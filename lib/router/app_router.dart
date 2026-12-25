import 'package:go_router/go_router.dart';

import '../screens/start_screen.dart';

/// Нэвтрэх, хэрэглэгч, админы зам болон ролийн redirect 2 дахь шатанд нэмэгдэнэ.
GoRouter createRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const StartScreen()),
  ],
);
