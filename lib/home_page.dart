// lib/home_page.dart
// This file contains the UI and logic to trigger and measure performance
// for different state management scenarios (simulated for BLOC/GetX).

import 'package:flutter/material.dart';
import 'dart:developer' as developer; // For developer.log to DevTools timeline
import 'dart:core'; // For Stopwatch, print etc.

// --- Helper Functions for Data Generation ---

// Generates a list of simple string items
List<String> _generateMockData(int count) {
  return List.generate(count, (index) => 'Item ${index + 1}');
}

// --- Helper Function for Performance Measurement ---

/// A generic function to perform an operation and measure its execution time.
/// It takes a future-returning operation and a description for logging.
Future<T> _performOperationAndMeasureTime<T>(
  Future<T> Function() operation,
  String description,
  String stateManagementMethod,
) async {
  final stopwatch = Stopwatch()..start(); // Start timing

  print('[$stateManagementMethod] Starting $description...');
  developer.log('[$stateManagementMethod] Starting $description...');

  try {
    final result = await operation(); // Execute the actual operation
    stopwatch.stop(); // Stop timing

    final elapsedMilliseconds = stopwatch.elapsedMilliseconds;
    developer.log('[$stateManagementMethod] $description took: $elapsedMilliseconds ms');
    print('[$stateManagementMethod] $description took: $elapsedMilliseconds ms'); // For console output

    return result;
  } catch (e) {
    stopwatch.stop(); // Ensure stopwatch stops even on error
    final elapsedMilliseconds = stopwatch.elapsedMilliseconds;
    developer.log(
      '[$stateManagementMethod] $description FAILED after: $elapsedMilliseconds ms with error: $e',
      level: 1000,
    ); // Higher level for errors
    print('[$stateManagementMethod] $description FAILED after: $elapsedMilliseconds ms with error: $e');
    rethrow; // Re-throw the error after logging
  }
}

// --- HomePage Widget ---

class HomePage extends StatefulWidget {
  final String stateManagementMethod; // To indicate which SM is being tested

  const HomePage({super.key, required this.stateManagementMethod});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<String> _data = []; // The data displayed in the list
  bool _isLoading = false; // Indicator for loading operations
  String _loadStatusMessage = 'Ready to test.'; // Status messages for the user
  int _currentDataCount = 0; // Tracks number of items currently in list

  // Controllers for text input for add/update
  final TextEditingController _addItemController = TextEditingController();
  final TextEditingController _updateIndexController = TextEditingController();
  final TextEditingController _updateValueController = TextEditingController();

  @override
  void dispose() {
    _addItemController.dispose();
    _updateIndexController.dispose();
    _updateValueController.dispose();
    super.dispose();
  }

  // --- Core Test Operation Methods ---

  Future<void> _loadData(int count) async {
    setState(() {
      _isLoading = true;
      _data = []; // Clear previous data
      _currentDataCount = 0;
      _loadStatusMessage = 'Loading $count entries...';
    });

    try {
      final loadedData = await _performOperationAndMeasureTime(
        () async {
          List<String> generated = _generateMockData(count);
          // Simulate network/database delay proportional to data size
          await Future.delayed(Duration(milliseconds: count > 100000 ? 5000 : 500));
          return generated;
        },
        'Initial Load ($count entries)',
        widget.stateManagementMethod,
      );

      setState(() {
        _data = loadedData;
        _currentDataCount = loadedData.length;
        _isLoading = false;
        _loadStatusMessage = 'Loaded $count entries.';
      });

    } catch (e) {
      setState(() {
        _isLoading = false;
        _loadStatusMessage = 'Load failed: $e';
        _data = [];
        _currentDataCount = 0;
      });
      print('Error loading data: $e');
    }
  }

  Future<void> _addItem() async {
    final newItemValue = _addItemController.text.trim();
    if (newItemValue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter an item name.')));
      return;
    }

    setState(() {
      _isLoading = true;
      _loadStatusMessage = 'Adding item...';
    });

    try {
      await _performOperationAndMeasureTime(
        () async {
       
          _data.add(newItemValue); // Directly modifying list for simulation
          await Future.delayed(const Duration(milliseconds: 100)); // Simulate minor delay
        },
        'Add Data Item',
        widget.stateManagementMethod,
      );

      setState(() {
        _data = List.from(_data); // Trigger rebuild for ListView.builder (important for direct list manipulation)
        _currentDataCount = _data.length;
        _isLoading = false;
        _loadStatusMessage = 'Item added: $newItemValue';
        _addItemController.clear();
      });

    } catch (e) {
      setState(() {
        _isLoading = false;
        _loadStatusMessage = 'Add item failed: $e';
      });
    }
  }

