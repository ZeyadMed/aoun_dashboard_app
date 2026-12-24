import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../models/client_change.dart';
import '../../data/client_details_data_source.dart';
import '../../data/client_details_model_request.dart';
import 'client_details_event.dart';

export 'client_details_event.dart';

typedef ClientDetailsState = BaseState<ClientDetailsResponse>;

/// بيانات العميل والعدّادات.
///
/// بيسمع لـ [ClientsChangeNotifier] عشان يتحدّث بعد التعديل أو
/// التفعيل/التعطيل من غير طلب جديد للسيرفر.
class ClientDetailsBloc extends Bloc<ClientDetailsEvent, ClientDetailsState> {
  final ClientDetailsDataSource _dataSource;
  late final StreamSubscription<ClientChange> _changesSub;

  int? _clientId;

  ClientDetailsBloc(this._dataSource, ClientsChangeNotifier changes)
      : super(const BaseState()) {
    on<LoadClientDetailsEvent>(_onLoad, transformer: restartable());
    on<ClientDetailsChangedEvent>(_onChanged, transformer: sequential());

    _changesSub = changes.changes
        .where((change) => change.id == _clientId)
        .listen((change) => add(ClientDetailsChangedEvent(change)));
  }

  Future<void> _onLoad(
    LoadClientDetailsEvent event,
    Emitter<ClientDetailsState> emit,
  ) async {
    _clientId = event.id;

    // السحب للتحديث مش بيغيّر الـ status، عشان الشاشة متتحوّلش لـ shimmer.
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
    ClientDetailsChangedEvent event,
    Emitter<ClientDetailsState> emit,
  ) async {
    final current = state.data;
    if (current == null) return;

    switch (event.change) {
      case ClientUpdated(:final client):
        emit(state.copyWith(data: current.copyWith(client: client)));

      case ClientActiveToggled(:final isActive):
        emit(
          state.copyWith(
            data: current.copyWith(
              client: current.client.copyWith(isActive: isActive),
            ),
          ),
        );

      // الحذف بيقفل الشاشة من الـ listener، والإضافة مش بتخص عميل موجود.
      case ClientDeleted() || ClientCreated():
        break;
    }
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
