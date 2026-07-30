import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/item_model.dart';
import '../../data/services/firebase_rtdb_service.dart';
import '../../data/services/firebase_storage_service.dart';
import '../../data/services/hive_service.dart';

class ItemViewModel extends StateNotifier<AsyncValue<List<ItemModel>>> {
  final FirebaseRtdbService _rtdbService;
  final FirebaseStorageService _storageService;
  final HiveService _hiveService;

  ItemViewModel(this._rtdbService, this._storageService, this._hiveService)
      : super(const AsyncValue.loading()) {
    _init();
  }

  void _init() {
    // Listen to approved items stream from Firebase
    _rtdbService.getApprovedItemsStream().listen(
      (items) {
        state = AsyncValue.data(items);
        // Cache the latest items for offline viewing
        _hiveService.cacheItems(items); 
      },
      onError: (error, stackTrace) {
        // If Firebase fails (e.g., no internet), fallback to Hive cache
        _loadCachedItems(error, stackTrace);
      },
    );
  }

  Future<void> _loadCachedItems(Object error, StackTrace stackTrace) async {
    try {
      final cached = await _hiveService.getCachedItems();
      if (cached.isNotEmpty) {
        state = AsyncValue.data(cached);
      } else {
        state = AsyncValue.error(error, stackTrace);
      }
    } catch (_) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  // Method to report a new Lost or Found item
  Future<void> reportItem({
    required String title,
    required String description,
    required String location,
    required ItemStatus status,
    required String contactNumber,
    required String reportedBy,
    File? image,
  }) async {
    try {
      // 1. Create a placeholder item (it returns the Firebase Generated Key)
      final tempItem = ItemModel(
        id: '', // Will be replaced by Firebase key
        title: title,
        description: description,
        location: location,
        status: status,
        contactNumber: contactNumber,
        dateReported: DateTime.now(),
        reportedBy: reportedBy,
        isApproved: false, // Default to false so admins can review
      );
      
      final generatedId = await _rtdbService.addItem(tempItem);

      // 2. If there's an image, upload it using the generated ID
      if (image != null) {
        final imageUrl = await _storageService.uploadImage(image, generatedId);
        // Update the item with the image URL
        await _rtdbService.updateItem(generatedId, {'imageUrl': imageUrl});
      }
    } catch (e) {
      throw Exception('Failed to report item: $e');
    }
  }
}
