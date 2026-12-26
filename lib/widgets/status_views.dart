import 'package:material_ui/material_ui.dart';

/// Өгөгдөл уншиж байх үеийн дэлгэц.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  /// Голд нь эргэлдэх тэмдэг харуулна.
  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

/// Алдаа гарсан үеийн дэлгэц.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  /// Алдааны текст, дахин оролдох товч харуулна.
  @override
  Widget build(BuildContext context) => MessageView(
    icon: Icons.error_outline,
    message: message,
    action: FilledButton(
      onPressed: onRetry,
      child: const Text('Дахин оролдох'),
    ),
  );
}

/// Голдоо icon, тексттэй энгийн дэлгэц. Хоосон жагсаалтад бас ашиглана.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  /// Icon, текст, товчийг доош нь дараалуулна.
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}
