
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:khair/main.dart';

void main() {
  // Initialize the FFI database factory for testing
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('Initial setup flow and main screen smoke test', (WidgetTester tester) async {
    // 1. Start with a clean slate for SharedPreferences
    SharedPreferences.setMockInitialValues({});
    
    // 2. Build our app. It should start at the SetupScreen.
    await tester.pumpWidget(const MyApp());

    // The app might show a loading indicator initially.
    await tester.pump(); 

    // Verify we are on the SetupScreen.
    expect(find.text('Welcome! Tell us about your inventory.'), findsOneWidget);

    // 3. Simulate user input and complete the setup.
    await tester.enterText(find.byType(TextFormField).at(0), '100');
    await tester.enterText(find.byType(TextFormField).at(1), '10');
    await tester.tap(find.text('Complete Setup'));
    
    // Wait for the app to transition to the MainScreen.
    await tester.pump(const Duration(seconds: 1)); // Pump for a second to allow transition
    await tester.pump(); // Pump again to rebuild

    // 4. Verify we are now on the MainScreen (specifically the Dashboard).
    expect(find.text('Remaining Bags'), findsOneWidget);
  });
}
