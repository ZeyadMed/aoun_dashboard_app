import '../../../../shared/logic/paged_search_bloc.dart';

export '../../../../shared/logic/paged_search_bloc.dart'
    show LoadPageEvent, LoadMorePageEvent, SearchPageEvent, PagedState;

/// بيقصر السجل على مندوب واحد (تبويب "سندات العمولة" في التفاصيل).
///
/// الـ endpoint مفيهوش فلتر بالمندوب، فبيبحث بموبايله ([phoneNumber] مش
/// بيتكرر بين المناديب) وبيفلتر النتيجة بـ [representativeId] للتأكيد.
class ScopePayoutsEvent extends PagedSearchEvent {
  final int representativeId;
  final String phoneNumber;

  const ScopePayoutsEvent({
    required this.representativeId,
    required this.phoneNumber,
  });

  @override
  List<Object?> get props => [representativeId, phoneNumber];
}
