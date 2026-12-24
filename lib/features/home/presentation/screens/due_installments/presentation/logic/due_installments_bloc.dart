import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../contracts/models/contract_change.dart';
import '../../../../../data/home_data_source.dart';
import '../../../../../models/due_installment_model.dart';
import 'due_installments_event.dart';

export 'due_installments_event.dart';

/// كل الأقساط المستحقة هذا الأسبوع، صفحة صفحة (Infinite scroll).
///
/// بيسمع لـ [ContractsChangeNotifier]: بعد أي تحصيل القسط بيتشال من
/// الليستة أو المتبقي بيتغيّر، فبيعيد التحميل من غير ما يفضّي اللي ظاهر.
class DueInstallmentsBloc extends Bloc<DueInstallmentsEvent,
    BaseState<PaginatedResponse<DueInstallment>>> {
  static const int pageSize = 20;

  final HomeDataSource _dataSource;
  late final StreamSubscription<ContractChange> _changesSub;

  /// بيزيد مع كل إعادة تحميل، عشان صفحة إضافية قديمة متتدمجش على ليستة
  /// اتحمّلت من جديد.
  int _generation = 0;

  DueInstallmentsBloc(this._dataSource, ContractsChangeNotifier changes)
      : super(const BaseState()) {
    on<LoadDueInstallmentsEvent>(_onLoad, transformer: restartable());
    on<LoadMoreDueInstallmentsEvent>(_onLoadMore, transformer: droppable());

    _changesSub = changes.changes
        .listen((_) => add(const LoadDueInstallmentsEvent(reset: false)));
  }

  bool get hasMore => state.data?.hasMore ?? false;

  Future<void> _onLoad(
    LoadDueInstallmentsEvent event,
    Emitter<BaseState<PaginatedResponse<DueInstallment>>> emit,
  ) async {
    final generation = ++_generation;
    emit(
      event.reset
          ? const BaseState(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final result = await _dataSource.getDueThisWeek(
      page: const PageParams(pageSize: pageSize),
    );
    if (generation != _generation) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (data) => emit(BaseState(status: Status.success, data: data)),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreDueInstallmentsEvent event,
    Emitter<BaseState<PaginatedResponse<DueInstallment>>> emit,
  ) async {
    final current = state.data;
    // `hasMore` = pageIndex < totalPages — بيوقف الطلب عند آخر صفحة.
    if (current == null || !current.hasMore || state.status == Status.loading) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(status: Status.isLoadingMore));

    final result = await _dataSource.getDueThisWeek(
      page: PageParams(pageIndex: current.pageIndex + 1, pageSize: pageSize),
    );
    if (generation != _generation) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.isLoadingMoreFailure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (next) => emit(
        BaseState(
          status: Status.success,
          data: current.appended(next, keyOf: (i) => i.installmentId),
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
