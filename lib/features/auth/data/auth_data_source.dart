import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../models/auth_session.dart';
import '../models/my_permissions.dart';

/// طلبات الـ auth بتاعة الداشبورد: الدخول، والصلاحيات، والخروج.
///
/// تجديد التوكن مش هنا — في `AuthInterceptor`.
abstract interface class AuthDataSource {
  Future<Either<Failure, AuthSession>> login({
    required String email,
    required String password,
    required bool rememberMe,
  });

  Future<Either<Failure, MyPermissions>> getMyPermissions();

  /// بيلغي الـ refresh token على السيرفر.
  Future<Either<Failure, Null>> logout({required String refreshToken});

  /// `POST app-users/{userId}/impersonate` — توكن مؤقت (120 دقيقة) بهوية
  /// المندوب، من غير refresh token. [userId] = `appUser.id` (GUID).
  Future<Either<Failure, AuthSession>> impersonate({required String userId});
}

class AuthDataSourceImpl implements AuthDataSource {
  final GenericDataSource genericDataSource;

  AuthDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, AuthSession>> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final result = await genericDataSource.postData<AuthSession>(
      endpoint: Endpoints.login,
      data: {
        'email': email,
        'password': password,
        'rememberMe': rememberMe,
        'deviceInfo': await DeviceInfoHelper.deviceInfo(),
        'deviceId': await DeviceInfoHelper.deviceId(),
      },
      fromJson: (json) => AuthSession.fromJson(
        json is Map ? Map<String, dynamic>.from(json) : const {},
      ),
      // 401 هنا معناه بيانات دخول غلط، مش توكن منتهي.
      skipAuthRefresh: true,
    );

    return result.fold(
      (fail) => Left(fail),
      (session) => session.isValid
          ? Right(session)
          : Left(ParsingFailure(message: 'Login response has no access token')),
    );
  }

  @override
  Future<Either<Failure, MyPermissions>> getMyPermissions() async {
    final result = await genericDataSource.fetchResult<MyPermissions>(
      endpoint: Endpoints.myPermissions,
      fromJson: (json) => MyPermissions.fromJson(
        json is Map ? Map<String, dynamic>.from(json) : const {},
      ),
    );
    return result.fold((fail) => Left(fail), (res) => Right(res));
  }

  @override
  Future<Either<Failure, Null>> logout({required String refreshToken}) async {
    final result = await genericDataSource.postData<Null>(
      endpoint: Endpoints.logout,
      data: {'refreshToken': refreshToken},
      skipAuthRefresh: true,
    );
    return result.fold((fail) => Left(fail), (_) => const Right(null));
  }

  @override
  Future<Either<Failure, AuthSession>> impersonate({
    required String userId,
  }) async {
    final result = await genericDataSource.postData<AuthSession>(
      endpoint: Endpoints.appUserImpersonate(userId),
      fromJson: (json) => AuthSession.fromJson(
        json is Map ? Map<String, dynamic>.from(json) : const {},
      ),
    );

    return result.fold(
      (fail) => Left(fail),
      (session) => session.isValid
          ? Right(session)
          : Left(
              ParsingFailure(message: 'Impersonation response has no token'),
            ),
    );
  }
}
