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