  Future<void> _updateItem() async {
    final indexText = _updateIndexController.text.trim();
    final newValue = _updateValueController.text.trim();
    if (indexText.isEmpty || newValue.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter both index and new value.')));
      return;
    }

    final int? index = int.tryParse(indexText);
    if (index == null || index < 0 || index >= _data.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid index. Please enter a number between 0 and ${_data.length - 1}.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _loadStatusMessage = 'Updating item at index $index...';
    });

    try {
      await _performOperationAndMeasureTime(
        () async {
          _data[index] = newValue; // Directly modifying list for simulation
          await Future.delayed(const Duration(milliseconds: 100)); // Simulate minor delay
        },
        'Item Update (simulated real-time)',
        widget.stateManagementMethod,
      );

      setState(() {
        _data = List.from(_data); // Trigger rebuild
        _isLoading = false;
        _loadStatusMessage = 'Item at index $index updated to "$newValue"';
        _updateIndexController.clear();
        _updateValueController.clear();
      });

    } catch (e) {
      setState(() {
        _isLoading = false;
        _loadStatusMessage = 'Update item failed: $e';
      });
    }
  }

  Future<void> _deleteItem(int index) async {
    if (index < 0 || index >= _data.length) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Invalid index to delete: $index.')));
      return;
    }

    setState(() {
      _isLoading = true;
      _loadStatusMessage = 'Deleting item at index $index...';
    });

    try {
      await _performOperationAndMeasureTime(
        () async {
          _data.removeAt(index); // Directly modifying list for simulation
          await Future.delayed(const Duration(milliseconds: 100)); // Simulate minor delay
        },
        'Delete Data Item',
        widget.stateManagementMethod,
      );

      setState(() {
        _data = List.from(_data); // Trigger rebuild
        _currentDataCount = _data.length;
        _isLoading = false;
        _loadStatusMessage = 'Item at index $index deleted.';
      });

    } catch (e) {
      setState(() {
        _isLoading = false;
        _loadStatusMessage = 'Delete item failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.stateManagementMethod} Performance Test'), centerTitle: true),
      body: SingleChildScrollView(
        // Allow scrolling for long content
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Status and Data Count ---
            Text(
              'Current Method: ${widget.stateManagementMethod}',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'Status: $_loadStatusMessage',
              textAlign: TextAlign.center,
              style: TextStyle(color: _isLoading ? Colors.orange : Colors.green),
            ),
            const SizedBox(height: 10),
            Text(
              'Data Items: $_currentDataCount',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),

            // --- Load Data Buttons ---
            ElevatedButton(
              onPressed: _isLoading ? null : () => _loadData(50),
              child: const Text('Test: Initial Load (50 entries)'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _isLoading ? null : () => _loadData(4800000), // 4.8 million
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent, // Highlight for large load
              ),
              child: const Text('Test: Initial Load (4.8 Million entries) - CAUTION!'),
            ),
            const SizedBox(height: 30),

            // --- Add Item Section ---
            Text('Add New Item', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            TextField(
              controller: _addItemController,
              decoration: InputDecoration(
                labelText: 'New Item Value',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _isLoading ? null : _addItem, child: const Text('Test: Add Item')),
            const SizedBox(height: 30),

            // --- Update Item Section ---
            Text('Update Item (by Index)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _updateIndexController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Index (0 to ${_currentDataCount > 0 ? _currentDataCount - 1 : 0})',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _updateValueController,
                    decoration: InputDecoration(
                      labelText: 'New Value',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _isLoading ? null : _updateItem,
              child: const Text('Test: Update Item (simulated real-time)'),
            ),
            const SizedBox(height: 30),

            // --- Delete Item Section ---
            Text('Delete Item (by Tapping on List Item)', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            if (_data.isEmpty && !_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.0),
                  child: Text('Load data first to see items for deletion.'),
                ),
              ),
            // --- Display Data List ---
            Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.4,
              ), // Limit list height to 40% of screen
              child:
                  _isLoading && _data.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : _data.isEmpty
                      ? const SizedBox.shrink() // No data to display
                      : ListView.builder(
                        shrinkWrap: true, // Important for ListView inside SingleChildScrollView
                        itemCount: _data.length,
                        itemBuilder: (context, index) {
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            child: ListTile(
                              leading: CircleAvatar(child: Text('$index')),
                              title: Text(_data[index]),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: _isLoading ? null : () => _deleteItem(index),
                              ),
                              onTap: () {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(SnackBar(content: Text('Tapped on Item $index: ${_data[index]}')));
                              },
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
