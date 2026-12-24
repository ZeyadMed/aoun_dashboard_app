import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/http/either.dart';
import '../../../../../../core/http/failure.dart';
import '../../../../../../core/http/http.dart';
import 'clients_list_model_request.dart';

abstract interface class ClientsListDataSource {
  /// بتجيب صفحة من ليستة العملاء مع عدّاد المتأخرين الكلي.
  Future<Either<Failure, ClientsListResponse>> getClients({
    required ClientsListParams params,
  });
}

class ClientsListDataSourceImpl implements ClientsListDataSource {
  final GenericDataSource genericDataSource;

  ClientsListDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, ClientsListResponse>> getClients({
    required ClientsListParams params,
  }) async {
    final result = await genericDataSource.fetchResult<ClientsListResponse>(
      endpoint: Endpoints.clients,
      queryParameters: params.toQuery(),
      fromJson: (json) => json is Map
          ? ClientsListResponse.fromJson(Map<String, dynamic>.from(json))
          : const ClientsListResponse(),
    );

    return result.fold((fail) => Left(fail), (res) => Right(res));
  }
}
