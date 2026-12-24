import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/shareholders_data_source.dart';
import '../../../../../models/shareholder_change.dart';
import '../../../../../models/shareholder_model.dart';

class LoadShareholderDetailsEvent extends Equatable {
  /// `true`: البيانات الحالية بتفضل ظاهرة، ولو الطلب فشل بتفضل زي ما هي
  /// (التحديث بعد عملية، أو المساهم اتحذف والشاشة بتتقفل).
  final bool silent;

  const LoadShareholderDetailsEvent({this.silent = false});

  @override
  List<Object?> get props => [silent];
}

typedef ShareholderDetailsState = BaseState<Shareholder>;

/// بيانات المساهم (`shareholders/{id}`). لو [initial] موجود (من القائمة)
/// بيظهر على طول والطلب بيحدّثه.
class ShareholderDetailsBloc
    extends Bloc<LoadShareholderDetailsEvent, ShareholderDetailsState> {
  final ShareholdersDataSource _dataSource;
  final int shareholderId;
  late final StreamSubscription<ShareholderChange> _changesSub;

  ShareholderDetailsBloc(
    this._dataSource,
    ShareholderChangeNotifier changes, {
    required this.shareholderId,
    Shareholder? initial,
  }) : super(
         initial == null
             ? const BaseState()
             : BaseState(status: Status.success, data: initial),
       ) {
    on<LoadShareholderDetailsEvent>(_onLoad, transformer: restartable());
    _changesSub = changes.figures.listen(
      (_) => add(const LoadShareholderDetailsEvent(silent: true)),
    );
  }

  Future<void> _onLoad(
    LoadShareholderDetailsEvent event,
    Emitter<ShareholderDetailsState> emit,
  ) async {
    if (!event.silent || state.data == null) {
      emit(state.copyWith(status: Status.loading));
    }

    final result = await _dataSource.getShareholder(shareholderId);

    result.fold(
      (failure) {
        if (event.silent && state.data != null) return;
        emit(
          state.copyWith(
            status: Status.failure,
            failure: failure,
            errorMessage: failure.message,
          ),
        );
      },
      (shareholder) =>
          emit(BaseState(status: Status.success, data: shareholder)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
