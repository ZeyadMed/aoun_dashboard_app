import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/representatives_data_source.dart';
import '../../../../../models/representative_change.dart';
import '../../../../../models/representative_model.dart';
import 'representative_form_event.dart';

export 'representative_form_event.dart';

typedef RepresentativeFormState = BaseState<Representative>;

/// حفظ فورم المندوب (إضافة أو تعديل). بعد النجاح بيبلّغ
/// [RepresentativesChangeNotifier] عشان الليستة والتفاصيل يتحدّثوا.
class RepresentativeFormBloc
    extends Bloc<SubmitRepresentativeFormEvent, RepresentativeFormState> {
  final RepresentativesDataSource _dataSource;
  final RepresentativesChangeNotifier _changes;

  RepresentativeFormBloc(this._dataSource, this._changes)
      : super(const BaseState()) {
    // `droppable`: الضغطة التانية على "حفظ" بتتجاهل — من غيرها كان ممكن
    // المندوب يتضاف مرتين.
    on<SubmitRepresentativeFormEvent>(_onSubmit, transformer: droppable());
  }

  Future<void> _onSubmit(
    SubmitRepresentativeFormEvent event,
    Emitter<RepresentativeFormState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading));

    final id = event.representativeId;
    final result = id == null
        ? await _dataSource.createRepresentative(event.request)
        : await _dataSource.updateRepresentative(id, event.request);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (rep) {
        _changes.notify(RepresentativeSaved(rep, created: !event.isEdit));
        emit(
          state.copyWith(
            status: Status.success,
            data: rep,
            metadata: {'isEdit': event.isEdit},
          ),
        );
      },
    );
  }
}
