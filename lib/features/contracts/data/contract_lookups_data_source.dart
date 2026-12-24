import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../models/lookup_models.dart';

/// القوايم المنسدلة في فورم العقد وتحويل طلب العميل.
///
/// كلها محتاجة `Clients.FullAccess`. النتيجة بتتخزّن في الذاكرة طول
/// الجلسة (الـ data source مسجّل `registerLazySingleton`)، و`refresh: true`
/// بيجيبها من السيرفر تاني (السحب للتحديث).
abstract interface class ContractLookupsDataSource {
  /// المنتجات النشطة بس.
  Future<Either<Failure, List<LookupItem>>> products({bool refresh = false});

  Future<Either<Failure, List<LookupItem>>> warehouses({bool refresh = false});

  /// من غير خزن الأرباح. المندوب بيشوف خزنه والخزن المشتركة بس.
  Future<Either<Failure, List<TreasuryLookup>>> treasuries({
    bool refresh = false,
  });

  /// للأدمن: "الإدارة" (id = 0) في أول الليستة. للمندوب: نفسه بس.
  Future<Either<Failure, List<LookupItem>>> representatives({
    bool refresh = false,
  });

  /// للعقد المباشر.
  Future<Either<Failure, List<LookupItem>>> suppliers({bool refresh = false});

  /// بيفضّي الكاش — لازم يتنادى عند تسجيل الخروج، لأن الخزن والمناديب
  /// بتختلف من مستخدم للتاني.
  void clearCache();
}

class ContractLookupsDataSourceImpl implements ContractLookupsDataSource {
  final GenericDataSource genericDataSource;

  ContractLookupsDataSourceImpl(this.genericDataSource);

  final Map<LookupType, List<Object>> _cache = {};

  @override
  Future<Either<Failure, List<LookupItem>>> products({bool refresh = false}) =>
      _items(LookupType.products, Endpoints.productsLookup, refresh: refresh);

  /// ⚠️ `warehouses/lookup` فيها الموقوفة ومن غير `isActive`، فبتتقارن
  /// بـ `GET warehouses` وبيتعلّم على الموقوف (`isActive: false`) عشان
  /// يتشال من اختيارات الإضافة. لو `GET warehouses` فشل (صلاحية مثلاً)
  /// القايمة بترجع زي ما هي. للمندوب `GET warehouses` متفلتر على نشاطه، فالـ
  /// موقوف اللي ملوش فيه حركة بيفضل ظاهر.
  @override
  Future<Either<Failure, List<LookupItem>>> warehouses({
    bool refresh = false,
  }) =>
      _cached(
        LookupType.warehouses,
        refresh: refresh,
        request: () async {
          final (lookup, all) = await (
            genericDataSource.fetchData<LookupItem>(
              endpoint: Endpoints.warehousesLookup,
              fromJson: (json) => LookupItem.fromJson(_asMap(json)),
            ),
            genericDataSource.sendRaw<Set<int>>(
              method: HttpMethod.get,
              endpoint: Endpoints.warehouses,
              parse: (body) => {
                for (final w in AppJson.list(
                  body['data'] is List ? body['data'] : const [],
                  (json) => json,
                ))
                  if (AppJson.toBool(w['isActive']) == false)
                    AppJson.toInt(w['id']) ?? 0,
              },
            ),
          ).wait;
          final inactive = all.fold((_) => const <int>{}, (ids) => ids);
          return lookup.fold(
            (failure) => Left(failure),
            (list) => Right([
              for (final item in list)
                inactive.contains(item.id)
                    ? item.copyWith(isActive: false)
                    : item,
            ]),
          );
        },
      );

  @override
  Future<Either<Failure, List<TreasuryLookup>>> treasuries({
    bool refresh = false,
  }) =>
      _cached(
        LookupType.treasuries,
        refresh: refresh,
        request: () => genericDataSource.fetchData<TreasuryLookup>(
          endpoint: Endpoints.treasuriesLookup,
          fromJson: (json) => TreasuryLookup.fromJson(_asMap(json)),
        ),
      );

  @override
  Future<Either<Failure, List<LookupItem>>> representatives({
    bool refresh = false,
  }) =>
      _items(
        LookupType.representatives,
        Endpoints.representativesLookup,
        query: const {'includeManagement': true},
        refresh: refresh,
      );

  @override
  Future<Either<Failure, List<LookupItem>>> suppliers({bool refresh = false}) =>
      _items(LookupType.suppliers, Endpoints.suppliersLookup, refresh: refresh);

  @override
  void clearCache() => _cache.clear();

  Future<Either<Failure, List<LookupItem>>> _items(
    LookupType type,
    String endpoint, {
    required bool refresh,
    Map<String, dynamic>? query,
  }) =>
      _cached(
        type,
        refresh: refresh,
        request: () => genericDataSource.fetchData<LookupItem>(
          endpoint: endpoint,
          queryParameters: query,
          fromJson: (json) => LookupItem.fromJson(_asMap(json)),
        ),
      );

  /// بيرجّع من الكاش لو موجود، وإلا بيطلب ويخزّن النتيجة الناجحة بس.
  Future<Either<Failure, List<T>>> _cached<T extends Object>(
    LookupType type, {
    required bool refresh,
    required Future<Either<Failure, List<T>>> Function() request,
  }) async {
    final cached = _cache[type];
    if (!refresh && cached != null) return Right(cached.cast<T>());

    final result = await request();
    result.fold((_) {}, (list) => _cache[type] = list);
    return result;
  }

  static Map<String, dynamic> _asMap(dynamic json) =>
      AppJson.map(json) ?? const {};
}
