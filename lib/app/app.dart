import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/app_settings.dart';
import '../ui/theme/varsity_cobalt_theme.dart';
import 'providers.dart';
import 'router.dart';

class PointsTableApp extends ConsumerWidget {
  const PointsTableApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final themeMode = switch (settingsAsync.asData?.value.themeMode) {
      AppThemeMode.dark => ThemeMode.dark,
      AppThemeMode.system => ThemeMode.system,
      _ => ThemeMode.light,
    };

    return MaterialApp.router(
      title: 'Points Table',
      debugShowCheckedModeBanner: false,
      theme: VarsityCobaltTheme.light(),
      darkTheme: VarsityCobaltTheme.dark(),
      themeMode: themeMode,
      routerConfig: createAppRouter(),
    );
  }
}
