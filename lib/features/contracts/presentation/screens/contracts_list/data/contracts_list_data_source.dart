import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/http/either.dart';
import '../../../../../../core/http/failure.dart';
import '../../../../../../core/http/http.dart';
import '../../../../../../core/params/params.dart';
import 'contracts_list_model_request.dart';

abstract interface class ContractsListDataSource {
  /// صفحة من ليستة المبيعات بالبحث والفلاتر.
  Future<Either<Failure, PaginatedResponse<ContractListItem>>> getContracts({
    required ContractsListParams params,
  });
}

class ContractsListDataSourceImpl implements ContractsListDataSource {
  final GenericDataSource genericDataSource;

  ContractsListDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, PaginatedResponse<ContractListItem>>> getContracts({
    required ContractsListParams params,
  }) async {
    final result = await genericDataSource
        .fetchResult<PaginatedResponse<ContractListItem>>(
      endpoint: Endpoints.contracts,
      queryParameters: params.toQuery(),
      fromJson: (json) => PaginatedResponse<ContractListItem>.fromJson(
        json,
        ContractListItem.fromJson,
      ),
    );

    return result.fold((fail) => Left(fail), (res) => Right(res));
  }
}
