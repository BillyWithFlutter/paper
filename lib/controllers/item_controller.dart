// lib/controllers/item_controller.dart
// The GetX Controller that handles state logic and interacts with the repository.

import 'package:get/get.dart';
import 'dart:developer' as developer;

import '../data/item_repository.dart'; // For developer.log

class ItemController extends GetxController {
  final ItemRepository itemRepository;

  // Observable state variables
  final RxList<String> items = <String>[].obs;
  final RxBool isLoading = false.obs;
  final RxString statusMessage = 'Ready to test.'.obs;

  ItemController({required this.itemRepository});

  // Generic measurement function for GetX operations
  Future<T> _performOperationAndMeasureTimeGetX<T>(Future<T> Function() operation, String description) async {
    final stopwatch = Stopwatch()..start();
    developer.log('[GETX] Starting $description...');
    print('[GETX] Starting $description...');

    try {
      final result = await operation();
      stopwatch.stop();

      final elapsedMilliseconds = stopwatch.elapsedMilliseconds;
      developer.log('[GETX] $description took: $elapsedMilliseconds ms');
      print('[GETX] $description took: $elapsedMilliseconds ms');

      // Update items from repository after operation if needed
      if (description.startsWith('Initial Load') || description.contains('Item')) {
        items.assignAll(itemRepository.currentItems);
      }
      return result;
    } catch (e) {
      stopwatch.stop();
      final elapsedMilliseconds = stopwatch.elapsedMilliseconds;
      developer.log('[GETX] $description FAILED after: $elapsedMilliseconds ms with error: $e', level: 1000);
      print('[GETX] $description FAILED after: $elapsedMilliseconds ms with error: $e');
      statusMessage.value = 'Operation failed: $e';
      rethrow;
    }
  }

  Future<void> loadItems(int count) async {
    isLoading.value = true;
    statusMessage.value = 'Loading $count entries...';
    try {
      await _performOperationAndMeasureTimeGetX(
        () => itemRepository.fetchItems(count),
        'Initial Load ($count entries)',
      );
      statusMessage.value = 'Loaded $count entries.';
    } catch (e) {
      statusMessage.value = 'Load failed: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addItem(String item) async {
    isLoading.value = true;
    statusMessage.value = 'Adding item...';
    try {
      await _performOperationAndMeasureTimeGetX(() => itemRepository.addItem(item), 'Add Data Item');
      statusMessage.value = 'Item added: $item';
    } catch (e) {
      statusMessage.value = 'Add item failed: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateItem(int index, String newValue) async {
    isLoading.value = true;
    statusMessage.value = 'Updating item...';
    try {
      await _performOperationAndMeasureTimeGetX(
        () => itemRepository.updateItem(index, newValue),
        'Item Update (simulated real-time)',
      );
      statusMessage.value = 'Item at index $index updated to "$newValue"';
    } catch (e) {
      statusMessage.value = 'Update item failed: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteItem(int index) async {
    isLoading.value = true;
    statusMessage.value = 'Deleting item...';
    try {
      await _performOperationAndMeasureTimeGetX(() => itemRepository.deleteItem(index), 'Delete Data Item');
      statusMessage.value = 'Item at index $index deleted.';
    } catch (e) {
      statusMessage.value = 'Delete item failed: $e';
    } finally {
      isLoading.value = false;
    }
  }
}
