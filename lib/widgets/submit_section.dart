import 'package:material_ui/material_ui.dart';

/// Формын доод хэсэг: алдааны текст ба илгээх товч.
class SubmitSection extends StatelessWidget {
  const SubmitSection({
    super.key,
    required this.label,
    required this.isBusy,
    required this.error,
    required this.onPressed,
  });

  final String label;
  final bool isBusy;
  final String? error;
  final VoidCallback onPressed;

  /// Хадгалж байх үед товчийг идэвхгүй болгоно.
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (error != null) ...[
        Text(
          error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        const SizedBox(height: 12),
      ],
      FilledButton(
        onPressed: isBusy ? null : onPressed,
        child: Text(isBusy ? 'Түр хүлээнэ үү…' : label),
      ),
    ],
  );
}
