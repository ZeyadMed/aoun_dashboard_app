part of 'http.dart';

class ApiConsumerImpl implements ApiConsumer {
  final Dio _dio;
  final int maxRetries;
  final Duration retryDelay;

  // تجديد التوكن عند 401 في [AuthInterceptor]، مش هنا.

  ApiConsumerImpl({
    required this._dio,
    this.maxRetries = 2,
    this.retryDelay = const Duration(seconds: 5),
  });

  // ─────────────────────────────────────────────
  // Private helpers
  // ─────────────────────────────────────────────

  Future<Either<Failure, Map<String, dynamic>>> _handleApiRequest(
    Future<Response> Function() request,
  ) async {
    try {
      final response = await request();
      if (response.data is Map<String, dynamic>) {
        return Right(response.data as Map<String, dynamic>);
      } else {
        return Right({"data": response.data});
      }
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(
        UnknownFailure(message: 'An unexpected error occurred: ${e.toString()}'),
      );
    }
  }

  Future<Either<Failure, String>> _handleDownloadRequest(
    Future<Response> Function() request,
    String savePath,
  ) async {
    try {
      await request();
      return Right(savePath);
    } on DioException catch (e) {
      return Left(_handleDioError(e));
    } catch (e) {
      return Left(
        UnknownFailure(message: 'An unexpected error occurred: ${e.toString()}'),
      );
    }
  }

