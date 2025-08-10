// lib/blocs/item_bloc.dart
// The Bloc that processes events and emits states.

import 'package:bloc/bloc.dart';
import 'dart:developer' as developer;

import '../data/item_repository.dart';
import 'item_event.dart';
import 'item_state.dart'; // For developer.log

class ItemBloc extends Bloc<ItemEvent, ItemState> {
  final ItemRepository itemRepository;

  ItemBloc({required this.itemRepository}) : super(ItemInitial()) {
    on<LoadItemsEvent>(_onLoadItems);
    on<AddItemEvent>(_onAddItem);
    on<UpdateItemEvent>(_onUpdateItem);
    on<DeleteItemEvent>(_onDeleteItem);
  }

  Future<void> _performOperationAndMeasureTimeBloc<T>(
    Future<T> Function() operation,
    String description,
    Emitter<ItemState> emit,
  ) async {
    final stopwatch = Stopwatch()..start(); // Start timing
    // final currentState = state is ItemLoadSuccess ? (state as ItemLoadSuccess).items : <String>[]; // This line is not used.

    developer.log('[BLOC] Starting $description...');
    print('[BLOC] Starting $description...');

    try {
      await operation(); // Await the operation, but do not try to return its result.
      stopwatch.stop();

      final elapsedMilliseconds = stopwatch.elapsedMilliseconds;
      developer.log('[BLOC] $description took: $elapsedMilliseconds ms');
      print('[BLOC] $description took: $elapsedMilliseconds ms');

      // Based on the operation, emit a success state with updated data
      if (description.startsWith('Initial Load')) {
        emit(ItemLoadSuccess(itemRepository.currentItems, 'Loaded ${itemRepository.currentItems.length} items.'));
      } else {
        emit(ItemOperationSuccess(itemRepository.currentItems, '$description completed.'));
      }
      // Removed: return result; // This was causing the error
    } catch (e) {
      stopwatch.stop();
      final elapsedMilliseconds = stopwatch.elapsedMilliseconds;
      developer.log('[BLOC] $description FAILED after: $elapsedMilliseconds ms with error: $e', level: 1000);
      print('[BLOC] $description FAILED after: $elapsedMilliseconds ms with error: $e');
      emit(ItemLoadFailure('Operation failed: $e')); // Or ItemOperationFailure
      rethrow;
    }
  }

  Future<void> _onLoadItems(LoadItemsEvent event, Emitter<ItemState> emit) async {
    emit(ItemLoadInProgress('Loading ${event.count} items...'));
    await _performOperationAndMeasureTimeBloc(
      () => itemRepository.fetchItems(event.count),
      'Initial Load (${event.count} entries)',
      emit,
    );
  }

  Future<void> _onAddItem(AddItemEvent event, Emitter<ItemState> emit) async {
    emit(ItemLoadInProgress('Adding item...')); // Use LoadInProgress for any ongoing work
    await _performOperationAndMeasureTimeBloc(() => itemRepository.addItem(event.item), 'Add Data Item', emit);
  }

  Future<void> _onUpdateItem(UpdateItemEvent event, Emitter<ItemState> emit) async {
    emit(ItemLoadInProgress('Updating item...'));
    await _performOperationAndMeasureTimeBloc(
      () => itemRepository.updateItem(event.index, event.newValue),
      'Item Update (simulated real-time)',
      emit,
    );
  }

  Future<void> _onDeleteItem(DeleteItemEvent event, Emitter<ItemState> emit) async {
    emit(ItemLoadInProgress('Deleting item...'));
    await _performOperationAndMeasureTimeBloc(() => itemRepository.deleteItem(event.index), 'Delete Data Item', emit);
  }
}
