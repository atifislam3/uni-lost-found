import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/firebase_rtdb_service.dart';
import '../../data/services/firebase_storage_service.dart';
import '../../data/services/firebase_auth_service.dart';
import '../../data/services/hive_service.dart';
import '../viewmodels/item_viewmodel.dart';
import '../../data/models/item_model.dart';

// Services Providers
final rtdbServiceProvider = Provider<FirebaseRtdbService>((ref) => FirebaseRtdbService());
final storageServiceProvider = Provider<FirebaseStorageService>((ref) => FirebaseStorageService());
final authServiceProvider = Provider<FirebaseAuthService>((ref) => FirebaseAuthService());
final hiveServiceProvider = Provider<HiveService>((ref) => HiveService());

// ViewModels Providers
final itemViewModelProvider = StateNotifierProvider<ItemViewModel, AsyncValue<List<ItemModel>>>((ref) {
  final rtdb = ref.watch(rtdbServiceProvider);
  final storage = ref.watch(storageServiceProvider);
  final hive = ref.watch(hiveServiceProvider);
  
  return ItemViewModel(rtdb, storage, hive);
});

// UI State Providers for HomeScreen
final searchProvider = StateProvider<String>((ref) => '');
final filterProvider = StateProvider<String>((ref) => 'All');

final filteredItemsProvider = Provider<AsyncValue<List<ItemModel>>>((ref) {
  final itemsState = ref.watch(itemViewModelProvider);
  final searchQuery = ref.watch(searchProvider).toLowerCase();
  final filter = ref.watch(filterProvider);

  return itemsState.whenData((items) {
    return items.where((item) {
      // 1. Apply status filter
      if (filter != 'All' && item.status.name.toLowerCase() != filter.toLowerCase()) {
        return false;
      }
      // 2. Apply search query
      if (searchQuery.isNotEmpty) {
        final matchesTitle = item.title.toLowerCase().contains(searchQuery);
        final matchesLocation = item.location.toLowerCase().contains(searchQuery);
        if (!matchesTitle && !matchesLocation) return false;
      }
      return true;
    }).toList();
  });
});

final isAdminProvider = FutureProvider<bool>((ref) async {
  final authService = ref.watch(authServiceProvider);
  return authService.isAdmin();
});
final pendingItemsStreamProvider = StreamProvider<List<ItemModel>>((ref) {
  final rtdb = ref.watch(rtdbServiceProvider);
  return rtdb.getPendingItemsStream();
});

final allItemsStreamProvider = StreamProvider<List<ItemModel>>((ref) {
  final rtdb = ref.watch(rtdbServiceProvider);
  return rtdb.getAllItemsStream();
});
