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

  final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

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

  void go(String routeName, {Object? extra}) {
    router.goNamed(routeName, extra: extra);
  }

  void goToLogin() {
    router.goNamed(AppRoutes.loginName);
  }

  void goToHome() {
    router.goNamed(AppRoutes.homeName);
  }

  Future<dynamic> goToDetail({Todo? todo}) async {
    return router.pushNamed(AppRoutes.detailName, extra: todo);
  }

  Future<void> goToTrash() async {
    await router.pushNamed(AppRoutes.trashName);
  }

  void goBack({dynamic result}) {
    if (router.canPop()) {
      router.pop(result);
    }
  }

  void replace(String routeName, {Object? extra}) {
    router.replaceNamed(routeName, extra: extra);
  }

  void clearStackAndNavigate(String routeName) {
    router.goNamed(routeName);
  }
}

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
