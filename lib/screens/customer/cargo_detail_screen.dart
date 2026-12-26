import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_exception.dart';
import '../../core/formatters.dart';
import '../../models/cargo.dart';
import '../../providers/cargo_detail_provider.dart';
import '../../providers/customer_cargo_provider.dart';
import '../../providers/load_provider.dart';
import '../../router/app_router.dart';
import '../../widgets/status_history_list.dart';
import '../../widgets/status_views.dart';

/// Нэг ачааны дэлгэрэнгүй дэлгэц.
class CargoDetailScreen extends StatelessWidget {
  const CargoDetailScreen({super.key});

  /// Засах дэлгэц нээгээд, буцаж ирэхэд мэдээллээ шинэчилнэ.
  Future<void> _edit(BuildContext context, CargoDetailProvider detail) async {
    await context.push(AppRoutes.editCargo(detail.cargoId));
    if (context.mounted) await detail.load();
  }

  /// Устгах эсэхийг асууж, зөвшөөрвөл устгаад жагсаалт руу буцна.
  Future<void> _delete(BuildContext context, Cargo cargo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ачаа устгах уу?'),
        content: Text('${cargo.trackCode} ачааг устгавал сэргээх боломжгүй.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Болих'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Устгах'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<CustomerCargoProvider>().remove(cargo.id);
      if (context.mounted) context.pop();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorText(e))));
    }
  }

  /// Засах, устгах товч зөвхөн «Бүртгүүлсэн» төлөвт гарна.
  @override
  Widget build(BuildContext context) {
    final detail = context.watch<CargoDetailProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ачааны мэдээлэл'),
        actions: [
          if (detail.canModify) ...[
            IconButton(
              tooltip: 'Засах',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _edit(context, detail),
            ),
            IconButton(
              tooltip: 'Устгах',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, detail.cargo!),
            ),
          ],
        ],
      ),
      body: switch (detail.state) {
        LoadState.loading => const LoadingView(),
        LoadState.error => ErrorView(
          message: detail.error,
          onRetry: detail.load,
        ),
        LoadState.ready => _DetailBody(detail: detail),
      },
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail});

  final CargoDetailProvider detail;

  /// Ачааны мэдээлэл, доор нь төлөвийн түүх.
  @override
  Widget build(BuildContext context) {
    final cargo = detail.cargo!;
    final weight = cargo.weightGrams;
    final price = cargo.price;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(cargo.trackCode, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(cargo.description),
        const SizedBox(height: 16),
        _InfoRow(
          label: 'Жин',
          value: weight == null ? 'Жинлээгүй' : formatWeight(weight),
        ),
        _InfoRow(
          label: 'Үнэ',
          value: price == null ? 'Жинлэсний дараа' : formatPrice(price),
        ),
        const SizedBox(height: 24),
        Text('Төлөвийн түүх', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        StatusHistoryList(history: detail.history),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  /// Зүүн талд нэр, баруун талд утга.
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(value, style: Theme.of(context).textTheme.titleMedium),
      ],
    ),
  );
}
