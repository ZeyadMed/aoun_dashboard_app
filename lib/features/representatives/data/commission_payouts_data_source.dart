import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../models/commission_payout_model.dart';

/// صرف العمولات وسجلها، وطلبات المناديب.
abstract interface class CommissionPayoutsDataSource {
  /// بيعمل سند صرف `PAY-COMM-...` وبيخصم المبلغ من [CommissionPayoutRequest.treasuryId].
  Future<Either<Failure, CommissionPayoutResult>> payCommission(
    int representativeId,
    CommissionPayoutRequest request,
  );

  /// بيرجّع أثر السند القديم ويطبّق الجديد. الحد الأقصى بيتحسب من غير
  /// السند ده نفسه.
  Future<Either<Failure, Null>> updatePayout(
    int voucherId,
    CommissionPayoutRequest request,
  );

  /// المبلغ بيرجع للخزنة.
  Future<Either<Failure, Null>> deletePayout(int voucherId);

  /// [search] باسم المندوب أو موبايله. المحاسب بياخد 403.
  Future<Either<Failure, PaginatedResponse<CommissionPayout>>> getPayouts({
    required PageParams page,
    String search = '',
  });

  /// [search] باسم المندوب. المندوب بيرجعله طلباته هو بس.
  Future<Either<Failure, PaginatedResponse<RepresentativeRequest>>>
      getRequests({required PageParams page, String search = ''});
}

class CommissionPayoutsDataSourceImpl implements CommissionPayoutsDataSource {
  final GenericDataSource genericDataSource;

  CommissionPayoutsDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, CommissionPayoutResult>> payCommission(
    int representativeId,
    CommissionPayoutRequest request,
  ) async {
    final result = await genericDataSource.postData<CommissionPayoutResult>(
      endpoint: Endpoints.representativeCommissionPayout(representativeId),
      data: request.toJson(),
      fromJson: (json) =>
          CommissionPayoutResult.fromJson(AppJson.map(json) ?? const {}),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, Null>> updatePayout(
    int voucherId,
    CommissionPayoutRequest request,
  ) async {
    final result = await genericDataSource.updateData<Null>(
      endpoint: Endpoints.commissionPayout(voucherId),
      data: request.toJson(),
    );
    return result.fold((fail) => Left(fail), (_) => const Right(null));
  }

  @override
  Future<Either<Failure, Null>> deletePayout(int voucherId) async {
    final result = await genericDataSource.deleteData<Null>(
      endpoint: Endpoints.commissionPayout(voucherId),
    );
    return result.fold((fail) => Left(fail), (_) => const Right(null));
  }

  @override
  Future<Either<Failure, PaginatedResponse<CommissionPayout>>> getPayouts({
    required PageParams page,
    String search = '',
  }) =>
      _page(
        Endpoints.commissionPayouts,
        page,
        search,
        CommissionPayout.fromJson,
      );

  @override
  Future<Either<Failure, PaginatedResponse<RepresentativeRequest>>>
      getRequests({required PageParams page, String search = ''}) => _page(
            Endpoints.representativeRequests,
            page,
            search,
            RepresentativeRequest.fromJson,
          );

  Future<Either<Failure, PaginatedResponse<T>>> _page<T>(
    String endpoint,
    PageParams page,
    String search,
    T Function(Map<String, dynamic> json) fromJson,
  ) async {
    final result = await genericDataSource.fetchResult<PaginatedResponse<T>>(
      endpoint: endpoint,
      queryParameters: {
        ...page.toJson(),
        if (search.trim().isNotEmpty) 'search': search.trim(),
      },
      fromJson: (json) => PaginatedResponse<T>.fromJson(json, fromJson),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }
}
