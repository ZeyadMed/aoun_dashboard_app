import '../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';

/// بيحدد الخزنة اللي حركاتها بتتعرض (`null` = كل الخزن المسموحة)
/// وبيحمّل أول صفحة.
class ScopeOperationsEvent extends PagedSearchEvent {
  final int? treasuryId;

  const ScopeOperationsEvent(this.treasuryId);

  @override
  List<Object?> get props => [treasuryId];
}
