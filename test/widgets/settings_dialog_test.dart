import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gate_monitor/services/mock_settings_service.dart';
import 'package:gate_monitor/state/providers.dart';
import 'package:gate_monitor/widgets/settings_dialog.dart';

void main() {
  testWidgets('SettingsDialog renders all fields', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SettingsDialog(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Gate URL'), findsOneWidget);
    expect(find.text('Admin Code'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('SettingsDialog disables Save and Reset until admin code is 212', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SettingsDialog(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Initially, buttons should be disabled
    final saveButtonFinder = find.widgetWithText(ElevatedButton, 'Save');
    final resetButtonFinder = find.widgetWithText(TextButton, 'Reset');

    expect(saveButtonFinder, findsOneWidget);
    expect(resetButtonFinder, findsOneWidget);

    final saveButton = tester.widget<ElevatedButton>(saveButtonFinder);
    final resetButton = tester.widget<TextButton>(resetButtonFinder);
    expect(saveButton.onPressed, isNull);
    expect(resetButton.onPressed, isNull);

    // Enter wrong admin code
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.pump();

    // Buttons should still be disabled
    final saveButton2 = tester.widget<ElevatedButton>(saveButtonFinder);
    final resetButton2 = tester.widget<TextButton>(resetButtonFinder);
    expect(saveButton2.onPressed, isNull);
    expect(resetButton2.onPressed, isNull);

    // Enter correct admin code
    await tester.enterText(find.byType(TextFormField).at(1), '212');
    await tester.pump();

    // Buttons should now be enabled
    final saveButton3 = tester.widget<ElevatedButton>(saveButtonFinder);
    final resetButton3 = tester.widget<TextButton>(resetButtonFinder);
    expect(saveButton3.onPressed, isNotNull);
    expect(resetButton3.onPressed, isNotNull);
  });

  testWidgets('SettingsDialog saves URL when admin code is correct', (WidgetTester tester) async {
    final container = ProviderContainer();
    final settingsService = container.read(settingsServiceProvider) as MockSettingsService;

    await tester.pumpWidget(
      ProviderScope(
        parent: container,
        child: const MaterialApp(
          home: Scaffold(
            body: SettingsDialog(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Enter admin code
    await tester.enterText(find.byType(TextFormField).at(1), '212');
    await tester.pump();

    // Enter new URL
    await tester.enterText(find.byType(TextFormField).at(0), 'http://example.com/gate');
    await tester.pump();

    // Tap Save
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Verify URL was saved
    final savedUrl = await settingsService.loadGateUrl();
    expect(savedUrl, 'http://example.com/gate');

    container.dispose();
  });

  testWidgets('SettingsDialog resets to default URL when admin code is correct', (WidgetTester tester) async {
    final container = ProviderContainer();
    final settingsService = container.read(settingsServiceProvider) as MockSettingsService;

    // Set a custom URL first
    await settingsService.saveGateUrl('http://custom.com/gate');

    await tester.pumpWidget(
      ProviderScope(
        parent: container,
        child: const MaterialApp(
          home: Scaffold(
            body: SettingsDialog(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify custom URL is loaded
    final urlField = tester.widget<TextFormField>(find.byType(TextFormField).at(0));
    expect(urlField.controller!.text, 'http://custom.com/gate');

    // Enter admin code
    await tester.enterText(find.byType(TextFormField).at(1), '212');
    await tester.pump();

    // Tap Reset
    await tester.tap(find.text('Reset'));
    await tester.pump();

    // Verify URL was reset to default
    final urlField2 = tester.widget<TextFormField>(find.byType(TextFormField).at(0));
    expect(urlField2.controller!.text, 'http://192.168.0.40/relay/0?turn=on&timer=5');

    container.dispose();
  });

  testWidgets('SettingsDialog validates Gate URL is required', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SettingsDialog(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Clear URL field
    await tester.enterText(find.byType(TextFormField).at(0), '');
    await tester.pump();

    // Enter admin code
    await tester.enterText(find.byType(TextFormField).at(1), '212');
    await tester.pump();

    // Try to save
    await tester.tap(find.text('Save'));
    await tester.pump();

    // Should show validation error
    expect(find.text('Gate URL is required'), findsOneWidget);
  });

  testWidgets('SettingsDialog closes on Cancel', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SettingsDialog(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Tap Cancel
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Dialog should be closed
    expect(find.byType(AlertDialog), findsNothing);
  });
}

