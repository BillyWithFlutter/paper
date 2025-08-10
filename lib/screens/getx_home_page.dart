
// lib/screens/getx_home_page.dart
// This is the UI specific to the GetX implementation.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/item_controller.dart';
import '../data/item_repository.dart';

// Changed to StatefulWidget to properly manage TextEditingControllers
class GetXHomePage extends StatefulWidget {
  final String stateManagementMethod;
  final ItemRepository itemRepository;

  const GetXHomePage({Key? key, required this.stateManagementMethod, required this.itemRepository}) : super(key: key);

  @override
  State<GetXHomePage> createState() => _GetXHomePageState();
}

class _GetXHomePageState extends State<GetXHomePage> {
  // GetX Controller instance, initialized once in the state
  late final ItemController itemController;

  // Controllers for text input for add/update, managed by the StatefulWidget's lifecycle
  final TextEditingController _addItemController = TextEditingController();
  final TextEditingController _updateIndexController = TextEditingController();
  final TextEditingController _updateValueController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Use Get.put to register the controller instance.
    // This ensures it's created and managed by GetX, and can be retrieved later with Get.find().
    itemController = Get.put(ItemController(itemRepository: widget.itemRepository));
  }

  @override
  void dispose() {
    // Dispose text editing controllers
    _addItemController.dispose();
    _updateIndexController.dispose();
    _updateValueController.dispose();
    // No need to dispose itemController if it's managed by Get.put and used with smart management
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.stateManagementMethod} Performance Test'),
        centerTitle: true,
      ),
      body: Obx(
        // Obx listens to changes in observable variables (RxList, RxBool, RxString)
        () {
          final items = itemController.items;
          final isLoading = itemController.isLoading.value;
          final statusMessage = itemController.statusMessage.value;
          final currentDataCount = items.length;

          return SingleChildScrollView(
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
                  'Status: $statusMessage',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: isLoading ? Colors.orange : (statusMessage.contains('Error') ? Colors.red : Colors.green)),
                ),
                const SizedBox(height: 10),
                Text(
                  'Data Items: $currentDataCount',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),

                // --- Load Data Buttons ---
                ElevatedButton(
                  onPressed: isLoading ? null : () => itemController.loadItems(50),
                  child: const Text('Test: Initial Load (50 entries)'),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: isLoading ? null : () => itemController.loadItems(4800000), // 4.8 million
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
                ElevatedButton(
                  onPressed: isLoading ? null : () => itemController.addItem(_addItemController.text),
                  child: const Text('Test: Add Item'),
                ),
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
                          labelText: 'Index (0 to ${currentDataCount > 0 ? currentDataCount - 1 : 0})',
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
                  onPressed: isLoading ? null : () => itemController.updateItem(
                    int.tryParse(_updateIndexController.text) ?? -1,
                    _updateValueController.text,
                  ),
                  child: const Text('Test: Update Item (simulated real-time)'),
                ),
                const SizedBox(height: 30),

                // --- Delete Item Section ---
                Text('Delete Item (by Tapping on List Item)', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                if (items.isEmpty && !isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.0),
                      child: Text('Load data first to see items for deletion.'),
                    ),
                  ),
                // --- Display Data List ---
                Container(
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4), // Limit list height
                  child: isLoading && items.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : items.isEmpty
                          ? const SizedBox.shrink()
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: items.length,
                              itemBuilder: (context, index) {
                                return Card(
                                  margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  child: ListTile(
                                    leading: CircleAvatar(child: Text('$index')),
                                    title: Text(items[index]),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: isLoading ? null : () => itemController.deleteItem(index),
                                    ),
                                    onTap: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Tapped on Item $index: ${items[index]}')),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}