import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trust_hire/app/account_controller.dart';
import 'package:trust_hire/app/rating_controller.dart';
import 'package:trust_hire/features/lifecycle/job_lifecycle.dart';
import 'package:trust_hire/features/ratings/worker_standing_view.dart';
import 'package:trust_hire/features/ratings/rating_rules.dart';
import 'package:trust_hire/models/account.dart';
import 'package:trust_hire/models/job.dart';
import 'package:trust_hire/models/job_status.dart';
import 'package:trust_hire/models/job_tag.dart';
import 'package:trust_hire/models/rating.dart';
import 'package:trust_hire/services/job_repository.dart';
import 'package:trust_hire/services/local_store.dart';
import 'package:trust_hire/services/media_store.dart';

import 'support/harness.dart';

/// Section 10, and the one asymmetry in it.
///
/// Both sides rate each other; only one of the two ratings is ever shown. A
/// worker's average follows them into every future job, so it is public and
/// it is the thing that decides what they are offered. A hirer's is collected
/// and kept internal, for spotting people who cause trouble — publishing it
/// would turn a labourer's honest complaint into a public accusation against
/// somebody with more standing than they have.
///
/// Most of what follows is about the things the rules **refuse**, because a
/// rating system's failure mode is not a wrong average — it is a score given
/// by somebody who was not there, or given twice, or given for work that
/// never happened.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    rootBundle.clear();
  });

  const rules = RatingRules();
  const somewhere = JobLocation(latitude: 33.7104, longitude: 73.0551);
  final now = DateTime(2026, 7, 27, 10);

  Job job({
    String id = 'job-1',
    JobStatus status = JobStatus.completed,
    String? workerId = 'user-009',
    int? agreedFare = 1800,
  }) => Job(
    id: id,
    location: somewhere,
    createdAt: now,
    tags: const {JobTag.misc},
    status: status,
    acceptedWorkerId: workerId,
    agreedFare: agreedFare,
    postedBy: 'user-003',
  );

  Rating rating(
    String id, {
    String jobId = 'job-1',
    RatedSide side = RatedSide.worker,
    int stars = 5,
  }) => Rating(id: id, jobId: jobId, side: side, stars: stars, createdAt: now);

  group('who may rate, and when', () {
    test('both sides may, once the job is finished', () {
      expect(
        rules.canRate(job(), role: JobRole.hirer, existing: const []),
        isTrue,
      );
      expect(
        rules.canRate(job(), role: JobRole.worker, existing: const []),
        isTrue,
      );
    });

    test('a bystander may not', () {
      // They were not there. A rating from somebody with no stake in the job
      // is either a mistake or an attack.
      expect(
        rules.canRate(job(), role: JobRole.bystander, existing: const []),
        isFalse,
      );
    });

    test('a cancelled job cannot be rated', () {
      // Nobody did any work. A one-star for a job that never happened is a
      // weapon rather than a signal, and cancelling already has its own
      // consequence in the wallet.
      for (final status in [
        JobStatus.open,
        JobStatus.accepted,
        JobStatus.inProgress,
        JobStatus.cancelled,
        JobStatus.expired,
      ]) {
        expect(
          rules.canRate(
            job(status: status),
            role: JobRole.hirer,
            existing: const [],
          ),
          isFalse,
          reason: 'a $status job should not be ratable',
        );
      }
    });

    test('nobody rates twice', () {
      final given = [rating('r1')];

      expect(
        rules.canRate(job(), role: JobRole.hirer, existing: given),
        isFalse,
      );
      // The other side has not gone yet, and is not blocked by the first.
      expect(
        rules.canRate(job(), role: JobRole.worker, existing: given),
        isTrue,
      );
    });

    test('the two sides are always opposite', () {
      // You cannot rate yourself. The hirer scores the worker and the worker
      // scores the hirer, and nothing in the API takes "who I am rating" as a
      // separate argument that could be got wrong.
      expect(rules.ratedBy(JobRole.hirer), RatedSide.worker);
      expect(rules.ratedBy(JobRole.worker), RatedSide.hirer);
    });

    test('a score has to be one somebody could have meant', () {
      expect(rules.isValidScore(0), isFalse);
      expect(rules.isValidScore(1), isTrue);
      expect(rules.isValidScore(5), isTrue);
      expect(rules.isValidScore(6), isFalse);
    });
  });

  group("a worker's public record", () {
    test('scores only the ratings of the worker', () {
      // The hirer's ratings sit in the same list. If they leaked into this
      // average, a worker's public number would move when somebody scored the
      // person who hired them.
      final standing = rules.standingFor(
        ratings: [
          rating('r1', stars: 5),
          rating('r2', stars: 3),
          rating('r3', side: RatedSide.hirer, stars: 1),
        ],
        completedJobs: [job()],
        // Everybody averages 4, as this worker does, so the score stays at 4.
        platformRatings: [rating('p1', stars: 4)],
      );

      expect(standing.score, 4.0);
    });

    test('an unrated worker shows nothing rather than a zero', () {
      // New is not bad. A zero out of five says the opposite of the truth
      // about somebody who has simply not started yet.
      final standing = rules.standingFor(
        ratings: const [],
        completedJobs: [job()],
        platformRatings: const [],
      );

      expect(standing.score, isNull);
      expect(standing.hasRating, isFalse);
      expect(standing.hasHistory, isTrue);
    });

    test('the fare average comes from the jobs, not from the ratings', () {
      // A worker who was never rated has still been paid, and a hirer
      // deciding what to offer should see that.
      final standing = rules.standingFor(
        ratings: const [],
        completedJobs: [
          job(id: 'a', agreedFare: 1000),
          job(id: 'b', agreedFare: 2000),
          // No agreed fare — the two sides settled it off the platform. It is
          // not a zero, so it must not drag the average down.
          job(id: 'c', agreedFare: null),
        ],
        platformRatings: const [],
      );

      expect(standing.completedJobs, 3);
      expect(standing.averageFare, 1500);
    });

    test('a worker with no history has no fare average', () {
      final standing = rules.standingFor(
        ratings: const [],
        completedJobs: const [],
        platformRatings: const [],
      );

      expect(standing.averageFare, isNull);
      expect(standing.hasHistory, isFalse);
    });
  });

  group("a hirer's record is its own", () {
    test('a hirer rating never counts towards a worker score', () {
      final standing = rules.standingFor(
        ratings: [rating('r1', side: RatedSide.hirer, stars: 1)],
        completedJobs: [job()],
        platformRatings: const [],
      );

      expect(
        standing.score,
        isNull,
        reason: 'a hirer rating alone must leave the worker unrated',
      );
    });

    test('and is scored when the hirer side is asked for', () {
      final given = [rating('r1', side: RatedSide.hirer, stars: 2)];
      final standing = rules.standingFor(
        ratings: given,
        completedJobs: [job()],
        platformRatings: given,
        side: RatedSide.hirer,
      );

      expect(standing.score, 2.0);
      expect(standing.reviewCount, 1);
      expect(standing.averageFare, isNull);
    });
  });

  group('the controller', () {
    Future<RatingController> controller() async {
      final store = await LocalStore.open();
      return RatingController(store)..load();
    }

    test('records a rating and survives a reload', () async {
      final store = await LocalStore.open();
      final ratings = RatingController(store)..load();

      final saved = await ratings.rate(
        job(),
        role: JobRole.hirer,
        stars: 4,
        note: '  on time  ',
      );

      expect(saved, isNotNull);
      expect(saved!.side, RatedSide.worker);
      expect(saved.stars, 4);
      expect(saved.note, 'on time', reason: 'the note should be trimmed');

      final reloaded = RatingController(store)..load();
      expect(reloaded.forJob('job-1'), hasLength(1));
    });

    test('an empty note is stored as absent, not as blank', () async {
      final ratings = await controller();
      final saved = await ratings.rate(
        job(),
        role: JobRole.hirer,
        stars: 5,
        note: '   ',
      );

      expect(saved!.note, isNull);
    });

    test('refuses rather than throws', () async {
      // A stale button is a race, not a programming error — by the time it is
      // tapped the screen behind it has usually moved on.
      final ratings = await controller();

      expect(
        await ratings.rate(job(), role: JobRole.hirer, stars: 9),
        isNull,
        reason: 'nine stars is not a score',
      );
      expect(
        await ratings.rate(
          job(status: JobStatus.cancelled),
          role: JobRole.hirer,
          stars: 5,
        ),
        isNull,
      );
      expect(
        await ratings.rate(job(), role: JobRole.bystander, stars: 5),
        isNull,
      );
    });

    test('a second rating from the same side is refused', () async {
      final ratings = await controller();

      expect(
        await ratings.rate(job(), role: JobRole.hirer, stars: 5),
        isNotNull,
      );
      expect(await ratings.rate(job(), role: JobRole.hirer, stars: 1), isNull);

      // The other side is still free to rate — the two are independent.
      expect(
        await ratings.rate(job(), role: JobRole.worker, stars: 3),
        isNotNull,
      );
      expect(ratings.forJob('job-1'), hasLength(2));
    });

    test('a standing counts only the jobs that worker finished', () async {
      final ratings = await controller();

      final theirs = job(id: 'a', workerId: 'user-009', agreedFare: 2000);
      final somebodyElses = job(id: 'b', workerId: 'user-016', agreedFare: 400);
      final unfinished = job(
        id: 'c',
        workerId: 'user-009',
        status: JobStatus.inProgress,
        agreedFare: 9000,
      );

      await ratings.rate(theirs, role: JobRole.hirer, stars: 5);
      await ratings.rate(somebodyElses, role: JobRole.hirer, stars: 1);

      final standing = ratings.standingFor(
        'user-009',
        jobs: [theirs, somebodyElses, unfinished],
      );

      expect(standing.completedJobs, 1);
      // One five-star review, with everybody averaging 3: (5 + 5 x 3) / 6.
      expect(standing.score, closeTo(20 / 6, 0.001));
      expect(
        standing.averageFare,
        2000,
        reason: 'an unfinished job is not money anybody has been paid',
      );
    });
  });

  test('both sides of one job, on one device', () async {
    // The loop demo accounts were built for, end to end. Hina posts and
    // finishes a job; Usman did the work. Each rates the other, and only one
    // of the two ratings shows up anywhere a person can see.
    final store = await LocalStore.open();
    final accounts = AccountController(store)..load();
    final ratings = RatingController(store)..load();
    const lifecycle = JobLifecycle();

    final finished = job(id: 'job-9', workerId: 'user-009');

    await accounts.switchTo(DemoAccounts.byId('user-003'));
    expect(
      lifecycle.roleFor(finished, viewerId: accounts.activeId),
      JobRole.hirer,
    );
    await ratings.rate(finished, role: JobRole.hirer, stars: 5);

    await accounts.switchTo(DemoAccounts.byId('user-009'));
    expect(
      lifecycle.roleFor(finished, viewerId: accounts.activeId),
      JobRole.worker,
    );
    await ratings.rate(finished, role: JobRole.worker, stars: 2);

    // Each has their own record. The platform average of 5 and 2 is 3.5, so by
    // BR-58 Usman is (5 + 5 x 3.5) / 6 and Hina, as a hirer, (2 + 5 x 3.5) / 6.
    expect(
      ratings.standingFor('user-009', jobs: [finished]).score,
      closeTo(3.75, 0.001),
    );
    expect(ratings.standingFor('user-003', jobs: [finished]).score, isNull);
    expect(
      ratings.hirerStandingFor('user-003', jobs: [finished]).score,
      closeTo(3.25, 0.001),
    );
  });

  group('a worker\'s record on screen', () {
    /// A seeded worker with all three facts: a rating, finished jobs, and so
    /// a usual fare.
    Future<(LocalStore, String)> workerWithARecord() async {
      final store = await LocalStore.open();
      final repository = JobRepository(store, MediaStore(store));
      await repository.ensureSeeded();
      final jobs = await repository.fetchJobs();
      final ratings = RatingController(store)..load();
      final worker = jobs
          .map((job) => job.acceptedWorkerId)
          .whereType<String>()
          .firstWhere((id) {
            final standing = ratings.standingFor(id, jobs: jobs);
            return standing.hasRating && standing.averageFare != null;
          });
      return (store, worker);
    }

    for (final locale in const [Locale('en'), Locale('ur')]) {
      testWidgets(
        'reads across as one bar, at 320px (${locale.languageCode})',
        (tester) async {
          // WP5: three facts of one kind, side by side, so a hirer comparing
          // two workers reads the same place for the same number. At the
          // narrowest phone the bar must still read across, not stack.
          tester.view.physicalSize = const Size(320, 720);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final (store, worker) = await workerWithARecord();
          await tester.pumpWidget(
            appHarness(
              store: store,
              locale: locale,
              child: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(32),
                  child: WorkerStandingView(workerId: worker),
                ),
              ),
            ),
          );
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }

          expect(tester.takeException(), isNull);
          final dividers = find.byType(VerticalDivider);
          expect(dividers, findsNWidgets(2));
          // Read across: the hairlines sit side by side, not one above the
          // other.
          final first = tester.getRect(dividers.at(0));
          final second = tester.getRect(dividers.at(1));
          expect(first.top, second.top);
          expect(first.left, isNot(second.left));
        },
      );
    }

    testWidgets('a worker with no history shows no fare cell, and no zero', (
      tester,
    ) async {
      final store = await LocalStore.open();
      await tester.pumpWidget(
        appHarness(
          store: store,
          child: const Scaffold(
            body: WorkerStandingView(workerId: 'nobody-yet'),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Not rated yet'), findsOneWidget);
      expect(find.text('Usual fare'), findsNothing);
      expect(find.byType(VerticalDivider), findsOneWidget);
    });
  });
}
