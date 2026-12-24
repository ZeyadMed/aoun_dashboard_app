import 'package:easy_localization/easy_localization.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/helpers/validators.dart';

/// الـ validators بتاعة فورم العقد وتحويل طلب العميل.
///
/// الأرقام بتتقري بـ `AppFormat.parseNumber` عشان الأرقام العربية و"٫"
/// تتقبل زي الإنجليزي.
abstract final class ContractFormValidators {
  const ContractFormValidators._();

  static String? required(String? value) =>
      Validators.validateEmpty(value?.trim());

  /// رقم مطلوب أكبر من صفر (السعر، الكمية).
  static String? positive(String? value) {
    final number = AppFormat.parseNumber(value);
    if (number == null) return Validators.validateEmpty(null);
    if (number <= 0) return 'contracts.validation.positive'.tr();
    return null;
  }

  /// رقم مطلوب، صفر أو أكتر (المقدم، الفايدة، سعر الشراء).
  static String? nonNegative(String? value) {
    final number = AppFormat.parseNumber(value);
    if (number == null) return Validators.validateEmpty(null);
    if (number < 0) return 'contracts.validation.non_negative'.tr();
    return null;
  }

  /// عدد صحيح مطلوب أكبر من صفر (عدد الأقساط).
  static String? positiveInt(String? value) {
    final number = AppFormat.parseNumber(value);
    if (number == null) return Validators.validateEmpty(null);
    if (number <= 0 || number != number.truncate()) {
      return 'contracts.validation.positive_int'.tr();
    }
    return null;
  }

  /// نسبة اختيارية من 0 لـ 100 (عمولة المندوب).
  static String? optionalPercent(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final number = AppFormat.parseNumber(value);
    if (number == null || number < 0 || number > 100) {
      return 'contracts.validation.percent'.tr();
    }
    return null;
  }

  /// [value] مش أكبر من [max] — بيرجع [message] (مترجمة جاهزة) لو أكبر.
  static String? atMost(String? value, num max, String message) {
    final number = AppFormat.parseNumber(value);
    if (number != null && number > max) return message;
    return null;
  }

  /// التاريخ مش قبل [min] (أول قسط قبل تاريخ البيع مثلاً).
  static String? notBefore(DateTime? date, DateTime min) {
    if (date == null) return null;
    final day = DateTime(date.year, date.month, date.day);
    final minDay = DateTime(min.year, min.month, min.day);
    return day.isBefore(minDay)
        ? 'contracts.validation.before_sale_date'.tr()
        : null;
  }
}
