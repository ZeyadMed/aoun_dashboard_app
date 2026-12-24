import 'dart:async';

/// مصدر التغيير في موديول الخزن.
enum TreasuryChange { treasury, operation, transfer, voucher, expense, revenue }

/// قناة بث التغييرات بين شاشات موديول الخزن.
///
/// أي عملية (خزنة، حركة، تحويل، سند، مصروف، إيراد) بتغيّر الأرصدة، فكل
/// الليستات اللي مفتوحة بتسمع هنا وبتتحدّث لوحدها من غير ما تتفضّى.
///
/// بتتسجّل `registerLazySingleton`.
class TreasuryChangeNotifier {
  final StreamController<TreasuryChange> _controller =
      StreamController<TreasuryChange>.broadcast();

  Stream<TreasuryChange> get changes => _controller.stream;

  void notify(TreasuryChange change) {
    if (!_controller.isClosed) _controller.add(change);
  }

  Future<void> dispose() => _controller.close();
}
