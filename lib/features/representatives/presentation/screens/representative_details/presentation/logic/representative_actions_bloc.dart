import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/representatives_data_source.dart';
import '../../../../../models/representative_change.dart';
import 'representative_actions_event.dart';

export 'representative_actions_event.dart';

typedef RepresentativeActionsState = BaseState<int>;

/// حذف المندوب — منفصل عن [RepresentativeDetailsBloc] عشان فشل الحذف
/// (زي "لا يمكن حذف المندوب لأن خزينته تحتوي على رصيد غير صفري.")
/// ميقلبش الشاشة كلها لشاشة خطأ.
class RepresentativeActionsBloc
    extends Bloc<DeleteRepresentativeEvent, RepresentativeActionsState> {
  final RepresentativesDataSource _dataSource;
  final RepresentativesChangeNotifier _changes;

  RepresentativeActionsBloc(this._dataSource, this._changes)
      : super(const BaseState()) {
    on<DeleteRepresentativeEvent>(_onDelete, transformer: droppable());
  }

  Future<void> _onDelete(
    DeleteRepresentativeEvent event,
    Emitter<RepresentativeActionsState> emit,
  ) async {
    emit(state.copyWith(status: Status.loading, data: event.id));

    final result = await _dataSource.deleteRepresentative(event.id);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (_) {
        _changes.notify(RepresentativeDeleted(event.id));
        emit(state.copyWith(status: Status.success));
      },
    );
  }
}
