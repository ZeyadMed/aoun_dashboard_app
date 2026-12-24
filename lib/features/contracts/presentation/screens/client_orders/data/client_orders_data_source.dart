import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/http/either.dart';
import '../../../../../../core/http/failure.dart';
import '../../../../../../core/http/http.dart';
import '../../../../../../core/params/params.dart';
import 'client_orders_model_request.dart';

abstract interface class ClientOrdersDataSource {
  /// صفحة من طلبات تطبيق العملاء. السيرفر مش بيفلتر بالحالة، فالتبويبات
  /// بتتفلتر في التطبيق.
  Future<Either<Failure, PaginatedResponse<ClientOrder>>> getOrders({
    required ClientOrdersParams params,
  });

  /// الطلب بيبقى `Rejected`.
  Future<Either<Failure, void>> reject({required int id});

  /// بيعمل عقد لكل صنف وبيرجّع أرقامهم.
  Future<Either<Failure, ConvertOrderResult>> convert({
    required int id,
    required ConvertOrderRequest request,
  });
}

class ClientOrdersDataSourceImpl implements ClientOrdersDataSource {
  final GenericDataSource genericDataSource;

  ClientOrdersDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, PaginatedResponse<ClientOrder>>> getOrders({
    required ClientOrdersParams params,
  }) async {
    final result =
        await genericDataSource.fetchResult<PaginatedResponse<ClientOrder>>(
      endpoint: Endpoints.clientOrders,
      queryParameters: params.toQuery(),
      fromJson: (json) =>
          PaginatedResponse<ClientOrder>.fromJson(json, ClientOrder.fromJson),
    );

    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, void>> reject({required int id}) async {
    final result = await genericDataSource.postData<Null>(
      endpoint: Endpoints.clientOrderReject(id),
    );

    return result.fold((fail) => Left(fail), (_) => const Right(null));
  }

  @override
  Future<Either<Failure, ConvertOrderResult>> convert({
    required int id,
    required ConvertOrderRequest request,
  }) async {
    final result = await genericDataSource.postData<ConvertOrderResult>(
      endpoint: Endpoints.clientOrderConvert(id),
      data: request.toJson(),
      fromJson: (json) =>
          ConvertOrderResult.fromJson(AppJson.map(json) ?? const {}),
    );

    return result.fold((fail) => Left(fail), (res) => Right(res));
  }
}
