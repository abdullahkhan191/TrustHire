import 'package:flutter/material.dart';
import '../../core/roles.dart';
import 'package:provider/provider.dart';

import '../../app/bid_controller.dart';
import '../../app/job_controller.dart';
import '../../app/message_controller.dart';
import '../../app/notification_controller.dart';
import '../../app/premium_controller.dart';
import '../../app/rating_controller.dart';
import '../../app/verification_controller.dart';
import '../../app/wallet_controller.dart';
import '../../core/formatters.dart';
import '../../core/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../services/location_service.dart';
import '../map/location_controller.dart';
import '../create_job/create_job_screen.dart';
import '../../app/profile_controller.dart';
import '../../models/job.dart';
import '../../models/notification.dart';
import '../../services/media_store.dart';
import '../../widgets/inbox_row.dart';
import '../../widgets/state_views.dart';
import '../jobs/job_details_sheet.dart';
import '../messaging/thread_screen.dart';
import '../../widgets/focus_ring.dart';

/// What happened, newest first.
///
/// The one screen in the app that is entirely derived — nothing here is stored
/// except the mark saying how far the reader had got. See [NotificationRules]
/// for why.
class UpdatesTab extends StatefulWidget {
  const UpdatesTab({super.key});

  @override
  State<UpdatesTab> createState() => _UpdatesTabState();
}

class _UpdatesTabState extends State<UpdatesTab> {
  @override
  void initState() {
    super.initState();
    // Opening the tab *is* reading it. Deferred a frame because this runs
    // during the first build and marking seen notifies listeners.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NotificationController>().markSeen();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final notifications = context.watch<NotificationController>();
    final jobs = context.watch<JobController>();

    final feed = buildFeed(context);
    if (feed.isEmpty) {
      // An empty inbox is an invitation, not a dead end: a hirer gets the
      // way to start one. A worker's way in is the Jobs destination, one tap
      // away in the bar, so a button here would only repeat it.
      final hiring = !context.watch<ProfileController>().isWorker;
      return EmptyView(
        icon: Icons.notifications_none_rounded,
        title: strings.updatesEmpty,
        message: strings.updatesEmptyMessage,
        action: hiring
            ? FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<String>(
                    fullscreenDialog: true,
                    builder: (_) => CreateJobScreen(
                      initialLocation:
                          context.read<LocationController>().position ??
                          LocationService.fallback,
                    ),
                  ),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(strings.postAJob),
              )
            : null,
      );
    }

    final seenAt = notifications.seenAt;
    final byId = {for (final job in jobs.jobs) job.id: job};

    // **One surface, rows divided by hairlines** — an inbox rather than a
    // stack of identical cards. Built lazily all the same: a busy account's
    // feed is long. See [InboxRow].
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: BrandSizing.spaceXl),
      itemCount: feed.length,
      itemBuilder: (context, index) {
        final entry = feed[index];

        return InboxRow(
          index: index,
          count: feed.length,
          // Highlighted only on the pass where it was still unseen. The mark
          // moves a frame after the tab opens, so the reader gets one look at
          // what is new rather than a list that was already grey.
          highlighted: seenAt != null && entry.at.isAfter(seenAt),
          child: _UpdateRow(
            entry: entry,
            job: entry.jobId == null ? null : byId[entry.jobId],
          ),
        );
      },
    );
  }
}

/// The feed for whoever is signed in.
///
/// A free function because the shell needs the same list to work out the badge
/// and must not build a tab to get it.
List<AppNotification> buildFeed(BuildContext context) {
  final notifications = context.watch<NotificationController>();
  final jobs = context.watch<JobController>();
  final bids = context.watch<BidController>();
  final ratings = context.watch<RatingController>();
  final wallet = context.watch<WalletController>();
  final premium = context.watch<PremiumController>();
  final verification = context.watch<VerificationController>();
  final messages = context.watch<MessageController>();

  return notifications.feed(
    jobs: jobs.jobs,
    bids: bids.bids,
    ratings: ratings.all,
    messages: messages.all,
    wallet: wallet.wallet,
    listing: premium.mine,
    review: verification.review,
    walletLocked: wallet.isLockedOut,
  );
}

class _UpdateRow extends StatelessWidget {
  const _UpdateRow({required this.entry, this.job});

  final AppNotification entry;
  final Job? job;

