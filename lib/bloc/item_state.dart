
// lib/blocs/item_state.dart
// Defines the states that the ItemBloc can emit.

import 'package:equatable/equatable.dart';

abstract class ItemState extends Equatable {
  const ItemState();

  @override
  List<Object> get props => [];
}

class ItemInitial extends ItemState {}

class ItemLoadInProgress extends ItemState {
  final String message;
  const ItemLoadInProgress(this.message);

  @override
  List<Object> get props => [message];
}

class ItemLoadSuccess extends ItemState {
  final List<String> items;
  final String message;
  const ItemLoadSuccess(this.items, this.message);

  @override
  List<Object> get props => [items, message];
}

class ItemLoadFailure extends ItemState {
  final String error;
  const ItemLoadFailure(this.error);

  @override
  List<Object> get props => [error];
}

class ItemOperationSuccess extends ItemLoadSuccess {
  const ItemOperationSuccess(super.items, super.message);
}

class ItemOperationFailure extends ItemLoadFailure {
  const ItemOperationFailure(super.error);
}