part of 'extensions.dart';
extension StringExtensions on String {
  num get numerate => num.tryParse(this)??0;

  /// بتحوّل الأرقام العربية (٠-٩) والفارسية (۰-۹) لأرقام إنجليزية (0-9).
  ///
  /// الكيبورد العربي بيكتب أرقام عربية، والسيرفر والـ validators
  /// بيتوقعوا أرقام إنجليزية.
  String get toEnglishDigits {
    final buffer = StringBuffer();
    for (final rune in runes) {
      if (rune >= 0x0660 && rune <= 0x0669) {
        buffer.writeCharCode(rune - 0x0660 + 0x30); // ٠-٩
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        buffer.writeCharCode(rune - 0x06F0 + 0x30); // ۰-۹
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }
}
