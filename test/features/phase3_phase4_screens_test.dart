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

    // Create a 2-player league tournament.
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Pitchside Derby',
    );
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
}
