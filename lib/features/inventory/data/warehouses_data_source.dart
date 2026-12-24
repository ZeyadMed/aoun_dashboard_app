import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../../treasury/data/treasury_response.dart';
import '../models/inventory_model.dart';
import '../models/stock_alert_model.dart';
import '../models/warehouse_model.dart';

/// المخازن: الملخص، والإضافة والتعديل والحذف، والجرد وإجمالياته،
/// والتنبيهات.
///
/// الردود بتتقري بـ [TreasuryResponse] عشان تقبل الشكلين (بالـ wrapper
/// `{statusCode, message, data}` أو من غيره).
///
/// ⚠️ `warehouses/lookup` في `ContractLookupsDataSource.warehouses` (متخزّن
/// في الكاش) — متعملهوش هنا تاني.
abstract interface class WarehousesDataSource {
  /// المندوب: المخازن اللي فيها حركة من عقوده أو فواتيره بس.
  Future<Either<Failure, List<WarehouseSummary>>> getSummary();

  /// كل المخازن من غير أرقام (للمندوب: نفس فلتر الملخص).
  Future<Either<Failure, List<Warehouse>>> getWarehouses();

  /// 404 "المخزن غير موجود" (أو المندوب ملوش حركات فيه).
  Future<Either<Failure, Warehouse>> getWarehouse(int id);

  /// 400 "اسم المخزن مطلوب." لو الاسم فاضي.
  Future<Either<Failure, Warehouse>> createWarehouse(
    WarehouseFormRequest request,
  );

  /// ⚠️ بيستبدل المخزن كله — [request] لازم يبقى فيه التلات حقول.
  Future<Either<Failure, Warehouse>> updateWarehouse(
    int id,
    WarehouseFormRequest request,
  );

  /// 409 لأي مخزن اتستخدم قبل كده (`ValidationFailure.isConflict`).
  Future<Either<Failure, String?>> deleteWarehouse(int id);

  /// 404 "المخزن غير موجود." لو `warehouseId` مش موجود أو مش من مخازن
  /// المندوب.
  Future<Either<Failure, PaginatedResponse<InventoryRow>>> getInventory({
    required PageParams page,
    InventoryFilter filter = const InventoryFilter(),
    String search = '',
  });

  Future<Either<Failure, InventoryTotalsResponse>> getInventoryTotals({
    InventoryFilter filter = const InventoryFilter(),
    String search = '',
  });

  /// [level] = `null` → كل المنتجات النشطة ومعاهم الكافي.
  Future<Either<Failure, StockAlertsResponse>> getAlerts({StockLevel? level});
}

class WarehousesDataSourceImpl implements WarehousesDataSource {
  final GenericDataSource genericDataSource;

  WarehousesDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, List<WarehouseSummary>>> getSummary() =>
      genericDataSource.sendRaw<List<WarehouseSummary>>(
        method: HttpMethod.get,
        endpoint: Endpoints.warehousesSummary,
        parse: (body) => TreasuryResponse.list(body, WarehouseSummary.fromJson),
      );

  @override
  Future<Either<Failure, List<Warehouse>>> getWarehouses() =>
      genericDataSource.sendRaw<List<Warehouse>>(
        method: HttpMethod.get,
        endpoint: Endpoints.warehouses,
        parse: (body) => TreasuryResponse.list(body, Warehouse.fromJson),
      );

  @override
  Future<Either<Failure, Warehouse>> getWarehouse(int id) =>
      genericDataSource.sendRaw<Warehouse>(
        method: HttpMethod.get,
        endpoint: Endpoints.warehouse(id),
        parse: (body) => Warehouse.fromJson(TreasuryResponse.object(body)),
      );

  @override
  Future<Either<Failure, Warehouse>> createWarehouse(
    WarehouseFormRequest request,
  ) => genericDataSource.sendRaw<Warehouse>(
    method: HttpMethod.post,
    endpoint: Endpoints.warehouses,
    data: request.toJson(),
    parse: (body) => Warehouse.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, Warehouse>> updateWarehouse(
    int id,
    WarehouseFormRequest request,
  ) => genericDataSource.sendRaw<Warehouse>(
    method: HttpMethod.put,
    endpoint: Endpoints.warehouse(id),
    data: request.toJson(),
    // لو الرد فاضي، المخزن زي ما اتبعت.
    parse: (body) {
      final json = TreasuryResponse.object(body);
      if (!json.containsKey('id')) {
        return Warehouse(
          id: id,
          name: request.name.trim(),
          location: request.location.trim().isEmpty
              ? null
              : request.location.trim(),
          isActive: request.isActive,
        );
      }
      return Warehouse.fromJson(json);
    },
  );

  @override
  Future<Either<Failure, String?>> deleteWarehouse(int id) =>
      genericDataSource.sendRaw<String?>(
        method: HttpMethod.delete,
        endpoint: Endpoints.warehouse(id),
        parse: TreasuryResponse.message,
      );

  @override
  Future<Either<Failure, PaginatedResponse<InventoryRow>>> getInventory({
    required PageParams page,
    InventoryFilter filter = const InventoryFilter(),
    String search = '',
  }) => genericDataSource.sendRaw<PaginatedResponse<InventoryRow>>(
    method: HttpMethod.get,
    endpoint: Endpoints.warehousesInventory,
    queryParameters: {
      ...page.toJson(),
      ...filter.toQuery(search: search),
    },
    parse: (body) => PaginatedResponse<InventoryRow>.fromJson(
      TreasuryResponse.unwrap(body),
      InventoryRow.fromJson,
    ),
  );

  @override
  Future<Either<Failure, InventoryTotalsResponse>> getInventoryTotals({
    InventoryFilter filter = const InventoryFilter(),
    String search = '',
  }) => genericDataSource.sendRaw<InventoryTotalsResponse>(
    method: HttpMethod.get,
    endpoint: Endpoints.warehousesInventoryTotals,
    queryParameters: filter.toQuery(search: search),
    parse: (body) =>
        InventoryTotalsResponse.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, StockAlertsResponse>> getAlerts({StockLevel? level}) =>
      genericDataSource.sendRaw<StockAlertsResponse>(
        method: HttpMethod.get,
        endpoint: Endpoints.inventoryAlerts,
        queryParameters: {'level': ?level?.apiValue},
        parse: (body) =>
            StockAlertsResponse.fromJson(TreasuryResponse.object(body)),
      );
}
