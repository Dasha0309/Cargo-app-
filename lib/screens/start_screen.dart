import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../widgets/status_views.dart';

/// Апп нээгдэхэд гарах эхний дэлгэц.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  /// Нэвтрэлт сэргээж байхад уншина, болохгүй бол алдаа харуулна.
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: auth.status == AuthStatus.error
          ? ErrorView(
              message: 'Өгөгдлийн сан нээж чадсангүй',
              onRetry: auth.restore,
            )
          : const LoadingView(),
    );
  }
}
