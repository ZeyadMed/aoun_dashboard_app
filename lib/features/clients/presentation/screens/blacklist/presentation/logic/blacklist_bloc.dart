import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/params/params.dart';
import '../../data/blacklist_data_source.dart';
import '../../data/blacklist_model_request.dart';
import 'blacklist_event.dart';

export 'blacklist_event.dart';

typedef BlacklistState = BaseState<PaginatedResponse<BlacklistClient>>;

/// بلوك القائمة السوداء: بحث وتحميل صفحات.
class BlacklistBloc extends Bloc<BlacklistEvent, BlacklistState> {
  final BlacklistDataSource _dataSource;

  BlacklistParams _params = const BlacklistParams();

  /// انظر الشرح في `ClientsListBloc._generation`.
  int _generation = 0;

  BlacklistBloc(this._dataSource) : super(const BaseState()) {
    on<LoadBlacklistEvent>(
      (event, emit) => _reload(emit, keepItems: !event.reset),
      transformer: restartable(),
    );
    on<LoadMoreBlacklistEvent>(_onLoadMore, transformer: droppable());
    on<SearchBlacklistEvent>(
      _onSearch,
      transformer: debounce(const Duration(milliseconds: 400)),
    );
  }

  BlacklistParams get params => _params;

  bool get hasMore => state.data?.hasMore ?? false;

  Future<void> _onSearch(
    SearchBlacklistEvent event,
    Emitter<BlacklistState> emit,
  ) async {
    final search = event.search.trim();
    if (search == _params.search) return;

    _params = _params.copyWith(search: search);
    await _reload(emit, keepItems: false);
  }

  Future<void> _reload(
    Emitter<BlacklistState> emit, {
    required bool keepItems,
  }) async {
    final generation = ++_generation;
    _params = _params.copyWith(page: _params.page.copyWith(pageIndex: 1));

    emit(
      state.copyWith(
        status: Status.loading,
        data: keepItems
            ? state.data
            : const PaginatedResponse<BlacklistClient>(),
      ),
    );

    final result = await _dataSource.getBlacklist(params: _params);
    if (generation != _generation) return;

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

  Future<void> _onLoadMore(
    LoadMoreBlacklistEvent event,
    Emitter<BlacklistState> emit,
  ) async {
    final current = state.data;
    if (current == null ||
        !current.hasMore ||
        state.status == Status.loading) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(status: Status.isLoadingMore));

    final next = _params.copyWith(
      page: _params.page.copyWith(pageIndex: current.pageIndex + 1),
    );
    final result = await _dataSource.getBlacklist(params: next);
    if (generation != _generation) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.isLoadingMoreFailure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (data) {
        _params = next;
        emit(
          state.copyWith(
            status: Status.success,
            data: current.appended(data, keyOf: (c) => c.id),
          ),
        );
      },
    );
  }
}
