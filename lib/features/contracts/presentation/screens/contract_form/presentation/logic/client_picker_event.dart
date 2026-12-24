import 'package:equatable/equatable.dart';

sealed class ClientPickerEvent extends Equatable {
  const ClientPickerEvent();

  @override
  List<Object?> get props => [];
}

/// أول صفحة بالبحث الحالي.
class LoadClientPickerEvent extends ClientPickerEvent {
  const LoadClientPickerEvent();
}

/// الصفحة اللي بعدها.
class LoadMoreClientPickerEvent extends ClientPickerEvent {
  const LoadMoreClientPickerEvent();
}

/// نص البحث — بالـ debounce في الـ bloc.
class SearchClientPickerEvent extends ClientPickerEvent {
  final String search;

  const SearchClientPickerEvent(this.search);

  @override
  List<Object?> get props => [search];
}
