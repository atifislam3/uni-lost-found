import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/item_model.dart';

class HiveService {
  static const String _boxName = 'itemsBox';
  static const String _itemsKey = 'cachedItems';

  Future<void> initHive() async {
    try {
      // Hive.initFlutter() is already called in main.dart
      await Hive.openBox(_boxName);
    } catch (e) {
      throw Exception('Failed to initialize Hive: $e');
    }
  }

  Future<void> cacheItems(List<ItemModel> items) async {
    try {
      final box = Hive.box(_boxName);
      final List<Map<String, dynamic>> itemsList = 
          items.map((e) => e.toJson()).toList();
          
      // Encode to JSON string to store without requiring custom TypeAdapters
      final jsonString = jsonEncode(itemsList);
      await box.put(_itemsKey, jsonString);
    } catch (e) {
      throw Exception('Failed to cache items: $e');
    }
  }

  Future<List<ItemModel>> getCachedItems() async {
    try {
      final box = Hive.box(_boxName);
      final cachedData = box.get(_itemsKey);
      
      if (cachedData != null && cachedData is String) {
        final List<dynamic> decodedList = jsonDecode(cachedData);
        return decodedList
            .map((e) => ItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception('Failed to get cached items: $e');
    }
  }

  Future<void> clearCache() async {
    try {
      final box = Hive.box(_boxName);
      await box.delete(_itemsKey);
    } catch (e) {
      throw Exception('Failed to clear cache: $e');
    }
  }
}
