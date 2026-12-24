import 'dart:async';

/// مصدر التغيير في موديول الموردين.
enum SupplierChange { supplier, payment, invoice }

/// قناة بث التغييرات بين شاشات الموردين والفواتير.
///
/// أي عملية (مورد، دفعة، فاتورة) بتغيّر أرقام المورد، فكل الشاشات المفتوحة
/// (الليستتين وكشف الحساب وتفاصيل الفاتورة) بتسمع هنا وبتتحدّث لوحدها من
/// غير ما تتفضّى. بتتسجّل `registerLazySingleton`.
class SupplierChangeNotifier {
  final StreamController<SupplierChange> _controller =
      StreamController<SupplierChange>.broadcast();

  Stream<SupplierChange> get changes => _controller.stream;

  void notify(SupplierChange change) {
    if (!_controller.isClosed) _controller.add(change);
  }

  Future<void> dispose() => _controller.close();
}
