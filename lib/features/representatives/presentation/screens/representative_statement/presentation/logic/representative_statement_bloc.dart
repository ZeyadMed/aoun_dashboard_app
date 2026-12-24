import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../data/representatives_data_source.dart';
import '../../../../../models/representative_change.dart';
import '../../../../../models/representative_statement_model.dart';
import 'representative_statement_event.dart';

export 'representative_statement_event.dart';

typedef RepresentativeStatementState = BaseState<RepresentativeStatement>;

/// كشف حساب المندوب: للأدمن `{id}/statement` (0 = "الإدارة")، وللمندوب
/// `me/statement` ("حسابي").
///
/// لازم [SelectStatementRepresentativeEvent] أو [LoadStatementEvent] بعد
/// الإنشاء. [representativeId] = `null` → كشف المندوب الحالي.
class RepresentativeStatementBloc
    extends Bloc<RepresentativeStatementEvent, RepresentativeStatementState> {
  static const int pageSize = 20;

  final RepresentativesDataSource _dataSource;
  late final StreamSubscription<RepresentativeChange> _changesSub;

  int? _representativeId;
  String _search = '';
  int _generation = 0;

  RepresentativeStatementBloc(
    this._dataSource,
    RepresentativesChangeNotifier changes,
  ) : super(const BaseState()) {
    on<LoadStatementEvent>(
      (event, emit) => _reload(emit, reset: event.reset),
      transformer: restartable(),
    );
    on<LoadMoreStatementEvent>(_onLoadMore, transformer: droppable());
    on<SearchStatementEvent>(
      _onSearch,
      transformer: debounce(const Duration(milliseconds: 400)),
    );
    on<SelectStatementRepresentativeEvent>(
      _onSelect,
      transformer: restartable(),
    );

    // صرف عمولة أو تعديل سند بيغيّر "المصروف" و"المستحق".
    _changesSub = changes.changes.listen((change) {
      final id = _representativeId;
      if (id == null ||
          change.representativeId == id ||
          change.representativeId == 0) {
        add(const LoadStatementEvent(reset: false));
      }
    });
  }

  int? get representativeId => _representativeId;

  String get search => _search;

  bool get hasMore => state.data?.contracts.hasMore ?? false;

  Future<void> _onSelect(
    SelectStatementRepresentativeEvent event,
    Emitter<RepresentativeStatementState> emit,
  ) async {
    if (event.representativeId == _representativeId && state.data != null) {
      return;
    }
    _representativeId = event.representativeId;
    await _reload(emit, reset: true);
  }

  Future<void> _onSearch(
    SearchStatementEvent event,
    Emitter<RepresentativeStatementState> emit,
  ) async {
    final search = event.search.trim();
    if (search == _search) return;
    _search = search;
    await _reload(emit, reset: false);
  }

  Future<void> _reload(
    Emitter<RepresentativeStatementState> emit, {
    required bool reset,
  }) async {
    final generation = ++_generation;
    emit(
      reset
          ? const BaseState(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final result = await _dataSource.getStatement(
      representativeId: _representativeId,
      page: const PageParams(pageSize: pageSize),
      search: _search,
    );
    if (generation != _generation) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (statement) => emit(BaseState(status: Status.success, data: statement)),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreStatementEvent event,
    Emitter<RepresentativeStatementState> emit,
  ) async {
    final current = state.data;
    if (current == null ||
        !current.contracts.hasMore ||
        state.status == Status.loading) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(status: Status.isLoadingMore));

    final result = await _dataSource.getStatement(
      representativeId: _representativeId,
      page: PageParams(
        pageIndex: current.contracts.pageIndex + 1,
        pageSize: pageSize,
      ),
      search: _search,
    );
    if (generation != _generation) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.isLoadingMoreFailure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (next) => emit(
        state.copyWith(
          status: Status.success,
          data: (state.data ?? current).appended(next),
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
