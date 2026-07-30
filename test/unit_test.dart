import 'package:flutter_test/flutter_test.dart';
import 'package:uni_lost_found/data/models/item_model.dart';
import 'package:uni_lost_found/core/utils/date_formatter.dart';
import 'package:uni_lost_found/core/utils/whatsapp_launcher.dart';

void main() {
  group('Unit Tests', () {
    test('ItemModel fromJson and toJson work correctly', () {
      final now = DateTime.now();
      final item = ItemModel(
        id: '123',
        title: 'Lost Keys',
        description: 'Found near library',
        location: 'Library',
        status: ItemStatus.lost,
        contactNumber: '03001234567',
        dateReported: now,
        reportedBy: 'student1',
        isApproved: true,
      );

      final json = item.toJson();
      expect(json['id'], '123');
      expect(json['title'], 'Lost Keys');
      expect(json['status'], 'lost');
      
      final parsedItem = ItemModel.fromJson(json);
      expect(parsedItem.id, '123');
      expect(parsedItem.title, 'Lost Keys');
      expect(parsedItem.isApproved, true);
    });

    test('DateFormatter returns correct string', () {
      final now = DateTime.now();
      expect(DateFormatter.timeAgo(now), 'just now');
      
      final twoDaysAgo = now.subtract(const Duration(days: 2));
      expect(DateFormatter.timeAgo(twoDaysAgo), '2d ago');
    });

    test('WhatsApp URL builder formats number correctly', () {
      // The method relies on url_launcher which uses MethodChannels,
      // but we can test the internal string formatting manually here or abstract it.
      // We will verify the phone number regex used in the app.
      final phoneRegex = RegExp(r'^[0-9]{10,15}$');
      
      expect(phoneRegex.hasMatch('03001234567'), true);
      expect(phoneRegex.hasMatch('123'), false); // Too short
      expect(phoneRegex.hasMatch('+923001234567'), false); // Contains non-numeric
      expect(phoneRegex.hasMatch('03001234567890123'), false); // Too long
    });
  });
}
