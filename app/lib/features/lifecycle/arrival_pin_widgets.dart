import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/job_controller.dart';
import '../../core/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../models/job.dart';
import 'arrival_rules.dart';

/// Minutes and seconds, counting a part second as a whole one so a countdown
/// never reads 0:00 while there is still time.
String countdownText(Duration left) {
  final seconds = (left.inMilliseconds / 1000).ceil();
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// Rebuilds once a second, for the two countdowns below.
class _EverySecond extends StatefulWidget {
  const _EverySecond({required this.builder});

  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<_EverySecond> createState() => _EverySecondState();
}

class _EverySecondState extends State<_EverySecond> {
  late final Timer _timer = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, DateTime.now());
}

/// The hirer's side: the code to read out, how long it lasts, and a way to
/// replace it (FR-149). The worker's screens never build this.
class ArrivalPinCard extends StatelessWidget {
  const ArrivalPinCard({
    super.key,
    required this.job,
    this.rules = const ArrivalRules(),
  });

  final Job job;
  final ArrivalRules rules;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final pin = job.arrivalPin!;

    return _EverySecond(
      builder: (context, now) {
        final expired = rules.isExpired(pin, now);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              expired ? strings.arrivalPinExpired : strings.arrivalPinGive,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (!expired) ...[
              const SizedBox(height: BrandSizing.spaceSm),
              // Spaced apart, to be read out one digit at a time.
              Text(
                pin.code.split('').join('  '),
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.displayMedium,
              ),
              Text(
                strings.arrivalPinExpiresIn(
                  countdownText(rules.timeLeft(pin, now)),
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall,
              ),
            ],
            const SizedBox(height: BrandSizing.spaceSm),
            OutlinedButton(
              onPressed: () => context.read<JobController>().saveJob(
                job.withArrivalPin(
                  rules.newPin(now: DateTime.now(), previous: pin),
                ),
              ),
              child: Text(strings.arrivalPinNew),
            ),
          ],
        );
      },
    );
  }
}

/// The worker's side: four boxes, a number pad and Start job (FR-150, FR-151).
class EnterPinSheet extends StatefulWidget {
  const EnterPinSheet({
    super.key,
    required this.jobId,
    this.rules = const ArrivalRules(),
  });

  final String jobId;
  final ArrivalRules rules;

  static Future<void> open(BuildContext context, String jobId) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => EnterPinSheet(jobId: jobId),
      );

  @override
  State<EnterPinSheet> createState() => _EnterPinSheetState();
}

class _EnterPinSheetState extends State<EnterPinSheet> {
  String _entry = '';
  bool _busy = false;

  void _type(String digit) {
    if (_entry.length < ArrivalRules.length) setState(() => _entry += digit);
  }

  void _erase() {
    if (_entry.isNotEmpty) {
      setState(() => _entry = _entry.substring(0, _entry.length - 1));
    }
  }

  Future<void> _start() async {
    final jobs = context.read<JobController>();
    final navigator = Navigator.of(context);
    final job = jobs.jobById(widget.jobId);
    final pin = job?.arrivalPin;
    if (job == null || pin == null) return navigator.pop();

    setState(() => _busy = true);
    final outcome = widget.rules.check(pin, _entry, now: DateTime.now());

    if (outcome.result == PinCheck.correct) {
      await jobs.saveJob(job.withWorkStarted());
      navigator.pop();
      return;
    }

    await jobs.saveJob(job.withArrivalPin(outcome.pin));
    if (mounted) {
      setState(() {
        _entry = '';
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final pin = context
        .watch<JobController>()
        .jobById(widget.jobId)
        ?.arrivalPin;

    return _EverySecond(
      builder: (context, now) {
        final locked = pin != null && widget.rules.isLocked(pin, now);
        final expired = pin != null && widget.rules.isExpired(pin, now);

        // Read from the stored pin, so closing the sheet forgets nothing.
        final problem = switch (pin) {
          null => null,
          _ when locked => strings.arrivalPinLocked(
            countdownText(widget.rules.lockLeft(pin, now)),
          ),
          _ when expired => strings.arrivalPinExpired,
          _ when pin.wrongTries > 0 => strings.arrivalPinWrong(
            widget.rules.triesLeft(pin),
          ),
          _ => null,
        };
        final canStart =
            !_busy &&
            !locked &&
            !expired &&
            _entry.length == ArrivalRules.length;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(BrandSizing.spaceMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.arrivalPinEnterTitle,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: BrandSizing.spaceMd),
              // Numbers read left to right in Urdu too.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < ArrivalRules.length; i++)
                      Container(
                        key: ValueKey('pin-box-$i'),
                        width: 56,
                        height: 64,
                        margin: const EdgeInsets.symmetric(
                          horizontal: BrandSizing.spaceXs,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BrandRadius.mediumAll,
                          border: Border.all(color: theme.colorScheme.outline),
                        ),
                        child: Text(
                          i < _entry.length ? _entry[i] : '',
                          style: theme.textTheme.headlineMedium,
                        ),
                      ),
                  ],
                ),
              ),
              if (problem != null) ...[
                const SizedBox(height: BrandSizing.spaceSm),
                Text(
                  problem,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
              const SizedBox(height: BrandSizing.spaceMd),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    for (final row in const [
                      ['1', '2', '3'],
                      ['4', '5', '6'],
                      ['7', '8', '9'],
                      ['', '0', '<'],
                    ])
                      Row(
                        children: [
                          for (final key in row)
                            Expanded(
                              child: switch (key) {
                                '' => const SizedBox.shrink(),
                                '<' => IconButton(
                                  onPressed: _erase,
                                  tooltip: strings.arrivalPinDelete,
                                  icon: const Icon(Icons.backspace_rounded),
                                ),
                                _ => TextButton(
                                  onPressed: () => _type(key),
                                  child: Text(
                                    key,
                                    style: theme.textTheme.headlineSmall,
                                  ),
                                ),
                              },
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: BrandSizing.spaceMd),
              ElevatedButton(
                onPressed: canStart ? _start : null,
                child: Text(strings.arrivalPinStart),
              ),
            ],
          ),
        );
      },
    );
  }
}
