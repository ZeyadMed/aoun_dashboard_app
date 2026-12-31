import 'package:easy_localization/easy_localization.dart';

class Validators {
  static String? displayNameValidator(String? displayName) {
    if (displayName == null || displayName.isEmpty) {
      return "nameMustBeNotEmpty".tr();
    }
    if (displayName.length < 3 || displayName.length > 30) {
      return "invalidName".tr();
    }
    return null;
  }

  static String? usernameValidator(String? username) {
    if (username == null || username.isEmpty) {
      return null; // يسمح بأن يكون فارغًا
    }
    if (username.trim().isEmpty) {
      return "usernameCannotBeOnlySpaces"
          .tr(); // لا يمكن أن يحتوي على مسافات فقط
    }
    if (username.startsWith(' ')) {
      return "usernameCannotStartWithSpace".tr(); // لا يمكن أن يبدأ بمسافة
    }
    return null;
  }

  static String? editProfileNameValidator(String? displayName) {
    if (displayName!.length < 3 || displayName.length > 20) {
      return "invalidName".tr();
    }
    return null;
  }

  static String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "emailMustBeNotEmpty".tr();
    }
    if (!RegExp(
      r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b',
    ).hasMatch(value)) {
      return "enter_vaild_email".tr();
    }
    return null;
  }

  static String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "please_enter_password".tr();
    }
    if (value.length < 8) {
      return "password_length".tr();
    }
    return null;
  }

  // ignore: non_constant_identifier_names
  static String? repeatPasswordValidator({String? value, String? Password}) {
    if (value != Password) {
      return "password_not_match".tr();
    }
    return null;
  }

  /// رقم مصري محلي (`01012345678`)، أو أي رقم دولي بكود الدولة
  /// (`+966512345678` أو `00966512345678`).
  ///
  /// [original]: الرقم المحفوظ في التعديل — لو متغيّرش بيعدّي حتى لو قديم
  /// ومش مطابق (زي السيرفر).
  static String? phoneNumberValidator(String? phoneNumber, {String? original}) {
    if (phoneNumber == null || phoneNumber.isEmpty) {
      return "phoneNumberEmpty".tr();
    }
    if (phoneNumber == original?.trim()) return null;

    final international = RegExp(r'^(?:\+|00)(\d+)$').firstMatch(phoneNumber);
    if (international != null) {
      return _isInternationalNumber(international.group(1)!)
          ? null
          : "invalidInternationalPhone".tr();
    }

    if (!RegExp(r'^01[0125]\d{8}$').hasMatch(phoneNumber)) {
      return "invalidPhoneNumberFormat".tr();
    }
    return null;
  }

  /// كود الدولة + الرقم: 8–15 رقم ومبيبدأش بصفر (E.164). المصري لازم يبقى
  /// موبايل صحيح.
  static bool _isInternationalNumber(String digits) => digits.startsWith('20')
      ? RegExp(r'^201[0125]\d{8}$').hasMatch(digits)
      : RegExp(r'^[1-9]\d{7,14}$').hasMatch(digits);

  static String? locationValidator(String? location) {
    if (location == null || location.isEmpty) {
      return "locationEmpty".tr();
    }
    return null;
  }

  static String? validateEmpty(String? text) {
    if (text == null || text.isEmpty) {
      return "fieldEmpty".tr();
    }
    return null;
  }

  static String? timeValidator(String? time) {
    if (time == null || time.isEmpty) {
      return "timeEmpty".tr();
    }
    if (!RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d:[0-5]\d$').hasMatch(time)) {
      return "invalidTime".tr();
    }
    return null;
  }

  static String? ageValidator(String? age) {
    if (age == null || age.isEmpty) {
      return null;
    }
    final int? ageValue = int.tryParse(age);
    if (ageValue == null || ageValue < 18 || ageValue > 48) {
      return "invalidAge".tr();
    }
    return null;
  }

  static String? countryValidator(String? country) {
    if (country == null || country.isEmpty) {
      return "countryEmpty".tr();
    }
    return null;
  }

  static String? cityValidator(String? city) {
    if (city == null || city.isEmpty) {
      return "  ".tr();
    }
    return null;
  }

  /// Validates an Egyptian national ID (الرقم القومي المصري).
  /// Requirements: exactly 14 characters and digits only.
  static String? nationalIdValidator(String? id) {
    if (id == null || id.isEmpty) {
      return "nationalIdEmpty".tr();
    }
    // exactly 14 digits
    if (!RegExp(r'^\d{14}$').hasMatch(id)) {
      return "invalidNationalId".tr();
    }
    return null;
  }

  /// Returns true if the input contains only ASCII digits 0-9.
  /// This excludes Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩) and Eastern-Arabic digits (۰۱۲۳۴۵۶۷۸۹).
  static bool isAsciiDigitsOnly(String input) {
    return RegExp(r'^[0-9]+$').hasMatch(input);
  }

  static String? englishDigitsOnlyValidator(
    String? value, {
    bool allowEmpty = false,
  }) {
    if (value == null || value.isEmpty) {
      return allowEmpty ? null : "fieldEmpty".tr();
    }
    if (!isAsciiDigitsOnly(value)) {
      return "onlyEnglishDigits".tr();
    }
    return null;
  }

  /// كلمة مرور حساب الداشبورد (المناديب والمستخدمين) بنفس شروط السيرفر:
  /// 6 حروف على الأقل، فيهم رقم وحرف إنجليزي صغير.
  ///
  /// [required] = `false` في التعديل: الفاضي معناه "سيب القديمة".
  static String? accountPassword(String? value, {bool required = true}) {
    if (value == null || value.isEmpty) {
      return required ? 'validation.password_required'.tr() : null;
    }
    if (value.length < 6) return 'validation.password_min'.tr();
    if (!RegExp(r'\d').hasMatch(value)) return 'validation.password_digit'.tr();
    if (!RegExp('[a-z]').hasMatch(value)) {
      return 'validation.password_lowercase'.tr();
    }
    return null;
  }
}
