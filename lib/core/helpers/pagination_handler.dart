part of "helpers.dart";

/// بتتولى منطق الـ pagination (الصفحات، الكاش، hasMoreData) من غير ما
/// تلمس الـ Bloc مباشرة.
///
/// الـ `emit` بتاع Bloc محمي (protected) ومينفعش يتنادى من بره، فالـ handler
/// بيبلّغ الحالة عن طريق [onState] والـ Bloc هو اللي بيعمل الـ emit بنفسه:
///
/// ```dart
/// class OrdersBloc extends Bloc<OrdersEvent, BaseState<Order>> {
///   late final _pagination = PaginationHandler<Order>(
///     currentState: () => state,
///     onState: emit,          // جوه الـ Bloc، فده مسموح
///   );
/// }
/// ```
class PaginationHandler<T> {
  bool isLoadingMore = false;
  bool hasMoreData = true;
  int currentPage = 1;
  final int pageSize;
  List<T> items = [];

  /// بترجّع آخر state للـ Bloc.
  final BaseState<T> Function() currentState;

  /// بيستقبل الـ state الجديدة — الـ Bloc بيمرّر `emit` هنا.
  final void Function(BaseState<T> state) onState;

  final String? cacheKey;

  PaginationHandler({
    required this.currentState,
    required this.onState,
    this.cacheKey,
    this.pageSize = 15,
  });

  void _emit(BaseState<T> state) => onState(state);

  Future<void> loadFirstPage(PaginateFunc<T> fetchFunction,
      {Map<String, dynamic>? params, String? cacheKey}) async {
    _emit(currentState().copyWith(status: Status.loading));
    items.clear();
    currentPage = 1;
    isLoadingMore = false;
    hasMoreData = true;

    final result = await fetchFunction(currentPage, pageSize, params);
    await result.fold((failure) async {
      // On failure, load from cache if available
      if(cacheKey != null){
        final cached = await getIt<IPaginatedCache<T>>().getCachedPage(cacheKey: cacheKey);
        if (cached.isNotEmpty) {
          items = cached;
          _emit(currentState()
              .copyWith(status: Status.success, items: List.from(items)));
        }
      }
     else {
        _emit(currentState()
            .copyWith(status: Status.failure, errorMessage: failure.message));
      }
    }, (data) async {
      items.addAll(data);
      if (cacheKey != null) {
        await getIt<IPaginatedCache<T>>().cachePage(items,
            cacheKey: cacheKey); // Cache the first page
      }
      if (data.length >= pageSize) {
        currentPage++;
      } else {
        hasMoreData = false;
      }
      _emit(
          currentState().copyWith(status: Status.success, items: List.from(items)));
    });
  }

  Future<void> fetchData(PaginateFunc<T> fetchFunction,
      {Map<String, dynamic>? params}) async {
    if (!hasMoreData || isLoadingMore) {
      logger(
          'Not loading more - hasMoreData: $hasMoreData, isLoadingMore: $isLoadingMore');
      return;
    }

    isLoadingMore = true;
    if (currentPage > 1) {
      _emit(currentState().copyWith(status: Status.isLoadingMore));
    }

    final result = await fetchFunction(currentPage, pageSize,
        params?..removeWhere((key, value) => value == null || value == ''));
    await result.fold(
          (failure) async {
        isLoadingMore = false;
        _emit(currentState()
            .copyWith(status: Status.failure, errorMessage: failure.message));
      },
          (data) async {
        items.addAll(data);
        if (data.length >= pageSize) {
          currentPage++;
          loggerFatal('Loaded more data, currentPage: $currentPage');
        } else {
          hasMoreData = false;
          loggerFatal('No more data to load');
        }
        isLoadingMore = false;
        _emit(currentState()
            .copyWith(status: Status.success, items: List.from(items)));
      },
    );
  }
}

typedef PaginateFunc<T> = Future<Either<Failure, List<T>>>
Function(int page, int limit, [Map<String, dynamic>? params]);