import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/http/either.dart';
import '../../../../../core/http/failure.dart';
import '../../../data/finance_data_source.dart';
import '../../../data/treasuries_data_source.dart';
import '../../../data/vouchers_data_source.dart';
import '../../../models/treasury_change.dart';
import 'treasury_actions_event.dart';

export 'treasury_actions_event.dart';

typedef TreasuryActionsState = BaseState<TreasuryAction>;

/// كل عمليات الإضافة والتعديل والحذف في موديول الخزن.
///
/// - `data`: العملية الحالية أو آخر عملية خلصت.
/// - `metadata['message']`: رسالة النجاح (من السيرفر، أو [TreasuryAction.successKey]
///   مترجمة في الـ listener لو السيرفر مرجّعش).
/// - `metadata['result']`: الخزنة بعد الإضافة/التعديل (`Treasury`).
///
/// بعد النجاح بيبلّغ [TreasuryChangeNotifier]، فكل الليستات بتتحدّث لوحدها.
class TreasuryActionsBloc
    extends Bloc<RunTreasuryActionEvent, TreasuryActionsState> {
  final TreasuriesDataSource _treasuries;
  final VouchersDataSource _vouchers;
  final FinanceDataSource _finance;
  final TreasuryChangeNotifier _changes;

  TreasuryActionsBloc(
    this._treasuries,
    this._vouchers,
    this._finance,
    this._changes,
  ) : super(const BaseState()) {
    // `droppable`: الضغطة التانية أثناء الحفظ بتتجاهل — من غيرها العملية
    // كانت ممكن تتسجّل مرتين.
    on<RunTreasuryActionEvent>(_onRun, transformer: droppable());
  }

  bool get isBusy => state.status == Status.loading;

  /// رسالة آخر نجاح من السيرفر، و`null` لو مرجّعش.
  String? get serverMessage => state.metadata['message'] as String?;

  Future<void> _onRun(
    RunTreasuryActionEvent event,
    Emitter<TreasuryActionsState> emit,
  ) async {
    final action = event.action;
    emit(BaseState<TreasuryAction>(status: Status.loading, data: action));

    final Either<Failure, Object?> result = await _request(action);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (value) {
        _changes.notify(action.change);
        emit(
          state.copyWith(
            status: Status.success,
            metadata: {
              if (value is String) 'message': value,
              if (value != null && value is! String) 'result': value,
            },
          ),
        );
      },
    );
  }

  Future<Either<Failure, Object?>> _request(
    TreasuryAction action,
  ) => switch (action) {
    CreateTreasuryAction(:final request) => _treasuries.createTreasury(request),
    UpdateTreasuryAction(:final id, :final request) =>
      _treasuries.updateTreasury(id, request),
    DeleteTreasuryAction(:final id) => _treasuries.deleteTreasury(id),
    UpdateOperationAction(:final id, :final request) =>
      _treasuries.updateOperation(id, request),
    DeleteOperationAction(:final id) => _treasuries.deleteOperation(id),
    CreateTransferAction(:final request) => _treasuries.createTransfer(request),
    UpdateTransferAction(:final id, :final request) =>
      _treasuries.updateTransfer(id, request),
    DeleteTransferAction(:final id) => _treasuries.deleteTransfer(id),
    CreateVoucherAction(:final request) => _vouchers.createVoucher(request),
    UpdateVoucherAction(:final id, :final request) => _vouchers.updateVoucher(
      id,
      request,
    ),
    DeleteVoucherAction(:final id) => _vouchers.deleteVoucher(id),
    CreateFinanceEntryAction(:final kind, :final request) =>
      _finance.createEntry(kind, request),
    UpdateFinanceEntryAction(:final kind, :final id, :final request) =>
      _finance.updateEntry(kind, id, request),
    DeleteFinanceEntryAction(:final kind, :final id) => _finance.deleteEntry(
      kind,
      id,
    ),
  };
}
