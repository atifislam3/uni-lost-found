import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/item_model.dart';
import '../providers/item_provider.dart';

class ItemViewModel extends AsyncNotifier<List<ItemModel>> {
  @override
  Future<List<ItemModel>> build() async {
    final rtdb = ref.read(rtdbServiceProvider);
    final hive = ref.read(hiveServiceProvider);

    // Initial load from Hive (cache) while setting up stream
    final cached = await hive.getCachedItems();

    // Listen to stream
    rtdb.getApprovedItemsStream().listen(
      (items) {
        state = AsyncValue.data(items);
        hive.cacheItems(items);
      },
      onError: (error, stackTrace) {
        if (cached.isNotEmpty) {
           state = AsyncValue.data(cached);
        } else {
           state = AsyncValue.error(error, stackTrace);
        }
      },
    );

    return cached; 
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
      final rtdbService = ref.read(rtdbServiceProvider);
      final storageService = ref.read(storageServiceProvider);

      final tempItem = ItemModel(
        id: '', 
        title: title,
        description: description,
        location: location,
        status: status,
        contactNumber: contactNumber,
        dateReported: DateTime.now(),
        reportedBy: reportedBy,
        isApproved: false,
      );
      
      final generatedId = await rtdbService.addItem(tempItem);

      if (image != null) {
        final imageUrl = await storageService.uploadImage(image, generatedId);
        await rtdbService.updateItem(generatedId, {'imageUrl': imageUrl});
      }
    } catch (e) {
      throw Exception('Failed to report item: $e');
    }
  }
}
