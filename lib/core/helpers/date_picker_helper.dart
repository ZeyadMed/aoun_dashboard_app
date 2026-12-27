part of 'helpers.dart';

/// اختيار تاريخ أو فترة. استخدمه بدل `showDatePicker` / `showDateRangePicker`
/// مباشرة: الـ calendar بياخد خطوطه من `textTheme`، ومقاسات التطبيق فيه
/// (`bodyLarge` = 30) أكبر من خانة اليوم فالأرقام كانت بتتقص.
abstract final class AppDatePicker {
  static Future<DateTime?> pickDate(
    BuildContext context, {
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
  }) =>
      showDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
        builder: _compactText,
      );

  static Future<DateTimeRange?> pickRange(
    BuildContext context, {
    required DateTime firstDate,
    required DateTime lastDate,
    DateTimeRange? initialDateRange,
  }) =>
      showDateRangePicker(
        context: context,
        firstDate: firstDate,
        lastDate: lastDate,
        initialDateRange: initialDateRange,
        builder: _compactText,
      );

  static Widget _compactText(BuildContext context, Widget? child) {
    final theme = Theme.of(context);
    final text = theme.textTheme;

    // خانات الـ calendar مقاسها ثابت في Flutter، فالخط ليه حد أقصى عشان
    // ميكبرش عنها على التابلت.
    TextStyle? sized(TextStyle? style, double size, {FontWeight? weight}) =>
        style?.copyWith(
          fontSize: size.sp.clamp(0.0, size * 1.2).toDouble(),
          fontWeight: weight,
        );

    return Theme(
      data: theme.copyWith(
        textTheme: text.copyWith(
          // الأيام والسنين وحقل الكتابة
          bodyLarge: sized(text.bodyLarge, 14),
          // أيام وشهور اختيار الفترة
          bodyMedium: sized(text.bodyMedium, 14),
          // التاريخ المختار في الهيدر
          headlineLarge: sized(text.headlineLarge, 20, weight: FontWeight.w600),
          headlineSmall: sized(text.headlineSmall, 18, weight: FontWeight.w600),
          titleLarge: sized(text.titleLarge, 16, weight: FontWeight.w600),
          // الشهر والسنة
          titleSmall: sized(text.titleSmall, 14, weight: FontWeight.w600),
          labelLarge: sized(text.labelLarge, 12),
        ),
      ),
      child: child!,
    );
  }
}
