import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/http/either.dart';
import '../../../../../../core/http/failure.dart';
import '../../../../../../core/http/http.dart';
import 'client_details_model_request.dart';

abstract interface class ClientDetailsDataSource {
  Future<Either<Failure, ClientDetailsResponse>> getDetails({required int id});

  /// كشف حساب مختصر لعقد. من غير [contractId] السيرفر بيختار أحدث عقد.
  ///
  /// بترجع `Right(null)` لو العميل ملهوش عقود (السيرفر بيرد 404) —
  /// دي حالة فاضية مش خطأ.
  Future<Either<Failure, ClientStatement?>> getStatement({
    required int clientId,
    int? contractId,
  });

  Future<Either<Failure, ClientContractsResponse>> getContracts({
    required int clientId,
    required ClientContractsParams params,
  });

  /// بتبدّل حالة التفعيل وبترجع الحالة الجديدة.
  Future<Either<Failure, bool>> toggleActive({required int id});

  /// بتفشل (400) لو العميل عنده عقود أو طلبات.
  Future<Either<Failure, void>> deleteClient({required int id});

  Future<Either<Failure, void>> changePassword({
    required int id,
    required String newPassword,
  });
}

class ClientDetailsDataSourceImpl implements ClientDetailsDataSource {
  final GenericDataSource genericDataSource;

  ClientDetailsDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, ClientDetailsResponse>> getDetails({
    required int id,
  }) async {
    final result = await genericDataSource.fetchResult<ClientDetailsResponse>(
      endpoint: Endpoints.clientDetails(id),
      fromJson: (json) => ClientDetailsResponse.fromJson(
        json is Map ? Map<String, dynamic>.from(json) : const {},
      ),
    );

    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, ClientStatement?>> getStatement({
    required int clientId,
    int? contractId,
  }) async {
    final result = await genericDataSource.fetchResult<ClientStatement>(
      endpoint: Endpoints.clientStatement(clientId),
      queryParameters: {'contractId': ?contractId},
      fromJson: (json) => ClientStatement.fromJson(
        json is Map ? Map<String, dynamic>.from(json) : const {},
      ),
    );

    return result.fold(
      // "لا توجد عقود لهذا العميل." → حالة فاضية.
      (fail) => fail is NotFoundFailure ? const Right(null) : Left(fail),
      (res) => Right(res),
    );
  }

  @override
  Future<Either<Failure, ClientContractsResponse>> getContracts({
    required int clientId,
    required ClientContractsParams params,
  }) async {
    final result = await genericDataSource.fetchResult<ClientContractsResponse>(
      endpoint: Endpoints.clientContracts(clientId),
      queryParameters: params.toQuery(),
      fromJson: (json) => ClientContractsResponse.fromJson(
        json is Map ? Map<String, dynamic>.from(json) : const {},
      ),
    );

    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, bool>> toggleActive({required int id}) async {
    final result = await genericDataSource.updateData<Map<String, dynamic>>(
      endpoint: Endpoints.clientToggleActive(id),
      fromJson: (json) =>
          json is Map ? Map<String, dynamic>.from(json) : <String, dynamic>{},
    );

    return result.fold(
      (fail) => Left(fail),
      // السيرفر بيرجع { id, isActive } بالحالة الجديدة.
      (json) {
        final isActive = json['isActive'];
        if (isActive is bool) return Right(isActive);
        return Left(ParsingFailure(message: 'isActive missing: $json'));
      },
    );
  }

  @override
  Future<Either<Failure, void>> deleteClient({required int id}) async {
    final result = await genericDataSource.deleteData<Null>(
      endpoint: Endpoints.clientDetails(id),
    );

    return result.fold((fail) => Left(fail), (_) => const Right(null));
  }

  @override
  Future<Either<Failure, void>> changePassword({
    required int id,
    required String newPassword,
  }) async {
    final result = await genericDataSource.updateData<Null>(
      endpoint: Endpoints.clientPassword(id),
      data: {'newPassword': newPassword},
    );

    return result.fold((fail) => Left(fail), (_) => const Right(null));
  }
}
