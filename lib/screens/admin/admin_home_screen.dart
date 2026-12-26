import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/status_views.dart';

/// Админы нүүр дэлгэц. Ачааны жагсаалт дараагийн шатанд орно.
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  /// Одоогоор зөвхөн гарчиг, гарах товчтой.
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Админ'),
      actions: [
        IconButton(
          tooltip: 'Гарах',
          icon: const Icon(Icons.logout),
          onPressed: context.read<AuthProvider>().logout,
        ),
      ],
    ),
    body: const MessageView(
      icon: Icons.inventory_2_outlined,
      message: 'Ачааны жагсаалт дараагийн шатанд нэмэгдэнэ',
    ),
  );
}
