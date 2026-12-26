/// Ачааны 5 төлөв, шилжих дарааллаараа.
enum CargoStatus {
  registered('registered', 'Бүртгүүлсэн'),
  atWarehouse('at_warehouse', 'Агуулахад ирсэн'),
  inTransit('in_transit', 'Тээвэрлэж байна'),
  arrived('arrived', 'УБ-д ирсэн'),
  delivered('delivered', 'Олгосон');

  const CargoStatus(this.code, this.label);

  /// Өгөгдлийн санд хадгалах утга.
  final String code;

  /// Дэлгэцэд харуулах нэр.
  final String label;

  /// Дараагийн төлөв. «Олгосон» бол null.
  CargoStatus? get next =>
      this == CargoStatus.values.last ? null : CargoStatus.values[index + 1];

  /// Сангаас уншсан текстийг төлөв болгоно.
  static CargoStatus fromCode(String code) =>
      values.firstWhere((status) => status.code == code);
}
