import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'providers/startup_provider.dart';
import 'router/app_router.dart';

class CargoApp extends StatefulWidget {
  const CargoApp({super.key, required this.initialize});

  /// Апп эхлэхэд хийх бэлтгэл (өгөгдлийн сан нээх).
  final Future<void> Function() initialize;

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StartupProvider(widget.initialize)..start(),
      child: MaterialApp.router(
        title: 'Карго',
        theme: buildAppTheme(),
        routerConfig: _router,
      ),
    );
  }
}
