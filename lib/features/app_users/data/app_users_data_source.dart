import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../models/app_user_model.dart';

/// حسابات الدخول (`app-users/*`) — كلها محتاجة `UserManagement`.
///
/// ⚠️ كل الـ endpoints هنا (ما عدا `roles`) بترجع الـ object أو الـ array
/// مباشرة من غير `{statusCode, message, data}`، فبتتقري بـ
/// [GenericDataSource.sendRaw] و[_AppUsersParser]. الأخطاء (نص عادي،
/// JSON array، أو ProblemDetails) بتتحوّل لرسالة في `ApiConsumer`.
abstract interface class AppUsersDataSource {
  /// كل المستخدمين — من غير pagination (البحث والفلترة في التطبيق).
  Future<Either<Failure, List<AppUser>>> getUsers();

  /// 404 بنص "المستخدم غير موجود".
  Future<Either<Failure, AppUser>> getUser(String id);

  /// السيرفر بيرفض الدور `Representative` هنا (400).
  Future<Either<Failure, Null>> createUser(AppUserFormRequest request);

  Future<Either<Failure, Null>> updateUser(String id, AppUserFormRequest request);

  /// 400 لو المستخدم مربوط بمندوب.
  Future<Either<Failure, Null>> deleteUser(String id);

  /// عليها الـ wrapper. بتتخزّن في الذاكرة لحد ما المستخدم يتغيّر.
  Future<Either<Failure, List<AppRole>>> getRoles({bool refresh = false});

  void clearCache();
}

class AppUsersDataSourceImpl implements AppUsersDataSource {
  final GenericDataSource genericDataSource;

  AppUsersDataSourceImpl(this.genericDataSource);

  List<AppRole>? _roles;

  @override
  Future<Either<Failure, List<AppUser>>> getUsers() =>
      genericDataSource.sendRaw<List<AppUser>>(
        method: HttpMethod.get,
        endpoint: Endpoints.appUsers,
        parse: (body) => _AppUsersParser.list(body, AppUser.fromJson),
      );

  @override
  Future<Either<Failure, AppUser>> getUser(String id) =>
      genericDataSource.sendRaw<AppUser>(
        method: HttpMethod.get,
        endpoint: Endpoints.appUser(id),
        parse: (body) => AppUser.fromJson(_AppUsersParser.object(body)),
      );

  @override
  Future<Either<Failure, Null>> createUser(AppUserFormRequest request) =>
      genericDataSource.sendRaw<Null>(
        method: HttpMethod.post,
        endpoint: Endpoints.appUsers,
        data: request.toJson(),
        parse: (_) => null,
      );

  @override
  Future<Either<Failure, Null>> updateUser(
    String id,
    AppUserFormRequest request,
  ) =>
      genericDataSource.sendRaw<Null>(
        method: HttpMethod.put,
        endpoint: Endpoints.appUser(id),
        data: request.toJson(),
        parse: (_) => null,
      );

  @override
  Future<Either<Failure, Null>> deleteUser(String id) =>
      genericDataSource.sendRaw<Null>(
        method: HttpMethod.delete,
        endpoint: Endpoints.appUser(id),
        parse: (_) => null,
      );

  @override
  Future<Either<Failure, List<AppRole>>> getRoles({bool refresh = false}) async {
    final cached = _roles;
    if (!refresh && cached != null) return Right(cached);

    final result = await genericDataSource.fetchData<AppRole>(
      endpoint: Endpoints.appUserRoles,
      fromJson: (json) => AppRole.fromJson(AppJson.map(json) ?? const {}),
    );
    return result.fold((fail) => Left(fail), (roles) {
      _roles = roles;
      return Right(roles);
    });
  }

  @override
  void clearCache() => _roles = null;
}

/// قراية ردود `app-users` اللي من غير wrapper.
///
/// `ApiConsumer` بيرجّع الـ object زي ما هو، وبيلف الـ array في
/// `{'data': [...]}`. لو السيرفر حط الـ wrapper في يوم، الاتنين شغالين.
abstract final class _AppUsersParser {
  static Map<String, dynamic> object(Map<String, dynamic> body) =>
      AppJson.map(body['data']) ?? body;

  static List<T> list<T>(
    Map<String, dynamic> body,
    T Function(Map<String, dynamic> json) fromJson,
  ) =>
      AppJson.list(body['data'], fromJson);
}
