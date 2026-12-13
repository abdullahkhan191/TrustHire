"""Trains and evaluates the TrustHire trade classifier.

Input: data/trade_text.csv (run build_dataset.py first).
Output, in results/:
  metrics.json            every number reported
  report.txt              per-class precision, recall and F1 on the test set
  model_comparison.png    5-fold cross-validation of four candidate models
  confusion_matrix.png    test set confusion matrix of the chosen model
  per_class_f1.png        test set F1 for every class
  refusal_by_category.png how often each kind of sentence is refused
  threshold.png           refusal threshold chosen on the training part
  model.json              the trained model, for the app

Steps:
1. Split the dataset 80/20, stratified by class, with a fixed seed.
2. Compare four models with 5-fold cross-validation on the training part only.
   Each model's settings are chosen by a small grid search inside the same
   folds. The model with the best mean macro F1 is chosen.
3. Train the chosen model on the whole training part and test it once on the
   test part, which no step before has seen.
4. Run the app's existing keyword rules on the same test part as a baseline.
5. Refuse when unsure: a sentence is also refused when the model's best score
   is below a threshold. The threshold is chosen on the training part only
   (cross-validated scores), to get the best F2 for refusing, a measure that
   counts a missed off-topic question twice as much as a wrong refusal.
   "No threshold" is one of the choices, and wins a tie.
6. Refusal check: 5-fold cross-validation over the whole dataset, so every
   sentence is predicted once by a model that never saw it, then the share
   refused (predicted off_topic) is counted for every category.
7. Challenge set: data/challenge.csv, written separately and never used for
   training or for choosing anything, is tested once with the final model.

Run from this folder: python train.py
"""

import csv
import json
import re
from pathlib import Path

import matplotlib
import numpy as np
from sklearn.feature_extraction.text import CountVectorizer, TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (accuracy_score, classification_report, confusion_matrix,
                             precision_recall_fscore_support)
from sklearn.base import clone
from sklearn.model_selection import (GridSearchCV, StratifiedKFold, cross_val_predict, cross_val_score,
                                     train_test_split)
from sklearn.naive_bayes import MultinomialNB
from sklearn.pipeline import Pipeline
from sklearn.svm import LinearSVC

from build_dataset import normalise

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

HERE = Path(__file__).parent
RESULTS = HERE / "results"
INTENT = HERE.parent.parent / "app" / "lib" / "features" / "assistant" / "assistant_intent.dart"
SEED = 42
OFF = "off_topic"


def letters(n=(1, 5)):
    """TF-IDF of letter groups of 1 to 5 characters inside each word."""
    return TfidfVectorizer(analyzer="char_wb", ngram_range=n, sublinear_tf=True)


# name: (pipeline, settings tried by the grid search)
CANDIDATES = {
    "Naive Bayes (letter groups)": (
        lambda: Pipeline([("vec", CountVectorizer(analyzer="char_wb", ngram_range=(1, 5))), ("clf", MultinomialNB())]),
        {"clf__alpha": [0.03, 0.1, 0.3]}),
    "Logistic regression (words)": (
        lambda: Pipeline([("vec", TfidfVectorizer(ngram_range=(1, 2), sublinear_tf=True)),
                          ("clf", LogisticRegression(max_iter=5000))]),
        {"clf__C": [5, 20, 100]}),
    "Logistic regression (letter groups)": (
        lambda: Pipeline([("vec", letters()), ("clf", LogisticRegression(max_iter=5000))]),
        {"clf__C": [5, 20, 100]}),
    "Linear SVM (letter groups)": (
        lambda: Pipeline([("vec", letters()), ("clf", LinearSVC())]),
        {"clf__C": [0.3, 1, 3]}),
}


# --- Baseline: the keyword rules in assistant_intent.dart -------------------

def keyword_rules():
    """Reads the _trade word lists from the app's Dart source."""
    src = INTENT.read_text(encoding="utf-8")
    block = src[src.index("static const _trade"):]
    block = block[:block.index("\n  };")]
    rules = []
    for m in re.finditer(r"JobTag\.(\w+):\s*\[(.*?)\]", block, re.S):
        rules.append((m.group(1), re.findall(r"'([^']*)'", m.group(2))))
    return rules


