import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../models/contract_change.dart';
import '../../../../../models/contract_details_model.dart';
import '../../data/contract_details_data_source.dart';
import 'contract_details_event.dart';

export 'contract_details_event.dart';

typedef ContractDetailsState = BaseState<ContractDetails>;

/// تفاصيل العقد.
///
/// بيسمع لـ [ContractsChangeNotifier]: بعد التعديل أو الإلغاء بيحمّل
/// التفاصيل تاني من غير ما يفضّي الشاشة، لأن الجدول والمبالغ بتتحسب
/// على السيرفر.
class ContractDetailsBloc
    extends Bloc<ContractDetailsEvent, ContractDetailsState> {
  final ContractDetailsDataSource _dataSource;
  late final StreamSubscription<ContractChange> _changesSub;

  int? _contractId;

  ContractDetailsBloc(this._dataSource, ContractsChangeNotifier changes)
      : super(const BaseState()) {
    on<LoadContractDetailsEvent>(_onLoad, transformer: restartable());
    on<ContractDetailsChangedEvent>(_onChanged, transformer: sequential());

    _changesSub = changes.changes
        .where(
          (change) => switch (change) {
            ContractSaved(:final id) ||
            ContractCancelled(:final id) ||
            ContractPaymentsChanged(:final id) =>
              id == _contractId,
            _ => false,
          },
        )
        .listen((change) => add(ContractDetailsChangedEvent(change)));
  }

  Future<void> _onLoad(
    LoadContractDetailsEvent event,
    Emitter<ContractDetailsState> emit,
  ) async {
    _contractId = event.id;

    // التحديث الصامت مش بيغيّر الـ status، عشان الشاشة متتحوّلش لتحميل.
    if (!event.silent || state.data == null) {
      emit(state.copyWith(status: Status.loading));
    }

    final result = await _dataSource.getDetails(id: event.id);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (data) => emit(state.copyWith(status: Status.success, data: data)),
    );
  }

  Future<void> _onChanged(
    ContractDetailsChangedEvent event,
    Emitter<ContractDetailsState> emit,
  ) async {
    final id = _contractId;
    if (id == null) return;

    final result = await _dataSource.getDetails(id: id);

    // فشل التحديث هنا مش بيقلب الشاشة لخطأ — البيانات القديمة تفضل،
    // والـ listener بيعرض رسالة.
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (data) => emit(state.copyWith(status: Status.success, data: data)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
