import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../models/treasury_model.dart';
import '../models/treasury_operation_model.dart';
import '../models/treasury_transfer_model.dart';
import 'treasury_response.dart';

/// الخزن وحركاتها والتحويلات بينها.
///
/// كل الطلبات بتعدّي على [GenericDataSource.sendRaw] و[TreasuryResponse]،
/// لأن `treasuries` و`treasuries/{id}` بيرجعوا من غير wrapper والباقي بيه.
/// العمليات (إضافة/تعديل/حذف) بترجع رسالة السيرفر لو موجودة.
abstract interface class TreasuriesDataSource {
  /// كل الخزن من غير pagination ومن غير خزن الأرباح. المندوب بيرجعله خزنه
  /// والخزن المشتركة المفعّلة بس.
  ///
  /// بتُستخدم كمان كمصدر للـ pickers بدل `treasuries/lookup` — نفس الخزن
  /// المسموحة (بعد فلترة `isActive`) ومعاها الرصيد.
  Future<Either<Failure, List<Treasury>>> getTreasuries();

  /// 404 بنص "الخزنة غير موجودة." — والمندوب بياخدها لو الخزنة مش مسموحة ليه.
  Future<Either<Failure, Treasury>> getTreasury(int id);

  Future<Either<Failure, Treasury>> createTreasury(TreasuryFormRequest request);

  Future<Either<Failure, Treasury>> updateTreasury(
    int id,
    TreasuryFormRequest request,
  );

  /// 400 لو عليها حركات أو سندات — البديل إيقافها.
  Future<Either<Failure, String?>> deleteTreasury(int id);

  /// الأحدث الأول. [treasuryId] = `null` → كل الخزن (المسموحة) من غير خزنة
  /// أرباح الشركة.
  Future<Either<Failure, PaginatedResponse<TreasuryOperation>>> getOperations({
    required PageParams page,
    int? treasuryId,
  });

  Future<Either<Failure, String?>> updateOperation(
    int id,
    TreasuryOperationUpdateRequest request,
  );

  /// العملية الأصلية بتتعكس كلها.
  Future<Either<Failure, String?>> deleteOperation(int id);

  Future<Either<Failure, PaginatedResponse<TreasuryTransfer>>> getTransfers({
    required PageParams page,
    TransfersFilter filter = const TransfersFilter(),
  });

  Future<Either<Failure, String?>> createTransfer(
    TreasuryTransferRequest request,
  );

  Future<Either<Failure, String?>> updateTransfer(
    int id,
    TreasuryTransferRequest request,
  );

  Future<Either<Failure, String?>> deleteTransfer(int id);
}

class TreasuriesDataSourceImpl implements TreasuriesDataSource {
  final GenericDataSource genericDataSource;

  TreasuriesDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, List<Treasury>>> getTreasuries() =>
      genericDataSource.sendRaw<List<Treasury>>(
        method: HttpMethod.get,
        endpoint: Endpoints.treasuries,
        parse: (body) => TreasuryResponse.list(
          body,
          Treasury.fromJson,
        ).where((t) => !t.type.isProfits).toList(),
      );

  @override
  Future<Either<Failure, Treasury>> getTreasury(int id) =>
      genericDataSource.sendRaw<Treasury>(
        method: HttpMethod.get,
        endpoint: Endpoints.treasury(id),
        parse: (body) => Treasury.fromJson(TreasuryResponse.object(body)),
      );

  @override
  Future<Either<Failure, Treasury>> createTreasury(
    TreasuryFormRequest request,
  ) => genericDataSource.sendRaw<Treasury>(
    method: HttpMethod.post,
    endpoint: Endpoints.treasuries,
    data: request.toJson(create: true),
    parse: (body) => Treasury.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, Treasury>> updateTreasury(
    int id,
    TreasuryFormRequest request,
  ) => genericDataSource.sendRaw<Treasury>(
    method: HttpMethod.put,
    endpoint: Endpoints.treasury(id),
    data: request.toJson(create: false),
    parse: (body) => Treasury.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, String?>> deleteTreasury(int id) =>
      _action(HttpMethod.delete, Endpoints.treasury(id));

  @override
  Future<Either<Failure, PaginatedResponse<TreasuryOperation>>> getOperations({
    required PageParams page,
    int? treasuryId,
  }) => _page(Endpoints.treasuryOperations, {
    ...page.toJson(),
    'treasuryId': ?treasuryId,
  }, TreasuryOperation.fromJson);

  @override
  Future<Either<Failure, String?>> updateOperation(
    int id,
    TreasuryOperationUpdateRequest request,
  ) => _action(
    HttpMethod.put,
    Endpoints.treasuryOperation(id),
    data: request.toJson(),
  );

  @override
  Future<Either<Failure, String?>> deleteOperation(int id) =>
      _action(HttpMethod.delete, Endpoints.treasuryOperation(id));

  @override
  Future<Either<Failure, PaginatedResponse<TreasuryTransfer>>> getTransfers({
    required PageParams page,
    TransfersFilter filter = const TransfersFilter(),
  }) => _page(Endpoints.treasuryTransfers, {
    ...page.toJson(),
    ...filter.toQuery(),
  }, TreasuryTransfer.fromJson);

  @override
  Future<Either<Failure, String?>> createTransfer(
    TreasuryTransferRequest request,
  ) => _action(
    HttpMethod.post,
    Endpoints.treasuryTransfers,
    data: request.toJson(),
  );

  @override
  Future<Either<Failure, String?>> updateTransfer(
    int id,
    TreasuryTransferRequest request,
  ) => _action(
    HttpMethod.put,
    Endpoints.treasuryTransfer(id),
    data: request.toJson(),
  );

  @override
  Future<Either<Failure, String?>> deleteTransfer(int id) =>
      _action(HttpMethod.delete, Endpoints.treasuryTransfer(id));

  Future<Either<Failure, PaginatedResponse<T>>> _page<T>(
    String endpoint,
    Map<String, dynamic> query,
    T Function(Map<String, dynamic> json) fromJson,
  ) => genericDataSource.sendRaw<PaginatedResponse<T>>(
    method: HttpMethod.get,
    endpoint: endpoint,
    queryParameters: query,
    parse: (body) =>
        PaginatedResponse<T>.fromJson(TreasuryResponse.unwrap(body), fromJson),
  );

  Future<Either<Failure, String?>> _action(
    HttpMethod method,
    String endpoint, {
    Map<String, dynamic>? data,
  }) => genericDataSource.sendRaw<String?>(
    method: method,
    endpoint: endpoint,
    data: data,
    parse: TreasuryResponse.message,
  );
}