def baseline_predict(text, rules):
    """First trade whose words match, as the app does; no match means the app
    cannot tell, which here counts as off-topic."""
    tokens = re.findall(r"\w+", text.lower())
    flat = " " + " ".join(tokens) + " "

    def has(term):
        if " " in term:
            return (" " + term) in flat
        if re.search(r"[^\x00-\x7F]", term):
            return any(t.startswith(term) for t in tokens)
        if term.startswith("="):
            return term[1:] in tokens
        return any(t.startswith(term) for t in tokens)

    for tag, terms in rules:
        if any(has(t) for t in terms):
            return tag
    return OFF


# --- Helpers -----------------------------------------------------------------

def scores(y_true, y_pred):
    p, r, f, _ = precision_recall_fscore_support(y_true, y_pred, average="macro", zero_division=0)
    return {"accuracy": accuracy_score(y_true, y_pred), "macro_precision": p, "macro_recall": r, "macro_f1": f}


def off_topic_scores(y_true, y_pred):
    """Refusing off-topic questions, as a yes/no task."""
    t = np.array([y == OFF for y in y_true])
    p = np.array([y == OFF for y in y_pred])
    tp, fp, fn = int((t & p).sum()), int((~t & p).sum()), int((t & ~p).sum())
    prec = tp / (tp + fp) if tp + fp else 0.0
    rec = tp / (tp + fn) if tp + fn else 0.0
    return {"precision": prec, "recall": rec, "f1": 2 * prec * rec / (prec + rec) if prec + rec else 0.0,
            "refused": tp, "answered_by_mistake": fn, "refused_by_mistake": fp,
            "app_help_refused_by_mistake": int(sum(1 for y, q in zip(y_true, y_pred) if y == "app_help" and q == OFF))}


def with_threshold(scores, classes, t):
    """Off-topic when the model says so, or when its best score is below t."""
    off = classes.index(OFF)
    best = scores.argmax(axis=1)
    return [OFF if b == off or s.max() < t else classes[b] for b, s in zip(best, scores)]


def f2(y_true, y_pred):
    o = off_topic_scores(y_true, y_pred)
    p, r = o["precision"], o["recall"]
    return 5 * p * r / (4 * p + r) if p + r else 0.0


