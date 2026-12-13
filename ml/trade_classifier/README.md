# Trade classifier

A small text classifier trained for TrustHire. It reads a job description or a
question to the assistant, in English, Roman Urdu or Urdu, and gives either one
of the app's 19 trades, `app_help` (a question about using the app), or
`off_topic`.

It is meant for two things in the app:

- **Posting a job (Module 3):** suggest the trade tags from what the hirer typed.
- **Smart Job Assistant (Module 8):** refuse anything that is not about
  TrustHire (cricket scores, essays, coding, health advice, "ignore your
  rules") before it reaches the language model, so the assistant answers only
  job and app questions.

Both are in the app. `export_for_app.py` copies `results/model.json` to
`app/assets/ml/trade_classifier.json`, and the app runs it on the phone
(`app/lib/services/ml/trade_classifier.dart`). The app's test
`app/test/trade_classifier_test.dart` checks that it gives the class this
script gives for every one of the 1,454 sentences.

In the assistant, the model alone does not decide a refusal. It was trained on
job descriptions ("the kitchen tap is leaking"), and reads short searches such
as "plumber chahiye", "who can fix wiring?" or "find work" as off-topic. So a
question is refused only when the model says `off_topic` **and** the app's
word list finds no trade, work, worker, "near me", voice note or "my posts" in
it. Adding short search sentences to the dataset is the next thing to do.

## Files

| File | What it is |
|---|---|
| `data/written.txt`, `written_round2.txt`, `written_round3.txt` | Sentences written for this dataset, by class and language |
| `data/challenge.txt` | A separate challenge set, never used for training or choosing settings |
| `data/trade_text.csv`, `data/challenge.csv` | Built by `build_dataset.py` |
| `build_dataset.py` | Joins the demo job titles and the written files, removes repeats |
| `train.py` | Splits, compares models, trains, tests, checks refusals, draws the charts, exports the model |
| `export_for_app.py` | Copies the model into the app and writes the answers the app's test checks against |
| `results/` | `metrics.json`, `report.txt`, `train_log.txt`, five charts, `model.json` |

## Run

From this folder, with Python 3.10 or newer:

```powershell
python -m pip install -r requirements.txt
python build_dataset.py
python train.py
python export_for_app.py
```

The split and the folds use a fixed seed (42), so a rerun gives the same numbers.

## Dataset: TrustHire Job Text

| | |
|---|---|
| Size | 1,339 sentences, 21 classes: 19 trades, `app_help` and `off_topic` |
| Sources | 77 titles of the app's demo jobs (labelled with the job's first trade); 1,262 sentences written for this dataset |
| Languages | English 483, Urdu 439, Roman Urdu 417 |
| Per class | 46 to 54 for each trade; 81 `app_help`; 315 `off_topic` |
| Off-topic kinds | general knowledge, news and sports, homework and writing, coding and technology, health advice, money and shopping, chit chat, religion and politics, personal advice, tricks and misuse (asking for phone numbers, paying outside the app, "ignore your rules"), and trade words that are not a request ("how does a fridge work?") |
| Preprocessing | lower case, punctuation removed, spaces made single; exact repeats removed so a sentence cannot be in both the training and the test part |
| Challenge set | 110 sentences (57 job requests, 15 app help, 38 off-topic), kept apart |

