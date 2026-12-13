import 'dart:math';

import '../../models/arrival_pin.dart';

/// What became of a code the worker typed.
enum PinCheck { correct, wrong, locked, expired }

/// The rules of the arrival PIN (FR-149, FR-151, FR-152, FR-199).
///
/// Pure functions over plain data, with the time passed in, so each limit can
/// be tested at its edge.
class ArrivalRules {
  const ArrivalRules({this.random});

  /// Injectable so a test can know the code. Null means [Random.secure].
  final Random? random;

  static const length = 4;
  static const lifetime = Duration(minutes: 30);
  static const lockTime = Duration(minutes: 10);
  static const maxTries = 3;

  /// A fresh code. [previous] is the code it replaces: the new one differs from
  /// it, and a lock that is still running carries over, so asking for a new
  /// code is not a way round three wrong tries.
  ArrivalPin newPin({required DateTime now, ArrivalPin? previous}) {
    final source = random ?? Random.secure();
    String code;
    do {
      code = List.generate(length, (_) => source.nextInt(10)).join();
    } while (code == previous?.code);

    return ArrivalPin(
      code: code,
      createdAt: now,
      lockedUntil: previous != null && isLocked(previous, now)
          ? previous.lockedUntil
          : null,
    );
  }

  Duration timeLeft(ArrivalPin pin, DateTime now) =>
      _notBelowZero(pin.createdAt.add(lifetime).difference(now));

  Duration lockLeft(ArrivalPin pin, DateTime now) => pin.lockedUntil == null
      ? Duration.zero
      : _notBelowZero(pin.lockedUntil!.difference(now));

  bool isExpired(ArrivalPin pin, DateTime now) =>
      timeLeft(pin, now) == Duration.zero;

  bool isLocked(ArrivalPin pin, DateTime now) =>
      lockLeft(pin, now) > Duration.zero;

  int triesLeft(ArrivalPin pin) => maxTries - pin.wrongTries;

  /// Judges [entry], and returns the pin as it should now be stored.
  ({PinCheck result, ArrivalPin pin}) check(
    ArrivalPin pin,
    String entry, {
    required DateTime now,
  }) {
    if (isLocked(pin, now)) return (result: PinCheck.locked, pin: pin);
    if (isExpired(pin, now)) return (result: PinCheck.expired, pin: pin);
    if (entry == pin.code) return (result: PinCheck.correct, pin: pin);

    final wrong = pin.wrongTries + 1;
    final locks = wrong >= maxTries;

    return (
      result: locks ? PinCheck.locked : PinCheck.wrong,
      pin: ArrivalPin(
        code: pin.code,
        createdAt: pin.createdAt,
        // The count starts again once the lock has been served.
        wrongTries: locks ? 0 : wrong,
        lockedUntil: locks ? now.add(lockTime) : null,
      ),
    );
  }

  static Duration _notBelowZero(Duration d) => d.isNegative ? Duration.zero : d;
}
