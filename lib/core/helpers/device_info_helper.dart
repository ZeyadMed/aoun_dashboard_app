part of "helpers.dart";

/// `deviceInfo` و`deviceId` اللي بيتبعتوا مع الـ login والـ refresh.
abstract final class DeviceInfoHelper {
  const DeviceInfoHelper._();

  static String? _cachedInfo;

  /// وصف الجهاز للعرض في جلسات المستخدم على الداشبورد:
  /// `Samsung SM-A546E / Android 14` أو `iPhone15,2 / iOS 17.1`.
  static Future<String> deviceInfo() async {
    final cached = _cachedInfo;
    if (cached != null) return cached;

    String info;
    try {
      final plugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final a = await plugin.androidInfo;
        info = '${_capitalize(a.manufacturer)} ${a.model} / '
            'Android ${a.version.release}';
      } else if (Platform.isIOS) {
        final i = await plugin.iosInfo;
        info = '${i.utsname.machine} / ${i.systemName} ${i.systemVersion}';
      } else {
        info = Platform.operatingSystem;
      }
    } catch (e) {
      loggerWarn('Failed to read device info: $e');
      info = Platform.operatingSystem;
    }
    return _cachedInfo = info;
  }

  /// ثابت للجهاز — بيتولّد مرة واحدة ويتحفظ.
  static Future<String> deviceId() => HiveServiceImpl.instance.getDeviceId();

  static String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
