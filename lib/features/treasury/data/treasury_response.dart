import '../../../core/helpers/helpers.dart';

/// قراية ردود موديول الخزن، بالـ wrapper `{statusCode, message, data}` أو
/// من غيره (`GET/POST/PUT/DELETE treasuries` بترجع من غير wrapper).
///
/// `ApiConsumer` بيرجّع الـ object زي ما هو، وبيلف الـ array في
/// `{'data': [...]}`. فالـ parser بيقبل الشكلين.
abstract final class TreasuryResponse {
  const TreasuryResponse._();

  /// المحتوى الفعلي: `data` لو الرد ملفوف، أو الرد نفسه لو object من غير
  /// wrapper (أو صفحة `{pageIndex, ..., data: [...]}`).
  static dynamic unwrap(Map<String, dynamic> body) {
    if (body.containsKey('pageIndex') || !body.containsKey('data')) return body;
    return body['data'];
  }

  static Map<String, dynamic> object(Map<String, dynamic> body) =>
      AppJson.map(unwrap(body)) ?? const {};

  static List<T> list<T>(
    Map<String, dynamic> body,
    T Function(Map<String, dynamic> json) fromJson,
  ) => AppJson.list(unwrap(body), fromJson);

  /// رسالة السيرفر (`"تم حذف الخزنة بنجاح."`)، و`null` لو مفيش.
  static String? message(Map<String, dynamic> body) =>
      AppJson.string(body['message']);
}
