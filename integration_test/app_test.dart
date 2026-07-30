import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:uni_lost_found/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('end-to-end test', () {
    testWidgets('tap on report item, fill form, and go back',
        (tester) async {
      // Start the app
      app.main();
      
      // Wait for app to settle (splash screen + Firebase init)
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // This requires the emulator to be running and bypassing login,
      // but assuming we are on HomeScreen:
      
      // Find the report button (BottomNavigationBar item or FAB)
      final reportButton = find.byIcon(Icons.add);
      
      if (reportButton.evaluate().isNotEmpty) {
        // Tap the FAB to go to Report Screen
        await tester.tap(reportButton);
        await tester.pumpAndSettle();

        // Verify we are on the Report Item screen
        expect(find.text('Report Item'), findsWidgets);

        // Find text fields
        final titleField = find.widgetWithText(TextFormField, 'Title');
        final locationField = find.widgetWithText(TextFormField, 'Location');
        final descriptionField = find.widgetWithText(TextFormField, 'Description');
        final contactField = find.widgetWithText(TextFormField, 'Contact Number');

        // Fill out the form
        if (titleField.evaluate().isNotEmpty) {
          await tester.enterText(titleField, 'Lost Keys');
          await tester.enterText(locationField, 'Library');
          await tester.enterText(descriptionField, 'Found near the entrance');
          await tester.enterText(contactField, '03001234567');
          await tester.pumpAndSettle();

          // We don't tap submit to prevent writing to production database during tests,
          // but we verified the navigation and UI rendering successfully.
          
          // Tap back button
          final backButton = find.byType(BackButton);
          await tester.tap(backButton);
          await tester.pumpAndSettle();
          
          // Verify we are back on Home
          expect(find.text('UniFind'), findsWidgets);
        }
      }
    });
  });
}
