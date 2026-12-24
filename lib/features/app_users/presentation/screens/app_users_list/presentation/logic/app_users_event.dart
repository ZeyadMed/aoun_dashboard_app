import 'package:equatable/equatable.dart';

sealed class AppUsersEvent extends Equatable {
  const AppUsersEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل كل المستخدمين والأدوار.
class LoadAppUsersEvent extends AppUsersEvent {
  /// `false`: البيانات الحالية بتفضل ظاهرة (السحب للتحديث).
  final bool reset;

  const LoadAppUsersEvent({this.reset = true});

  @override
  List<Object?> get props => [reset];
}

/// بحث في التطبيق نفسه (بالإيميل أو الموبايل) — القائمة بتيجي كاملة.
class SearchAppUsersEvent extends AppUsersEvent {
  final String search;

  const SearchAppUsersEvent(this.search);

  @override
  List<Object?> get props => [search];
}

/// فلترة بالدور. `null` = الكل.
class FilterAppUsersByRoleEvent extends AppUsersEvent {
  final String? role;

  const FilterAppUsersByRoleEvent(this.role);

  @override
  List<Object?> get props => [role];
}
