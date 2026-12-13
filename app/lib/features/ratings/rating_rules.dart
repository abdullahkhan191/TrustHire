import '../../models/job.dart';
import '../../models/job_status.dart';
import '../../models/rating.dart';
import '../lifecycle/job_lifecycle.dart';

/// Section 10, as rules.
///
/// Pure functions over plain data, like the visibility, bidding and lifecycle
/// rules before it. What a worker's public number is decides what future
/// hirers offer them, so it should be checkable without a widget.
class RatingRules {
  const RatingRules();

  static const minStars = 1;
  static const maxStars = 5;

  /// `m` in BR-58: how many "average" reviews every score starts with.
  static const priorWeight = 5;

  /// Whether this person can rate this job now.
  ///
  /// Only after it finished, only the two people involved, and only once.
  /// A cancelled job is deliberately not ratable: nobody did any work, and a
  /// one-star rating for a job that never happened is a weapon rather than a
  /// signal.
  bool canRate(
    Job job, {
    required JobRole role,
    required List<Rating> existing,
  }) {
    if (job.status != JobStatus.completed) return false;
    if (role == JobRole.bystander) return false;

    return !existing.any((r) => r.jobId == job.id && r.side == ratedBy(role));
  }

  /// Who a given person rates. The two sides are always opposite — you cannot
  /// rate yourself.
  RatedSide ratedBy(JobRole role) =>
      role == JobRole.hirer ? RatedSide.worker : RatedSide.hirer;

  /// Whether a score is one a person could have meant.
  bool isValidScore(int stars) => stars >= minStars && stars <= maxStars;

  /// BR-58: `(v × R + m × C) / (v + m)`.
  ///
  /// [received] are one person's reviews, so `v × R` is simply their total.
  /// [platformAverage] is `C`, the average over everybody. A person with one
  /// five-star review therefore sits near the average rather than above
  /// somebody with fifty reviews at 4.8. Null when nobody has rated them.
  double? reputationScore(
    List<Rating> received, {
    required double platformAverage,
  }) {
    if (received.isEmpty) return null;

    final total = received.fold<int>(0, (sum, r) => sum + r.stars);
    return (total + priorWeight * platformAverage) /
        (received.length + priorWeight);
  }

  /// What is shown about one person, as a worker or as a hirer.
  ///
  /// [ratings] should be every rating of them, [completedJobs] every finished
  /// job they had that part in, and [platformRatings] every rating there is,
  /// which `C` is taken from. [side] picks which of their two records this is:
  /// both are shown, a worker's to hirers and a hirer's to workers (FR-040).
  ///
  /// The fare average is computed from the jobs rather than from the ratings,
  /// because a worker who was never rated has still been paid.
  Standing standingFor({
    required List<Rating> ratings,
    required List<Job> completedJobs,
    required List<Rating> platformRatings,
    RatedSide side = RatedSide.worker,
  }) {
    final received = ratings
        .where((r) => r.side == side)
        .toList(growable: false);

    final platformAverage = platformRatings.isEmpty
        ? 0.0
        : platformRatings.fold<int>(0, (sum, r) => sum + r.stars) /
              platformRatings.length;

    final fares = completedJobs
        .map((job) => job.agreedFare)
        .whereType<int>()
        .toList(growable: false);

    return Standing(
      completedJobs: completedJobs.length,
      reviewCount: received.length,
      score: reputationScore(received, platformAverage: platformAverage),
      // Rounded to whole rupees, like every other fare in the app. A hirer
      // does not have a "usual fare", only a worker does.
      averageFare: side == RatedSide.hirer || fares.isEmpty
          ? null
          : fares.fold<int>(0, (sum, fare) => sum + fare) ~/ fares.length,
    );
  }
}
