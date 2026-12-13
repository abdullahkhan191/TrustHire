import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trust_hire/app/account_controller.dart';
import 'package:trust_hire/app/job_controller.dart';
import 'package:trust_hire/app/message_controller.dart';
import 'package:trust_hire/app/rating_controller.dart';
import 'package:trust_hire/app/wallet_controller.dart';
import 'package:trust_hire/features/create_job/create_job_screen.dart';
import 'package:trust_hire/features/jobs/job_details_sheet.dart';
import 'package:trust_hire/features/lifecycle/arrival_pin_widgets.dart';
import 'package:trust_hire/features/lifecycle/arrival_rules.dart';
import 'package:trust_hire/features/lifecycle/job_lifecycle.dart';
import 'package:trust_hire/features/lifecycle/job_status_panel.dart';
import 'package:trust_hire/features/messaging/messaging_rules.dart';
import 'package:trust_hire/features/messaging/thread_screen.dart';
import 'package:trust_hire/features/ratings/rating_rules.dart';
import 'package:trust_hire/l10n/app_localizations.dart';
import 'package:trust_hire/models/account.dart';
import 'package:trust_hire/models/arrival_pin.dart';
import 'package:trust_hire/models/job.dart';
import 'package:trust_hire/models/job_status.dart';
import 'package:trust_hire/models/job_tag.dart';
import 'package:trust_hire/models/rating.dart';
import 'package:trust_hire/models/wallet.dart';
import 'package:trust_hire/services/job_repository.dart';
import 'package:trust_hire/services/local_store.dart';
import 'package:trust_hire/services/media_store.dart';
import 'package:trust_hire/services/message_repository.dart';

import 'support/harness.dart';
import 'support/test_strings.dart';

