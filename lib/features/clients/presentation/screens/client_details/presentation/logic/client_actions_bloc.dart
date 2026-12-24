import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../models/client_change.dart';
import '../../data/client_details_data_source.dart';
import 'client_actions_event.dart';

export 'client_actions_event.dart';

typedef ClientActionsState = BaseState<ClientAction>;

/// أكشنز العميل: تفعيل/تعطيل، حذف، تغيير كلمة المرور.
///
/// منفصل عن [ClientDetailsBloc] عشان فشل أكشن (زي "لا يمكن حذف العميل
/// لوجود عقود مرتبطة به.") ميقلبش شاشة التفاصيل كلها لشاشة خطأ.
///
/// - `data`: الأكشن الحالي أو آخر أكشن خلص.
/// - `metadata['isActive']`: الحالة الجديدة بعد التفعيل/التعطيل.
class ClientActionsBloc extends Bloc<ClientActionsEvent, ClientActionsState> {
  final ClientDetailsDataSource _dataSource;
  final ClientsChangeNotifier _changes;

  ClientActionsBloc(this._dataSource, this._changes)
      : super(const BaseState()) {
    // `droppable`: الضغطة التانية أثناء التنفيذ بتتجاهل — من غيرها
    // دبل-كليك على "تعطيل" كان هيرجّع العميل مفعّل تاني.
    on<ToggleClientActiveEvent>(_onToggle, transformer: droppable());
    on<DeleteClientEvent>(_onDelete, transformer: droppable());
    on<ChangeClientPasswordEvent>(_onChangePassword, transformer: droppable());
  }

  bool get isBusy => state.status == Status.loading;

  Future<void> _onToggle(
    ToggleClientActiveEvent event,
    Emitter<ClientActionsState> emit,
  ) =>
      _run(
        emit,
        event,
        () => _dataSource.toggleActive(id: event.id),
        onSuccess: (isActive) {
          _changes.notify(ClientActiveToggled(event.id, isActive: isActive));
          return {'isActive': isActive};
        },
      );

  Future<void> _onDelete(
    DeleteClientEvent event,
    Emitter<ClientActionsState> emit,
  ) =>
      _run(
        emit,
        event,
        () => _dataSource.deleteClient(id: event.id),
        onSuccess: (_) {
          _changes.notify(ClientDeleted(event.id));
          return const {};
        },
      );

  Future<void> _onChangePassword(
    ChangeClientPasswordEvent event,
    Emitter<ClientActionsState> emit,
  ) =>
      _run(
        emit,
        event,
        () => _dataSource.changePassword(
          id: event.id,
          newPassword: event.newPassword,
        ),
        onSuccess: (_) => const {},
      );

  /// نفس التسلسل لكل الأكشنز: loading → طلب → success/failure.
  Future<void> _run<T>(
    Emitter<ClientActionsState> emit,
    ClientActionsEvent event,
    Future<Either<Failure, T>> Function() request, {
    required Map<String, dynamic> Function(T result) onSuccess,
  }) async {
    emit(
      state.copyWith(
        status: Status.loading,
        data: event.action,
        metadata: const {},
      ),
    );

    final result = await request();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (value) => emit(
        state.copyWith(status: Status.success, metadata: onSuccess(value)),
      ),
    );
  }
}
