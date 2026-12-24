import 'dart:async';

import 'package:equatable/equatable.dart';

import 'representative_model.dart';

/// تغيير حصل في موديول المناديب في شاشة تانية.
///
/// الليستة والتفاصيل والخزن وكشف الحساب وسجل الصرف بيسمعوا للتغييرات دي
/// وبيتحدّثوا لوحدهم — بغض النظر المستخدم رجع إزاي.
sealed class RepresentativeChange extends Equatable {
  /// المندوب اللي اتغيّر.
  final int representativeId;

  const RepresentativeChange(this.representativeId);

  @override
  List<Object?> get props => [representativeId];
}

/// اتضاف مندوب أو اتعدّل.
class RepresentativeSaved extends RepresentativeChange {
  final Representative representative;
  final bool created;

  RepresentativeSaved(this.representative, {required this.created})
      : super(representative.id);

  @override
  List<Object?> get props => [representativeId, representative, created];
}

class RepresentativeDeleted extends RepresentativeChange {
  const RepresentativeDeleted(super.representativeId);
}

/// اتصرفت عمولة، أو سند عمولة اتعدّل أو اتحذف — الأرقام (المستحق
/// والمصروف ورصيد الخزنة) اتغيّرت.
///
/// [representativeId] = 0 لو مش معروف (حذف سند من مكان مفيهوش المندوب).
class CommissionChanged extends RepresentativeChange {
  const CommissionChanged(super.representativeId);
}

/// قناة بث التغييرات بين شاشات موديول المناديب.
///
/// بتتسجّل `registerLazySingleton`.
class RepresentativesChangeNotifier {
  final StreamController<RepresentativeChange> _controller =
      StreamController<RepresentativeChange>.broadcast();

  Stream<RepresentativeChange> get changes => _controller.stream;

  void notify(RepresentativeChange change) {
    if (!_controller.isClosed) _controller.add(change);
  }

  Future<void> dispose() => _controller.close();
}
