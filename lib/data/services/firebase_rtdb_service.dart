import 'package:firebase_database/firebase_database.dart';
import '../models/item_model.dart';

class FirebaseRtdbService {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
  
  Stream<List<ItemModel>> getApprovedItemsStream() {
    return _dbRef
        .child('items')
        .orderByChild('isApproved')
        .equalTo(true)
        .onValue
        .map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      
      final items = data.entries.map((e) {
        final Map<String, dynamic> itemMap = Map<String, dynamic>.from(e.value as Map);
        itemMap['id'] = e.key; // Ensure ID is accurately set from DB key
        return ItemModel.fromJson(itemMap);
      }).toList();
      
      // Sort by date reported descending (newest first)
      items.sort((a, b) => b.dateReported.compareTo(a.dateReported));
      return items;
    });
  }

  Stream<List<ItemModel>> getPendingItemsStream() {
    return _dbRef
        .child('items')
        .orderByChild('isApproved')
        .equalTo(false)
        .onValue
        .map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      
      final items = data.entries.map((e) {
        final Map<String, dynamic> itemMap = Map<String, dynamic>.from(e.value as Map);
        itemMap['id'] = e.key;
        return ItemModel.fromJson(itemMap);
      }).toList();
      
      items.sort((a, b) => b.dateReported.compareTo(a.dateReported));
      return items;
    });
  }

  Stream<List<ItemModel>> getAllItemsStream() {
    return _dbRef.child('items').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];
      
      final items = data.entries.map((e) {
        final Map<String, dynamic> itemMap = Map<String, dynamic>.from(e.value as Map);
        itemMap['id'] = e.key;
        return ItemModel.fromJson(itemMap);
      }).toList();
      
      items.sort((a, b) => b.dateReported.compareTo(a.dateReported));
      return items;
    });
  }

  Future<String> addItem(ItemModel item) async {
    try {
      final newItemRef = _dbRef.child('items').push();
      final id = newItemRef.key!;
      final newItem = item.copyWith(id: id);
      await newItemRef.set(newItem.toJson());
      return id;
    } catch (e) {
      throw Exception('Failed to add item: $e');
    }
  }

  Future<void> updateItem(String id, Map<String, dynamic> updates) async {
    try {
      await _dbRef.child('items').child(id).update(updates);
    } catch (e) {
      throw Exception('Failed to update item: $e');
    }
  }

  Future<void> deleteItem(String id) async {
    try {
      await _dbRef.child('items').child(id).remove();
    } catch (e) {
      throw Exception('Failed to delete item: $e');
    }
  }

  Future<Map<String, int>> getCounts() async {
    try {
      final snapshot = await _dbRef.child('items').get();
      int lost = 0;
      int found = 0;
      
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        for (var value in data.values) {
          final item = Map<String, dynamic>.from(value as Map);
          // Only counting approved items for the dashboard metrics
          if (item['isApproved'] == true) {
            if (item['status'] == ItemStatus.lost.name) {
              lost++;
            } else if (item['status'] == ItemStatus.found.name) {
              found++;
            }
          }
        }
      }
      return {'lost': lost, 'found': found};
    } catch (e) {
      throw Exception('Failed to get counts: $e');
    }
  }
}
