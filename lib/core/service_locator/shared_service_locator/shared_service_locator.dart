part of '../service_locator.dart';

class SharedServiceLocator {
  static Future<void> execute({required GetIt getIt}) async {
    // ─── Session ──────────────────────────────────────────────
    // لازم تتحمّل قبل أي request: الـ interceptor بيقرا التوكن منها.
    final sessionStorage = SessionStorage();
    await sessionStorage.load();
    getIt.registerSingleton<SessionStorage>(sessionStorage);
    getIt.registerLazySingleton<PermissionsService>(() => PermissionsService());
    getIt.registerLazySingleton<SessionManager>(
      () => SessionManager(getIt(), getIt()),
    );

    // ─── Network ──────────────────────────────────────────────
    final baseOptions = BaseOptions(
      baseUrl: Endpoints.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
        'Accept-Language':
            navigatorKey.currentContext?.isArabic ?? true ? 'ar' : 'en',
      },
    );
    PrettyDioLogger logger() => PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: true,
          maxWidth: 90,
        );

    getIt.registerLazySingleton<Dio>(
      () => Dio(baseOptions)
        ..interceptors.addAll([
          // التوكن والـ refresh (الـ Authorization بيتحط هنا مش في الـ headers).
          AuthInterceptor(
            sessions: getIt<SessionManager>(),
            // من غير AuthInterceptor: للـ refresh وإعادة الطلب.
            plainDio: Dio(baseOptions)
              ..interceptors.addAll([if (kDebugMode) logger()]),
          ),
          // الـ logging في dev بس.
          if (kDebugMode) logger(),
        ]),
    );
    getIt.registerLazySingleton<ApiConsumer>(
        () => ApiConsumerImpl(dio: getIt<Dio>()));
    getIt.registerLazySingleton<GenericDataSource>(
        () => GenericDataSource(getIt<ApiConsumer>()));
    getIt.registerLazySingleton<SyncManager>(() => SyncManager());
    getIt.registerLazySingleton<ConnectivityService>(
        () => ConnectivityService.instance);

    // getIt.registerLazySingleton<SyncBloc>(() => SyncBloc(syncManager: getIt<SyncManager>(), connectivityService: getIt<ConnectivityService>()));
  }
}
