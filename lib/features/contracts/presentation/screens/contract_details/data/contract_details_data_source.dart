import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/http/either.dart';
import '../../../../../../core/http/failure.dart';
import '../../../../../../core/http/http.dart';
import '../../../../models/contract_details_model.dart';

abstract interface class ContractDetailsDataSource {
  /// العقد كامل: الأصناف، الملخص، جدول الأقساط، والدفعات.
  Future<Either<Failure, ContractDetails>> getDetails({required int id});

  /// بيرجّع البضاعة للمخزن، ويرد المقدم من الخزنة، ويمسح الجدول.
  ///
  /// بيفشل (400) لو العقد ملغي بالفعل أو اتحصّل فيه أقساط.
  Future<Either<Failure, void>> cancel({required int id});

  /// حذف نهائي — لازم العقد يكون ملغي. بيحذف فاتورة المورد المرتبطة كمان.
  Future<Either<Failure, void>> delete({required int id});
}

class ContractDetailsDataSourceImpl implements ContractDetailsDataSource {
  final GenericDataSource genericDataSource;

  ContractDetailsDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, ContractDetails>> getDetails({required int id}) async {
    final result = await genericDataSource.fetchResult<ContractDetails>(
      endpoint: Endpoints.contractDetails(id),
      fromJson: (json) => ContractDetails.fromJson(AppJson.map(json) ?? {}),
    );

    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, void>> cancel({required int id}) async {
    final result = await genericDataSource.postData<Null>(
      endpoint: Endpoints.contractCancel(id),
    );

    return result.fold((fail) => Left(fail), (_) => const Right(null));
  }

  @override
  Future<Either<Failure, void>> delete({required int id}) async {
    final result = await genericDataSource.deleteData<Null>(
      endpoint: Endpoints.contract(id),
    );

    return result.fold((fail) => Left(fail), (_) => const Right(null));
  }
}
