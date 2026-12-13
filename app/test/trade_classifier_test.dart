import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trust_hire/app/job_controller.dart';
import 'package:trust_hire/features/assistant/assistant_engine.dart';
import 'package:trust_hire/features/assistant/assistant_screen.dart';
import 'package:trust_hire/features/assistant/assistant_search.dart';
import 'package:trust_hire/features/create_job/create_job_screen.dart';
import 'package:trust_hire/l10n/app_localizations.dart';
import 'package:trust_hire/models/job.dart';
import 'package:trust_hire/models/job_tag.dart';
import 'package:trust_hire/services/job_repository.dart';
import 'package:trust_hire/services/local_store.dart';
import 'package:trust_hire/services/media_store.dart';
import 'package:trust_hire/services/ml/trade_classifier.dart';
import 'package:trust_hire/widgets/tag_tile.dart';

import 'support/fake_ai.dart';
import 'support/harness.dart';
import 'support/test_strings.dart';

/// The trade classifier of `ml/trade_classifier` (report, Section 4.3), run
/// in the app: that it answers as scikit-learn does, that the assistant
/// refuses what it should and only that, and that the job form suggests a
/// trade without choosing it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Read from the files, not the asset bundle: a plain test has no bundle.
  final classifier = TradeClassifier.fromJson(
    jsonDecode(File(TradeClassifier.asset).readAsStringSync())
        as Map<String, Object?>,
  );

  late AppStrings strings;
  setUpAll(() async => strings = await loadStrings());

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    rootBundle.clear();
    TradeClassifier.forget();
  });

  test('ATC-45 FR-157: gives the class scikit-learn gives, for every '
      'sentence of the dataset and the challenge set', () {
    final cases =
        (jsonDecode(
                  File(
                    'test/fixtures/trade_classifier_cases.json',
                  ).readAsStringSync(),
                )
                as List)
            .cast<Map<String, Object?>>();
    expect(cases.length, greaterThan(1400));

    final wrong = <String>[];
    for (final c in cases) {
      final text = c['text']! as String;
      final scores = classifier.scores(text);
      var best = 0;
      for (var i = 1; i < scores.length; i++) {
        if (scores[i] > scores[best]) best = i;
      }
      if (classifier.classes[best] != c['label'] ||
          (scores[best] - (c['score']! as num)).abs() > 1e-5) {
        wrong.add('$text: ${classifier.classes[best]} ${scores[best]}');
      }
    }
    expect(wrong, isEmpty);
  });

  test('the letter groups are scikit-learn\'s', () {
    expect(TradeClassifier.normalise('  Nalka   LEAK!! ہے؟ '), 'nalka leak ہے');
    expect(TradeClassifier.letterGroups('ab', 1, 3), [
      ' ', 'a', 'b', ' ', //
      ' a', 'ab', 'b ', //
      ' ab', 'ab ',
    ]);
    // A word shorter than the longest group is counted once, whole.
    expect(TradeClassifier.letterGroups('a', 1, 5), [
      ' ',
      'a',
      ' ',
      ' a',
      'a ',
      ' a ',
    ]);
    expect(classifier.classify(''), isNull);
    expect(classifier.classify('?!'), isNull);
  });

  group('the assistant', () {
    const engine = AssistantEngine();
    final now = DateTime(2026, 12, 14, 10);
    const here = JobLocation(latitude: 31.52, longitude: 74.35);
    final jobs = [
      Job(
        id: 'paint-1',
        location: here,
        createdAt: now.subtract(const Duration(days: 1)),
        title: 'Paint two rooms',
        tags: const {JobTag.painting},
        postedBy: 'hirer-1',
      ),
    ];
    AssistantData data() => AssistantData(
      jobs: jobs,
      listings: const [],
      names: const {},
      standing: const {},
      now: now,
      isWorker: true,
      myTrades: const {JobTag.painting},
      here: here,
    );

    test('ATC-46 FR-157, BR-52: refuses a question outside the app before '
        'searching or asking a model', () async {
      for (final question in [
        'What is the capital of France?',
        'Write my English essay for school',
        'Who won the cricket match yesterday?',
        'mujhe python code likh do',
        'آج موسم کیسا ہے؟',
        'Tell me a joke',
      ]) {
        final model = ScriptedModel(const []);
        final reply = await engine.answer(
          question,
          data: data(),
          model: model,
          classifier: classifier,
        );
        expect(reply.offTopic, isTrue, reason: question);
        expect(reply.jobs, isEmpty, reason: question);
        expect(model.requests, isEmpty, reason: '$question reached the model');
      }
    });

    test('ATC-47 FR-157: still answers requests for work or workers, '
        'including short searches the classifier alone would refuse', () async {
      for (final request in [
        'painting jobs near me',
        'plumber chahiye',
        'who can fix wiring?',
        'electrical jobs in Lahore',
        'رنگ کا کام',
        'Need someone to paint my room',
        'any work today?',
        'find work',
        'who is good near me',
      ]) {
        final reply = await engine.answer(
          request,
          data: data(),
          classifier: classifier,
        );
        expect(reply.offTopic, isFalse, reason: request);
      }
      // A painting search still finds the painting job.
      final reply = await engine.answer(
        'painting jobs near me',
        data: data(),
        classifier: classifier,
      );
      expect([for (final hit in reply.jobs) hit.id], ['paint-1']);
    });

    test('a question about the app is not refused', () async {
      final reply = await engine.answer(
        'how do I post a job',
        data: data(),
        classifier: classifier,
      );
      expect(reply.offTopic, isFalse);
    });
  });

  testWidgets('ATC-49 FR-157: the assistant screen says it can only help '
      'with TrustHire', (tester) async {
    final store = (await tester.runAsync(LocalStore.open))!;
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      appHarness(store: store, child: const AssistantScreen()),
    );
    await tester.runAsync(TradeClassifier.load);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'What is the weather?');
    await tester.tap(find.byTooltip('Ask'));
    await tester.pumpAndSettle();

    expect(find.text(strings.assistantOffTopic), findsOneWidget);
    expect(find.text(strings.assistantHelp), findsNothing);
  });

  testWidgets('ATC-48 FR-028: the job form suggests the trade its words '
      'describe, and adds it only when tapped', (tester) async {
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = await LocalStore.open();
    final jobs = JobController(JobRepository(store, MediaStore(store)));
    await tester.pumpWidget(
      appHarness(
        store: store,
        jobs: jobs,
        child: const CreateJobScreen(initialLocation: here),
      ),
    );
    // The model is read from the bundle once the form opens.
    await tester.runAsync(TradeClassifier.load);
    await tester.pump();

    bool plumbingChosen() => tester
        .widgetList<TagTile>(find.byType(TagTile))
        .any((tile) => tile.tag == JobTag.plumbing && tile.selected);

    expect(find.byKey(const ValueKey('trade-suggestion')), findsNothing);

    await tester.enterText(
      find.byType(TextField).first,
      'Kitchen tap is leaking',
    );
    await tester.pump();

    final chip = find.byKey(const ValueKey('trade-suggestion'));
    expect(chip, findsOneWidget);
    expect(find.text(strings.tradeSuggestion), findsOneWidget);
    expect(
      find.descendant(of: chip, matching: find.text(strings.tagPlumbing)),
      findsOneWidget,
    );
    expect(plumbingChosen(), isFalse, reason: 'suggested, not chosen');

    await tester.tap(chip);
    await tester.pump();

    expect(plumbingChosen(), isTrue);
    // Chosen now, so no longer offered.
    expect(find.byKey(const ValueKey('trade-suggestion')), findsNothing);
  });
}

const here = JobLocation(latitude: 31.52, longitude: 74.35);
