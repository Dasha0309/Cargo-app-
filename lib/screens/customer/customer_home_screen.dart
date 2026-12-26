import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../models/cargo.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_cargo_provider.dart';
import '../../providers/load_provider.dart';
import '../../router/app_router.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/status_views.dart';

/// Хэрэглэгчийн нүүр: нийт төлбөр ба ачааны жагсаалт.
class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  /// Жагсаалтын төлөвөөс хамаарч уншиж байгаа, алдаа, өгөгдлийг харуулна.
  @override
  Widget build(BuildContext context) {
    final cargos = context.watch<CustomerCargoProvider>();
    final name = context.watch<AuthProvider>().user?.name ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text('Сайн уу, $name'),
        actions: [
          IconButton(
            tooltip: 'Гарах',
            icon: const Icon(Icons.logout),
            onPressed: context.read<AuthProvider>().logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.newCargo),
        icon: const Icon(Icons.add),
        label: const Text('Ачаа нэмэх'),
      ),
      body: switch (cargos.state) {
        LoadState.loading => const LoadingView(),
        LoadState.error => ErrorView(
          message: cargos.error,
          onRetry: cargos.load,
        ),
        LoadState.ready => _CargoList(cargos: cargos),
      },
    );
  }
}

class _CargoList extends StatelessWidget {
  const _CargoList({required this.cargos});

  final CustomerCargoProvider cargos;

  /// Дээр нь нийт төлбөр, доор нь ачаанууд. Ачаагүй бол хоосон гэж бичнэ.
  @override
  Widget build(BuildContext context) => Column(
    children: [
      _TotalCard(total: cargos.totalDue),
      Expanded(
        child: cargos.items.isEmpty
            ? const MessageView(
                icon: Icons.inventory_2_outlined,
                message: 'Ачаа бүртгээгүй байна',
              )
            : RefreshIndicator(
                onRefresh: cargos.load,
                child: ListView.builder(
                  // Сүүлийн мөр нэмэх товчны доор орохоос сэргийлнэ.
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: cargos.items.length,
                  itemBuilder: (context, index) =>
                      _CargoTile(cargo: cargos.items[index]),
                ),
              ),
      ),
    ],
  );
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total});

  final int total;

  /// Нийт төлбөрийн карт.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.all(16),
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Expanded(child: Text('Олгогдоогүй ачааны нийт төлбөр')),
            const SizedBox(width: 12),
            Text(formatPrice(total), style: theme.textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}

class _CargoTile extends StatelessWidget {
  const _CargoTile({required this.cargo});

  final Cargo cargo;

  /// Нэг ачааны мөр: трак код, тайлбар, төлөв, үнэ.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final price = cargo.price;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.cargo(cargo.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(cargo.trackCode, style: theme.textTheme.titleMedium),
              Text(
                cargo.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusChip(status: cargo.status),
                  Text(
                    price == null ? 'Жинлээгүй' : formatPrice(price),
                    style: theme.textTheme.titleSmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
