/// قراءة الأرقام من الـ JSON بأمان.
///
/// المبالغ والكميات `decimal` على السيرفر، فبتوصل أحياناً `int` (`850`)
/// وأحياناً `double` (`28500.5`). **ممنوع** `as double` — بيعمل crash مع
/// الـ `int`. أي قيمة `null` أو مش رقم بترجع صفر.
abstract final class JsonNum {
  const JsonNum._();

  static double toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? 0;
  }

  static int toInt(dynamic v) {
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }

  static int? toIntOrNull(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  /// بيرجع الـ map الداخلي لو موجود، وmap فاضي غير كده.
  static Map<String, dynamic> map(dynamic v) =>
      v is Map ? Map<String, dynamic>.from(v) : const {};

  static List<Map<String, dynamic>> list(dynamic v) => v is List
      ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
      : const [];
}
