import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:points_table/app/app.dart';
import 'package:points_table/app/providers.dart';
import 'package:points_table/data/local/app_database.dart';

void main() {
  testWidgets('PointsTableApp boots to Home hub with Football active', (
    tester,
  ) async {
    final db = AppDatabase.inMemory();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: const PointsTableApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Points Table'), findsOneWidget);
    expect(find.text('Choose a sport'), findsOneWidget);
    expect(find.text('Football'), findsOneWidget);
    expect(find.text('Football (Digital)'), findsOneWidget);
    expect(find.text('Fighting 1v1'), findsOneWidget);
    expect(find.text('Cricket'), findsOneWidget);
    expect(find.text('Basketball'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
    await db.close();
  });
}
