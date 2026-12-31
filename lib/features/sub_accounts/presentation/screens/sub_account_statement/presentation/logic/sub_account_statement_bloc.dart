import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';
import '../../../../../data/sub_accounts_data_source.dart';
import '../../../../../models/sub_account_change.dart';
import '../../../../../models/sub_account_model.dart';
import '../../../../../models/sub_account_voucher_model.dart';
import '../../../../shared/sub_account_statements_loader.dart';

export '../../../../../../representatives/presentation/shared/logic/paged_search_bloc.dart';

/// كشف حساب فرعي: الصفحات على السندات، و[account] (الـ Header) بييجي مع
/// أول صفحة وبيتحدّث قبل ما الـ state الجديدة تطلع.
///
/// بعد أي عملية في الموديول الكشف كله بيتحمّل من جديد (`balanceAfter`
/// بيتحسب من الأول لو سند قديم اتعدّل).
class SubAccountStatementBloc extends PagedSearchBloc<SubAccountVoucher> {
  final SubAccountsDataSource _dataSource;
  final int subAccountId;

  SubAccountStatementBloc(
    this._dataSource,
    SubAccountChangeNotifier changes, {
    required this.subAccountId,
    SubAccount? initial,
  }) : _account = initial,
       super(refreshOn: changes.changes);

  SubAccount? _account;

  /// `null` لحد ما أول صفحة توصل (لو الشاشة اتفتحت من غير الحساب).
  SubAccount? get account => _account;

  @override
  Future<Either<Failure, PaginatedResponse<SubAccountVoucher>>> fetch(
    PageParams page,
    String search,
  ) async {
    final result = await _dataSource.getStatement(subAccountId, page: page);
    return result.fold((failure) => Left(failure), (statement) {
      _account = statement.account;
      return Right(statement.vouchers);
    });
  }

  /// الكشف بكل سنداته — لملف المشاركة.
  Future<Either<Failure, SubAccountStatement>> fetchAll() =>
      fetchSubAccountStatement(_dataSource, subAccountId);

  @override
  Object? keyOf(SubAccountVoucher item) => item.id;
}