  /// One icon per kind, chosen so the list can be scanned without reading it.
  (IconData, Color) _glyph(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return switch (entry.kind) {
      NotificationKind.offerReceived => (
        Icons.local_offer_rounded,
        context.colours.text,
      ),
      NotificationKind.offerAccepted => (
        Icons.check_circle_outline_rounded,
        context.colours.good,
      ),
      NotificationKind.offerPassedOver => (
        Icons.do_not_disturb_on_rounded,
        scheme.outline,
      ),
      NotificationKind.jobStarted => (
        Icons.play_circle_outline_rounded,
        context.colours.text,
      ),
      NotificationKind.workSubmitted => (
        Icons.hourglass_top_rounded,
        context.colours.text,
      ),
      NotificationKind.jobCompleted => (
        Icons.task_alt_rounded,
        context.colours.good,
      ),
      NotificationKind.jobCancelled => (Icons.cancel_rounded, scheme.outline),
      NotificationKind.jobExpired => (Icons.timer_off_rounded, scheme.outline),
      NotificationKind.ratingReceived => (
        Icons.star_outline_rounded,
        context.colours.text,
      ),
      NotificationKind.commissionCharged => (
        Icons.receipt_long_rounded,
        scheme.onSurfaceVariant,
      ),
      NotificationKind.walletCredited => (
        Icons.account_balance_wallet_rounded,
        context.colours.good,
      ),
      NotificationKind.walletLocked => (
        Icons.lock_outline_rounded,
        scheme.error,
      ),
      NotificationKind.subscriptionExpiring => (
        Icons.schedule_rounded,
        context.colours.info,
      ),
      NotificationKind.subscriptionLapsed => (
        Icons.badge_rounded,
        scheme.error,
      ),
      NotificationKind.verificationApproved => (
        Icons.verified_rounded,
        context.colours.good,
      ),
      NotificationKind.verificationRejected => (
        Icons.gpp_bad_rounded,
        scheme.error,
      ),
      NotificationKind.messageReceived => (
        Icons.forum_rounded,
        context.colours.text,
      ),
    };
  }

  String _line(BuildContext context, AppStrings strings) {
    final money = entry.amount == null
        ? ''
        : Format.fare(strings, entry.amount!);

    return switch (entry.kind) {
      NotificationKind.offerReceived => strings.notifOfferReceived(
        context
                .read<JobController>()
                .userById(entry.otherPartyId ?? '')
                ?.name ??
            strings.someone,
        money,
      ),
      NotificationKind.offerAccepted => strings.notifOfferAccepted(money),
      NotificationKind.offerPassedOver => strings.notifOfferPassedOver,
      NotificationKind.jobStarted => strings.notifJobStarted,
      NotificationKind.workSubmitted => strings.notifWorkSubmitted,
      // The fare is worth repeating on completion — it is the moment somebody
      // checks what they are owed — but a job with no agreed fare has none to
      // repeat, and "finished at Rs. 0" would be a lie.
      NotificationKind.jobCompleted =>
        entry.amount == null
            ? strings.notifJobCompleted
            : strings.notifJobCompletedFare(money),
      NotificationKind.jobCancelled => strings.notifJobCancelled,
      NotificationKind.jobExpired => strings.notifJobExpired,
      NotificationKind.ratingReceived => strings.notifRatingReceived(
        entry.stars ?? 0,
      ),
      NotificationKind.commissionCharged => strings.notifCommissionCharged(
        money,
      ),
      NotificationKind.walletCredited => strings.notifWalletCredited(money),
      NotificationKind.walletLocked => strings.notifWalletLocked,
      NotificationKind.subscriptionExpiring =>
        strings.notifSubscriptionExpiring,
      NotificationKind.subscriptionLapsed => strings.notifSubscriptionLapsed,
      NotificationKind.verificationApproved =>
        strings.notifVerificationApproved,
      NotificationKind.verificationRejected =>
        strings.notifVerificationRejected,
      NotificationKind.messageReceived => strings.notifMessageReceived(
        context
                .read<JobController>()
                .userById(entry.otherPartyId ?? '')
                ?.name ??
            strings.someone,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final (icon, colour) = _glyph(context);
    final target = job;

    return FocusRing(
      child: InkWell(
        onTap: target == null
            ? null
            // A message entry goes to the conversation. Opening the job sheet
            // instead would put the reader one more tap from the thing they
            // were told about.
            : entry.kind == NotificationKind.messageReceived
            ? () => ThreadScreen.open(context, jobId: target.id)
            : () => JobDetailsSheet.open(
                context,
                jobId: target.id,
                mediaStore: context.read<MediaStore>(),
              ),
        child: Padding(
          padding: const EdgeInsets.all(BrandSizing.spaceMd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colour.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: colour, size: 22),
              ),
              const SizedBox(width: BrandSizing.spaceSm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _line(context, strings),
                      style: theme.textTheme.bodyLarge,
                    ),
                    if (target != null) ...[
                      const SizedBox(height: BrandSizing.spaceXs),
                      Text(
                        // What the update is *about*. Without it the list is a
                        // column of "Job finished" with no way to tell which.
                        target.title ?? target.area ?? strings.untitledJob,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: BrandSizing.spaceXs),
                    Text(
                      Format.posted(strings, entry.at, DateTime.now()),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (target != null)
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.outline,
                  semanticLabel: strings.openDetails,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
