import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/representatives_data_source.dart';
import '../../../../../models/representative_change.dart';
import '../../../../../models/representative_model.dart';
import 'representative_details_event.dart';

export 'representative_details_event.dart';

typedef RepresentativeDetailsState = BaseState<Representative>;

/// بيانات المندوب في شاشة التفاصيل (`GET representatives/{id}`).
///
/// بعد التعديل من الفورم البيانات بتتحدّث من [RepresentativesChangeNotifier]
/// من غير طلب جديد.
class RepresentativeDetailsBloc
    extends Bloc<RepresentativeDetailsEvent, RepresentativeDetailsState> {
  final RepresentativesDataSource _dataSource;
  late final StreamSubscription<RepresentativeChange> _changesSub;

  RepresentativeDetailsBloc(
    this._dataSource,
    RepresentativesChangeNotifier changes,
  ) : super(const BaseState()) {
    on<LoadRepresentativeDetailsEvent>(_onLoad, transformer: restartable());
    on<_RepresentativeUpdatedEvent>(
      (event, emit) => emit(state.copyWith(data: event.representative)),
    );

    _changesSub = changes.changes.listen((change) {
      if (change is RepresentativeSaved &&
          change.representativeId == state.data?.id) {
        add(_RepresentativeUpdatedEvent(change.representative));
      }
    });
  }

  Future<void> _onLoad(
    LoadRepresentativeDetailsEvent event,
    Emitter<RepresentativeDetailsState> emit,
  ) async {
    emit(
      event.silent
          ? state.copyWith(status: Status.loading)
          : const BaseState(status: Status.loading),
    );

    final result = await _dataSource.getRepresentative(event.id);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (rep) => emit(BaseState(status: Status.success, data: rep)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}

class _RepresentativeUpdatedEvent extends RepresentativeDetailsEvent {
  final Representative representative;

  const _RepresentativeUpdatedEvent(this.representative);

  @override
  List<Object?> get props => [representative];
}
