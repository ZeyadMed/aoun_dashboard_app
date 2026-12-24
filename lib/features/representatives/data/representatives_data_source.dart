import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../models/representative_model.dart';
import '../models/representative_statement_model.dart';

/// Body إضافة مندوب أو تعديله.
class RepresentativeFormRequest {
  final String fullName;
  final String email;

  /// مطلوب في الإضافة. في التعديل لو فاضي الباسورد القديم بيفضل.
  final String password;
  final String phoneNumber;
  final RepresentativePermission permissions;
  final num profitRatePercent;
  final int performanceRating;
  final RepresentativeStatus status;

  const RepresentativeFormRequest({
    required this.fullName,
    required this.email,
    required this.password,
    required this.phoneNumber,
    required this.permissions,
    required this.profitRatePercent,
    required this.performanceRating,
    required this.status,
  });

  /// `permissions` بيتبعت دايماً لأن السيرفر مش بيتأكد منه.
  Map<String, dynamic> toJson() => {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'password': password,
        'phoneNumber': phoneNumber.trim(),
        'permissions': permissions.apiValue,
        'profitRatePercent': profitRatePercent,
        'performanceRating': performanceRating,
        'status': status.apiValue,
      };
}

/// المناديب: القائمة والتفاصيل والإضافة والتعديل والحذف، والخزن، وكشف
/// الحساب.
abstract interface class RepresentativesDataSource {
  /// الأحدث الأول. [search] بالاسم أو الموبايل.
  Future<Either<Failure, PaginatedResponse<Representative>>> getRepresentatives({
    required PageParams page,
    String search = '',
  });

  /// 404 "المندوب غير موجود.".
  Future<Either<Failure, Representative>> getRepresentative(int id);

  /// بيعمل حساب دخول ودور `Representative` وخزنة أرباح رصيدها 0.
  Future<Either<Failure, Representative>> createRepresentative(
    RepresentativeFormRequest request,
  );

  Future<Either<Failure, Representative>> updateRepresentative(
    int id,
    RepresentativeFormRequest request,
  );

  /// بيحذف المندوب وحساب دخوله وخزنة أرباحه مرة واحدة.
  Future<Either<Failure, Null>> deleteRepresentative(int id);

  /// من غير pagination. المندوب بيرجعله عنصر واحد هو نفسه.
  Future<Either<Failure, List<RepresentativeTreasury>>> getSubTreasuries();

  /// كشف الحساب. [representativeId] = `null` → `me/statement` (للمندوب)،
  /// و0 → "الإدارة". الـ pagination على العقود بس، و[search] باسم العميل.
  Future<Either<Failure, RepresentativeStatement>> getStatement({
    int? representativeId,
    required PageParams page,
    String search = '',
  });
}

class RepresentativesDataSourceImpl implements RepresentativesDataSource {
  final GenericDataSource genericDataSource;

  RepresentativesDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, PaginatedResponse<Representative>>> getRepresentatives({
    required PageParams page,
    String search = '',
  }) async {
    final result =
        await genericDataSource.fetchResult<PaginatedResponse<Representative>>(
      endpoint: Endpoints.representatives,
      queryParameters: _query(page, search),
      fromJson: (json) => PaginatedResponse<Representative>.fromJson(
        json,
        Representative.fromJson,
      ),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, Representative>> getRepresentative(int id) async {
    final result = await genericDataSource.fetchResult<Representative>(
      endpoint: Endpoints.representative(id),
      fromJson: (json) => Representative.fromJson(_asMap(json)),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, Representative>> createRepresentative(
    RepresentativeFormRequest request,
  ) async {
    final result = await genericDataSource.postData<Representative>(
      endpoint: Endpoints.representatives,
      data: request.toJson(),
      fromJson: (json) => Representative.fromJson(_asMap(json)),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, Representative>> updateRepresentative(
    int id,
    RepresentativeFormRequest request,
  ) async {
    final result = await genericDataSource.updateData<Representative>(
      endpoint: Endpoints.representative(id),
      data: request.toJson(),
      fromJson: (json) => Representative.fromJson(_asMap(json)),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, Null>> deleteRepresentative(int id) async {
    final result = await genericDataSource.deleteData<Null>(
      endpoint: Endpoints.representative(id),
    );
    return result.fold((fail) => Left(fail), (_) => const Right(null));
  }

  @override
  Future<Either<Failure, List<RepresentativeTreasury>>>
      getSubTreasuries() async {
    final result = await genericDataSource.fetchData<RepresentativeTreasury>(
      endpoint: Endpoints.representativesSubTreasuries,
      fromJson: (json) => RepresentativeTreasury.fromJson(_asMap(json)),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, RepresentativeStatement>> getStatement({
    int? representativeId,
    required PageParams page,
    String search = '',
  }) async {
    final result = await genericDataSource.fetchResult<RepresentativeStatement>(
      endpoint: representativeId == null
          ? Endpoints.myRepresentativeStatement
          : Endpoints.representativeStatement(representativeId),
      queryParameters: _query(page, search),
      fromJson: (json) => RepresentativeStatement.fromJson(_asMap(json)),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  static Map<String, dynamic> _query(PageParams page, String search) => {
        ...page.toJson(),
        if (search.trim().isNotEmpty) 'search': search.trim(),
      };

  static Map<String, dynamic> _asMap(dynamic json) =>
      AppJson.map(json) ?? const {};
}
