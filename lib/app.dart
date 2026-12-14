import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/home_page.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/usuarios/presentation/pages/crear_usuario_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(path: '/home', builder: (context, state) => const HomePage()),
      GoRoute(
        path: '/usuarios/crear',
        builder: (context, state) => const CrearUsuarioPage(),
      ),
    ],
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isAuthenticated = authState.asData?.value != null;
      final user = ref.read(authProvider).asData?.value;

      final isLogin = state.matchedLocation == '/login';

      if (!isAuthenticated && !isLogin) {
        return '/login';
      }

      if (isAuthenticated && isLogin) {
        return '/home';
      }

      if (state.uri.path == '/usuarios/crear' &&
          user?.esSuperadministrador != true) {
        return '/home';
      }

      return null;
    },
  );

  ref.listen(authProvider, (previous, next) {
    router.refresh();
  });

  ref.onDispose(router.dispose);

  return router;
});

class GestionFlotaApp extends ConsumerWidget {
  const GestionFlotaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Gestión Flota',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF17365D)),
      ),
    );
  }
}
