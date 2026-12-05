import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/competition_workspace/competition_workspace_screen.dart';
import '../features/competitions/competitions_list_screen.dart';
import '../features/competitions/create_competition_screen.dart';
import '../features/home/home_screen.dart';
import '../features/players/players_screen.dart';
import '../features/settings/settings_screen.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String players = '/players';
  static const String settings = '/settings';
  static const String competitions = '/competitions';
  static const String createCompetition = '/competitions/new';

  static String competitionDetail(
    String id, {
    int tab = 0,
    String? matchId,
  }) {
    final params = <String, String>{
      if (tab != 0) 'tab': '$tab',
      'matchId': ?matchId,
    };
    final query = params.isEmpty
        ? ''
        : '?${params.entries.map((e) => '${e.key}=${e.value}').join('&')}';
    return '/competitions/$id$query';
  }
}

CustomTransitionPage<void> _buildTransitionPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final slide = Tween<Offset>(
        begin: const Offset(0.05, 0.015),
        end: Offset.zero,
      ).animate(curved);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: slide,
          child: child,
        ),
      );
    },
  );
}

GoRouter createAppRouter({Widget? homeBuilder}) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: homeBuilder ?? const HomeScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.players,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const PlayersScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const SettingsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.competitions,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: CompetitionsListScreen(
            gameId: state.uri.queryParameters['gameId'],
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.createCompetition,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: CreateCompetitionScreen(
            initialGameId: state.uri.queryParameters['gameId'],
          ),
        ),
      ),
      GoRoute(
        path: '/competitions/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          final tab = int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0;
          final matchId = state.uri.queryParameters['matchId'];
          return _buildTransitionPage(
            state: state,
            child: CompetitionWorkspaceScreen(
              competitionId: id,
              initialTabIndex: tab,
              initialMatchId: matchId,
            ),
          );
        },
      ),
    ],
  );
}
