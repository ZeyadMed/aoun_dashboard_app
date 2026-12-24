part of "helpers.dart";

/// قراية آمنة لقيم الـ JSON اللي جاية من الـ API.
///
/// كل الدوال بترجع `null` (أو ليستة فاضية) بدل ما ترمي exception لو النوع
/// مختلف عن المتوقع، عشان حقل واحد غلط ميكسرش الشاشة كلها.
abstract final class AppJson {
  const AppJson._();

  static int? toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  static num? toNum(dynamic v) {
    if (v == null) return null;
    if (v is num) return v;
    return num.tryParse(v.toString());
  }

  static bool? toBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    final s = v.toString().toLowerCase();
    if (s == 'true' || s == '1') return true;
    if (s == 'false' || s == '0') return false;
    return null;
  }

  /// النص بعد الـ trim، و`null` لو فاضي.
  static String? string(dynamic v) {
    final s = v?.toString().trim();
    return (s == null || s.isEmpty) ? null : s;
  }

  static Map<String, dynamic>? map(dynamic v) =>
      v is Map ? Map<String, dynamic>.from(v) : null;

  /// بتحوّل ليستة objects بـ [fromJson] وبتتجاهل أي عنصر مش object.
  static List<T> list<T>(
    dynamic v,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    if (v is! List) return <T>[];
    return v
        .whereType<Map>()
        .map((e) => fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