def main():
    RESULTS.mkdir(exist_ok=True)
    rows = list(csv.DictReader((HERE / "data" / "trade_text.csv").open(encoding="utf-8")))
    texts = [normalise(r["text"]) for r in rows]
    labels = [r["label"] for r in rows]
    idx = np.arange(len(rows))
    tr, te = train_test_split(idx, test_size=0.2, stratify=labels, random_state=SEED)
    x_tr, y_tr = [texts[i] for i in tr], [labels[i] for i in tr]
    x_te, y_te = [texts[i] for i in te], [labels[i] for i in te]

    # 2. Model comparison, training part only.
    folds = StratifiedKFold(n_splits=5, shuffle=True, random_state=SEED)
    comparison, fitted = {}, {}
    for name, (build, grid) in CANDIDATES.items():
        search = GridSearchCV(build(), grid, cv=folds, scoring="f1_macro").fit(x_tr, y_tr)
        k = search.best_index_
        f1_mean, f1_std = search.cv_results_["mean_test_score"][k], search.cv_results_["std_test_score"][k]
        acc = cross_val_score(search.best_estimator_, x_tr, y_tr, cv=folds, scoring="accuracy")
        comparison[name] = {"settings": search.best_params_, "f1_mean": f1_mean, "f1_std": f1_std,
                            "acc_mean": acc.mean(), "acc_std": acc.std()}
        fitted[name] = search.best_estimator_  # refitted on the whole training part
        print(f"CV {name:38s} F1 {f1_mean:.3f} ± {f1_std:.3f}   accuracy {acc.mean():.3f} ± {acc.std():.3f}   {search.best_params_}")
    chosen = max(comparison, key=lambda n: comparison[n]["f1_mean"])

    # 3. Final model, tested once.
    model = fitted[chosen]
    pred = list(model.predict(x_te))
    score = model.decision_function(x_te)
    classes = list(model.classes_)
    top3 = np.mean([y in [classes[k] for k in np.argsort(-p)[:3]] for y, p in zip(y_te, score)])
    test = scores(y_te, pred) | {"top3_accuracy": float(top3)}
    by_language = {}
    for lang in ("English", "Roman Urdu", "Urdu"):
        k = [j for j, i in enumerate(te) if rows[i]["language"] == lang]
        by_language[lang] = {"n": len(k), "accuracy": accuracy_score([y_te[j] for j in k], [pred[j] for j in k])}

    # 4. Baseline on the same test rows.
    rules = keyword_rules()
    base = [baseline_predict(rows[i]["text"], rules) for i in te]

    # 5. Refusal threshold, from cross-validated scores on the training part only.
    tr_scores = cross_val_predict(clone(model), x_tr, y_tr, cv=folds, method="decision_function")
    grid = [-np.inf] + list(np.round(np.arange(-1.0, 0.41, 0.05), 2))
    curve = []
    for t in grid:
        p = with_threshold(tr_scores, classes, t)
        o = off_topic_scores(y_tr, p)
        inside = [q for y, q in zip(y_tr, p) if y != OFF]
        curve.append({"t": float(t), "f2": f2(y_tr, p), "off_topic_answered": 1 - o["recall"],
                      "in_scope_refused": sum(q == OFF for q in inside) / len(inside)})
    threshold = max(curve, key=lambda c: c["f2"])["t"]  # max() keeps the first of a tie: no threshold
    pred_t = with_threshold(score, classes, threshold)
    test_t = scores(y_te, pred_t) | {"off_topic": off_topic_scores(y_te, pred_t)}
    threshold_chart(curve, threshold)

    # 6. Refusal by category, every sentence predicted once by a model that never saw it.
    every = with_threshold(cross_val_predict(clone(model), texts, labels, cv=folds, method="decision_function"),
                           classes, threshold)
    refusal = {}
    for r, p in zip(rows, every):
        c = r["category"] if r["label"] == OFF else ("app help" if r["label"] == "app_help" else "job requests (19 trades)")
        n, k = refusal.get(c, (0, 0))
        refusal[c] = (n + 1, k + (p == OFF))
    refusal = {c: {"n": n, "refused": k, "rate": k / n} for c, (n, k) in refusal.items()}
    off_all = off_topic_scores(labels, list(every))
    leaks = [{"text": r["text"], "category": r["category"], "predicted": p}
             for r, p in zip(rows, every) if r["label"] == OFF and p != OFF]

    mistakes = [{"text": rows[i]["text"], "true": y_te[j], "predicted": pred[j]}
                for j, i in enumerate(te) if pred[j] != y_te[j]]
    metrics = {
        "dataset": {"rows": len(rows), "train": len(tr), "test": len(te), "classes": len(classes)},
        "cross_validation_on_train": comparison,
        "chosen_model": chosen,
        "test": test,
        "test_off_topic": off_topic_scores(y_te, pred),
        "test_by_language": by_language,
        "baseline_keyword_rules": scores(y_te, base) | {"off_topic": off_topic_scores(y_te, base)},
        "test_mistakes": mistakes,
        "refusal_threshold": None if threshold == -np.inf else threshold,
        "threshold_curve_on_train": curve,
        "test_with_threshold": test_t,
        "refusal_cross_validated_all_rows_with_threshold": off_all,
        "refusal_by_category": refusal,
        "off_topic_answered_by_mistake": leaks,
    }
    (RESULTS / "metrics.json").write_text(json.dumps(metrics, indent=2, ensure_ascii=False), encoding="utf-8")
    (RESULTS / "report.txt").write_text(classification_report(y_te, pred, digits=3, zero_division=0), encoding="utf-8")

    print(f"\nChosen: {chosen}\nTest ({len(te)} rows): " + ", ".join(f"{k} {v:.3f}" for k, v in test.items()))
    print("Off-topic blocking:", {k: round(v, 3) if isinstance(v, float) else v for k, v in metrics["test_off_topic"].items()})
    print("By language:", {k: f"{v['accuracy']:.3f} (n={v['n']})" for k, v in by_language.items()})
    b = metrics["baseline_keyword_rules"]
    print(f"Baseline keyword rules: accuracy {b['accuracy']:.3f}, macro F1 {b['macro_f1']:.3f}, off-topic recall {b['off_topic']['recall']:.3f}")
    print(f"Mistakes ({len(mistakes)}):")
    for m in mistakes:
        print(f"  {m['true']:>15} -> {m['predicted']:<15} {m['text']}")
    # 7. Challenge set, tested once.
    ch = list(csv.DictReader((HERE / "data" / "challenge.csv").open(encoding="utf-8")))
    ch_pred = with_threshold(model.decision_function([normalise(r["text"]) for r in ch]), classes, threshold)
    ch_y = [r["label"] for r in ch]
    in_scope = [(y, p) for y, p in zip(ch_y, ch_pred) if y != OFF]
    challenge = {
        "rows": len(ch), "accuracy": accuracy_score(ch_y, ch_pred),
        "off_topic": off_topic_scores(ch_y, ch_pred),
        "job_requests_right_trade": sum(y == p for y, p in in_scope if y != "app_help") / sum(1 for y, _ in in_scope if y != "app_help"),
        "wrong": [{"text": r["text"], "true": y, "predicted": p} for r, y, p in zip(ch, ch_y, ch_pred) if y != p],
    }
    metrics["challenge_set"] = challenge
    (RESULTS / "metrics.json").write_text(json.dumps(metrics, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"\nChallenge set ({len(ch)}): accuracy {challenge['accuracy']:.3f}, right trade {challenge['job_requests_right_trade']:.3f}, "
          f"off-topic {challenge['off_topic']}")
    for w in challenge["wrong"]:
        print(f"  {w['true']:>15} -> {w['predicted']:<15} {w['text']}")

    print(f"\nThreshold {threshold}. Test with it: accuracy {test_t['accuracy']:.3f}, macro F1 {test_t['macro_f1']:.3f}, "
          f"off-topic {test_t['off_topic']}")
    print("Refusal with threshold, cross-validated over all rows:", {k: round(v, 3) if isinstance(v, float) else v for k, v in off_all.items()})
    for c, v in sorted(refusal.items(), key=lambda kv: kv[1]["rate"]):
        print(f"  {c:30s} {v['refused']:4d} / {v['n']:<4d} refused ({v['rate']:.0%})")
    print(f"Off-topic answered by mistake ({len(leaks)}):")
    for m in leaks:
        print(f"  [{m['category']}] -> {m['predicted']}: {m['text']}")

    charts(comparison, chosen, y_te, pred, classes)
    refusal_chart(refusal)
    export(model, classes, threshold)


def charts(comparison, chosen, y_te, pred, classes):
    names = list(comparison)
    fig, ax = plt.subplots(figsize=(8, 3.6))
    means = [comparison[n]["f1_mean"] for n in names]
    stds = [comparison[n]["f1_std"] for n in names]
    bars = ax.barh(names, means, xerr=stds, color=["#1f5f8b" if n == chosen else "#9db4c8" for n in names], capsize=4)
    for b, m, sd in zip(bars, means, stds):
        ax.text(m + sd + 0.02, b.get_y() + b.get_height() / 2, f"{m:.3f}", va="center")
    ax.set_xlim(0, 1)
    ax.set_xlabel("Macro F1, 5-fold cross-validation on the training part")
    ax.set_title("Model comparison")
    fig.tight_layout()
    fig.savefig(RESULTS / "model_comparison.png", dpi=200)
    plt.close(fig)

    cm = confusion_matrix(y_te, pred, labels=classes)
    fig, ax = plt.subplots(figsize=(9, 8))
    ax.imshow(cm, cmap="Blues")
    ax.set_xticks(range(len(classes)), classes, rotation=60, ha="right")
    ax.set_yticks(range(len(classes)), classes)
    for i in range(len(classes)):
        for j in range(len(classes)):
            if cm[i, j]:
                ax.text(j, i, cm[i, j], ha="center", va="center", color="white" if cm[i, j] > cm.max() / 2 else "black", fontsize=9)
    ax.set_xlabel("Predicted class")
    ax.set_ylabel("True class")
    ax.set_title("Confusion matrix on the test part")
    fig.tight_layout()
    fig.savefig(RESULTS / "confusion_matrix.png", dpi=200)
    plt.close(fig)

    _, _, f1, support = precision_recall_fscore_support(y_te, pred, labels=classes, zero_division=0)
    order = np.argsort(f1)
    fig, ax = plt.subplots(figsize=(8, 6))
    ax.barh([classes[k] for k in order], [f1[k] for k in order], color="#1f5f8b")
    for n, k in enumerate(order):
        ax.text(f1[k] + 0.01, n, f"{f1[k]:.2f} (n={support[k]})", va="center", fontsize=8)
    ax.set_xlim(0, 1.15)
    ax.set_xlabel("F1 score on the test part")
    ax.set_title("F1 score by class")
    fig.tight_layout()
    fig.savefig(RESULTS / "per_class_f1.png", dpi=200)
    plt.close(fig)


def refusal_chart(refusal):
    names = sorted(refusal, key=lambda c: refusal[c]["rate"])
    fig, ax = plt.subplots(figsize=(8, 5.5))
    colors = ["#c0392b" if c in ("app help", "job requests (19 trades)") else "#1f5f8b" for c in names]
    ax.barh(names, [refusal[c]["rate"] for c in names], color=colors)
    for n, c in enumerate(names):
        v = refusal[c]
        ax.text(v["rate"] + 0.01, n, f"{v['rate']:.0%} ({v['refused']}/{v['n']})", va="center", fontsize=8)
    ax.set_xlim(0, 1.2)
    ax.set_xlabel("Share refused as off-topic (5-fold cross-validation, every sentence tested once)")
    ax.set_title("Refusal by kind of sentence: blue should be high, red should be low")
    fig.tight_layout()
    fig.savefig(RESULTS / "refusal_by_category.png", dpi=200)
    plt.close(fig)


def threshold_chart(curve, chosen):
    curve = [c for c in curve if c["t"] != -np.inf]
    t = [c["t"] for c in curve]
    fig, ax = plt.subplots(figsize=(8, 4))
    ax.plot(t, [c["off_topic_answered"] for c in curve], label="Off-topic answered by mistake", color="#c0392b")
    ax.plot(t, [c["in_scope_refused"] for c in curve], label="Job or app question refused by mistake", color="#1f5f8b")
    ax.plot(t, [c["f2"] for c in curve], label="F2 for refusing", color="#555555", linestyle="--")
    if chosen != -np.inf:
        ax.axvline(chosen, color="black", linewidth=0.8)
        ax.text(chosen + 0.02, 0.9, f"chosen {chosen}", fontsize=9)
    else:
        ax.text(t[0], 0.9, "chosen: no threshold (none did better)", fontsize=9)
    ax.set_xlabel("Threshold on the model's best score (below it, refuse)")
    ax.set_ylabel("Share (training part, 5-fold)")
    ax.set_ylim(0, 1)
    ax.legend(fontsize=8, loc="center left")
    ax.set_title("Choosing the refusal threshold")
    fig.tight_layout()
    fig.savefig(RESULTS / "threshold.png", dpi=200)
    plt.close(fig)


def export(model, classes, threshold):
    """Writes what the app needs to run the model: the letter groups with their
    IDF weights, and the weights and bias of every class."""
    vec, clf = model.steps[0][1], model.steps[1][1]
    vocab = sorted(vec.vocabulary_, key=vec.vocabulary_.get)
    data = {
        "model": type(clf).__name__, "analyzer": "char_wb", "ngram_range": list(vec.ngram_range),
        "sublinear_tf": True, "norm": "l2",
        "classes": classes, "refuse_below": None if threshold == -np.inf else threshold, "vocabulary": vocab,
        "idf": [round(float(v), 5) for v in vec.idf_],
        "coef": [[round(float(v), 5) for v in row] for row in clf.coef_],
        "intercept": [round(float(v), 5) for v in clf.intercept_],
    }
    (RESULTS / "model.json").write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"model.json: {len(vocab)} letter groups x {len(classes)} classes")


if __name__ == "__main__":
    main()
