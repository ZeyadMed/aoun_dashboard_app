import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/params/params.dart';
import '../models/finance_entry_model.dart';
import 'treasury_response.dart';

/// المصروفات والإيرادات — نفس الـ API بالظبط، والفرق في [FinanceKind].
abstract interface class FinanceDataSource {
  /// الأحدث الأول. `summary` إجمالي الكل ومش بيتأثر بالفلاتر.
  Future<Either<Failure, FinanceEntriesPage>> getEntries(
    FinanceKind kind, {
    required PageParams page,
    FinanceFilter filter = const FinanceFilter(),
  });

  Future<Either<Failure, String?>> createEntry(
    FinanceKind kind,
    FinanceEntryRequest request,
  );

  Future<Either<Failure, String?>> updateEntry(
    FinanceKind kind,
    int id,
    FinanceEntryRequest request,
  );

  Future<Either<Failure, String?>> deleteEntry(FinanceKind kind, int id);
}

class FinanceDataSourceImpl implements FinanceDataSource {
  final GenericDataSource genericDataSource;

  FinanceDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, FinanceEntriesPage>> getEntries(
    FinanceKind kind, {
    required PageParams page,
    FinanceFilter filter = const FinanceFilter(),
  }) => genericDataSource.sendRaw<FinanceEntriesPage>(
    method: HttpMethod.get,
    endpoint: kind.listEndpoint,
    queryParameters: {...page.toJson(), ...filter.toQuery()},
    parse: (body) => FinanceEntriesPage.fromJson(TreasuryResponse.object(body)),
  );

  @override
  Future<Either<Failure, String?>> createEntry(
    FinanceKind kind,
    FinanceEntryRequest request,
  ) => _action(HttpMethod.post, kind.listEndpoint, data: request.toJson());

  @override
  Future<Either<Failure, String?>> updateEntry(
    FinanceKind kind,
    int id,
    FinanceEntryRequest request,
  ) => _action(HttpMethod.put, kind.itemEndpoint(id), data: request.toJson());

  @override
  Future<Either<Failure, String?>> deleteEntry(FinanceKind kind, int id) =>
      _action(HttpMethod.delete, kind.itemEndpoint(id));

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
