import 'package:equatable/equatable.dart';

sealed class MonthlyProfitsEvent extends Equatable {
  const MonthlyProfitsEvent();

  @override
  List<Object?> get props => [];
}

/// بتحمّل الأرباح بالفلاتر الحالية (أول مرة، السحب للتحديث، إعادة المحاولة).
class LoadMonthlyProfitsEvent extends MonthlyProfitsEvent {
  const LoadMonthlyProfitsEvent();
}

/// بتغيّر السنة المعروضة.
class ChangeProfitsYearEvent extends MonthlyProfitsEvent {
  final int year;

  const ChangeProfitsYearEvent(this.year);

  @override
  List<Object?> get props => [year];
}

/// للأدمن: [representativeId] = `null` للكل، و0 للإدارة.
class ChangeProfitsRepresentativeEvent extends MonthlyProfitsEvent {
  final int? representativeId;

  /// الاسم المعروض في الفلتر (جاي من الـ lookup).
  final String? representativeName;

  const ChangeProfitsRepresentativeEvent({
    this.representativeId,
    this.representativeName,
  });

  @override
  List<Object?> get props => [representativeId, representativeName];
}
