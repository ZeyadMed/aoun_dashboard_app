import 'package:easy_localization/easy_localization.dart';

import '../../../../core/helpers/validators.dart';

/// الـ validators بتاعة فورم العميل وBottomSheet كلمة المرور.
///
/// بتستخدم `Validators` الموجودة في core لكل حاجة ممكنة. الفرق الوحيد:
/// - الحقول الاختيارية (إيميل، رقم قومي، واتساب) بتعدّي لو فاضية.
/// - كلمة المرور 6 حروف على الأقل زي ما الـ API طالب، مش 8 زي
///   `Validators.passwordValidator`.
abstract final class ClientFormValidators {
  const ClientFormValidators._();

  static const int minPasswordLength = 6;

  static String? required(String? value) =>
      Validators.validateEmpty(value?.trim());

  /// مطلوب: مصري محلي أو دولي بكود الدولة. [original] الرقم المحفوظ في
  /// التعديل.
  static String? phone(String? value, {String? original}) =>
      Validators.phoneNumberValidator(value?.trim(), original: original);

  static String? optionalPhone(String? value, {String? original}) =>
      _isEmpty(value) ? null : phone(value, original: original);

  static String? optionalEmail(String? value) =>
      _isEmpty(value) ? null : Validators.emailValidator(value!.trim());

  /// الرقم القومي اختياري، بس لو اتكتب لازم يبقى 14 رقم.
  static String? optionalNationalId(String? value) =>
      _isEmpty(value) ? null : Validators.nationalIdValidator(value!.trim());

  static String? password(String? value) {
    if (value == null || value.isEmpty) return Validators.validateEmpty(value);
    if (value.length < minPasswordLength) return 'clients.password_length'.tr();
    return null;
  }

  static String? confirm(String? value, String password) =>
      value == password ? null : 'clients.password_mismatch'.tr();

  static bool _isEmpty(String? value) => value == null || value.trim().isEmpty;
}
