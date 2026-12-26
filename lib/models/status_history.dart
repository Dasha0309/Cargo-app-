import 'cargo_status.dart';

/// Ачаа аль төлөвт хэзээ орсон бэ гэдэг бичлэг.
class StatusHistory {
  const StatusHistory({
    required this.cargoId,
    required this.status,
    required this.changedAt,
  });

  /// Сангийн мөрөөс түүх үүсгэнэ.
  factory StatusHistory.fromMap(Map<String, Object?> map) => StatusHistory(
    cargoId: map['cargo_id']! as int,
    status: CargoStatus.fromCode(map['status']! as String),
    changedAt: DateTime.fromMillisecondsSinceEpoch(map['changed_at']! as int),
  );

  final int cargoId;
  final CargoStatus status;
  final DateTime changedAt;
}
