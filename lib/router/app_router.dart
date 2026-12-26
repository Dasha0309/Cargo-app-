import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/cargo_repository.dart';
import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../providers/cargo_detail_provider.dart';
import '../providers/customer_cargo_provider.dart';
import '../screens/admin/admin_home_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/customer/cargo_detail_screen.dart';
import '../screens/customer/cargo_form_screen.dart';
import '../screens/customer/customer_home_screen.dart';
import '../screens/start_screen.dart';

/// Аппын замуудын нэр.
class AppRoutes {
  const AppRoutes._();

  static const start = '/';
  static const login = '/login';
  static const register = '/register';
  static const customer = '/customer';
  static const admin = '/admin';
  static const newCargo = '$customer/new';

  /// Ачааны дэлгэрэнгүй дэлгэцийн зам.
  static String cargo(int id) => '$customer/cargo/$id';

  /// Ачаа засах дэлгэцийн зам.
  static String editCargo(int id) => '${cargo(id)}/edit';
}

/// Энэ зам руу орж болох эсэхийг шалгана. Болохгүй бол очих замыг буцаана.
String? redirectFor(AuthStatus status, AppUser? user, String location) {
  if (status == AuthStatus.loading || status == AuthStatus.error) {
    return location == AppRoutes.start ? null : AppRoutes.start;
  }
  if (user == null) {
    final isAuthPage =
        location == AppRoutes.login || location == AppRoutes.register;
    return isAuthPage ? null : AppRoutes.login;
  }
  // Роль бүр зөвхөн өөрийн нүүр болон түүний доторх замд орно.
  final home = user.isAdmin ? AppRoutes.admin : AppRoutes.customer;
  final isAllowed = location == home || location.startsWith('$home/');
  return isAllowed ? null : home;
}

/// Аппын бүх замыг үүсгэнэ. Нэвтрэлт өөрчлөгдөх бүрд redirect дахин ажиллана.
GoRouter createRouter(AuthProvider auth) => GoRouter(
  refreshListenable: auth,
  redirect: (context, state) =>
      redirectFor(auth.status, auth.user, state.uri.path),
  routes: [
    GoRoute(
      path: AppRoutes.start,
      builder: (context, state) => const StartScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: AppRoutes.admin,
      builder: (context, state) => const AdminHomeScreen(),
    ),
    // Хэрэглэгчийн бүх дэлгэц нэг жагсаалтын provider-ийг хамт ашиглана.
    ShellRoute(
      builder: (context, state, child) => ChangeNotifierProvider(
        create: (context) =>
            CustomerCargoProvider(context.read<CargoRepository>(), auth.user!)
              ..load(),
        child: child,
      ),
      routes: [
        GoRoute(
          path: AppRoutes.customer,
          builder: (context, state) => const CustomerHomeScreen(),
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, state) => const CargoFormScreen(),
            ),
            GoRoute(
              path: 'cargo/:id',
              builder: (context, state) => ChangeNotifierProvider(
                create: (context) => CargoDetailProvider(
                  context.read<CargoRepository>(),
                  auth.user!,
                  _cargoId(state),
                )..load(),
                child: const CargoDetailScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) =>
                      CargoFormScreen(cargoId: _cargoId(state)),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Замаас ачааны id-г авна. Тоо биш бол 0, тэгвэл «олдсонгүй» гэж гарна.
int _cargoId(GoRouterState state) =>
    int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
