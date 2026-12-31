import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketdocs/core/constants/app_constants.dart';
import 'package:pocketdocs/core/providers/app_providers.dart';
import 'package:pocketdocs/core/security/secure_key_store.dart';
import 'package:pocketdocs/data/database/app_database.dart';
import 'package:pocketdocs/data/models/demo_id_card_model.dart';
import 'package:pocketdocs/features/demo_document/demo_id_card_widget.dart';
import 'package:pocketdocs/features/home/home_screen.dart';
import 'package:pocketdocs/features/onboarding/onboarding_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  testWidgets('OnboardingScreen displays 3 slides with Next and Skip', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: OnboardingScreen()),
    );

    expect(find.text('Your documents in one place.'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Access your personal files anytime.'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(
      find.text('Keep your documents organized and protected.'),
      findsOneWidget,
    );
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('DemoIdCardWidget always shows DEMO banner and watermark', (
    tester,
  ) async {
    final card = DemoIdCardModel(
      demoNumber: 'DEMO-0000-9999',
      fullName: 'Test User',
      dateOfBirth: '01 Jan 2000',
      gender: 'Other',
      createdAt: DateTime(2026, 1, 1),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DemoIdCardWidget(card: card),
        ),
      ),
    );

    expect(find.text(AppConstants.demoIdBanner), findsOneWidget);
    expect(find.text('DEMO'), findsOneWidget);
    expect(find.text('DEMO-0000-9999'), findsOneWidget);
  });

  testWidgets('HomeScreen renders categories and quick access cards', (
    tester,
  ) async {
    final db = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: inMemoryDatabasePath,
    );
    await tester.runAsync(() => db.database);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          secureKeyStoreProvider.overrideWithValue(InMemorySecureKeyStore()),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('Quick Access'), findsOneWidget);
    expect(find.text('My Documents'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Identity Documents'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Identity Documents'), findsOneWidget);

    await tester.runAsync(() => db.close());
  });
}
