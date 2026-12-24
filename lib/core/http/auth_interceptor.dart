part of 'http.dart';

/// بيحط التوكن على كل request، وبيجدّده مرة واحدة لما السيرفر يرجّع 401.
///
/// **الـ lock**: [QueuedInterceptor] بيعالج الأخطاء واحد ورا التاني. لو كذا
/// request فشلوا بـ 401 مع بعض، أول واحد بيعمل refresh، والباقيين لما
/// ييجي دورهم بيلاقوا التوكن اتغيّر عن اللي اتبعت بيه — فبيعيدوا الطلب
/// على طول من غير refresh تاني.
///
/// * refresh نجح → الطلب الأصلي بيتعاد بالتوكن الجديد.
/// * السيرفر رفض الـ refresh token، أو الجلسة impersonation (ملهاش refresh)
///   → [SessionManager.expire] (logout وشاشة الدخول).
/// * الـ refresh فشل من غير رد (مفيش نت) → الخطأ بيعدّي زي ما هو والجلسة
///   بتفضل، عشان انقطاع النت ميطلّعش المستخدم.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({required this.sessions, required this.plainDio});

  /// حطه `true` في `Options.extra` للطلبات اللي مينفعش تعمل refresh
  /// (الـ login مثلاً — 401 فيه معناه بيانات غلط).
  static const String skipAuthRefreshKey = 'skipAuthRefresh';
  static const String _retriedKey = 'authRetried';

  final SessionManager sessions;

  /// Dio من غير interceptors للـ refresh وإعادة الطلب. لازم يبقى منفصل:
  /// إعادة الطلب على نفس الـ Dio جوه `onError` بتقفل الطابور على نفسها.
  final Dio plainDio;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = sessions.current?.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    } else {
      options.headers.remove('Authorization');
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final session = sessions.current;

    if (err.response?.statusCode != 401 ||
        options.extra[skipAuthRefreshKey] == true ||
        options.extra[_retriedKey] == true ||
        session == null) {
      return handler.next(err);
    }

    // request تاني جدّد التوكن وإحنا مستنيين في الطابور.
    final sentToken = options.headers['Authorization']?.toString();
    if (sentToken != 'Bearer ${session.accessToken}') {
      return _retry(options, handler, err);
    }

    if (session.isImpersonation || session.refreshToken.isEmpty) {
      await sessions.expire();
      return handler.next(err);
    }

    switch (await _refresh(session.refreshToken)) {
      case _RefreshResult.success:
        return _retry(options, handler, err);
      case _RefreshResult.rejected:
        await sessions.expire();
        return handler.next(err);
      case _RefreshResult.unreachable:
        return handler.next(err);
    }
  }

  Future<_RefreshResult> _refresh(String refreshToken) async {
    try {
      loggerInfo('Refreshing access token...');
      final response = await plainDio.post<dynamic>(
        Endpoints.refreshToken,
        data: {
          'refreshToken': refreshToken,
          'deviceInfo': await DeviceInfoHelper.deviceInfo(),
          'deviceId': await DeviceInfoHelper.deviceId(),
        },
      );

      final body = response.data;
      final data = body is Map ? body['data'] : null;
      final access = data is Map ? data['accessToken']?.toString() ?? '' : '';
      final refresh = data is Map ? data['refreshToken']?.toString() ?? '' : '';
      if (access.isEmpty || refresh.isEmpty) return _RefreshResult.rejected;

      // الـ refresh token بيتغيّر مع كل تجديد — لازم الاتنين يتحفظوا.
      await sessions.updateTokens(accessToken: access, refreshToken: refresh);
      loggerInfo('Access token refreshed');
      return _RefreshResult.success;
    } on DioException catch (e) {
      loggerWarn('Token refresh failed: ${e.response?.statusCode ?? e.type}');
      return e.response == null
          ? _RefreshResult.unreachable
          : _RefreshResult.rejected;
    } catch (e) {
      loggerWarn('Token refresh failed: $e');
      return _RefreshResult.rejected;
    }
  }

  Future<void> _retry(
    RequestOptions options,
    ErrorInterceptorHandler handler,
    DioException original,
  ) async {
    final token = sessions.current?.accessToken;
    if (token == null) return handler.next(original);

    options.headers['Authorization'] = 'Bearer $token';
    options.extra[_retriedKey] = true;
    try {
      handler.resolve(await plainDio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}

enum _RefreshResult { success, rejected, unreachable }
