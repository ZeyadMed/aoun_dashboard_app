import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/http/either.dart';
import '../../../../../../core/http/failure.dart';
import '../../../../../../core/http/http.dart';
import 'contract_form_model_request.dart';

abstract interface class ContractFormDataSource {
  /// `POST /contracts` أو `POST /contracts/direct` حسب
  /// [ContractFormRequest.isDirect].
  Future<Either<Failure, ContractSaveResult>> create(
    ContractFormRequest request,
  );

  /// `PUT /contracts/{id}` أو `PUT /contracts/direct/{id}`.
  ///
  /// السيرفر بيرجّع المخزون والمقدم القديم تلقائياً قبل ما يطبّق التعديل.
  Future<Either<Failure, ContractSaveResult>> update(
    int id,
    ContractFormRequest request,
  );
}

class ContractFormDataSourceImpl implements ContractFormDataSource {
  final GenericDataSource genericDataSource;

  ContractFormDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, ContractSaveResult>> create(
    ContractFormRequest request,
  ) async {
    final result = await genericDataSource.postData<ContractSaveResult>(
      endpoint:
          request.isDirect ? Endpoints.directContracts : Endpoints.contracts,
      data: request.toJson(),
      fromJson: _parse,
    );

    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, ContractSaveResult>> update(
    int id,
    ContractFormRequest request,
  ) async {
    final result = await genericDataSource.updateData<ContractSaveResult>(
      endpoint: request.isDirect
          ? Endpoints.directContract(id)
          : Endpoints.contract(id),
      data: request.toJson(),
      fromJson: _parse,
    );

    return result.fold(
      (fail) => Left(fail),
      // رقم العقد معروف في التعديل حتى لو الرد مرجّعهوش.
      (res) => Right(res.id == 0 ? res.copyWith(id: id) : res),
    );
  }

  static ContractSaveResult _parse(dynamic json) =>
      ContractSaveResult.fromJson(AppJson.map(json) ?? const {});
}
