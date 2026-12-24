import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/params/params.dart';
import '../../data/client_details_data_source.dart';
import '../../data/client_details_model_request.dart';
import 'client_collect_event.dart';

export 'client_collect_event.dart';

typedef ClientCollectState = BaseState<List<ClientContract>>;

/// زرار "تحصيل" على مستوى العميل: بيجيب عقوده النشطة اللي عليها باقي.
///
/// الـ listener بيقرر بعدها: مفيش → رسالة، عقد واحد → شاشة التحصيل على
/// طول، أكتر من عقد → BottomSheet يختار منه.
///
/// منفصل عن `ClientContractsBloc` لأن ليستة التبويب بتتحمّل صفحات (10)
/// وممكن تكون متفلترة بمندوب، وهنا محتاجين كل العقود النشطة.
class ClientCollectBloc
    extends Bloc<FindCollectableContractsEvent, ClientCollectState> {
  final ClientDetailsDataSource _dataSource;

  /// العميل نادراً ما يكون عنده أكتر من كده عقود، فصفحة واحدة كفاية.
  static const int _pageSize = 50;

  ClientCollectBloc(this._dataSource) : super(const BaseState()) {
    on<FindCollectableContractsEvent>(_onFind, transformer: droppable());
  }

  Future<void> _onFind(
    FindCollectableContractsEvent event,
    Emitter<ClientCollectState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final result = await _dataSource.getContracts(
      clientId: event.clientId,
      params: const ClientContractsParams(page: PageParams(pageSize: _pageSize)),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (data) => emit(
        state.copyWith(
          status: Status.success,
          data: data.items.data
              .where(
                (c) =>
                    c.status == ContractStatus.active && c.remainingAmount > 0,
              )
              .toList(),
        ),
      ),
    );
  }
}
