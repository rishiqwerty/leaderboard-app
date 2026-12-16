import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:points_table/app/app.dart';
import 'package:points_table/app/providers.dart';
import 'package:points_table/data/local/app_database.dart';
import 'package:points_table/domain/models/app_settings.dart';
import 'package:points_table/ui/theme/varsity_cobalt_theme.dart';
import 'package:points_table/ui/theme/varsity_cobalt_tokens.dart';
import 'package:points_table/ui/widgets/floating_glass_bottom_nav.dart';
import 'package:points_table/ui/widgets/glass_app_bar.dart';
import 'package:points_table/ui/widgets/sport_action_burst.dart';
import 'package:points_table/ui/widgets/surface_card.dart';

void main() {
  Future<void> pumpMobileApp(WidgetTester tester, AppDatabase db) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: const PointsTableApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> disposeApp(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
    await db.close();
  }

  testWidgets('Full match score entry updates standings and top scorers across tabs', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    // Create a 2-player league tournament with 1 hour score lock.
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Pitchside Derby',
    );
    expect(find.text('1 hour'), findsOneWidget);
    await tester.tap(find.text('1 hour'));
    await tester.pumpAndSettle();
    final addIcon = find.byIcon(Symbols.person_add);
    for (final name in ['Dorm Utd', 'Cedar FC']) {
      await tester.enterText(
        find.widgetWithText(TextField, 'New player name'),
        name,
      );
      await tester.ensureVisible(addIcon);
      await tester.pumpAndSettle();
      await tester.tap(addIcon);
      await tester.pumpAndSettle();
    }

    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.ensureVisible(createBtn);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    // Open tournament workspace from Home card.
    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();

    expect(find.text('Points table'), findsOneWidget);
    expect(find.text('0/1'), findsOneWidget);
    expect(find.text('Generate Winner Chart Prompt'), findsNothing);

    // Switch to Matches (Scorekeeper) tab and increment home score twice (2 - 0).
    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();

    expect(find.text('Scorekeeper'), findsOneWidget);
    final increaseBtns = find.byTooltip('Increase goals');
    await tester.tap(increaseBtns.first);
    await tester.pump();
    await tester.tap(increaseBtns.first);
    await tester.pumpAndSettle();

    final saveBtn = find.text('Save Result');
    await tester.ensureVisible(saveBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(find.text('Score saved and points table updated.'), findsOneWidget);
    // Score update steppers, Save Result, and Reset are hidden once saved.
    expect(find.byTooltip('Increase goals'), findsNothing);
    expect(find.text('Save Result'), findsNothing);
    expect(find.text('Reset'), findsNothing);
    expect(find.text('Edit'), findsOneWidget);

    // Switch to Table tab and verify 3 pts and Top scorers.
    await tester.tap(find.text('Table'));
    await tester.pumpAndSettle();

    expect(find.text('Top scorers'), findsOneWidget);
    expect(find.text('+2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    // Switch back to Overview tab -> verify Winner Trophy card, 1h lock note, & Edit Name work.
    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();

    expect(find.byType(BackdropFilter), findsWidgets);
    expect(find.text('TOURNAMENT WINNER'), findsOneWidget);
    expect(find.text('League Champion · 3 pts'), findsOneWidget);
    expect(find.text('Generate Winner Chart Prompt'), findsOneWidget);

    // Open Winner Chart Prompt sheet, customize instructions, and close.
    final promptBtn = find.text('Generate Winner Chart Prompt');
    await Scrollable.ensureVisible(
      tester.element(promptBtn),
      alignment: 0.35,
    );
    await tester.pumpAndSettle();
    await tester.tap(promptBtn);
    await tester.pumpAndSettle();

    expect(find.text('Winner chart image prompt'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField).last,
      'Golden trophy with rain',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Pitchside Derby'), findsWidgets);
    expect(find.textContaining('Dorm Utd'), findsWidgets);
    expect(find.textContaining('Golden trophy with rain'), findsWidgets);

    await tester.tap(find.text('Copy Prompt'));
    await tester.pumpAndSettle();
    expect(find.text('Winner chart image prompt'), findsNothing);

    await tester.tap(find.byTooltip('Edit tournament name'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Pitchside Champions',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Pitchside Champions'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Knockout Bracket switches to zoomable Chart view and highlights player path', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Chart Cup',
    );
    await tester.tap(find.text('Knockout'));
    await tester.pumpAndSettle();

    final addIcon = find.byIcon(Symbols.person_add);
    for (final name in ['Alice', 'Bob', 'Cara', 'Dan']) {
      await tester.enterText(
        find.widgetWithText(TextField, 'New player name'),
        name,
      );
      await tester.ensureVisible(addIcon);
      await tester.pumpAndSettle();
      await tester.tap(addIcon);
      await tester.pumpAndSettle();
    }

    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(createBtn);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bracket'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Chart'));
    await tester.pumpAndSettle();

    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text('Pinch to zoom · Tap a player to trace their path'), findsOneWidget);

    // Panning horizontally on the knockout chart moves the InteractiveViewer
    // instead of sliding the parent PageView to another tab.
    final viewer = tester.widget<InteractiveViewer>(
      find.byType(InteractiveViewer),
    );
    final initialTranslation = viewer.transformationController!.value
        .getTranslation();
    await tester.drag(
      find.byType(InteractiveViewer),
      const Offset(-140, -60),
    );
    await tester.pumpAndSettle();

    final afterTranslation = viewer.transformationController!.value
        .getTranslation();
    expect(afterTranslation.x, isNot(equals(initialTranslation.x)));
    expect(afterTranslation.y, isNot(equals(initialTranslation.y)));
    expect(find.byType(InteractiveViewer), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Alice'));
    await tester.pumpAndSettle();
    expect(find.text("Tracing Alice's path"), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Create competition displays 9-player knockout decision card and modal prompt', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Nine Cup',
    );

    // Switch to Knockout format.
    await tester.tap(find.text('Knockout'));
    await tester.pumpAndSettle();

    final addIcon = find.byIcon(Symbols.person_add);
    final nameField = find.widgetWithText(TextField, 'New player name');
    for (var i = 1; i <= 9; i++) {
      await tester.dragUntilVisible(
        nameField,
        find.byType(ListView),
        const Offset(0, -160),
      );
      await Scrollable.ensureVisible(
        tester.element(nameField),
        alignment: 0.45,
      );
      await tester.pumpAndSettle();
      await tester.enterText(nameField, 'Player $i');
      await Scrollable.ensureVisible(
        tester.element(addIcon),
        alignment: 0.45,
      );
      await tester.pumpAndSettle();
      await tester.tap(addIcon);
      await tester.pumpAndSettle();
    }

    // Inline banner is visible near the top without scrolling past all 9 player cards.
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(
      find.text('9 players in Knockout — choose how to proceed'),
      findsOneWidget,
    );

    // Tapping Create Tournament opens the mandatory 3-option decision sheet.
    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.dragUntilVisible(
      createBtn,
      find.byType(ListView),
      const Offset(0, -300),
    );
    await Scrollable.ensureVisible(
      tester.element(createBtn),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(find.text('1. Change to League Mode (Round-Robin)'), findsOneWidget);
    expect(find.text('2. Play-In match to decide #8'), findsOneWidget);
    expect(find.text('3. Knockout + Top-Scoring Winner vs Extra'), findsOneWidget);

    await tester.tap(find.text('Use Selected Knockout Format'));
    await tester.pumpAndSettle();

    expect(find.text('Nine Cup'), findsWidgets);

    await disposeApp(tester, db);
  });

  testWidgets('Dark mode renders Settings, Home, and Overview cleanly', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.byTooltip('Settings & backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    Navigator.of(tester.element(find.text('Settings & backup'))).pop();
    await tester.pumpAndSettle();

    expect(find.text('Points Table'), findsOneWidget);
    expect(find.text('Recent games'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Participant with team label highlights player name and renders team name below', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Club Clash',
    );
    final addIcon = find.byIcon(Symbols.person_add);
    await tester.enterText(
      find.widgetWithText(TextField, 'New player name'),
      'Rishav',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Club / Team label (optional)'),
      'Real Madrid',
    );
    await tester.ensureVisible(addIcon);
    await tester.pumpAndSettle();
    await tester.tap(addIcon);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'New player name'),
      'Sam',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Club / Team label (optional)'),
      'Arsenal',
    );
    await tester.ensureVisible(addIcon);
    await tester.pumpAndSettle();
    await tester.tap(addIcon);
    await tester.pumpAndSettle();

    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(createBtn);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();

    // Overview highlights player names alongside team subtitle.
    expect(find.text('Rishav'), findsWidgets);
    expect(find.text('Sam'), findsWidgets);
    expect(find.text('Real Madrid'), findsWidgets);
    expect(find.text('Arsenal'), findsWidgets);

    // Table renders player name above team subtitle.
    await tester.tap(find.text('Table'));
    await tester.pumpAndSettle();
    expect(find.text('Rishav'), findsWidgets);
    expect(find.text('Real Madrid'), findsWidgets);

    // Matches (Scorekeeper) renders player name above team subtitle on steppers.
    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();
    expect(find.text('Rishav'), findsWidgets);
    expect(find.text('Real Madrid'), findsWidgets);
    expect(find.text('Sam'), findsWidgets);
    expect(find.text('Arsenal'), findsWidgets);

    await disposeApp(tester, db);
  });

  testWidgets('Completed Final shows short winner summary card on Home and live lock countdown', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Grand Cup',
    );
    await tester.tap(find.text('Knockout'));
    await tester.pumpAndSettle();

    final addIcon = find.byIcon(Symbols.person_add);
    for (final name in ['Alpha', 'Beta']) {
      await tester.enterText(
        find.widgetWithText(TextField, 'New player name'),
        name,
      );
      await tester.ensureVisible(addIcon);
      await tester.pumpAndSettle();
      await tester.tap(addIcon);
      await tester.pumpAndSettle();
    }

    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(createBtn);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();

    final increaseBtns = find.byTooltip('Increase goals');
    await tester.tap(increaseBtns.first);
    await tester.pump();
    await tester.tap(increaseBtns.first);
    await tester.pumpAndSettle();

    final saveBtn = find.text('Save Result');
    await tester.ensureVisible(saveBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    // Overview displays live countdown timer to lock scores.
    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Scores lock in '), findsOneWidget);

    // Return to Home: completed Final recent match card hides buttons & navigates on tap.
    await tester.tap(find.byTooltip('Back to all sports'));
    await tester.pumpAndSettle();

    expect(find.text('FINAL'), findsOneWidget);
    expect(find.text('Winner: Alpha · 2-0'), findsOneWidget);
    expect(find.text('Enter Score'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Tournament'), findsNothing);

    await tester.tap(find.text('Winner: Alpha · 2-0'));
    await tester.pumpAndSettle();
    expect(find.text('TOURNAMENT WINNER'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Settings persists Pitch Black, Line Border, Gold Shimmer, and Champion Podium', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.byTooltip('Settings & backup'));
    await tester.pumpAndSettle();

    for (final label in [
      'Pitch Black',
      'Line Border',
      'Gold Shimmer',
      'Champion Podium',
    ]) {
      final target = find.text(label);
      await Scrollable.ensureVisible(
        tester.element(target),
        alignment: 0.45,
      );
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    final rows = await db.select(db.appSettingsTable).get();
    final map = {for (final r in rows) r.key: r.value};
    expect(map['dark_surface_style'], AppDarkSurfaceStyle.pitchBlack.value);
    expect(map['glass_edge_style'], AppBarEdgeStyle.lineBorder.value);
    expect(map['confetti_style'], AppConfettiStyle.goldShimmer.value);
    expect(map['winner_design'], AppWinnerDesign.championPodium.value);

    await disposeApp(tester, db);
  });

  testWidgets('Groups + Knockout offers Final, Semi-Finals, and Quarter-Finals by player count', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Groups + KO'));
    await tester.pumpAndSettle();

    expect(find.text('Final only (Top 2)'), findsOneWidget);
    expect(find.text('Semi-Finals (Top 4)'), findsOneWidget);
    expect(find.text('Quarter-Finals (8+)'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Completed League shows winner trophy summary on Home & Scorekeeper offers Edit + Next Match', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Mini League',
    );
    final addIcon = find.byIcon(Symbols.person_add);
    for (final name in ['Rex', 'Max', 'Leo']) {
      await tester.enterText(
        find.widgetWithText(TextField, 'New player name'),
        name,
      );
      await tester.ensureVisible(addIcon);
      await tester.pumpAndSettle();
      await tester.tap(addIcon);
      await tester.pumpAndSettle();
    }

    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(createBtn);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();

    // Swiping left slides smoothly from Overview to Table tab via PageView.
    await tester.fling(find.byType(PageView), const Offset(-320, 0), 800);
    await tester.pumpAndSettle();
    expect(find.text('Football (Digital) · Points Table'), findsOneWidget);

    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();

    // Score match 1 -> 1-0, save -> shows Edit + Next Match and hides + / - steppers.
    for (var m = 0; m < 3; m++) {
      final inc = find.byTooltip('Increase goals');
      await tester.ensureVisible(inc.first);
      await tester.pumpAndSettle();
      await tester.tap(inc.first);
      await tester.pumpAndSettle();
      final saveBtn = find.text('Save Result');
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.byTooltip('Increase goals'), findsNothing);
      expect(find.text('Edit'), findsOneWidget);

      if (m < 2) {
        final nextBtn = find.text('Next Match');
        expect(nextBtn, findsOneWidget);
        await tester.ensureVisible(nextBtn);
        await tester.pumpAndSettle();
        await tester.tap(nextBtn);
        await tester.pumpAndSettle();
      } else {
        // Test Edit re-enables steppers + Reset + Save Result.
        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle();
        expect(find.byTooltip('Increase goals'), findsWidgets);
        expect(find.text('Reset'), findsOneWidget);
        expect(find.text('Save Result'), findsOneWidget);
        await tester.tap(find.text('Save Result'));
        await tester.pumpAndSettle();
      }
    }

    // Back to Home: completed League final match renders trophy summary without buttons.
    await tester.tap(find.byTooltip('Back to all sports'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Winner: '), findsOneWidget);
    expect(find.text('Enter Score'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Tournament'), findsNothing);

    await tester.tap(find.textContaining('Winner: '));
    await tester.pumpAndSettle();
    expect(find.text('TOURNAMENT WINNER'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Top content clears GlassAppBar without initial overlap across all pages', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    double appBarBottom() => tester.getBottomLeft(find.byType(GlassAppBar)).dy;

    // 1. Home screen
    expect(
      tester.getTopLeft(find.text('Recent games')).dy,
      greaterThanOrEqualTo(appBarBottom()),
    );

    // 2. Players screen
    await tester.tap(find.byTooltip('Players directory'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byType(TextField)).dy,
      greaterThanOrEqualTo(appBarBottom()),
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // 3. Settings screen
    await tester.tap(find.byTooltip('Settings & backup'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Appearance')).dy,
      greaterThanOrEqualTo(appBarBottom()),
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // 4. Create Competition screen
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.widgetWithText(TextField, 'Tournament Name')).dy,
      greaterThanOrEqualTo(appBarBottom()),
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Clearance Cup',
    );
    final addIcon = find.byIcon(Symbols.person_add);
    final nameField = find.widgetWithText(TextField, 'New player name');
    for (final name in ['P1', 'P2']) {
      await tester.dragUntilVisible(
        nameField,
        find.byType(ListView),
        const Offset(0, -160),
      );
      await Scrollable.ensureVisible(
        tester.element(nameField),
        alignment: 0.45,
      );
      await tester.pumpAndSettle();
      await tester.enterText(nameField, name);
      await Scrollable.ensureVisible(
        tester.element(addIcon),
        alignment: 0.45,
      );
      await tester.pumpAndSettle();
      await tester.tap(addIcon);
      await tester.pumpAndSettle();
    }
    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.dragUntilVisible(
      createBtn,
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    // 5. Workspace Overview & Scorekeeper tabs
    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('PLAYERS')).dy,
      greaterThanOrEqualTo(appBarBottom()),
    );

    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Scorekeeper')).dy,
      greaterThanOrEqualTo(appBarBottom()),
    );

    await disposeApp(tester, db);
  });

  testWidgets('Allows adding/editing team label for existing local player in Create Competition', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    // Seed an existing local player via Players directory.
    await tester.tap(find.byTooltip('Players directory'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add player'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Player / Team Name'),
      'Rishav',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save Player'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // Open Create tournament and pick existing player 'Rishav'.
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Existing Team Cup',
    );

    final chip = find.widgetWithText(ActionChip, 'Rishav');
    await tester.dragUntilVisible(
      chip,
      find.byType(ListView),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();

    // Tap edit team / label on picked existing player.
    final editTeamBtn = find.byTooltip('Edit team / label').first;
    await tester.ensureVisible(editTeamBtn);
    await tester.pumpAndSettle();
    await tester.tap(editTeamBtn);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Real Madrid',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Real Madrid'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Team Football creates multi-player squads and logs goals & assists', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    // Select Football (Team Squads) preset.
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Football (Team Squads)').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Sunday Pitch Cup',
    );

    // Add Team 1: Northside FC (Atul, Karan)
    await tester.dragUntilVisible(
      find.widgetWithText(TextField, 'Team Name'),
      find.byType(ListView),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Team Name'),
      'Northside FC',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Add squad player'),
      'Atul',
    );
    await tester.tap(find.text('Squad +'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Add squad player'),
      'Karan',
    );
    await tester.tap(find.text('Squad +'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add Team'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Team'));
    await tester.pumpAndSettle();

    // Add Team 2: Southside (Sagar, Faiz)
    await tester.enterText(
      find.widgetWithText(TextField, 'Team Name'),
      'Southside',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Add squad player'),
      'Sagar',
    );
    await tester.tap(find.text('Squad +'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add Team'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Team'));
    await tester.pumpAndSettle();

    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.dragUntilVisible(
      createBtn,
      find.byType(ListView),
      const Offset(0, -240),
    );
    await Scrollable.ensureVisible(
      tester.element(createBtn),
      alignment: 0.5,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();
    expect(find.text('TEAMS'), findsOneWidget);
    expect(find.text('Northside FC vs Southside'), findsOneWidget);

    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();
    expect(find.text('PLAYER GOALS & ASSISTS (OPTIONAL)'), findsOneWidget);

    // Increment Atul's Goal once via the G '+' stepper -> auto bumps Northside FC score to 1.
    final gHeader = find.text('PLAYER GOALS & ASSISTS (OPTIONAL)');
    await tester.ensureVisible(gHeader);
    await tester.pumpAndSettle();
    final miniPlus = find.descendant(
      of: find.ancestor(of: gHeader, matching: find.byType(Container)).first,
      matching: find.byIcon(Symbols.add),
    );
    await tester.tap(miniPlus.first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Save Result'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Result'));
    await tester.pumpAndSettle();

    // Verify Points Table shows TEAM header & Top scorers & assists leaderboard.
    await tester.tap(find.text('Table'));
    await tester.pumpAndSettle();
    expect(find.text('TEAM'), findsOneWidget);
    expect(find.text('Top scorers & assists'), findsOneWidget);
    expect(find.text('1G · 0A'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Home header renders app logo and requires double back press to exit', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    var popCount = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') {
        popCount++;
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await pumpMobileApp(tester, db);

    // Header renders the bundled app logo asset inside GlassAppBar.
    expect(
      find.descendant(
        of: find.byType(GlassAppBar),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );

    // First back press shows prompt and does NOT exit.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Press back again to exit'), findsOneWidget);
    expect(popCount, 0);

    // Second back press within 2s exits via SystemNavigator.pop.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(popCount, 1);

    await disposeApp(tester, db);
  });

  testWidgets('Settings persists Dynamic (Monet) preset and theme applies dynamic scheme while keeping semantic greens', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.byTooltip('Settings & backup'));
    await tester.pumpAndSettle();

    // Dynamic (Monet) is active by default and falls back cleanly without OS dynamic colors.
    expect(
      find.text('Wallpaper colors apply on Android 12+; using Varsity Cobalt fallback here.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Varsity Cobalt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dynamic (Monet)'));
    await tester.pumpAndSettle();

    final rows = await db.select(db.appSettingsTable).get();
    expect(
      rows.any((r) => r.key == 'accent_preset' && r.value == 'monet'),
      isTrue,
    );

    // Verify VarsityCobaltTheme applies dynamicScheme primary while preserving semantic green & Pitch Black.
    final monetLightSeed = ColorScheme.fromSeed(
      seedColor: const Color(0xFFE65100),
      brightness: Brightness.light,
    );
    final monetDarkSeed = ColorScheme.fromSeed(
      seedColor: const Color(0xFFE65100),
      brightness: Brightness.dark,
    );

    final lightTheme = VarsityCobaltTheme.light(
      accent: AppAccentPreset.monet,
      dynamicScheme: monetLightSeed,
    );
    expect(lightTheme.colorScheme.primary, monetLightSeed.primary);
    expect(lightTheme.colorScheme.secondary, VarsityCobaltColors.lightSecondary);

    final darkPitchBlackTheme = VarsityCobaltTheme.dark(
      accent: AppAccentPreset.monet,
      darkSurface: AppDarkSurfaceStyle.pitchBlack,
      dynamicScheme: monetDarkSeed,
    );
    expect(darkPitchBlackTheme.colorScheme.primary, monetDarkSeed.primary);
    expect(darkPitchBlackTheme.colorScheme.secondary, VarsityCobaltColors.darkSecondary);
    expect(darkPitchBlackTheme.colorScheme.surface, const Color(0xFF000000));

    await disposeApp(tester, db);
  });

  testWidgets('Required inputs show inline validation warnings on Create screen', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    // Tapping Add with empty player name shows inline field warning.
    await tester.ensureVisible(find.byIcon(Symbols.person_add));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Symbols.person_add));
    await tester.pumpAndSettle();
    expect(find.text('Enter a player name before adding.'), findsWidgets);

    // Tapping Create with empty Tournament Name shows inline Required warning.
    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.dragUntilVisible(
      createBtn,
      find.byType(ListView),
      const Offset(0, -240),
    );
    await Scrollable.ensureVisible(
      tester.element(createBtn),
      alignment: 0.5,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsWidgets);
    expect(find.text('Tournament name is required.'), findsWidgets);

    // Fill name -> submit with <2 players warns about minimum players.
    await tester.drag(find.byType(ListView), const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Validation Cup',
    );
    await tester.dragUntilVisible(
      createBtn,
      find.byType(ListView),
      const Offset(0, -240),
    );
    await Scrollable.ensureVisible(
      tester.element(createBtn),
      alignment: 0.5,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();
    expect(find.text('Add at least 2 players to create the tournament.'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('7-fighter Fighting 1v1 Knockout offers full strategy options and modal prompt', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    // Switch to Fighting 1v1 (Tekken).
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fighting 1v1').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Iron Fist 7',
    );
    await tester.tap(find.text('Knockout'));
    await tester.pumpAndSettle();

    final addIcon = find.byIcon(Symbols.person_add);
    final nameField = find.widgetWithText(TextField, 'New player name');
    for (var i = 1; i <= 7; i++) {
      await tester.dragUntilVisible(
        nameField,
        find.byType(ListView),
        const Offset(0, -160),
      );
      await Scrollable.ensureVisible(
        tester.element(nameField),
        alignment: 0.45,
      );
      await tester.pumpAndSettle();
      await tester.enterText(nameField, 'Fighter $i');
      await Scrollable.ensureVisible(
        tester.element(addIcon),
        alignment: 0.45,
      );
      await tester.pumpAndSettle();
      await tester.tap(addIcon);
      await tester.pumpAndSettle();
    }

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(
      find.text('7 fighters in Knockout — choose how to proceed'),
      findsOneWidget,
    );
    expect(find.text('3 Play-Ins'), findsOneWidget);
    expect(find.text('Best Winner vs Extra'), findsOneWidget);
    expect(find.text('Round-1 Byes'), findsOneWidget);

    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.dragUntilVisible(
      createBtn,
      find.byType(ListView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(find.text('1. Change to League Mode (Round-Robin)'), findsOneWidget);
    expect(find.text('2. 3 Play-In matches to decide Semis'), findsOneWidget);
    expect(find.text('3. Knockout + Top-Scoring Winner vs Extra'), findsOneWidget);
    expect(find.text('4. Standard Knockout with Round-1 Byes'), findsOneWidget);

    final useFormatBtn = find.text('Use Selected Knockout Format');
    await tester.ensureVisible(useFormatBtn);
    await tester.pumpAndSettle();
    await tester.tap(useFormatBtn);
    await tester.pumpAndSettle();

    expect(find.text('Iron Fist 7'), findsWidgets);

    await disposeApp(tester, db);
  });

  testWidgets('Scorekeeper player goal minus stepper decrements actual team goals', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Football (Team Squads)').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Decrement Sync Cup',
    );

    await tester.dragUntilVisible(
      find.widgetWithText(TextField, 'Team Name'),
      find.byType(ListView),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Team Name'),
      'Red United',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Add squad player'),
      'Atul',
    );
    await tester.tap(find.text('Squad +'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add Team'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Team'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Team Name'),
      'Blue City',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Add squad player'),
      'Sagar',
    );
    await tester.tap(find.text('Squad +'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add Team'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Team'));
    await tester.pumpAndSettle();

    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.dragUntilVisible(
      createBtn,
      find.byType(ListView),
      const Offset(0, -240),
    );
    await Scrollable.ensureVisible(
      tester.element(createBtn),
      alignment: 0.5,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();

    final gHeader = find.text('PLAYER GOALS & ASSISTS (OPTIONAL)');
    await tester.ensureVisible(gHeader);
    await tester.pumpAndSettle();
    final playerCard = find.ancestor(
      of: gHeader,
      matching: find.byType(Container),
    ).first;
    final miniPlus = find.descendant(
      of: playerCard,
      matching: find.byIcon(Symbols.add),
    );
    final miniMinus = find.descendant(
      of: playerCard,
      matching: find.byIcon(Symbols.remove),
    );

    // Increment Atul G twice -> Logged: 2 / 2 goals.
    await tester.tap(miniPlus.first);
    await tester.pumpAndSettle();
    await tester.tap(miniPlus.first);
    await tester.pumpAndSettle();
    expect(find.text('Logged: 2 / 2 goals'), findsOneWidget);

    // Decrement Atul G once -> Actual team goals drops to 1 as well.
    await tester.tap(miniMinus.first);
    await tester.pumpAndSettle();
    expect(find.text('Logged: 1 / 1 goals'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Card Games uses Points Table only with no Knockout, logs rounds, and crowns winner', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    expect(find.text('Card Games'), findsOneWidget);
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Card Games').last);
    await tester.pumpAndSettle();

    // Format selector & Knockout are completely removed for Card Games.
    expect(find.text('Knockout'), findsNothing);
    expect(find.text('Groups + KO'), findsNothing);
    expect(find.text('Win pts'), findsNothing);
    expect(find.text('Lowest score wins (e.g. Rummy)'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Card Game Title (optional)'),
      'Rummy',
    );
    await tester.tap(find.text('Lowest score wins (e.g. Rummy)'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Friday Card Night',
    );

    final addIcon = find.byIcon(Symbols.person_add);
    final nameField = find.widgetWithText(TextField, 'New player name');
    for (final name in ['Rishav', 'Aman', 'Karan']) {
      await tester.dragUntilVisible(
        nameField,
        find.byType(ListView),
        const Offset(0, -160),
      );
      await tester.pumpAndSettle();
      await tester.enterText(nameField, name);
      await tester.ensureVisible(addIcon);
      await tester.pumpAndSettle();
      await tester.tap(addIcon);
      await tester.pumpAndSettle();
    }

    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Card Game Table',
    );
    await tester.dragUntilVisible(
      createBtn,
      find.byType(ListView),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();
    expect(find.text('Rummy · Overview'), findsOneWidget);
    // No Matches or Bracket tabs exist on Card Games workspace.
    expect(find.text('Bracket'), findsNothing);
    expect(find.text('Matches'), findsNothing);
    expect(find.text('Points Table'), findsOneWidget);

    // Log Round 1 Scores directly from Points Table tab.
    await tester.tap(find.text('Points Table'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log Round Scores'));
    await tester.pumpAndSettle();
    expect(find.text('Log Round 1 Scores'), findsOneWidget);

    final scoreFields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    // Rishav=0 (blank -> 0), Aman=25, Karan=40
    await tester.enterText(scoreFields.at(1), '25');
    await tester.enterText(scoreFields.at(2), '40');
    await tester.ensureVisible(find.text('Save Round 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Round 1'));
    await tester.pumpAndSettle();

    expect(find.text('Round log'), findsOneWidget);
    expect(find.text('Round 1'), findsOneWidget);

    // Finish & Crown Winner -> Rishav (0 lowest score) wins!
    await tester.tap(find.text('Crown Winner'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Crown Winner'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Table Champion'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Homepage renders redesigned recent game, tournament progress card, sport grid, and match history', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Home Showcase League',
    );
    final addIcon = find.byIcon(Symbols.person_add);
    final nameField = find.widgetWithText(TextField, 'New player name');
    for (final name in ['Alice', 'Bob', 'Cara']) {
      await tester.dragUntilVisible(
        nameField,
        find.byType(ListView),
        const Offset(0, -160),
      );
      await tester.pumpAndSettle();
      await tester.enterText(nameField, name);
      await tester.ensureVisible(addIcon);
      await tester.pumpAndSettle();
      await tester.tap(addIcon);
      await tester.pumpAndSettle();
    }

    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.dragUntilVisible(
      createBtn,
      find.byType(ListView),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    // Score 2 of the 3 matches so Home displays featured match + recent match history + 2/3 progress.
    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();

    for (var m = 0; m < 2; m++) {
      final inc = find.byTooltip('Increase goals');
      await Scrollable.ensureVisible(
        tester.element(inc.first),
        alignment: 0.4,
      );
      await tester.pumpAndSettle();
      await tester.tap(inc.first);
      await tester.pumpAndSettle();
      final saveBtn = find.text('Save Result');
      await Scrollable.ensureVisible(
        tester.element(saveBtn),
        alignment: 0.4,
      );
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();
      if (m == 0) {
        final nextBtn = find.text('Next Match');
        await Scrollable.ensureVisible(
          tester.element(nextBtn),
          alignment: 0.4,
        );
        await tester.pumpAndSettle();
        await tester.tap(nextBtn);
        await tester.pumpAndSettle();
      }
    }

    // Navigate back to Home.
    await tester.tap(find.byTooltip('Back to all sports'));
    await tester.pumpAndSettle();

    expect(find.text('FULL TIME'), findsOneWidget);
    expect(find.text('Enter Score'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Tournament'), findsOneWidget);
    expect(find.text('Your tournaments'), findsOneWidget);
    expect(find.byType(TournamentProgressBar), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Recent match history'),
      find.byType(ListView),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    expect(find.text('Recent match history'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Cricket supports Quick Match (simple/advanced, all-overs/ball-by-ball, extras, optional toss) and NRR Tournament', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    // 1. Open Cricket from Home sport discovery grid & launch Quick Match.
    await tester.dragUntilVisible(
      find.text('Cricket'),
      find.byType(ListView),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cricket'));
    await tester.pumpAndSettle();

    expect(find.text('Quick Match'), findsOneWidget);
    await tester.tap(find.text('Quick Match'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Match Title'),
      'Sunday Turf T10',
    );

    // Add 2 Cricket teams without requiring pre-built squads.
    final teamField = find.widgetWithText(TextField, 'Team Name');
    final addTeamBtn = find.text('Add Team');
    for (final team in ['Royal XI', 'Titans XI']) {
      await tester.dragUntilVisible(
        teamField,
        find.byType(ListView),
        const Offset(0, -180),
      );
      await tester.pumpAndSettle();
      await tester.enterText(teamField, team);
      await tester.ensureVisible(addTeamBtn);
      await tester.pumpAndSettle();
      await tester.tap(addTeamBtn);
      await tester.pumpAndSettle();
    }

    final startMatchBtn = find.widgetWithText(
      FilledButton,
      'Start Cricket Match',
    );
    await tester.dragUntilVisible(
      startMatchBtn,
      find.byType(ListView),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    await tester.tap(startMatchBtn);
    await tester.pumpAndSettle();

    // Lands straight on Quick Match Scorecard with optional Toss & Simple/Advanced modes.
    expect(find.text('Scorecard'), findsOneWidget);
    expect(find.text('Simple (Score & Over)'), findsOneWidget);
    expect(find.text('Advanced (Players)'), findsOneWidget);
    expect(find.text('All Overs'), findsOneWidget);
    expect(find.text('Per Over'), findsOneWidget);
    expect(find.text('Ball by Ball'), findsOneWidget);

    // Add 10 runs cleanly via quick chip in 1st innings.
    await tester.ensureVisible(find.text('+10'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+10'));
    await tester.pumpAndSettle();

    // Enable optional Extras ("All Together").
    await tester.dragUntilVisible(
      find.text('All Together'),
      find.byType(ListView),
      const Offset(0, -160),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('All Together'));
    await tester.pumpAndSettle();

    // Switch Batting & Fielding in Simple mode from whole team to Individual players.
    await tester.dragUntilVisible(
      find.text('By player').first,
      find.byType(ListView),
      const Offset(0, -160),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('By player').first);
    await tester.pumpAndSettle();
    expect(find.text('Add batter name'), findsOneWidget);

    // Save result -> shows Cricket margin & score on Home!
    final saveBtn = find.widgetWithText(FilledButton, 'Save Result');
    await tester.dragUntilVisible(
      saveBtn,
      find.byType(ListView),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(find.text('Royal XI won by 10 runs'), findsWidgets);

    await tester.tap(find.byTooltip('Back to all sports'));
    await tester.pumpAndSettle();

    // Returns to Cricket list showing Single Match status under Completed, then back to Home.
    await tester.tap(find.text('Completed (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Sunday Turf T10'), findsWidgets);
    expect(find.text('Single Match'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Sunday Turf T10'), findsWidgets);
    expect(find.text('Royal XI won by 10 runs'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Cricket animated Coin Toss announces winner and sets batting order before match start', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.dragUntilVisible(
      find.text('Cricket'),
      find.byType(ListView),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cricket'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quick Match'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Match Title'),
      'Coin Toss Qualifier',
    );
    final teamField = find.widgetWithText(TextField, 'Team Name');
    final addTeamBtn = find.text('Add Team');
    for (final team in ['Mumbai Blue', 'Chennai Gold']) {
      await tester.dragUntilVisible(
        teamField,
        find.byType(ListView),
        const Offset(0, -180),
      );
      await tester.pumpAndSettle();
      await tester.enterText(teamField, team);
      await tester.ensureVisible(addTeamBtn);
      await tester.pumpAndSettle();
      await tester.tap(addTeamBtn);
      await tester.pumpAndSettle();
    }

    // Enable Coin Toss when match starts (no winner pre-selected in setup!).
    final tossSwitch = find.text('Use Coin Toss when match starts');
    await tester.dragUntilVisible(
      tossSwitch,
      find.byType(ListView),
      const Offset(0, 180),
    );
    await Scrollable.ensureVisible(
      tester.element(tossSwitch),
      alignment: 0.45,
    );
    await tester.pumpAndSettle();
    await tester.tap(tossSwitch);
    await tester.pumpAndSettle();
    expect(find.text('Mumbai Blue won toss'), findsNothing);

    final startBtn = find.widgetWithText(FilledButton, 'Start Cricket Match');
    await tester.dragUntilVisible(
      startBtn,
      find.byType(ListView),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    await tester.tap(startBtn);

    // Let async DB creation, workspace transition, and Riverpod stream settle to auto-launch Toss.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Cricket Coin Toss'), findsOneWidget);
    expect(find.textContaining('Flipping coin between'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.textContaining('won the toss!'), findsOneWidget);
    expect(find.textContaining('choose?'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining('will bat first'),
      ),
      findsOneWidget,
    );

    // Winner can elect to Bowl first cleanly.
    await tester.tap(find.text('Bowl first'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Start Play'));
    await tester.pumpAndSettle();

    expect(find.text('Scorecard'), findsOneWidget);
    expect(find.text('Redo Coin Toss'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Overview page renders Cobalt hero card, underline tabs, and dual comparison stat bars', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'City Derby',
    );
    final addIcon = find.byIcon(Symbols.person_add);
    final nameField = find.widgetWithText(TextField, 'New player name');
    for (final name in ['Karan', 'Vikram']) {
      await tester.enterText(nameField, name);
      await tester.ensureVisible(addIcon);
      await tester.pumpAndSettle();
      await tester.tap(addIcon);
      await tester.pumpAndSettle();
    }
    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.dragUntilVisible(
      createBtn,
      find.byType(ListView),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();

    // Summary displays Next Match spotlight cleanly without duplicating Stats bars.
    expect(find.text('Summary'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
    expect(find.text('Players'), findsOneWidget);
    expect(find.text('Fixtures'), findsOneWidget);
    expect(find.text('Next Match'), findsOneWidget);
    expect(find.text('Open Scorekeeper'), findsOneWidget);
    expect(find.text('Table Points'), findsNothing);

    // Switch to Stats -> shows dual comparison bars & #1 vs #2 Leaders.
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Table Points'), findsOneWidget);
    expect(find.text('Win Rate'), findsOneWidget);
    expect(find.text('#1 vs #2 Leaders'), findsOneWidget);

    await tester.tap(find.text('Players'));
    await tester.pumpAndSettle();
    expect(find.text('Karan'), findsWidgets);
    expect(find.text('Vikram'), findsWidgets);

    await tester.tap(find.text('Fixtures'));
    await tester.pumpAndSettle();
    expect(find.text('All matches'), findsOneWidget);

    // Expand match detail drawer inside Fixtures.
    final detailsBtn = find.byTooltip('Show details').first;
    await tester.ensureVisible(detailsBtn);
    await tester.pumpAndSettle();
    await tester.tap(detailsBtn);
    await tester.pumpAndSettle();
    expect(find.text('Score Match'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Players directory highlights Top Winners and filters Career Stats per game', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Dir Stats Cup',
    );
    final addIcon = find.byIcon(Symbols.person_add);
    final nameField = find.widgetWithText(TextField, 'New player name');
    for (final name in ['Zoya', 'Kabir']) {
      await tester.enterText(nameField, name);
      await tester.ensureVisible(addIcon);
      await tester.pumpAndSettle();
      await tester.tap(addIcon);
      await tester.pumpAndSettle();
    }
    final createBtn = find.widgetWithText(
      FilledButton,
      'Create Tournament & Generate Fixtures',
    );
    await tester.dragUntilVisible(
      createBtn,
      find.byType(ListView),
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();

    // Score Zoya 1 - 0 Kabir.
    final inc = find.byTooltip('Increase goals').first;
    await tester.ensureVisible(inc);
    await tester.pumpAndSettle();
    await tester.tap(inc);
    await tester.pumpAndSettle();
    final saveBtn = find.text('Save Result');
    await tester.ensureVisible(saveBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    // Navigate back to Home -> Players directory.
    await tester.tap(find.byTooltip('Back to all sports'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Players directory'));
    await tester.pumpAndSettle();

    expect(find.byType(FloatingGlassBottomNav), findsOneWidget);
    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('TOP WINNERS'), findsOneWidget);
    expect(find.text('Most Wins'), findsOneWidget);

    // Open in-directory Stats tab & filter by Football (Digital) / Football.
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('OVERALL TOP WINNER'), findsOneWidget);
    expect(find.text('Zoya'), findsWidgets);

    // Switch category chip -> Football (Football Team Squads, currently unused) -> shows clean empty state.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Football'));
    await tester.pumpAndSettle();
    expect(find.text('No Football stats yet'), findsOneWidget);

    // Switch to All Games -> expand Zoya's per-game breakdown row.
    await tester.tap(find.widgetWithText(ChoiceChip, 'All Games'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zoya').last);
    await tester.pumpAndSettle();
    expect(find.text('Football (Digital)'), findsNWidgets(2));
    expect(find.text('1W-0D-0L · 1 cup · 1🏆 · 1G'), findsOneWidget);

    // Swiping horizontally returns to Directory tab smoothly.
    await tester.fling(
      find.byType(PageView),
      const Offset(300, 0),
      800,
    );
    await tester.pumpAndSettle();
    expect(find.text('TOP WINNERS'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Manage all separates Active and Completed competitions with sliding tabs and triggers Football goal burst', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();
    await pumpMobileApp(tester, db);

    Future<void> createTwoPlayerTournament(
      String title,
      List<String> players,
    ) async {
      await tester.tap(find.text('New'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Tournament Name'),
        title,
      );
      final addIcon = find.byIcon(Symbols.person_add);
      final nameField = find.widgetWithText(TextField, 'New player name');
      for (final name in players) {
        await tester.enterText(nameField, name);
        await tester.ensureVisible(addIcon);
        await tester.pumpAndSettle();
        await tester.tap(addIcon);
        await tester.pumpAndSettle();
      }
      final createBtn = find.widgetWithText(
        FilledButton,
        'Create Tournament & Generate Fixtures',
      );
      await tester.dragUntilVisible(
        createBtn,
        find.byType(ListView).first,
        const Offset(0, -240),
      );
      await tester.ensureVisible(createBtn);
      await tester.pumpAndSettle();
      await tester.tap(createBtn);
      await tester.pumpAndSettle();
    }

    // Create & finish one competition so it lands under Completed.
    await createTwoPlayerTournament('Finished Cup', ['Rohan', 'Meera']);
    await tester.tap(find.text('Open Tournament'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Matches'));
    await tester.pumpAndSettle();

    final inc = find.byTooltip('Increase goals').first;
    await tester.ensureVisible(inc);
    await tester.pumpAndSettle();
    await tester.tap(inc);
    await tester.pump(const Duration(milliseconds: 140));
    expect(find.byType(SportActionBurstOverlay), findsWidgets);
    expect(find.text('GOAL!'), findsOneWidget);
    await tester.pumpAndSettle();

    final saveBtn = find.text('Save Result');
    await tester.ensureVisible(saveBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Back to all sports'));
    await tester.pumpAndSettle();

    // Create a second competition left in-progress.
    await createTwoPlayerTournament('Active League', ['Aarav', 'Vivaan']);

    // Open Manage all (scroll below GlassAppBar).
    final manageAll = find.text('Manage all');
    await tester.dragUntilVisible(
      manageAll,
      find.byType(ListView),
      const Offset(0, -180),
    );
    await Scrollable.ensureVisible(
      tester.element(manageAll),
      alignment: 0.45,
    );
    await tester.pumpAndSettle();
    await tester.tap(manageAll);
    await tester.pumpAndSettle();

    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('Active (1)'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);
    expect(find.text('Active League'), findsOneWidget);

    await tester.tap(find.text('Completed (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Finished Cup'), findsOneWidget);

    // Swiping horizontally switches back to the Active tab automatically.
    await tester.fling(
      find.byType(PageView),
      const Offset(300, 0),
      800,
    );
    await tester.pumpAndSettle();
    expect(find.text('Active League'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('SportActionBurstOverlay animates all sport scoring kinds and settles cleanly', (
    tester,
  ) async {
    var eventSeq = 0;
    SportActionEvent? currentEvent;

    await tester.pumpWidget(
      MaterialApp(
        theme: VarsityCobaltTheme.dark(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return Stack(
                children: [
                  Center(
                    child: FilledButton(
                      onPressed: () {
                        setState(() {
                          const cases = [
                            (SportActionKind.footballGoal, 'GOAL!'),
                            (SportActionKind.cricketSix, 'SIX!'),
                            (SportActionKind.cricketFour, 'FOUR!'),
                            (SportActionKind.cricketWicket, 'WICKET!'),
                            (SportActionKind.cricketRun, '+2 RUNS'),
                            (SportActionKind.cardDeal, 'ROUND LOGGED'),
                            (SportActionKind.combatStrike, 'STRIKE!'),
                            (SportActionKind.customPoint, 'POINT!'),
                          ];
                          final item = cases[eventSeq % cases.length];
                          eventSeq++;
                          currentEvent = SportActionEvent(
                            id: eventSeq,
                            kind: item.$1,
                            label: item.$2,
                            subtitle: 'Tester',
                          );
                        });
                      },
                      child: const Text('Fire Burst'),
                    ),
                  ),
                  Positioned.fill(
                    child: SportActionBurstOverlay(event: currentEvent),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    const expectedLabels = [
      'GOAL!',
      'SIX!',
      'FOUR!',
      'WICKET!',
      '+2 RUNS',
      'ROUND LOGGED',
      'STRIKE!',
      'POINT!',
    ];

    for (final label in expectedLabels) {
      await tester.tap(find.text('Fire Burst'));
      await tester.pump(const Duration(milliseconds: 140));
      expect(find.text(label), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text(label), findsNothing);
    }
  });
}
