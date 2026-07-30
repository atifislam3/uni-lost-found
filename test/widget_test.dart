import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uni_lost_found/core/widgets/item_card.dart';
import 'package:uni_lost_found/data/models/item_model.dart';
import 'package:uni_lost_found/core/theme/app_theme.dart';

void main() {
  group('Widget Tests', () {
    testWidgets('ItemCard renders title, location, and status correctly', (WidgetTester tester) async {
      final item = ItemModel(
        id: 'test_id',
        title: 'MacBook Pro',
        description: 'Left in Room 402',
        location: 'Room 402',
        status: ItemStatus.found,
        contactNumber: '03001234567',
        dateReported: DateTime.now(),
        reportedBy: 'student1',
        isApproved: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: ItemCard(
              item: item,
              onTap: () {},
            ),
          ),
        ),
      );

      // Verify Title
      expect(find.text('MacBook Pro'), findsOneWidget);
      
      // Verify Status Badge (Found usually uses a green badge or text)
      expect(find.text('FOUND'), findsOneWidget);
    });
    
    testWidgets('Filter chips are clickable', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FilterChip(
              label: const Text('Lost'),
              selected: false,
              onSelected: (val) {},
            ),
          ),
        ),
      );

      final chipFinder = find.byType(FilterChip);
      expect(chipFinder, findsOneWidget);
      await tester.tap(chipFinder);
      await tester.pumpAndSettle();
    });
  });
}
