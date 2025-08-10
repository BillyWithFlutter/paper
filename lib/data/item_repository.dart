// lib/data/item_repository.dart
// This file acts as a mock data source (e.g., simulating API calls or database operations).
// It's separated so both Bloc and GetX can use the same data logic.

import 'dart:async';
import 'dart:math';

class ItemRepository {
  // Simulate a backend/database with a list of items
  final List<String> _items = [];
  final Random _random = Random();

  /// Generates a list of simple string items.
  /// Simulates a network/database delay proportional to data size.
  Future<List<String>> fetchItems(int count) async {
    print('[Repository] Fetching $count items...');
    _items.clear(); // Clear previous data in mock repository

    // Simulate delay
    await Future.delayed(Duration(milliseconds: count > 100000 ? 5000 : 500));

    // Generate items
    for (int i = 0; i < count; i++) {
      _items.add('Item ${i + 1} - ${DateTime.now().microsecondsSinceEpoch % 10000}');
    }
    print('[Repository] Fetched $count items.');
    return List.from(_items); // Return a copy
  }

  /// Adds a new item. Simulates a small delay.
  Future<void> addItem(String item) async {
    print('[Repository] Adding item: $item');
    await Future.delayed(const Duration(milliseconds: 100));
    _items.add(item);
    print('[Repository] Item added.');
  }

  /// Updates an item at a given index. Simulates a small delay.
  Future<void> updateItem(int index, String newValue) async {
    print('[Repository] Updating item at index $index to $newValue');
    await Future.delayed(const Duration(milliseconds: 100));
    if (index >= 0 && index < _items.length) {
      _items[index] = newValue;
      print('[Repository] Item updated.');
    } else {
      throw Exception('Index out of bounds for update: $index');
    }
  }

  /// Deletes an item at a given index. Simulates a small delay.
  Future<void> deleteItem(int index) async {
    print('[Repository] Deleting item at index $index');
    await Future.delayed(const Duration(milliseconds: 100));
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      print('[Repository] Item deleted.');
    } else {
      throw Exception('Index out of bounds for delete: $index');
    }
  }

  // Method to get the current items in the repository without re-fetching
  List<String> get currentItems => List.from(_items);
}
