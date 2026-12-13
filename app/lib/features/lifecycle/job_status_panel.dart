import 'package:flutter/material.dart';
import '../../core/roles.dart';
import 'package:provider/provider.dart';

import '../../app/account_controller.dart';
import '../../app/job_controller.dart';
import '../../app/wallet_controller.dart';
import '../../core/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/job.dart';
import '../../models/job_status.dart';
import '../../services/media_store.dart';
import '../../app/rating_controller.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_pill.dart';
import '../jobs/photo_gallery.dart';
import '../ratings/rating_sheet.dart';
import 'arrival_pin_widgets.dart';
import 'arrival_rules.dart';
import 'job_lifecycle.dart';
import 'submit_work_sheet.dart';

/// Where a job stands, and what the person looking at it can do next.
///
/// One panel for both sides. The actions differ — the hirer confirms arrival
/// and finishes the job, the worker submits the work — but the *state* is the
/// same fact for everybody, and showing it in two different places would let
/// the two drift.
class JobStatusPanel extends StatelessWidget {
  const JobStatusPanel({
    super.key,
    required this.job,
    this.lifecycle = const JobLifecycle(),
    this.showsCancel = true,
    this.showsStatus = true,
  });

  final Job job;
  final JobLifecycle lifecycle;

  /// Whether "Call this off" is drawn here with the other next steps.
  ///
  /// False in the job sheet since 0.23, which puts it in the sheet's More
  /// menu: as a full-width red button it was the first thing a hirer saw on
  /// their own posting, above the offers they had come to choose between.
  final bool showsCancel;

  /// Whether the status pill heads the panel. False in the job sheet, which
  /// shows it beside "Posted 3 hours ago" at the top, where it was a lone
  /// small label below the details.
  final bool showsStatus;

  Future<void> _run(BuildContext context, JobAction action) =>
      runJobAction(context, job, action, lifecycle: lifecycle);

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final me = context.watch<AccountController>().activeId;
    final role = lifecycle.roleFor(job, viewerId: me);
    final actions = [
      for (final action in lifecycle.actionsFor(job, role: role))
        if (showsCancel || action != JobAction.cancel) action,
    ];

