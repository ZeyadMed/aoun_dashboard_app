import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/http/either.dart';
import '../../../../../../core/http/failure.dart';
import '../../../../../../core/http/http.dart';
import 'balance_check_model_request.dart';

abstract interface class BalanceCheckDataSource {
  /// تقيل على السيرفر — بيتنادى من شاشة فحص التوازن بس. 403 للمندوب.
  Future<Either<Failure, BalanceCheck>> getBalanceCheck();
}

class BalanceCheckDataSourceImpl implements BalanceCheckDataSource {
  final GenericDataSource genericDataSource;

  BalanceCheckDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, BalanceCheck>> getBalanceCheck() async {
    final result = await genericDataSource.fetchResult<BalanceCheck>(
      endpoint: Endpoints.balanceCheck,
      fromJson: (json) => json is Map
          ? BalanceCheck.fromJson(Map<String, dynamic>.from(json))
          : const BalanceCheck(),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }
}
