import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:todo_app_bloc/core/navigation/app_routes.dart';
import 'package:todo_app_bloc/domain/entities/todo.dart';
import 'package:todo_app_bloc/presentation/bloc/auth/auth_bloc.dart';
import 'package:todo_app_bloc/presentation/bloc/auth/auth_state.dart';
import 'package:todo_app_bloc/presentation/screens/login_screen.dart';
import 'package:todo_app_bloc/presentation/screens/todo_detail_screen.dart';
import 'package:todo_app_bloc/presentation/screens/todo_screen.dart';
import 'package:todo_app_bloc/presentation/screens/trash_screen.dart';

class NavigationService {
  static final NavigationService instance = NavigationService._();
  NavigationService._();

  final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

  late final GoRouter router;

  void init({required AuthBloc authBloc}) {
    router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: AppRoutes.home,
      refreshListenable: _GoRouterRefreshStream(authBloc.stream),
      redirect: (context, state) {
        final authState = authBloc.state;
        final bool isLoggedIn = authState.status == AuthStatus.authenticated;
        final bool isLoggingIn = state.uri.toString() == AppRoutes.login;

        if (!isLoggedIn && !isLoggingIn) {
          return AppRoutes.login;
        }

        if (isLoggedIn && isLoggingIn) {
          return AppRoutes.home;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.login,
          name: AppRoutes.loginName,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.home,
          name: AppRoutes.homeName,
          builder: (context, state) => const TodoScreen(),
          routes: [
            GoRoute(
              path: AppRoutes.detail,
              name: AppRoutes.detailName,
              builder: (context, state) {
                // Manejo de parámetros "extra" (objeto complejo)
                final todo = state.extra as Todo?;
                return TodoDetailScreen(todo: todo);
              },
            ),
             GoRoute(
              path: AppRoutes.trash,
              name: AppRoutes.trashName,
              builder: (context, state) => const TrashScreen(),
            ),
          ],
        ),
      ],
    );
  }

  // --- Métodos de Navegación Semánticos ---

  /// Navegar a una ruta específica.
  void go(String routeName, {Object? extra}) {
    router.goNamed(routeName, extra: extra);
  }

  /// Navegar a Login limpiando el stack (logout).
  void goToLogin() {
    // goNamed limpia el stack porque Login es ruta raíz en nuestra configuración
    // o simplemente usamos go(AppRoutes.login)
    router.goNamed(AppRoutes.loginName);
  }

  /// Navegar a Home.
  void goToHome() {
    router.goNamed(AppRoutes.homeName);
  }

  /// Navegar a Detalle (Add/Edit).
  /// Retorna un Future que se completa cuando se hace pop con resultado.
  Future<dynamic> goToDetail({Todo? todo}) async {
    // Usamos pushNamed para apilar la vista y poder esperar un resultado
    return router.pushNamed(AppRoutes.detailName, extra: todo);
  }
  
  /// Navegar a Papelera.
  Future<void> goToTrash() async {
    await router.pushNamed(AppRoutes.trashName);
  }

  /// Volver atrás.
  /// Si se provee [result], se retorna a la pantalla anterior.
  void goBack({dynamic result}) {
    if (router.canPop()) {
      router.pop(result);
    }
  }

  /// Reemplazar la ruta actual.
  void replace(String routeName, {Object? extra}) {
    router.replaceNamed(routeName, extra: extra);
  }

  /// Limpiar stack y navegar (similar a pushAndRemoveUntil).
  /// En GoRouter, usar `go` hacia una ruta raíz efectivamente resetea el stack
  /// visualmente para esa rama.
  void clearStackAndNavigate(String routeName) {
    router.goNamed(routeName);
  }
}

/// Clase auxiliar para convertir Stream a Listenable compatible con GoRouter
class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
