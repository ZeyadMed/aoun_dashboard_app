part of 'local_storage.dart';

/// تخزين الجلسة (التوكنات + الدور والصلاحيات) في `flutter_secure_storage`.
///
/// بيحتفظ بنسخة في الذاكرة عشان القراءة تبقى synchronous (الـ interceptor
/// والشاشات). لازم [load] يتنادى مرة عند الإقلاع قبل أي request.
///
/// **الـ impersonation**: جلسة الأدمن الأصلية بتتحفظ تحت مفتاح منفصل
/// (`original_session`) طول ما هو داخل بحساب مندوب، عشان يرجع لها.
class SessionStorage {
  SessionStorage([FlutterSecureStorage? secure])
      : _secure = secure ?? const FlutterSecureStorage();

  static const String _sessionKey = 'auth_session';
  static const String _originalKey = 'original_session';

  final FlutterSecureStorage _secure;
  AuthSession? _session;
  AuthSession? _original;

  /// الجلسة الحالية، و`null` لو مفيش تسجيل دخول.
  AuthSession? get session => _session;

  /// جلسة الأدمن الأصلية أثناء الدخول بحساب مندوب، و`null` غير كده.
  AuthSession? get original => _original;

  String? get accessToken => _session?.accessToken;

  /// بيقرا الجلسة المحفوظة. لو البيانات بايظة بيمسحها.
  ///
  /// لو التطبيق اتقفل أثناء الدخول بحساب مندوب ووقته خلص، بيرجع للجلسة
  /// الأصلية على طول من غير ما يطلب من السيرفر.
  Future<void> load() async {
    try {
      _session = await _read(_sessionKey);
      _original = await _read(_originalKey);

      final current = _session;
      if (current == null || !current.isImpersonation) {
        // جلسة أصلية متبقية من غير impersonation — ملهاش لازمة.
        if (_original != null) await _clearOriginal();
        return;
      }

      final original = _original;
      if (current.isImpersonationExpired && original != null) {
        await _secure.write(key: _sessionKey, value: jsonEncode(original));
        _session = original;
        await _clearOriginal();
      }
    } catch (e) {
      loggerWarn('Failed to read saved session: $e');
      await clear();
    }
  }

  Future<AuthSession?> _read(String key) async {
    final raw = await _secure.read(key: key);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return null;
    final session = AuthSession.fromJson(decoded);
    return session.isValid ? session : null;
  }

  /// [persist] = `false` لما المستخدم يشيل "تذكرني": الجلسة بتفضل في
  /// الذاكرة بس، والتطبيق هيطلب تسجيل دخول تاني بعد ما يتقفل.
  Future<void> save(AuthSession session, {bool persist = true}) async {
    _session = session;
    if (persist) {
      await _secure.write(key: _sessionKey, value: jsonEncode(session));
    } else {
      await _secure.delete(key: _sessionKey);
    }
  }

  /// بيحدّث الجلسة الحالية ويكتبها لو كانت محفوظة.
  Future<void> update(AuthSession Function(AuthSession current) change) async {
    final current = _session;
    if (current == null) return;
    final persisted = await _secure.containsKey(key: _sessionKey);
    await save(change(current), persist: persisted);
  }

  /// بيحط جلسة المندوب مكان الحالية، وبيحفظ الحالية كـ [original].
  ///
  /// لو جلسة الأدمن مش محفوظة ("تذكرني" مقفولة) الاتنين بيفضلوا في الذاكرة
  /// بس، زي الجلسة العادية.
  Future<void> startImpersonation(AuthSession impersonation) async {
    final current = _session;
    if (current == null) return;

    final persisted = await _secure.containsKey(key: _sessionKey);
    _original = current;
    if (persisted) {
      await _secure.write(key: _originalKey, value: jsonEncode(current));
    }
    await save(impersonation, persist: persisted);
  }

  /// بيرجّع جلسة الأدمن الأصلية. بيرجع `false` لو مفيش جلسة أصلية.
  Future<bool> restoreOriginal() async {
    final original = _original;
    if (original == null) return false;

    final persisted = await _secure.containsKey(key: _originalKey);
    await save(original, persist: persisted);
    await _clearOriginal();
    return true;
  }

  Future<void> _clearOriginal() async {
    _original = null;
    await _secure.delete(key: _originalKey);
  }

  Future<void> clear() async {
    _session = null;
    await _secure.delete(key: _sessionKey);
    await _clearOriginal();
  }
}
