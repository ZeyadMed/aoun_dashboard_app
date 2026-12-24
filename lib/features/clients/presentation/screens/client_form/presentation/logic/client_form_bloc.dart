import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../models/client_change.dart';
import '../../../../../models/client_details_model.dart';
import '../../data/client_form_data_source.dart';
import 'client_form_event.dart';

export 'client_form_event.dart';

typedef ClientFormState = BaseState<ClientDetails>;

/// حفظ فورم العميل (إضافة أو تعديل).
///
/// بعد النجاح بيبلّغ [ClientsChangeNotifier] عشان الليستة وشاشة التفاصيل
/// يتحدّثوا.
class ClientFormBloc extends Bloc<SubmitClientFormEvent, ClientFormState> {
  final ClientFormDataSource _dataSource;
  final ClientsChangeNotifier _changes;

  ClientFormBloc(this._dataSource, this._changes) : super(const BaseState()) {
    // `droppable`: الضغطة التانية على "حفظ" أثناء الرفع بتتجاهل،
    // من غيرها كان ممكن العميل يتضاف مرتين.
    on<SubmitClientFormEvent>(_onSubmit, transformer: droppable());
  }

  Future<void> _onSubmit(
    SubmitClientFormEvent event,
    Emitter<ClientFormState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final clientId = event.clientId;
    final result = clientId == null
        ? await _dataSource.createClient(event.request)
        : await _dataSource.updateClient(clientId, event.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (client) {
        _changes.notify(
          event.isEdit ? ClientUpdated(client) : ClientCreated(client),
        );
        emit(
          state.copyWith(
            status: Status.success,
            data: client,
            metadata: {'isEdit': event.isEdit},
          ),
        );
      },
    );
  }
}
