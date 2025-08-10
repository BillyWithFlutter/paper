// lib/screens/bloc_home_page.dart
// This is the UI specific to the BLOC implementation.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/item_bloc.dart';
import '../bloc/item_event.dart';
import '../bloc/item_state.dart'; // <--- ADD THIS LINE

class BlocHomePage extends StatefulWidget {
  final String stateManagementMethod;

  const BlocHomePage({super.key, required this.stateManagementMethod});

  @override
  _BlocHomePageState createState() => _BlocHomePageState();
}

class _BlocHomePageState extends State<BlocHomePage> {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.stateManagementMethod} Performance Test'), centerTitle: true),
      body: BlocConsumer<ItemBloc, ItemState>(
        listener: (context, state) {
          // Listen for state changes to show messages or handle errors
          if (state is ItemLoadSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is ItemLoadFailure) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${state.error}')));
          }
        },
        builder: (context, state) {
          List<String> items = [];
          bool isLoading = false;
          String statusMessage = 'Ready to test.';
          int currentDataCount = 0;

          if (state is ItemInitial) {
            statusMessage = 'Initialized.';
          } else if (state is ItemLoadInProgress) {
            isLoading = true;
            statusMessage = state.message;
            if (context.read<ItemBloc>().itemRepository.currentItems.isNotEmpty) {
              items = context.read<ItemBloc>().itemRepository.currentItems; // Accessing repository directly as fallback
            }
          } else if (state is ItemLoadSuccess) {
            items = state.items;
            statusMessage = state.message;
            currentDataCount = items.length;
          } else if (state is ItemLoadFailure) {
            statusMessage = 'Error: ${state.error}';
          }

          // Ensure currentDataCount always reflects the latest item count
          currentDataCount = items.length;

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
                  style: TextStyle(
                    color: isLoading ? Colors.orange : (state is ItemLoadFailure ? Colors.red : Colors.green),
                  ),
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
                  onPressed: isLoading ? null : () => context.read<ItemBloc>().add(const LoadItemsEvent(50)),
                  child: const Text('Test: Initial Load (50 entries)'),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed:
                      isLoading
                          ? null
                          : () => context.read<ItemBloc>().add(const LoadItemsEvent(4800000)), // 4.8 million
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
                ElevatedButton(onPressed: isLoading ? null : _addItem, child: const Text('Test: Add Item')),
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
                  onPressed: isLoading ? null : _updateItem,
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
                  child:
                      isLoading &&
                              items
                                  .isEmpty // Show loading indicator only if data is empty and loading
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
                                    onPressed:
                                        isLoading ? null : () => context.read<ItemBloc>().add(DeleteItemEvent(index)),
                                  ),
                                  onTap: () {
                                    ScaffoldMessenger.of(
                                      context,
                                    ).showSnackBar(SnackBar(content: Text('Tapped on Item $index: ${items[index]}')));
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

  void _addItem() {
    final newItemValue = _addItemController.text.trim();
    if (newItemValue.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter an item name.')));
      return;
    }
    context.read<ItemBloc>().add(AddItemEvent(newItemValue));
    _addItemController.clear();
  }

  void _updateItem() {
    final indexText = _updateIndexController.text.trim();
    final newValue = _updateValueController.text.trim();
    final int? index = int.tryParse(indexText);

    if (indexText.isEmpty || newValue.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter both index and new value.')));
      return;
    }

    if (index == null ||
        index < 0 ||
        index >=
            (context.read<ItemBloc>().state is ItemLoadSuccess
                ? (context.read<ItemBloc>().state as ItemLoadSuccess).items.length
                : 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Invalid index. Please enter a number between 0 and ${(context.read<ItemBloc>().state is ItemLoadSuccess ? (context.read<ItemBloc>().state as ItemLoadSuccess).items.length : 0) - 1}.',
          ),
        ),
      );
      return;
    }
    context.read<ItemBloc>().add(UpdateItemEvent(index, newValue));
    _updateIndexController.clear();
    _updateValueController.clear();
  }
}
