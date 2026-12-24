import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/http/either.dart';
import '../../../../../../core/http/failure.dart';
import '../../../../../../core/http/http.dart';
import '../../../../../../core/params/params.dart';
import 'blacklist_model_request.dart';

abstract interface class BlacklistDataSource {
  /// صفحة من العملاء المتعثرين، مرتبة أبجدياً.
  ///
  /// ⚠️ الـ endpoint ده مش بيتفلتر للمندوب حالياً — الشاشة بتتخفي عنه.
  Future<Either<Failure, PaginatedResponse<BlacklistClient>>> getBlacklist({
    required BlacklistParams params,
  });
}

class BlacklistDataSourceImpl implements BlacklistDataSource {
  final GenericDataSource genericDataSource;

  BlacklistDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, PaginatedResponse<BlacklistClient>>> getBlacklist({
    required BlacklistParams params,
  }) async {
    final result =
        await genericDataSource.fetchResult<PaginatedResponse<BlacklistClient>>(
      endpoint: Endpoints.clientsBlacklist,
      queryParameters: params.toQuery(),
      fromJson: (json) => PaginatedResponse<BlacklistClient>.fromJson(
        json,
        BlacklistClient.fromJson,
      ),
    );

    return result.fold((fail) => Left(fail), (res) => Right(res));
  }
}
