import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Declarative route definitions matching the Phase 1 navigation plan.
abstract final class AppRoutes {
  static const String home = '/';
  static const String players = '/players';
  static const String settings = '/settings';
}

GoRouter createAppRouter({Widget? homeBuilder}) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) =>
            homeBuilder ??
            const Scaffold(
              body: SafeArea(
                child: Center(
                  child: Text('Points Table — Phase 1 Foundation Ready'),
                ),
              ),
            ),
      ),
    ],
  );
}
