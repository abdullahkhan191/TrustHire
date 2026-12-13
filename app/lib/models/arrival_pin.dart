/// The four digit code that starts a job once the worker is there (FR-149).
///
/// Kept on the job, on this device. The report has the server hold only a hash
/// of it; there is no server yet.
class ArrivalPin {
  const ArrivalPin({
    required this.code,
    required this.createdAt,
    this.wrongTries = 0,
    this.lockedUntil,
  });

  final String code;
  final DateTime createdAt;

  /// Wrong entries since this code was made or the last lock began.
  final int wrongTries;

  /// Set after too many wrong entries.
  final DateTime? lockedUntil;

  factory ArrivalPin.fromJson(Map<String, dynamic> json) => ArrivalPin(
    code: json['code'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    wrongTries: json['wrongTries'] as int? ?? 0,
    lockedUntil: json['lockedUntil'] == null
        ? null
        : DateTime.parse(json['lockedUntil'] as String),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'createdAt': createdAt.toIso8601String(),
    'wrongTries': wrongTries,
    'lockedUntil': lockedUntil?.toIso8601String(),
  };
}
