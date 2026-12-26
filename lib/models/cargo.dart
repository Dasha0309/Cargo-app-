import 'cargo_status.dart';

/// Нэг ачааны мэдээлэл.
class Cargo {
  const Cargo({
    required this.id,
    required this.ownerId,
    required this.trackCode,
    required this.description,
    required this.status,
    required this.createdAt,
    this.weightGrams,
    this.price,
  });

  /// Сангийн мөрөөс ачаа үүсгэнэ.
  factory Cargo.fromMap(Map<String, Object?> map) => Cargo(
    id: map['id']! as int,
    ownerId: map['owner_id']! as int,
    trackCode: map['track_code']! as String,
    description: map['description']! as String,
    status: CargoStatus.fromCode(map['status']! as String),
    weightGrams: map['weight_grams'] as int?,
    price: map['price'] as int?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
  );

  final int id;
  final int ownerId;
  final String trackCode;
  final String description;
  final CargoStatus status;

  /// Жин граммаар. Админ жинлэх хүртэл null.
  final int? weightGrams;

  /// Үнэ төгрөгөөр. Жин бүртгэх хүртэл null.
  final int? price;

  final DateTime createdAt;
}
