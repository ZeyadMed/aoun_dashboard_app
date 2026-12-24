part of "local_storage.dart";

/// تخزين Hive للحاجات اللي مش سرية: الثيم، والمستخدم، و`deviceId`.
///
/// التوكنات والصلاحيات **مش هنا** — في [SessionStorage]
/// (`flutter_secure_storage`).
class HiveServiceImpl implements IThemeCache, IUserCache {
  // ---------------------- Boxes ----------------------
  static const String userBoxName = 'user_box';
  static const String themeBoxName = 'theme_box';
  static const String deviceBoxName = 'device_box';

  // ----------------------- Keys ----------------------
  static const String currentUserKey = 'current_user';
  static const String themeModeKey = 'theme_mode';
  static const String deviceIdKey = 'device_id';

  static Box<String>? _themeBox;
  static Box<String>? _deviceBox;
  static Box<String>? _userBox;

  const HiveServiceImpl._();

  static const HiveServiceImpl instance = HiveServiceImpl._();

  static Future<void> init() async {
    await Hive.initFlutter();

    _themeBox = await Hive.openBox<String>(themeBoxName);
    _deviceBox = await Hive.openBox<String>(deviceBoxName);
    _userBox = await Hive.openBox<String>(userBoxName);
  }

  // ---------------------- User ----------------------
  @override
  Future<void> cacheUserModel(Map<String, dynamic> user) async {
    await _userBox?.put(currentUserKey, jsonEncode(user));
    loggerInfo('User model cached');
  }

  @override
  Map<String, dynamic>? getCachedUserModel() {
    final raw = _userBox?.get(currentUserKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (e) {
      loggerWarn('Failed to decode cached user model: $e');
      return null;
    }
  }

  @override
  Future<void> updateCachedUserModel(Map<String, dynamic> user) async {
    final current = getCachedUserModel() ?? <String, dynamic>{};
    await cacheUserModel({...current, ...user});
  }

  @override
  Future<void> clearUserModel() async {
    await _userBox?.delete(currentUserKey);
    loggerInfo('User model cleared');
  }

  // ---------------------- Theme ----------------------
  @override
  Future<void> saveThemeMode(String themeMode) async {
    await _themeBox?.put(themeModeKey, themeMode);
    loggerInfo('Theme mode saved: $themeMode');
  }

  @override
  String? getThemeMode() {
    final theme = _themeBox?.get(themeModeKey);
    if (theme != null) {
      loggerInfo('Retrieved theme mode from cache: $theme');
    }
    return theme;
  }

  @override
  Future<void> clearThemeMode() async {
    await _themeBox?.delete(themeModeKey);
    loggerInfo('Theme mode cleared');
  }

  // ---------------------- Device ID ----------------------
  /// معرّف ثابت للجهاز: بيتولّد مرة واحدة ويفضل لحد ما التطبيق يتمسح
  /// (مش بيتمسح مع تسجيل الخروج).
  Future<String> getDeviceId() async {
    String? deviceId = _deviceBox?.get(deviceIdKey);

    if (deviceId == null) {
      deviceId = const Uuid().v4();
      await _deviceBox?.put(deviceIdKey, deviceId);
      loggerInfo('New Device ID created: $deviceId');
    }

    return deviceId;
  }
}
