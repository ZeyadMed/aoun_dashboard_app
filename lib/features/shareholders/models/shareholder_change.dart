import 'dart:async';

/// مصدر التغيير في موديول المساهمين.
///
/// - [shareholder]: إضافة/تعديل/حذف مساهم.
/// - [capital]: إيداع/سحب/رسملة — بيغيّر نسب ملكية كل المساهمين.
/// - [profit]: تسوية أو رسملة الكل.
/// - [company]: إيداع/سحب على رصيد الشركة.
/// - [classification]: إضافة/تعديل/حذف تصنيف.
enum ShareholderChange { shareholder, capital, profit, company, classification }

/// قناة بث التغييرات بين شاشات المساهمين. بتتسجّل `registerLazySingleton`.
///
/// أغلب العمليات بتغيّر أرقام كل المساهمين (نسب الملكية ورصيد الشركة)،
/// فالشاشات المفتوحة بتسمع لكل حاجة ما عدا التصنيفات.
class ShareholderChangeNotifier {
  final StreamController<ShareholderChange> _controller =
      StreamController<ShareholderChange>.broadcast();

  Stream<ShareholderChange> get changes => _controller.stream;

  /// كل التغييرات اللي بتأثر على الأرقام (من غير التصنيفات).
  Stream<ShareholderChange> get figures =>
      changes.where((c) => c != ShareholderChange.classification);

  void notify(ShareholderChange change) {
    if (!_controller.isClosed) _controller.add(change);
  }

  Future<void> dispose() => _controller.close();
}
