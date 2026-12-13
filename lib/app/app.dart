import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/models/app_settings.dart';
import '../ui/theme/monet_color_builder.dart';
import '../ui/theme/varsity_cobalt_theme.dart';
import 'providers.dart';
import 'router.dart';

class PointsTableApp extends ConsumerStatefulWidget {
  const PointsTableApp({super.key});

  @override
  ConsumerState<PointsTableApp> createState() => _PointsTableAppState();
}

class _PointsTableAppState extends ConsumerState<PointsTableApp> {
  late final GoRouter _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final settings = settingsAsync.asData?.value;
    final themeMode = switch (settings?.themeMode) {
      AppThemeMode.dark => ThemeMode.dark,
      AppThemeMode.system => ThemeMode.system,
      _ => ThemeMode.light,
    };
    final accent = settings?.accentPreset ?? AppAccentPreset.varsityCobalt;
    final darkSurface =
        settings?.darkSurfaceStyle ?? AppDarkSurfaceStyle.slate;
    final appearance = AppAppearanceExtension(
      glassBlurLevel: settings?.glassBlurLevel ?? 0.75,
      glassEdgeStyle: settings?.glassEdgeStyle ?? AppBarEdgeStyle.softBlur,
      confettiStyle: settings?.confettiStyle ?? AppConfettiStyle.classicShower,
      winnerDesign: settings?.winnerDesign ?? AppWinnerDesign.trophyHero,
    );

    return MonetColorBuilder(
      builder: (context, lightDynamic, darkDynamic) {
        return MaterialApp.router(
          title: 'Points Table',
          debugShowCheckedModeBanner: false,
          theme: VarsityCobaltTheme.light(
            accent: accent,
            appearance: appearance,
            dynamicScheme: lightDynamic,
          ),
          darkTheme: VarsityCobaltTheme.dark(
            accent: accent,
            darkSurface: darkSurface,
            appearance: appearance,
            dynamicScheme: darkDynamic,
          ),
          themeMode: themeMode,
          routerConfig: _router,
        );
      },
    );
  }
}
