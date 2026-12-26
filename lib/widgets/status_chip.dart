import 'package:material_ui/material_ui.dart';

import '../models/cargo_status.dart';

/// Ачааны төлөвийг өнгөтэй шошгоор харуулна.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final CargoStatus status;

  /// Төлөвт тохирох өнгө.
  Color get _color => switch (status) {
    CargoStatus.registered => const Color(0xFF546E7A),
    CargoStatus.atWarehouse => const Color(0xFF9A5B00),
    CargoStatus.inTransit => const Color(0xFF0B63B6),
    CargoStatus.arrived => const Color(0xFF6A3FA0),
    CargoStatus.delivered => const Color(0xFF2E7D32),
  };

  /// Шошгыг зурна.
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Text(
        status.label,
        style: TextStyle(
          color: _color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
