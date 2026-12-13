"""Copies the trained model into the app and writes the answers the app must give.

    python export_for_app.py      (after train.py)

Writes:
  app/assets/ml/trade_classifier.json            the model, as train.py exported it
  app/test/fixtures/trade_classifier_cases.json  every sentence with the class and score
                                                 this script gives it

The app runs the model in Dart (app/lib/services/ml/trade_classifier.dart). Its test
reads the cases file and must give the same class for every sentence. This script
first checks its own plain-Python reading of the model against scikit-learn, so the
cases are what scikit-learn would answer.
"""

import csv
import json
import math
import shutil
from pathlib import Path

import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer

from build_dataset import normalise

HERE = Path(__file__).resolve().parent
APP = HERE.parent.parent / "app"
MODEL = HERE / "results" / "model.json"


def letter_groups(text, low, high):
    """scikit-learn's char_wb analyzer: groups of letters inside each word, the
    word padded with a space on both sides."""
    out = []
    for word in text.split():
        w = " " + word + " "
        for n in range(low, high + 1):
            offset = 0
            out.append(w[offset:offset + n])
            while offset + n < len(w):
                offset += 1
                out.append(w[offset:offset + n])
            if offset == 0:  # a short word is counted once
                break
    return out


def scores(model, index, text):
    counts = {}
    for g in letter_groups(normalise(text), *model["ngram_range"]):
        if g in index:
            counts[index[g]] = counts.get(index[g], 0) + 1
    x = {i: (1 + math.log(c)) * model["idf"][i] for i, c in counts.items()}
    norm = math.sqrt(sum(v * v for v in x.values()))
    if norm:
        x = {i: v / norm for i, v in x.items()}
    return [sum(row[i] * v for i, v in x.items()) + b for row, b in zip(model["coef"], model["intercept"])]


def main():
    model = json.loads(MODEL.read_text(encoding="utf-8"))
    index = {g: i for i, g in enumerate(model["vocabulary"])}
    classes = model["classes"]

    texts = [r["text"] for r in csv.DictReader((HERE / "data" / "trade_text.csv").open(encoding="utf-8"))]
    texts += [r["text"] for r in csv.DictReader((HERE / "data" / "challenge.csv").open(encoding="utf-8"))]
    texts += ["", "   ", "???", "123", "ok"]  # edge cases: nothing to read

    # Plain Python against scikit-learn, with the same vocabulary and IDF.
    vec = TfidfVectorizer(analyzer="char_wb", ngram_range=tuple(model["ngram_range"]), sublinear_tf=True,
                          vocabulary=index)
    vec.fit(["a"])
    vec.idf_ = np.array(model["idf"])
    sk = vec.transform([normalise(t) for t in texts]) @ np.array(model["coef"]).T + np.array(model["intercept"])
    mine = np.array([scores(model, index, t) for t in texts])
    gap = float(np.abs(sk - mine).max())
    assert gap < 1e-9, gap
    print(f"plain Python matches scikit-learn on {len(texts)} sentences (largest difference {gap:.1e})")

    cases = [{"text": t, "label": classes[int(np.argmax(s))], "score": round(float(max(s)), 6)}
             for t, s in zip(texts, mine)]
    (APP / "assets" / "ml").mkdir(parents=True, exist_ok=True)
    shutil.copyfile(MODEL, APP / "assets" / "ml" / "trade_classifier.json")
    (APP / "test" / "fixtures").mkdir(parents=True, exist_ok=True)
    (APP / "test" / "fixtures" / "trade_classifier_cases.json").write_text(
        json.dumps(cases, ensure_ascii=False, indent=0), encoding="utf-8", newline="\n")
    print(f"wrote the model and {len(cases)} cases into {APP}")


if __name__ == "__main__":
    main()