  Failure _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.cancel:
        navigatorKey.currentContext?.showTopSnackBar(
            type: SnackBarType.error, message: 'تم الغاء الطلب');
        return ServerFailure(message: 'تم إلغاء الطلب');
      case DioExceptionType.connectionTimeout:
        navigatorKey.currentContext?.showTopSnackBar(
            type: SnackBarType.error, message: 'انتهت مهلة الاتصال');
        return ServerFailure(message: 'انتهت مهلة الاتصال');
      case DioExceptionType.receiveTimeout:
        navigatorKey.currentContext?.showTopSnackBar(
            type: SnackBarType.error, message: 'انتهت مهلة الاتصال');
        return ServerFailure(message: 'انتهت مهلة الاستقبال في الاتصال');
      case DioExceptionType.sendTimeout:
        navigatorKey.currentContext?.showTopSnackBar(
            type: SnackBarType.error, message: 'انتهت مهلة الاتصال');
        return ServerFailure(message: 'انتهت مهلة الإرسال في الاتصال');
      case DioExceptionType.transformTimeout:
        navigatorKey.currentContext?.showTopSnackBar(
            type: SnackBarType.error, message: 'انتهت مهلة الاتصال');
        return ServerFailure(message: 'انتهت مهلة معالجة البيانات');
      case DioExceptionType.badResponse:
        return _handleBadResponse(error);
      case DioExceptionType.badCertificate:
        return ServerFailure(message: 'تعذر الاتصال');
      case DioExceptionType.connectionError:
        navigatorKey.currentContext?.showTopSnackBar(
            type: SnackBarType.error, message: 'تعذر الاتصال');
        return NetworkFailure(message: 'تعذر الاتصال');
      case DioExceptionType.unknown:
        return UnknownFailure(message: 'Unexpected error: ${error.message}');
    }
  }

  Failure _handleBadResponse(DioException error) {
    // 403 بيرجع من غير body، فلازم يتحدد قبل فحص الـ data.
    if (error.response?.statusCode == 403) {
      return ForbiddenFailure(message: 'ليس لديك صلاحية لهذا الإجراء');
    }

    if (error.response?.data == null) {
      return ServerFailure(
        message: 'Received invalid status code: ${error.response?.statusCode}',
      );
    }

    try {
      final res = error.response!;
      final data = res.data;

      Map<String, dynamic>? decoded;
      String? textMessage;

      // بعض الـ endpoints (app-users) بترجع الخطأ JSON array
      // (`[{code, description}]`) أو ProblemDetails (`{title, errors}`)،
      // فبنحوّلهم لرسالة نصية.
      final dynamic body = data is String ? _tryDecode(data) : data;
      if (body is Map<String, dynamic>) {
        decoded = body;
        if (!decoded.containsKey('message')) {
          textMessage = _problemDetailsMessage(decoded);
        }
      } else if (body is List) {
        textMessage = _identityErrorsMessage(body);
      } else if (data is String) {
        textMessage = data.trim();
      }

      switch (res.statusCode) {
        case 503:
          return ServerFailure(message: 'network failure ${error.message}');
        case 401:
          final msg = _extractErrorMessage(decoded, textMessage, 'غير مصرح لك');
          return ValidationFailure(message: msg, errors: [msg]);
        case 413:
          navigatorKey.currentContext?.showTopSnackBar(
              type: SnackBarType.error, message: 'File size is too large');
          return ServerFailure(message: 'File size is too large');
        case 404:
          // رسالة السيرفر لو موجودة ("المندوب غير موجود." مثلاً).
          return NotFoundFailure(
            message: _extractErrorMessage(decoded, textMessage, 'لا توجد نتائج'),
          );
        case 407:
          loggerWarn('APP IS OPENED IN ANOTHER DEVICE');
          return SyncAppFailure(message: 'تم فتح التطبيق في جهاز آخر');
        case 402:
          return PaymentFailure(message: error.message ?? "");

        // ─────────────────────────────────────────────
        // FIX 3: كود 409 كان متكرر في مكانين — دلوقتي في مكان واحد بس
        // ─────────────────────────────────────────────
        // 409 في أي endpoint غير الدخول معناه تعارض بيانات ("يوجد مندوب آخر
        // بنفس رقم الهاتف." مثلاً)، فبترجع رسالة السيرفر زي باقي الـ 4xx.
        case 409 when error.requestOptions.path != Endpoints.login:
          final msg = _extractErrorMessage(decoded, textMessage, 'حدث خطأ');
          return ValidationFailure(message: msg, errors: [msg], statusCode: 409);
        case 409:
          loggerWarn('VERIFYERROR');
          navigatorKey.currentContext?.showTopSnackBar(
              type: SnackBarType.error, message: 'الحساب غير مفعل');

          final context = navigatorKey.currentContext;
          if (context != null) {
            String? phoneNumber;
            final requestData = error.requestOptions.data;
            if (requestData is Map<String, dynamic>) {
              phoneNumber = requestData['userNameOrEmail'] as String?;
            }
            if (phoneNumber != null) {
              context.push(AppRouter.login, extra: phoneNumber);
            } else {
              context.push(AppRouter.login);
            }
          }
          return VerifyOTPFailure(message: 'خطأ في التحقق من الكود');
      }

      if (decoded != null && decoded.containsKey('message')) {
        if (decoded.containsKey('result') && decoded['result'] is Map) {
          return _handleValidationErrors(decoded);
        }

        final String message = decoded['message'];
        return (res.statusCode != null &&
                res.statusCode! >= 400 &&
                res.statusCode! < 500)
            ? ValidationFailure(message: message, errors: [message])
            : ServerFailure(message: message);
      }

      if (textMessage != null && textMessage.isNotEmpty) {
        final code = res.statusCode ?? 0;
        if (code >= 400 && code < 500) {
          return ValidationFailure(
              message: textMessage, errors: [textMessage]);
        }
        return ServerFailure(message: textMessage);
      }
    } catch (e) {
      return ServerFailure(
        message: 'Received invalid status code: ${error.response?.statusCode}',
      );
    }

    return ServerFailure(
      message: 'Received invalid status code: ${error.response?.statusCode}',
    );
  }

  static dynamic _tryDecode(String data) {
    try {
      return json.decode(data);
    } catch (_) {
      return null;
    }
  }

  /// ProblemDetails: أول رسالة في `errors`، وإلا `title`.
  static String? _problemDetailsMessage(Map<String, dynamic> body) {
    final errors = body['errors'];
    if (errors is Map) {
      for (final value in errors.values) {
        if (value is List && value.isNotEmpty) return value.first.toString();
        if (value is String && value.isNotEmpty) return value;
      }
    }
    final title = body['title']?.toString().trim();
    return (title == null || title.isEmpty) ? null : title;
  }

  /// `[{code, description}]` (أخطاء Identity): الـ descriptions سطر سطر.
  static String? _identityErrorsMessage(List body) {
    final messages = [
      for (final e in body)
        if (e is Map && e['description'] != null) e['description'].toString()
        else if (e is String) e,
    ];
    return messages.isEmpty ? null : messages.join('\n');
  }

  String _extractErrorMessage(
    Map<String, dynamic>? decoded,
    String? textMessage,
    String defaultMessage,
  ) {
    if (decoded != null && decoded.containsKey('message')) {
      return decoded['message']?.toString() ?? defaultMessage;
    }
    if (textMessage?.isNotEmpty == true) {
      return textMessage!;
    }
    return defaultMessage;
  }

  ValidationFailure _handleValidationErrors(Map<String, dynamic> decoded) {
    final errors = decoded['result'] as Map<String, dynamic>;
    final List<String> messages = [];

    errors.forEach((key, value) {
      if (value is List) {
        messages.addAll(value.map((e) => '$key: $e'));
      } else if (value is String) {
        messages.add('$key: $value');
      }
    });

    final message = decoded['message'] ?? 'حدث خطأ ما';

    if (messages.isNotEmpty) {
      navigatorKey.currentContext?.showTopSnackBar(
          type: SnackBarType.error, message: messages.first);
    }

    return ValidationFailure(
      message: messages.isNotEmpty ? messages.first : message,
      errors: messages,
    );
  }

  // ─────────────────────────────────────────────
  // Public API methods
  // ─────────────────────────────────────────────

  @override
  Future<Either<Failure, Map<String, dynamic>>> retryApiCall(
    Future<Either<Failure, Map<String, dynamic>>> Function() apiCall, {
    int retryCount = 0,
  }) async {
    final result = await apiCall();
    return result.fold(
      (failure) async {
        if (retryCount < maxRetries) {
          log("API failed, retrying attempt #${retryCount + 1}");
          await Future.delayed(retryDelay);
          return retryApiCall(apiCall, retryCount: retryCount + 1);
        } else {
          log("Max retries reached, API failed: ${failure.message}");
          return Left(failure);
        }
      },
      (success) => Right(success),
    );
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> get(
    String url, {
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? data,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
    bool skipAuthRefresh = false,
  }) {
    return _handleApiRequest(
      () => _dio.get(
        url,
        queryParameters: queryParameters,
        options: Options(
          headers: headers,
          extra: {AuthInterceptor.skipAuthRefreshKey: skipAuthRefresh},
        ),
        cancelToken: cancelToken,
        data: data,
        onReceiveProgress: onReceiveProgress,
      ),
    );
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> post(
    String url, {
    Map<String, dynamic>? data,
    FormData? formData,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    bool skipAuthRefresh = false,
  }) {
    return _handleApiRequest(
      () => _dio.post(
        url,
        queryParameters: queryParameters,
        options: Options(
          headers: headers,
          extra: {AuthInterceptor.skipAuthRefreshKey: skipAuthRefresh},
        ),
        data: formData ?? data,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      ),
    );
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> patch(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return _handleApiRequest(
      () => _dio.patch(
        url,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      ),
    );
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> put(
    String url, {
    Object? data,
    bool formData = false,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return _handleApiRequest(
      () => _dio.put(
        url,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      ),
    );
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> sendMultipart(
    String url, {
    required String method,
    required Future<FormData> Function() buildFormData,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) {
    return _handleApiRequest(
      // نسخة جديدة من الـ FormData في كل محاولة (انظر التوثيق في ApiConsumer).
      () async => _dio.request(
        url,
        data: await buildFormData(),
        queryParameters: queryParameters,
        options: Options(method: method, headers: headers),
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      ),
    );
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> delete(
    String url, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) {
    return _handleApiRequest(
      () => _dio.delete(
        url,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  Future<Either<Failure, String>> downloadFile({
    required String url,
    required String savePath,
    ProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _handleDownloadRequest(
      () => _dio.download(
        url,
        savePath,
        onReceiveProgress: onReceiveProgress,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      ),
      savePath,
    );
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> head(
    String url, {
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) {
    return _handleApiRequest(
      () => _dio.head(
        url,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        cancelToken: cancelToken,
      ),
    );
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> uploadFile(
    String url, {
    required Map<String, dynamic> formData,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return _handleApiRequest(
      () => _dio.post(
        url,
        data: FormData.fromMap(formData),
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      ),
    );
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> postFormData(
    String url, {
    Map<String, dynamic>? data,
    FormData? formData,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) {
    return _handleApiRequest(
      () => _dio.post(
        url,
        queryParameters: queryParameters,
        options: Options(headers: headers),
        data: formData,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      ),
    );
  }

  @override
  void addInterceptor(Interceptor interceptor) {
    _dio.interceptors.add(interceptor);
  }

  @override
  void removeAllInterceptors() {
    _dio.interceptors.clear();
    _dio.options.headers.clear();
  }

  @override
  void updateHeader(Map<String, dynamic> headers) {
    _dio.options.headers.addAll(headers);
  }

}