/// Automated test cases for requirements in the FYP report. Each name starts
/// with its test case ID and the requirement or business rule it covers.
void main() {
  late AppStrings strings;

  setUpAll(() async => strings = await loadStrings());

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    rootBundle.clear();
  });

  const hirer = 'user-003';
  const worker = 'user-009';
  const somewhere = JobLocation(latitude: 33.7104, longitude: 73.0551);
  const lifecycle = JobLifecycle();

  Job job({
    String id = 'atc-job',
    JobStatus status = JobStatus.accepted,
    String? contactNumber,
  }) => Job(
    id: id,
    location: somewhere,
    createdAt: DateTime(2026, 12, 1),
    title: 'Fix the gate',
    tags: const {JobTag.misc},
    status: status,
    postedBy: hirer,
    acceptedWorkerId: status == JobStatus.open ? null : worker,
    agreedFare: status == JobStatus.open ? null : 3000,
    contactNumber: contactNumber,
    isLocal: true,
  );

  /// A store holding [saved] on top of the demo data.
  Future<(LocalStore, JobController)> appWith(List<Job> saved) async {
    final store = await LocalStore.open();
    final jobs = JobController(JobRepository(store, MediaStore(store)));
    await jobs.load();
    for (final one in saved) {
      await jobs.saveJob(one);
    }
    return (store, jobs);
  }

  Future<AccountController> signedInAs(LocalStore store, String id) async {
    final accounts = AccountController(store)..load();
    await accounts.switchTo(DemoAccounts.byId(id));
    return accounts;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void tallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('No phone numbers', () {
    testWidgets('ATC-01 FR-033: the job form asks for no phone number', (
      tester,
    ) async {
      tallScreen(tester);
      final (store, jobs) = await appWith(const []);
      await tester.pumpWidget(
        appHarness(
          store: store,
          jobs: jobs,
          child: const CreateJobScreen(initialLocation: somewhere),
        ),
      );
      await settle(tester);

      expect(find.text(strings.chatNotPhoneNote), findsOneWidget);
      expect(
        tester
            .widgetList<TextField>(find.byType(TextField))
            .where((field) => field.keyboardType == TextInputType.phone),
        isEmpty,
      );
    });

    Future<void> openDetails(WidgetTester tester, String viewer) async {
      tallScreen(tester);
      final (store, jobs) = await appWith([job(contactNumber: '0300 4471902')]);
      await tester.pumpWidget(
        appHarness(
          store: store,
          jobs: jobs,
          accounts: await signedInAs(store, viewer),
          child: Scaffold(
            body: JobDetailsSheet(
              jobId: 'atc-job',
              mediaStore: MediaStore(store),
            ),
          ),
        ),
      );
      await settle(tester);
    }

    testWidgets(
      'ATC-02 FR-147: an accepted job offers chat and shows no number',
      (tester) async {
        await openDetails(tester, worker);

        expect(find.text(strings.openMessages), findsOneWidget);
        expect(find.text(strings.cannotBidAccepted), findsNothing);
        expect(find.textContaining('4471902'), findsNothing);
      },
    );

    testWidgets('ATC-03 BR-55: a third person is offered no chat', (
      tester,
    ) async {
      await openDetails(tester, 'user-016');

      expect(find.text(strings.openMessages), findsNothing);
      expect(find.textContaining('4471902'), findsNothing);
    });
  });

  group('The worker submits and the hirer finishes', () {
    test('ATC-04 BR-15: work can be submitted only after arrival', () {
      expect(
        lifecycle.actionsFor(job(), role: JobRole.worker),
        isNot(contains(JobAction.submitWork)),
      );
      expect(
        lifecycle.actionsFor(
          job(status: JobStatus.inProgress),
          role: JobRole.worker,
        ),
        contains(JobAction.submitWork),
      );
      expect(job().withSubmission(note: 'early').status, JobStatus.accepted);
    });

    test('ATC-05 BR-17: submitting does not finish the job', () {
      final working = job(status: JobStatus.inProgress);
      expect(
        lifecycle.actionsFor(working, role: JobRole.hirer),
        isNot(contains(JobAction.markComplete)),
      );

      final sent = working.withSubmission(note: 'Gate fixed');
      expect(sent.status, JobStatus.submitted);
      expect(sent.submissionNote, 'Gate fixed');
      expect(lifecycle.actionsFor(sent, role: JobRole.hirer), [
        JobAction.markComplete,
      ]);
      expect(lifecycle.actionsFor(sent, role: JobRole.worker), isEmpty);
    });

    testWidgets(
      'ATC-06 FR-055, FR-139: submit, finish, and the worker pays commission',
      (tester) async {
        tallScreen(tester);
        final (store, jobs) = await appWith([
          job(status: JobStatus.inProgress),
        ]);
        final accounts = await signedInAs(store, worker);
        final wallet = WalletController(store)..setAccount(worker);

        await tester.pumpWidget(
          appHarness(
            store: store,
            jobs: jobs,
            accounts: accounts,
            wallet: wallet,
            child: Scaffold(
              body: Consumer<JobController>(
                builder: (_, controller, _) =>
                    JobStatusPanel(job: controller.jobById('atc-job')!),
              ),
            ),
          ),
        );
        await settle(tester);

        await tester.tap(find.text(strings.submitWork));
        await settle(tester);
        await tester.enterText(find.byType(TextField), 'Gate fixed');
        await tester.tap(find.text(strings.taskCompleted));
        await settle(tester);

        expect(jobs.jobById('atc-job')!.status, JobStatus.submitted);
        expect(find.text(strings.submittedForWorker), findsOneWidget);

        // The same phone, now used by the hirer.
        await accounts.switchTo(DemoAccounts.byId(hirer));
        wallet.setAccount(hirer);
        await settle(tester);
        await tester.tap(find.text(strings.markComplete));
        await settle(tester);

        expect(jobs.jobById('atc-job')!.status, JobStatus.completed);

        int commissionIn(String account) =>
            (WalletController(store)..setAccount(account)).wallet.entries
                .where(
                  (e) =>
                      e.kind == WalletEntryKind.commission &&
                      e.jobId == 'atc-job',
                )
                .length;

        expect(commissionIn(worker), 1, reason: 'the worker pays the 5%');
        expect(commissionIn(hirer), 0, reason: 'the hirer pays nothing extra');
      },
    );

    test('ATC-07 FR-055: submissions and bookings survive a reload', () async {
      final booking = Job(
        id: 'atc-booking',
        location: somewhere,
        createdAt: DateTime(2026, 12, 1),
        title: 'Deep clean',
        tags: const {JobTag.cleaning},
        postedBy: hirer,
        bookedWorkerId: worker,
        listedFare: 3000,
        agreedFare: 2925,
        isLocal: true,
      );
      final sent = job(status: JobStatus.inProgress).withSubmission(note: 'ok');
      final (store, _) = await appWith([booking, sent]);

      final reloaded = JobController(JobRepository(store, MediaStore(store)));
      await reloaded.load();

      expect(reloaded.jobById('atc-booking')!.bookedWorkerId, worker);
      expect(reloaded.jobById('atc-booking')!.listedFare, 3000);
      expect(reloaded.jobById('atc-job')!.status, JobStatus.submitted);
      expect(reloaded.jobById('atc-job')!.submissionNote, 'ok');
    });
  });

  group('Chat is read-only after the job ends', () {
    test('ATC-08 BR-55: which job states accept a message', () {
      const expected = <JobStatus, bool>{
        JobStatus.open: false,
        JobStatus.accepted: true,
        JobStatus.inProgress: true,
        JobStatus.submitted: true,
        JobStatus.completed: false,
        JobStatus.cancelled: false,
        JobStatus.expired: false,
      };

      for (final status in JobStatus.values) {
        expect(
          const MessagingRules().acceptsMessages(job(status: status)),
          expected[status],
          reason: status.id,
        );
      }
    });

    testWidgets('ATC-09 FR-172: a finished job shows the read-only banner', (
      tester,
    ) async {
      final (store, jobs) = await appWith([job(status: JobStatus.completed)]);
      await tester.pumpWidget(
        appHarness(
          store: store,
          jobs: jobs,
          accounts: await signedInAs(store, hirer),
          messages: MessageController(MessageRepository(store))
            ..setAccount(hirer),
          child: const ThreadScreen(jobId: 'atc-job'),
        ),
      );
      await settle(tester);

      expect(find.text(strings.messagesFinished), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });
  });

  group('Reputation', () {
    Future<void> openAsWorker(
      WidgetTester tester, {
      required bool rated,
    }) async {
      tallScreen(tester);
      final finished = job(id: 'atc-done', status: JobStatus.completed);
      final next = job(status: JobStatus.open);
      final (store, jobs) = await appWith([finished, next]);
      // Start with no reviews, so the demo data's own do not move the score.
      await store.writeCollection(StoreKeys.ratings, const []);
      final ratings = RatingController(store)..load();
      if (rated) {
        await ratings.rate(finished, role: JobRole.worker, stars: 4);
      }

      await tester.pumpWidget(
        appHarness(
          store: store,
          jobs: jobs,
          ratings: ratings,
          accounts: await signedInAs(store, worker),
          child: Scaffold(
            body: JobDetailsSheet(
              jobId: 'atc-job',
              mediaStore: MediaStore(store),
            ),
          ),
        ),
      );
      await settle(tester);
    }

    testWidgets("ATC-10 FR-040: a worker sees the hirer's rating", (
      tester,
    ) async {
      await openAsWorker(tester, rated: true);

      // One review of 4 where everybody's average is 4 stays at 4.0.
      expect(find.textContaining('4.0 (1 review)'), findsOneWidget);
    });

    testWidgets('ATC-11 FR-040: an unrated hirer is "Not rated yet"', (
      tester,
    ) async {
      await openAsWorker(tester, rated: false);

      expect(find.textContaining(strings.notRatedYet), findsOneWidget);
    });

    Rating stars(int value, int index) => Rating(
      id: 'r$index',
      jobId: 'j$index',
      side: RatedSide.worker,
      stars: value,
      createdAt: DateTime(2026, 12, 1),
    );

    test('ATC-12 BR-58: the score is (v x R + m x C) / (v + m)', () {
      // v = 1, R = 5, m = 5, C = 4: (5 + 20) / 6.
      expect(
        const RatingRules().reputationScore([stars(5, 0)], platformAverage: 4),
        closeTo(25 / 6, 0.0001),
      );
    });

    test('ATC-13 BR-58: no reviews give no score, many give your own', () {
      const rules = RatingRules();
      expect(rules.reputationScore(const [], platformAverage: 4), isNull);

      final many = [for (var i = 0; i < 995; i++) stars(5, i)];
      expect(
        rules.reputationScore(many, platformAverage: 3),
        closeTo(4.99, 0.001),
      );
    });
  });

  group('Arrival PIN', () {
    const rules = ArrivalRules();
    final start = DateTime(2026, 12, 13, 10);

    ArrivalPin pin() => ArrivalPin(code: '4821', createdAt: start);

    DateTime after(int minutes, [int seconds = 0]) =>
        start.add(Duration(minutes: minutes, seconds: seconds));

    Widget panel(LocalStore store, JobController jobs, AccountController who) =>
        appHarness(
          store: store,
          jobs: jobs,
          accounts: who,
          child: Scaffold(
            body: Consumer<JobController>(
              builder: (_, controller, _) => SingleChildScrollView(
                child: JobStatusPanel(job: controller.jobById('atc-job')!),
              ),
            ),
          ),
        );

    Future<void> type(WidgetTester tester, String code) async {
      for (final digit in code.split('')) {
        await tester.tap(find.widgetWithText(TextButton, digit));
      }
      await tester.pump();
    }

    String wrongFor(String code) =>
        '${(int.parse(code[0]) + 1) % 10}${code.substring(1)}';

    testWidgets('ATC-14 FR-149: confirming arrival shows the hirer a code', (
      tester,
    ) async {
      tallScreen(tester);
      final (store, jobs) = await appWith([job()]);
      await tester.pumpWidget(
        panel(store, jobs, await signedInAs(store, hirer)),
      );
      await settle(tester);

      await tester.tap(find.text(strings.confirmArrival));
      await settle(tester);

      final saved = jobs.jobById('atc-job')!;
      expect(saved.status, JobStatus.accepted, reason: 'not started yet');
      expect(saved.arrivalPin!.code, matches(RegExp(r'^\d{4}$')));
      expect(find.text(strings.arrivalPinGive), findsOneWidget);
      expect(
        find.text(saved.arrivalPin!.code.split('').join('  ')),
        findsOneWidget,
      );
    });

    testWidgets('ATC-15 SEC-10: the worker is never shown the code', (
      tester,
    ) async {
      tallScreen(tester);
      final (store, jobs) = await appWith([job().withArrivalPin(pin())]);
      await tester.pumpWidget(
        panel(store, jobs, await signedInAs(store, worker)),
      );
      await settle(tester);

      expect(find.byType(ArrivalPinCard), findsNothing);
      expect(find.textContaining('4  8  2  1'), findsNothing);
      expect(find.text(strings.arrivalPinEnter), findsOneWidget);
    });

    testWidgets('ATC-16 FR-150, FR-151, BR-15: the right code starts the job', (
      tester,
    ) async {
      tallScreen(tester);
      final fresh = const ArrivalRules().newPin(now: DateTime.now());
      final (store, jobs) = await appWith([job().withArrivalPin(fresh)]);
      await tester.pumpWidget(
        panel(store, jobs, await signedInAs(store, worker)),
      );
      await settle(tester);

      expect(find.text(strings.submitWork), findsNothing);
      await tester.tap(find.text(strings.arrivalPinEnter));
      await settle(tester);

      final startButton = find.widgetWithText(
        ElevatedButton,
        strings.arrivalPinStart,
      );
      await type(tester, fresh.code.substring(0, 3));
      expect(
        tester.widget<ElevatedButton>(startButton).onPressed,
        isNull,
        reason: 'disabled until all four digits are in',
      );
      await tester.tap(find.byTooltip(strings.arrivalPinDelete));
      await tester.tap(find.byTooltip(strings.arrivalPinDelete));
      await tester.tap(find.byTooltip(strings.arrivalPinDelete));

      await type(tester, wrongFor(fresh.code));
      await tester.tap(startButton);
      await settle(tester);
      expect(find.text(strings.arrivalPinWrong(2)), findsOneWidget);
      expect(jobs.jobById('atc-job')!.status, JobStatus.accepted);

      await type(tester, fresh.code);
      await tester.tap(startButton);
      await settle(tester);
      expect(jobs.jobById('atc-job')!.status, JobStatus.inProgress);
      expect(find.text(strings.submitWork), findsOneWidget);

      // And it is still started after the app is opened again.
      final again = JobController(JobRepository(store, MediaStore(store)));
      await again.load();
      expect(again.jobById('atc-job')!.status, JobStatus.inProgress);
    });

    test('ATC-17 FR-152: three wrong tries lock entry for ten minutes', () {
      var held = pin();
      final results = <PinCheck>[];
      for (var i = 0; i < 3; i++) {
        final outcome = rules.check(held, '0000', now: after(1));
        results.add(outcome.result);
        held = outcome.pin;
      }
      expect(results, [PinCheck.wrong, PinCheck.wrong, PinCheck.locked]);

      // Even the right code is refused until the lock has been served.
      expect(
        rules.check(held, '4821', now: after(10, 59)).result,
        PinCheck.locked,
      );
      expect(
        rules.check(held, '4821', now: after(11)).result,
        PinCheck.correct,
      );
    });

    test('ATC-18 FR-152, FR-199: a code lasts thirty minutes', () {
      expect(
        rules.check(pin(), '4821', now: after(29, 59)).result,
        PinCheck.correct,
      );
      expect(
        rules.check(pin(), '4821', now: after(30)).result,
        PinCheck.expired,
      );
    });

    test('ATC-19 FR-152: a new code cancels the old and keeps a lock', () {
      final replaced = rules.newPin(now: after(31), previous: pin());
      expect(replaced.code, isNot('4821'));
      expect(
        rules.check(replaced, '4821', now: after(31)).result,
        PinCheck.wrong,
      );
      expect(
        rules.check(replaced, replaced.code, now: after(31)).result,
        PinCheck.correct,
      );

      final locked = ArrivalPin(
        code: '4821',
        createdAt: start,
        lockedUntil: after(12),
      );
      final duringLock = rules.newPin(now: after(5), previous: locked);
      expect(
        rules.check(duringLock, duringLock.code, now: after(6)).result,
        PinCheck.locked,
      );
    });
  });
}