    final ending = switch (job.status) {
      JobStatus.completed => strings.jobFinished,
      JobStatus.cancelled => strings.jobCalledOff,
      JobStatus.expired => strings.jobExpired,
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showsStatus)
          Row(
            children: [
              JobStatusChip(status: job.status),
              const SizedBox(width: BrandSizing.spaceSm),
              if (job.status == JobStatus.inProgress)
                Expanded(
                  child: Text(
                    strings.statusInProgress,
                    style: theme.textTheme.labelSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          )
        else if (job.status == JobStatus.inProgress)
          Text(strings.statusInProgress, style: theme.textTheme.bodyMedium),

        // A Mode B job says which mode it came from, because the two behave
        // differently and the difference is not otherwise visible: there are
        // no offers to read, the price was fixed before anybody was asked, and
        // the worker's only choice is yes or no. Saying "open" and nothing
        // else would leave both sides waiting for a bidding screen that is
        // never going to appear.
        if (job.isDirectBooking) ...[
          const SizedBox(height: BrandSizing.spaceSm),
          NoticePanel(
            icon: Icons.badge_rounded,
            message: switch ((role, job.status)) {
              (JobRole.worker, JobStatus.open) => strings.bookingRequest,
              (JobRole.hirer, JobStatus.open) => strings.bookingAwaitingWorker,
              _ => strings.bookedFrom,
            },
          ),
        ],

        if (ending != null) ...[
          const SizedBox(height: BrandSizing.spaceSm),
          NoticePanel(message: ending, icon: Icons.info_outline_rounded),
        ],

        // Arrival: the hirer holds the code, the worker is told to ask for it.
        if (job.status == JobStatus.accepted && job.arrivalPin != null) ...[
          if (role == JobRole.hirer) ...[
            const SizedBox(height: BrandSizing.spaceSm),
            ArrivalPinCard(job: job),
          ],
          if (role == JobRole.worker) ...[
            const SizedBox(height: BrandSizing.spaceSm),
            NoticePanel(
              icon: Icons.pin_rounded,
              message: strings.arrivalPinWorkerWaiting,
            ),
          ],
        ],

        // What the worker sent, and whose move it is now.
        if (job.status == JobStatus.submitted && role != JobRole.bystander) ...[
          const SizedBox(height: BrandSizing.spaceSm),
          NoticePanel(
            icon: Icons.hourglass_top_rounded,
            message: role == JobRole.hirer
                ? strings.submittedForHirer
                : strings.submittedForWorker,
          ),
        ],
        if (job.status.hasWorker && role != JobRole.bystander) ...[
          if (job.submissionNote != null) ...[
            const SizedBox(height: BrandSizing.spaceSm),
            Text(job.submissionNote!, style: theme.textTheme.bodyMedium),
          ],
          if (job.submissionPhotoPath != null) ...[
            const SizedBox(height: BrandSizing.spaceSm),
            PhotoGallery(
              photos: [job.submissionPhotoPath!],
              mediaStore: context.read<MediaStore>(),
              height: 160,
            ),
          ],
        ],

        // Only on a finished job, and only for the two people who were in it.
        // A cancelled job is deliberately not ratable — nobody did any work,
        // and a one-star for a job that never happened is a weapon rather
        // than a signal.
        if (job.status == JobStatus.completed && role != JobRole.bystander)
          _RatingPrompt(job: job, role: role),

        for (final action in actions) ...[
          const SizedBox(height: BrandSizing.spaceSm),
          if (action == JobAction.cancel)
            OutlinedButton(
              onPressed: () => _run(context, action),
              style: OutlinedButton.styleFrom(
                foregroundColor: context.colours.bad,
              ),
              child: Text(strings.cancelJob),
            )
          // Declining is not a failure and is not charged for, so it gets a
          // plain outline rather than the red one cancelling wears.
          else if (action == JobAction.declineBooking)
            OutlinedButton(
              onPressed: () => _run(context, action),
              child: Text(strings.declineBooking),
            )
          else
            FilledButton(
              onPressed: () => _run(context, action),
              child: Text(switch (action) {
                JobAction.confirmArrival => strings.confirmArrival,
                JobAction.enterPin => strings.arrivalPinEnter,
                JobAction.submitWork => strings.submitWork,
                JobAction.markComplete => strings.markComplete,
                JobAction.cancel => strings.cancelJob,
                JobAction.acceptBooking => strings.acceptBooking,
                JobAction.declineBooking => strings.declineBooking,
              }),
            ),
        ],
      ],
    );
  }
}

/// The way in to rating the other person, once there is one.
///
/// It replaces itself with a note when the rating is already given, rather
/// than disappearing: a button that vanishes reads as a failed tap, and a
/// person who cannot remember whether they rated somebody will tap it again.
class _RatingPrompt extends StatelessWidget {
  const _RatingPrompt({required this.job, required this.role});

  final Job job;
  final JobRole role;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final ratings = context.watch<RatingController>();

    if (!ratings.canRate(job, role: role)) {
      return Padding(
        padding: const EdgeInsets.only(top: BrandSizing.spaceSm),
        child: Text(strings.alreadyRated, style: theme.textTheme.labelSmall),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: BrandSizing.spaceSm),
      child: FilledButton.tonalIcon(
        onPressed: () => RatingSheet.open(context, job: job, role: role),
        icon: const Icon(Icons.star_border_rounded),
        label: Text(strings.rateThisJob),
      ),
    );
  }
}

/// The state, as a word rather than a colour.
///
/// Section 29 of the brand guidelines: colour is never the only carrier of
/// meaning, so the chip is labelled and the tint only reinforces it.
/// A job's status as a pill. Public since 0.23 so a hirer's list of postings
/// can say where each one stands without opening it.
///
/// **One loud style, for the one kind of state that needs somebody**: work
/// agreed or under way is ink (the action colour). Everything else — taking offers,
/// finished, called off, expired — is the quiet pill, and the word says
/// which. Finished used to be a filled teal pill, so in a list of postings
/// the job that needed nothing was the heaviest thing on the screen.
class JobStatusChip extends StatelessWidget {
  const JobStatusChip({super.key, required this.status});

