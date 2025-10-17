import 'package:flutter_test/flutter_test.dart';
import 'package:phamdongminhhoang_flutterdoanltdd/main.dart';
import 'package:phamdongminhhoang_flutterdoanltdd/providers/settings_provider.dart';

void main() {
  testWidgets('Game Platform app smoke test', (WidgetTester tester) async {
    // Initialize SettingsProvider for testing
    final settingsProvider = SettingsProvider();
    await settingsProvider.initialize();
    
    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(settingsProvider: settingsProvider));

    // Verify that our app loads
    expect(find.byType(MyApp), findsOneWidget);

    // Wait for initial load
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });

  testWidgets('App navigation test', (WidgetTester tester) async {
    // Initialize SettingsProvider for testing
    final settingsProvider = SettingsProvider();
    await settingsProvider.initialize();
    
    // Build our app
    await tester.pumpWidget(MyApp(settingsProvider: settingsProvider));
    await tester.pumpAndSettle();

    // App should load without errors
    expect(find.byType(MyApp), findsOneWidget);
  });
}
