import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';

/// اختيار تصنيف من شريط الـ Chips (`null` = الكل).
class SelectProductsCategoryEvent extends PagedSearchEvent {
  final int? categoryId;

  const SelectProductsCategoryEvent(this.categoryId);

  @override
  List<Object?> get props => [categoryId];
}
