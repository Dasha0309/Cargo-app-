import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'data/cargo_repository.dart';
import 'data/session_store.dart';
import 'data/user_repository.dart';
import 'providers/auth_provider.dart';
import 'router/app_router.dart';

/// Аппын үндсэн widget.
class CargoApp extends StatefulWidget {
  const CargoApp({
    super.key,
    required this.users,
    required this.cargos,
    this.session = const SessionStore(),
  });

  final UserRepository users;
  final CargoRepository cargos;
  final SessionStore session;

  /// Widget-ийн төлөвийг үүсгэнэ.
  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  late final AuthProvider _auth;
  late final GoRouter _router;

  /// Өмнөх нэвтрэлтийг сэргээж, router-ийг үүсгэнэ.
  @override
  void initState() {
    super.initState();
    _auth = AuthProvider(widget.users, widget.session)..restore();
    _router = createRouter(_auth);
  }

  /// Апп хаагдахад router, auth хоёрыг чөлөөлнө.
  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  /// Provider, theme, router гурвыг аппад холбоно.
  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider.value(value: widget.cargos),
      ChangeNotifierProvider.value(value: _auth),
    ],
    child: MaterialApp.router(
      title: 'Карго',
      theme: buildAppTheme(),
      routerConfig: _router,
    ),
  );
}
