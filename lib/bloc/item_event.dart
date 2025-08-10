// lib/blocs/item_event.dart
// Defines the events that can be dispatched to the ItemBloc.

import 'package:equatable/equatable.dart'; 

abstract class ItemEvent extends Equatable {
  const ItemEvent();

  @override
  List<Object> get props => [];
}

class LoadItemsEvent extends ItemEvent {
  final int count;
  const LoadItemsEvent(this.count);

  @override
  List<Object> get props => [count];
}

class AddItemEvent extends ItemEvent {
  final String item;
  const AddItemEvent(this.item);

  @override
  List<Object> get props => [item];
}

class UpdateItemEvent extends ItemEvent {
  final int index;
  final String newValue;
  const UpdateItemEvent(this.index, this.newValue);

  @override
  List<Object> get props => [index, newValue];
}

class DeleteItemEvent extends ItemEvent {
  final int index;
  const DeleteItemEvent(this.index);

  @override
  List<Object> get props => [index];
}
