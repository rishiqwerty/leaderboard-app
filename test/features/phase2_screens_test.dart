import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:points_table/app/app.dart';
import 'package:points_table/app/providers.dart';
import 'package:points_table/data/local/app_database.dart';
import 'package:points_table/domain/models/app_settings.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, AppDatabase db) async {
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

  testWidgets('Players directory creates and persists a player', (tester) async {
    final db = AppDatabase.inMemory();
    await pumpApp(tester, db);

    await tester.tap(find.byTooltip('Players directory'));
    await tester.pumpAndSettle();

    expect(find.text('Players directory'), findsOneWidget);
    await tester.tap(find.byTooltip('Add player'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Player / Team Name'),
      'Ali Hassan',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save Player'));
    await tester.pumpAndSettle();

    expect(find.text('Ali Hassan'), findsOneWidget);
    expect(find.text('AH'), findsOneWidget);

    await disposeApp(tester, db);
  });

  testWidgets('Settings screen toggles theme mode in local database', (tester) async {
    final db = AppDatabase.inMemory();
    await pumpApp(tester, db);

    await tester.tap(find.byTooltip('Settings & backup'));
    await tester.pumpAndSettle();

    expect(find.text('Settings & backup'), findsOneWidget);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pitch Emerald'));
    await tester.pumpAndSettle();

    final rows = await db.select(db.appSettingsTable).get();
    expect(
      rows.any((r) => r.key == 'theme_mode' && r.value == AppThemeMode.dark.value),
      isTrue,
    );
    expect(
      rows.any((r) =>
          r.key == 'accent_preset' &&
          r.value == AppAccentPreset.pitchEmerald.value),
      isTrue,
    );

    await disposeApp(tester, db);
  });

  testWidgets('Create competition screen creates tournament with inline players and fixtures', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = AppDatabase.inMemory();
    await pumpApp(tester, db);

    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();

    expect(find.text('Create tournament'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Tournament Name'),
      'Friday FC 27 Cup',
    );

    final addIcon = find.byIcon(Symbols.person_add);
    await tester.enterText(
      find.widgetWithText(TextField, 'New player name'),
      'Rishav',
    );
    await tester.ensureVisible(addIcon);
    await tester.pumpAndSettle();
    await tester.tap(addIcon);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'New player name'),
      'Sam',
    );
    await tester.ensureVisible(addIcon);
    await tester.pumpAndSettle();
    await tester.tap(addIcon);
    await tester.pumpAndSettle();

    expect(find.text('Add players (2 selected)'), findsOneWidget);
    expect(find.text('Shuffle'), findsOneWidget);
    await tester.tap(find.text('Shuffle'));
    await tester.pumpAndSettle();
    // Dismiss the "Players shuffled" snackbar so it does not cover the bottom submit button.
    ScaffoldMessenger.of(
      tester.element(find.text('Add players (2 selected)')),
    ).hideCurrentSnackBar();
    await tester.pumpAndSettle();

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

    expect(find.text('Friday FC 27 Cup'), findsWidgets);
    expect(find.text('0/1'), findsOneWidget);

    final matches = await db.select(db.matches).get();
    expect(matches.length, 1);

    await disposeApp(tester, db);
  });
}
