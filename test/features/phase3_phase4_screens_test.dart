import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:points_table/app/app.dart';
import 'package:points_table/app/providers.dart';
import 'package:points_table/data/local/app_database.dart';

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
    await tester.ensureVisible(promptBtn);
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
    for (var i = 1; i <= 9; i++) {
      await tester.enterText(
        find.widgetWithText(TextField, 'New player name'),
        'Player $i',
      );
      await tester.ensureVisible(addIcon);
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
    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    await tester.ensureVisible(createBtn);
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
      find.widgetWithText(TextField, 'FC 27 Club / Team label (optional)'),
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
      find.widgetWithText(TextField, 'FC 27 Club / Team label (optional)'),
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
}
