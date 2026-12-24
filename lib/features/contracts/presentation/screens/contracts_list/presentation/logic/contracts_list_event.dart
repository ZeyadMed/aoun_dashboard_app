import 'package:equatable/equatable.dart';

import '../../../../../models/contract_change.dart';
import '../../data/contracts_list_model_request.dart';

sealed class ContractsListEvent extends Equatable {
  const ContractsListEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل أول صفحة.
class LoadContractsEvent extends ContractsListEvent {
  /// `true`: بتفضّي الليستة وبتعرض shimmer (أول فتح أو إعادة المحاولة).
  /// `false`: البيانات الحالية تفضل ظاهرة لحد ما الجديدة توصل (السحب للتحديث).
  final bool reset;

  const LoadContractsEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

/// الصفحة اللي بعدها عند الوصول لآخر الليستة.
class LoadMoreContractsEvent extends ContractsListEvent {
  const LoadMoreContractsEvent();
}

/// نص البحث — الـ debounce (400ms) متعمول على الحدث ده في الـ bloc.
class SearchContractsEvent extends ContractsListEvent {
  final String search;

  const SearchContractsEvent(this.search);

  @override
  List<Object?> get props => [search];
}

/// فلاتر جديدة من الـ BottomSheet أو من شيل Chip.
class ApplyContractsFilterEvent extends ContractsListEvent {
  final ContractsFilter filter;

  const ApplyContractsFilterEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}

/// تغيير حصل على عقد في شاشة تانية — من `ContractsChangeNotifier`.
class ContractsListChangedEvent extends ContractsListEvent {
  final ContractChange change;

  const ContractsListChangedEvent(this.change);

  @override
  List<Object?> get props => [change];
}
