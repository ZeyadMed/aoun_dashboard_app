import 'package:equatable/equatable.dart';

import '../../../../../models/client_change.dart';

sealed class ClientsListEvent extends Equatable {
  const ClientsListEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل أول صفحة.
class LoadClientsEvent extends ClientsListEvent {
  /// `true`: بتفضّي الليستة وبتعرض shimmer (أول فتح أو إعادة المحاولة).
  /// `false`: بتسيب البيانات الحالية ظاهرة لحد ما الجديدة توصل (السحب للتحديث).
  final bool reset;

  const LoadClientsEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

/// بتحمّل الصفحة اللي بعدها عند الوصول لآخر الليستة.
class LoadMoreClientsEvent extends ClientsListEvent {
  const LoadMoreClientsEvent();
}

/// بتغيّر نص البحث. الـ debounce (400ms) متعمول على الحدث ده في الـ bloc.
class SearchClientsEvent extends ClientsListEvent {
  final String search;

  const SearchClientsEvent(this.search);

  @override
  List<Object?> get props => [search];
}

/// بتبدّل فلتر "المتأخرين بس".
class ToggleOverdueFilterEvent extends ClientsListEvent {
  final bool onlyOverdue;

  const ToggleOverdueFilterEvent(this.onlyOverdue);

  @override
  List<Object?> get props => [onlyOverdue];
}

/// تغيير حصل على عميل في شاشة تانية — بيتبعت من [ClientsChangeNotifier].
class ClientChangedEvent extends ClientsListEvent {
  final ClientChange change;

  const ClientChangedEvent(this.change);

  @override
  List<Object?> get props => [change];
}
