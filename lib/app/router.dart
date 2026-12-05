import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
}

GoRouter createAppRouter({Widget? homeBuilder}) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => homeBuilder ?? const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.players,
        builder: (context, state) => const PlayersScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.competitions,
        builder: (context, state) => CompetitionsListScreen(
          gameId: state.uri.queryParameters['gameId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.createCompetition,
        builder: (context, state) => CreateCompetitionScreen(
          initialGameId: state.uri.queryParameters['gameId'],
        ),
      ),
    ],
  );
}
