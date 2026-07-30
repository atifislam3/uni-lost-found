import 'package:hive_flutter/hive_flutter.dart';
import '../models/item_model.dart';

class HiveService {
  static const String itemsBoxName = 'itemsBox';

  static Future<void> init() async {
    // Note: To store objects, we need to generate and register a HiveAdapter.
    // For now, we'll store JSON maps until the adapter is generated.
    await Hive.openBox<Map>(itemsBoxName);
  }

  static Box<Map> get _itemsBox => Hive.box<Map>(itemsBoxName);

  static Future<void> cacheItems(List<ItemModel> items) async {
    final Map<dynamic, Map> itemsMap = {
      for (var item in items) item.id: item.toJson()
    };
    await _itemsBox.putAll(itemsMap);
  }

  static List<ItemModel> getCachedItems() {
    if (!_itemsBox.isOpen) return [];
    
    final items = <ItemModel>[];
    for (var key in _itemsBox.keys) {
      final json = _itemsBox.get(key);
      if (json != null) {
        final Map<String, dynamic> map = Map<String, dynamic>.from(json as Map);
        map['id'] = key.toString();
        items.add(ItemModel.fromJson(map));
      }
    }
    return items;
  }

  static Future<void> clearCache() async {
    await _itemsBox.clear();
  }
}
