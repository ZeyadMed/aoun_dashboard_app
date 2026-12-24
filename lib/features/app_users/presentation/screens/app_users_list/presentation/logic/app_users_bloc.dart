import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../representatives/models/representative_change.dart';
import '../../../../../data/app_users_data_source.dart';
import '../../../../../models/app_user_model.dart';
import 'app_users_event.dart';

export 'app_users_event.dart';

/// المستخدمين والأدوار، والفلاتر الحالية.
class AppUsersData extends Equatable {
  final List<AppUser> users;
  final List<AppRole> roles;
  final String search;

  /// `null` = كل الأدوار.
  final String? role;

  const AppUsersData({
    this.users = const [],
    this.roles = const [],
    this.search = '',
    this.role,
  });

  /// المستخدمين بعد البحث والفلترة.
  List<AppUser> get visible {
    final q = search.trim().toLowerCase();
    return users.where((u) {
      if (role != null && u.role != role) return false;
      if (q.isEmpty) return true;
      return u.email.toLowerCase().contains(q) ||
          (u.phoneNumber?.contains(q) ?? false);
    }).toList();
  }

  /// الاسم العربي للدور، والـ id نفسه لو الأدوار لسه متحمّلتش.
  String roleName(String? id) {
    if (id == null) return '';
    for (final r in roles) {
      if (r.id == id) return r.nameAr;
    }
    return id;
  }

  AppUsersData copyWith({
    List<AppUser>? users,
    List<AppRole>? roles,
    String? search,
    String? Function()? role,
  }) =>
      AppUsersData(
        users: users ?? this.users,
        roles: roles ?? this.roles,
        search: search ?? this.search,
        role: role == null ? this.role : role(),
      );

  @override
  List<Object?> get props => [users, roles, search, role];
}

typedef AppUsersState = BaseState<AppUsersData>;

/// ليستة المستخدمين: بتيجي كاملة (من غير pagination)، فالبحث والفلترة
/// بالدور في التطبيق.
///
/// بتتحدّث لوحدها بعد إضافة أو تعديل أو حذف مستخدم، وبعد أي تغيير في
/// المناديب (إضافة مندوب بتعمل حساب دخول).
class AppUsersBloc extends Bloc<AppUsersEvent, AppUsersState> {
  final AppUsersDataSource _dataSource;
  late final StreamSubscription<Object?> _changesSub;

  AppUsersBloc(
    this._dataSource,
    AppUsersChangeNotifier changes,
    RepresentativesChangeNotifier representatives,
  ) : super(const BaseState(data: AppUsersData())) {
    on<LoadAppUsersEvent>(_onLoad, transformer: restartable());
    on<SearchAppUsersEvent>(
      (event, emit) => emit(
        state.copyWith(data: _data.copyWith(search: event.search)),
      ),
    );
    on<FilterAppUsersByRoleEvent>(
      (event, emit) => emit(
        state.copyWith(data: _data.copyWith(role: () => event.role)),
      ),
    );

    _changesSub = MergeStream<Object?>([
      changes.changes,
      representatives.changes,
    ]).listen((_) => add(const LoadAppUsersEvent(reset: false)));
  }

  AppUsersData get _data => state.data ?? const AppUsersData();

  Future<void> _onLoad(
    LoadAppUsersEvent event,
    Emitter<AppUsersState> emit,
  ) async {
    emit(
      event.reset
          ? state.copyWith(
              status: Status.loading,
              data: _data.copyWith(users: const []),
            )
          : state.copyWith(status: Status.loading),
    );

    final results = await Future.wait([
      _dataSource.getUsers(),
      _dataSource.getRoles(),
    ]);
    final users = results[0];
    final roles = results[1];

    users.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (list) => emit(
        BaseState(
          status: Status.success,
          data: _data.copyWith(
            users: list.cast<AppUser>(),
            // لو الأدوار فشلت، الأسماء بتتعرض بالـ id لحد التحديث الجاي.
            roles: roles.fold((_) => null, (r) => r.cast<AppRole>()),
          ),
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