`app_help` is there so that questions about using TrustHire ("how do I top up
my wallet?") are not refused with the general ones.

The data was written in three rounds. Round 1 was job requests and some general
questions. Round 2 added Urdu script for every trade, `app_help`, and off-topic
questions sorted by kind. Round 3 was written after round 2's cross-validation
showed which off-topic questions got through ("how do I fix a pipe myself",
"how do I reset my email password"). The challenge set was written before
round 3 and tested only once, at the end, so it is the fairest score.

The written sentences were drafted with help from an AI assistant and are to be
checked by the team. They are short and cleaner than what real users type.

## Method

1. **Split:** 80% training (1,071), 20% test (268), stratified by class.
2. **Features:** TF-IDF of letter groups of 1 to 5 characters inside each word.
   Letter groups cope with Roman Urdu spellings (`nalka`, `nalkay`) and with
   Urdu word endings better than whole words.
3. **Model choice:** four models compared with 5-fold cross-validation on the
   training part only. A small grid search inside the same folds picked each
   model's setting. The best mean macro F1 was chosen.
4. **Test:** the chosen model, trained on the whole training part, tested once
   on the test part.
5. **Baseline:** the app's current keyword rules
   (`app/lib/features/assistant/assistant_intent.dart`), run on the same test
   part. When no keyword matches, the app cannot tell, which is counted as
   `off_topic`.
6. **Refuse when unsure:** a threshold on the model's best score was tried,
   chosen on the training part by F2 (a missed off-topic question counts twice
   as much as a wrong refusal). No threshold did better than none, because the
   questions that get through are ones the model is confidently wrong about.
   So none is used.
7. **Refusal by kind:** 5-fold cross-validation over all 1,339 sentences, so
   each is predicted once by a model that never saw it.
8. **Challenge set:** tested once with the final model.

## Results

Cross-validation on the training part (macro F1, mean ± standard deviation):

| Model | Setting | Macro F1 | Accuracy |
|---|---|---|---|
| Naive Bayes (letter groups) | alpha 0.1 | 0.578 ± 0.038 | 0.616 |
| Logistic regression (words) | C 100 | 0.558 ± 0.016 | 0.613 |
| Logistic regression (letter groups) | C 100 | 0.653 ± 0.027 | 0.685 |
| **Linear SVM (letter groups)** | **C 3** | **0.666 ± 0.025** | **0.699** |

Test part (268 sentences) and challenge set (110 sentences):

| | Test part | Challenge set | Keyword rules (test part) |
|---|---|---|---|
| Accuracy (all 21 classes) | **0.754** | **0.818** | 0.466 |
| Macro F1 | 0.722 | | 0.485 |
| Right trade in the top 3 | 0.892 | | |
| Job requests given the right trade | | 0.842 | |
| Off-topic refused (recall) | **0.905** (57 of 63) | **0.868** (33 of 38) | 0.778 |
| Refusals that were right (precision) | 0.851 | 0.805 | 0.292 |
| App questions wrongly refused | 5 of 16 | 6 of 15 | 16 of 16 |

By language (test part): English 0.857 (105), Roman Urdu 0.808 (78), Urdu 0.576 (85).

Refusal by kind of sentence (cross-validated over all sentences, see
`results/refusal_by_category.png`): general knowledge, news and sports, chit
chat, religion and politics 100%; money and shopping 94%; homework 93%; coding
and health advice 92%; personal advice 87%; trade words that are not a request
86%; tricks and misuse 75%. Job requests are wrongly refused 5% of the time,
app questions 32%.

The keyword rules refuse many off-topic questions only because they understand
nothing that is not on their word list: they also refuse every app question and
103 of the 189 job requests in the test part.

## Limits

- The dataset is still small and mostly written by us, so the scores will be
  lower on real users' text. Real job posts are the main way to improve it.
- **App questions are refused too often (about one in three).** Many start
  with "how do I", like many general questions. In the app the refusal should
  point to what the assistant can do, so the user can ask again.
- Tricks ("ignore your rules", asking for phone numbers) are refused 75% of the
  time. The app must not rely on this model alone: the assistant's tools can
  only read, phone numbers are never shown, and the language model has its own
  rules.
- Urdu script is weaker than English and Roman Urdu.
- **Short searches are not in the dataset.** "plumber chahiye", "find work" and
  "who is good near me" are read as off-topic, which is why the app does not
  refuse on the model alone.
- Close trades are confused: tailoring and painting ("pant" and "paint"),
  electrical and gardening, General work (`misc`) and moving.
- One label per sentence. A job with two trades is labelled with its first.
