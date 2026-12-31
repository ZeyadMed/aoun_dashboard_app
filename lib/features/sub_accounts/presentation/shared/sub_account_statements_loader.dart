import '../../../../core/http/either.dart';
import '../../../../core/http/failure.dart';
import '../../../../core/params/params.dart';
import '../../data/sub_accounts_data_source.dart';
import '../../models/sub_account_model.dart';
import '../../models/sub_account_voucher_model.dart';

/// كشف حساب واحد بكل سنداته.
Future<Either<Failure, SubAccountStatement>> fetchSubAccountStatement(
  SubAccountsDataSource dataSource,
  int subAccountId,
) async {
  SubAccount? account;
  final result = await fetchAllPages<SubAccountVoucher>((page) async {
    final result = await dataSource.getStatement(subAccountId, page: page);
    return result.fold((failure) => Left(failure), (statement) {
      account ??= statement.account;
      return Right(statement.vouchers);
    });
  });
  return result.fold(
    (failure) => Left(failure),
    (vouchers) => Right(
      SubAccountStatement(
        account: account!,
        vouchers: PaginatedResponse(
          pageSize: vouchers.length,
          count: vouchers.length,
          totalPages: 1,
          data: vouchers,
        ),
      ),
    ),
  );
}

/// كشوف [accounts] بنفس الترتيب، 4 طلبات مع بعض بالكتير عشان السيرفر.
///
/// أي كشف يفشل → الكل بيفشل: ملف ناقص حساب أسوأ من رسالة خطأ.
Future<Either<Failure, List<SubAccountStatement>>> fetchSubAccountStatements(
  SubAccountsDataSource dataSource,
  List<SubAccount> accounts,
) async {
  const chunk = 4;
  final statements = <SubAccountStatement>[];
  for (var i = 0; i < accounts.length; i += chunk) {
    final results = await Future.wait([
      for (final account in accounts.skip(i).take(chunk))
        fetchSubAccountStatement(dataSource, account.id),
    ]);
    for (final result in results) {
      final failure = result.fold<Failure?>((f) => f, (s) {
        statements.add(s);
        return null;
      });
      if (failure != null) return Left(failure);
    }
  }
  return Right(statements);
}
