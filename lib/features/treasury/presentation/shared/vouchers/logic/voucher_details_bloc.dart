import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../core/enum/status.dart';
import '../../../../data/vouchers_data_source.dart';
import '../../../../models/treasury_change.dart';
import '../../../../models/voucher_model.dart';

/// تحميل سند (`GET vouchers/{id}`).
///
/// [initial] (من الليستة) بيظهر على طول، والطلب بيكمّل في الخلفية.
/// [silent] = `true` بيسيب البيانات الحالية ظاهرة (تحديث بعد تغيير).
class LoadVoucherDetailsEvent extends Equatable {
  final int id;
  final Voucher? initial;
  final bool silent;

  const LoadVoucherDetailsEvent(this.id, {this.initial, this.silent = false});

  @override
  List<Object?> get props => [id, initial, silent];
}

typedef VoucherDetailsState = BaseState<Voucher>;

/// تفاصيل سند — للإيصال، ولفورم التعديل لو اتفتح من غير `extra`.
///
/// بيتحدّث لوحده بعد أي عملية في موديول الخزن ([TreasuryChangeNotifier]).
class VoucherDetailsBloc
    extends Bloc<LoadVoucherDetailsEvent, VoucherDetailsState> {
  final VouchersDataSource _dataSource;
  late final StreamSubscription<TreasuryChange> _changesSub;
  int? _id;

  VoucherDetailsBloc(this._dataSource, TreasuryChangeNotifier changes)
    : super(const BaseState()) {
    on<LoadVoucherDetailsEvent>(_onLoad, transformer: restartable());
    _changesSub = changes.changes.listen((_) {
      final id = _id;
      if (id != null) add(LoadVoucherDetailsEvent(id, silent: true));
    });
  }

  Future<void> _onLoad(
    LoadVoucherDetailsEvent event,
    Emitter<VoucherDetailsState> emit,
  ) async {
    _id = event.id;
    final initial = event.initial;
    if (initial != null) {
      emit(BaseState(status: Status.loading, data: initial));
    } else if (event.silent && state.data != null) {
      emit(state.copyWith(status: Status.loading));
    } else {
      emit(const BaseState(status: Status.loading));
    }

    final result = await _dataSource.getVoucher(event.id);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (voucher) => emit(BaseState(status: Status.success, data: voucher)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
