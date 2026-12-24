part of "helpers.dart";

/// بيفتح تطبيقات خارجية: الاتصال، الواتساب، والخرايط.
///
/// كل الدوال بترجع `bool` بدل ما ترمي exception، عشان الشاشة تقدر
/// تعرض رسالة لو التطبيق مش متثبّت.
abstract final class AppLauncher {
  const AppLauncher._();

  /// بيفتح شاشة الاتصال بالرقم.
  static Future<bool> call(String? phone) async {
    final digits = phone?.replaceAll(RegExp(r'[^0-9+]'), '') ?? '';
    if (digits.isEmpty) return false;
    return _launch(Uri(scheme: 'tel', path: digits));
  }

  /// بيفتح محادثة واتساب على الرقم، مع رسالة جاهزة اختيارية.
  ///
  /// الرقم بيتحوّل لصيغة دولية بـ [AppFormat.whatsappNumber].
  static Future<bool> whatsapp(String? phone, {String? message}) async {
    final number = AppFormat.whatsappNumber(phone);
    if (number.isEmpty) return false;

    final uri = Uri.https('wa.me', '/$number', {
      if (message != null && message.isNotEmpty) 'text': message,
    });
    return _launch(uri);
  }

  /// بيفتح واتساب برسالة جاهزة والمستخدم بيختار جهة الاتصال بنفسه.
  static Future<bool> whatsappShare(String message) async {
    if (message.trim().isEmpty) return false;
    return _launch(Uri.https('wa.me', '/', {'text': message}));
  }

  /// بيفتح الخرايط على العنوان النصي.
  static Future<bool> maps(String? address) async {
    final query = address?.trim() ?? '';
    if (query.isEmpty) return false;

    return _launch(
      Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query}),
    );
  }

  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      loggerWarn('AppLauncher failed for $uri → $e');
      return false;
    }
  }
}
