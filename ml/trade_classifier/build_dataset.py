"""Builds data/trade_text.csv, the TrustHire Job Text dataset.

Two sources:
- the titles of the app's demo jobs (app/assets/seed/jobs.json), labelled with
  the job's first trade tag;
- data/written*.txt, sentences written for this dataset in English, Roman Urdu
  and Urdu: job requests for the 19 trades, questions about using the app
  (app_help), and off-topic questions the app must refuse.

Every row gets a category. For a trade or app_help it is the label; for an
off-topic question it is the kind of question (general knowledge, chit chat,
trade words that are not a request, and so on), set by "#: name" lines.

Exact repeats (after lower-casing and removing punctuation) are kept once, so the
same sentence can never be in both the training and the test part.

data/challenge.txt is written to data/challenge.csv on its own. It is never
used for training; a training sentence that repeats a challenge sentence is
dropped.

Run from this folder: python build_dataset.py
"""

import csv
import json
import re
from pathlib import Path

HERE = Path(__file__).parent
SEED = HERE.parent.parent / "app" / "assets" / "seed" / "jobs.json"
WRITTEN = sorted((HERE / "data").glob("written*.txt"))
OUT = HERE / "data" / "trade_text.csv"
CHALLENGE = HERE / "data" / "challenge.txt"
CHALLENGE_OUT = HERE / "data" / "challenge.csv"
FIELDS = ["text", "label", "category", "language", "source"]
LANG = {"en": "English", "ru": "Roman Urdu", "ur": "Urdu"}


def normalise(text):
    """Lower case, punctuation removed, single spaces. Also used by train.py."""
    text = text.lower()
    text = re.sub(r"[^\w\s]", " ", text)
    return re.sub(r"\s+", " ", text).strip()


def read_sentences(path):
    """(text, label, language, category) for every sentence line of a file."""
    label = category = None
    for line in path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line.startswith("## "):
            label = line[3:].strip()
            category = label if label != "off_topic" else "general (round 1)"
        elif line.startswith("#:"):
            category = line[2:].strip() if label == "off_topic" else label
        elif line and not line.startswith("#"):
            code, text = line.split("|", 1)
            yield text, label, LANG[code], category


def write(path, rows):
    with path.open("w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=FIELDS)
        writer.writeheader()
        writer.writerows(rows)


def main():
    challenge = [{"text": t.strip(), "label": l, "category": c, "language": g, "source": "challenge"}
                 for t, l, g, c in read_sentences(CHALLENGE)]
    write(CHALLENGE_OUT, challenge)
    rows, seen = [], {normalise(r["text"]) for r in challenge}

    def add(text, label, language, source, category):
        key = normalise(text)
        if key and key not in seen:
            seen.add(key)
            rows.append({"text": text.strip(), "label": label, "category": category,
                         "language": language, "source": source})

    for job in json.loads(SEED.read_text(encoding="utf-8")):
        if job.get("title") and job.get("tags"):
            add(job["title"], job["tags"][0], "English", "demo job title", job["tags"][0])

    for path in WRITTEN:
        for text, label, language, category in read_sentences(path):
            add(text, label, language, "written", category)

    write(OUT, rows)
    print(f"{len(rows)} rows written to {OUT.name}, {len(challenge)} to {CHALLENGE_OUT.name}")


if __name__ == "__main__":
    main()
