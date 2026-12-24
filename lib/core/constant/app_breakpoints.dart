/// نقاط التحول (breakpoints) المعتمدة في التطبيق.
///
/// أي منطق responsive لازم يرجع للقيم دي بدل أرقام مكتوبة inline.
/// بتستخدمها `ContextExtensions` في `core/extensions/context_extension.dart`.
abstract final class AppBreakpoints {
  const AppBreakpoints._();

  /// أقل من كده يعتبر موبايل صغير (بالعرض).
  static const double smallMobile = 360;

  /// `shortestSide` أكبر من أو يساوي كده يعتبر تابلت.
  static const double tablet = 600;

  /// أقصى عرض للمحتوى الطولي (فورم/نص) على التابلت.
  static const double maxContentWidth = 600;
}