  final JobStatus status;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final label = status.label(strings);

    return switch (status) {
      JobStatus.open => StatusPill.muted(context, label),
      JobStatus.accepted ||
      JobStatus.inProgress ||
      JobStatus.submitted => StatusPill.emphasised(context, label),
      // Not the error treatment for the last two: a job that was called off
      // or ran out of time is over, not wrong, and colouring it like a
      // failure would tell the person who cancelled it that they did
      // something bad.
      JobStatus.completed ||
      JobStatus.cancelled ||
      JobStatus.expired => StatusPill.muted(context, label),
    };
  }
}

/// Takes [action] on [job] as whoever is signed in: asks first where the
/// action cannot be undone, then moves the job and settles any money.
///
/// Public so the job sheet's More menu can call off a job through exactly the
/// same path as the buttons here — one confirmation, one set of wallet rules.
Future<void> runJobAction(
  BuildContext context,
  Job job,
  JobAction action, {
  JobLifecycle lifecycle = const JobLifecycle(),
}) async {
  final strings = AppStrings.of(context);
  final jobs = context.read<JobController>();
  final wallet = context.read<WalletController>();
  final media = context.read<MediaStore>();
  final me = context.read<AccountController>().activeId;
  final role = lifecycle.roleFor(job, viewerId: me);

  if (action == JobAction.cancel || action == JobAction.declineBooking) {
    final isDecline = action == JobAction.declineBooking;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: const RoundedRectangleBorder(borderRadius: BrandRadius.largeAll),
        title: Text(
          isDecline ? strings.declineBookingTitle : strings.cancelJob,
        ),
        content: Text(
          isDecline
              ? strings.declineBookingExplanation
              : strings.cancelJobExplanation,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.keepJob),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: isDecline ? null : context.colours.bad,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(isDecline ? strings.declineBooking : strings.cancelJob),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
  }

  // Null when the job moved on while the sheet was open — a race, not an
  // error, so nothing is said and nothing is written.
  final next = lifecycle.resultOf(action, job: job, role: role);
  if (next == null) return;

  // Confirming arrival only makes the code; the job starts when it is entered.
  if (action == JobAction.confirmArrival) {
    await jobs.saveJob(
      job.withArrivalPin(const ArrivalRules().newPin(now: DateTime.now())),
    );
    return;
  }
  if (action == JobAction.enterPin) {
    await EnterPinSheet.open(context, job.id);
    return;
  }

  if (action == JobAction.submitWork) {
    final sent = await SubmitWorkSheet.open(context);
    if (sent == null) return;

    final photo = sent.photo;
    await jobs.saveJob(
      job.withSubmission(
        note: sent.note,
        photoPath: photo == null
            ? null
            : await media.save(photo, extension: 'jpg'),
      ),
    );
    return;
  }

  // Accepting a booking also records *who* accepted it. Nothing else here
  // changes more than the status, which is why this is the one branch.
  final updated = action == JobAction.acceptBooking
      ? job.withBookingAccepted()
      : job.withStatus(next);

  await jobs.saveJob(updated);

  // The money follows the status, and only after it is saved. If the write
  // above fails, nobody has been charged for a job that did not finish.
  // Both wallet calls are idempotent by job id, so a retry cannot charge
  // twice — see WalletController.
  if (next == JobStatus.completed && job.agreedFare != null) {
    await wallet.recordCompletionOf(updated);
  } else if (next == JobStatus.cancelled &&
      role == JobRole.worker &&
      // Declining a booking is not walking away from work: nothing was ever
      // agreed, nobody has been left waiting on the day, and Section 9 makes
      // it the worker's call. Charging for it would make availability
      // something a worker has to pay to have.
      action != JobAction.declineBooking) {
    // Only the worker is penalised. Section 11 charges the person who
    // accepted a job and then walked away from it.
    await wallet.recordWorkerCancellation(jobId: job.id);
  }
}
