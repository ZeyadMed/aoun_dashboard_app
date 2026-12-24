import 'dart:async';

/// مصدر التغيير في موديول الحسابات الفرعية.
enum SubAccountChange { account, voucher, transfer }

/// قناة بث التغييرات بين شاشات الحسابات الفرعية.
///
/// أي عملية (حساب، سند، تحويل) بتغيّر الأرصدة، فكل الشاشات المفتوحة
/// (الليستة، والكشف، وكل السندات، والتحويلات) بتسمع هنا وبتتحدّث لوحدها.
/// بتتسجّل `registerLazySingleton`.
class SubAccountChangeNotifier {
  final StreamController<SubAccountChange> _controller =
      StreamController<SubAccountChange>.broadcast();

  Stream<SubAccountChange> get changes => _controller.stream;

  void notify(SubAccountChange change) {
    if (!_controller.isClosed) _controller.add(change);
  }

  Future<void> dispose() => _controller.close();
}
