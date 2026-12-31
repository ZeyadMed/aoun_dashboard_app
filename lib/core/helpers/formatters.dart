part of "helpers.dart";

/// ─────────────────────────────────────────────────────────────
/// تنسيق الأرقام والتواريخ المستخدم في كل الشاشات.
///
/// القاعدة: أي مبلغ أو تاريخ بيتعرض للمستخدم لازم يعدّي من هنا،
/// عشان الشكل يفضل موحّد في التطبيق كله.
/// ─────────────────────────────────────────────────────────────
abstract final class AppFormat {
  const AppFormat._();

  static final NumberFormat _money = NumberFormat('#,##0.##', 'en');
  static final NumberFormat _int = NumberFormat('#,##0', 'en');
  static final DateFormat _date = DateFormat('yyyy/MM/dd', 'en');
  static final DateFormat _dateTime = DateFormat('yyyy/MM/dd - hh:mm a', 'en');
  static final DateFormat _apiDate = DateFormat('yyyy-MM-dd', 'en');
  static final DateFormat _apiDateTime =
      DateFormat("yyyy-MM-dd'T'HH:mm:ss", 'en');

  /// مبلغ من غير عملة: `21000` → `21,000`.
  static String number(num? value) {
    if (value == null) return '-';
    return _money.format(value);
  }

  static String integer(num? value) => value == null ? '-' : _int.format(value);

  /// مبلغ بالعملة: `21000` → `21,000 ج.م`.
  static String money(num? value) {
    if (value == null) return '-';
    return '${_money.format(value)} ${'common.currency'.tr()}';
  }

  static final NumberFormat _compact = NumberFormat('#,##0.#', 'en');

  /// رقم مختصر للكروت الصغيرة: `850000` → `850 ألف`، `1200000` →
  /// `1.2 مليون`، و`950` → `950`. بيحافظ على السالب.
  ///
  /// الرقم الكامل لازم يتعرض في مكان تاني (BottomSheet أو Tooltip).
  static String compact(num? value) {
    if (value == null) return '-';
    final abs = value.abs();
    if (abs >= 1000000) {
      return '${_compact.format(value / 1000000)} ${'common.million'.tr()}';
    }
    if (abs >= 1000) {
      return '${_compact.format(value / 1000)} ${'common.thousand'.tr()}';
    }
    return _money.format(value);
  }

  /// [compact] بالعملة: `850000` → `850 ألف ج.م`.
  static String compactMoney(num? value) {
    if (value == null) return '-';
    return '${compact(value)} ${'common.currency'.tr()}';
  }

  /// نسبة مئوية: `50` → `50%`، `12.5` → `12.5%`.
  static String percent(num? value) {
    if (value == null) return '-';
    return '${_money.format(value)}%';
  }

  /// تاريخ قصير: `2026/10/15`.
  static String date(DateTime? value) =>
      value == null ? '-' : _date.format(value);

  /// الشهر والسنة: `ديسمبر 2026` — لعناوين الحركات المجمّعة بالشهر.
  static String monthYear(DateTime? value) => value == null
      ? '-'
      : '${'common.month_${value.month}'.tr()} ${value.year}';

  static String dateTime(DateTime? value) =>
      value == null ? '-' : _dateTime.format(value);

  static final DateFormat _time = DateFormat('hh:mm a', 'en');

  /// الوقت بس بالتوقيت المحلي: `12:30 PM`.
  static String time(DateTime? value) =>
      value == null ? '-' : _time.format(value.toLocal());

  /// وقت نسبي: "الآن"، "منذ 5 دقائق"، "منذ ساعتين"، "منذ 3 أيام". بعد شهر
  /// بيرجع التاريخ العادي.
  ///
  /// الـ API بيرجع التواريخ من غير timezone، فبتتقارن بالوقت المحلي زي
  /// ما هي.
  static String relative(DateTime? value, {DateTime? now}) {
    if (value == null) return '-';
    final diff = (now ?? DateTime.now()).difference(value);
    if (diff.inMinutes < 1) return 'common.ago_now'.tr();
    if (diff.inMinutes < 60) {
      return 'common.ago_minutes'.plural(diff.inMinutes);
    }
    if (diff.inHours < 24) return 'common.ago_hours'.plural(diff.inHours);
    if (diff.inDays < 30) return 'common.ago_days'.plural(diff.inDays);
    return date(value);
  }

  // ─── صيغ الـ API (مش للعرض) ─────────────────────────────────

  /// `DateOnly` في الـ API: `2026-12-22`.
  static String apiDate(DateTime value) => _apiDate.format(value);

  /// `DateTime` في الـ API من غير وقت ولا timezone: `2026-12-22T00:00:00`.
  static String apiDateTime(DateTime value) =>
      _apiDateTime.format(DateTime(value.year, value.month, value.day));

  /// `DateTime` في الـ API **بالوقت** ومن غير timezone:
  /// `2026-12-22T10:30:00` — لما الترتيب بالوقت بيفرق (الدفعات مثلاً).
  static String apiTimestamp(DateTime value) => _apiDateTime.format(value);

  /// بيقرّب لرقمين عشريين (للمبالغ المحسوبة قبل إرسالها) — النص بيتقرّب
  /// بعيد عن الصفر (`0.005` → `0.01`).
  static double round2(num value) => (value * 100).roundToDouble() / 100;

  /// زي [round2] بس لـ 3 أرقام (الكميات).
  static double round3(num value) => (value * 1000).roundToDouble() / 1000;

  /// مبلغ مقرّب لأقرب جنيه بالعملة: `1234.6` → `1,235 ج.م`، و`null` → `—`.
  static String roundedMoney(num? value) {
    if (value == null) return '—';
    return '${_int.format(value.round())} ${'common.currency'.tr()}';
  }

  static final NumberFormat _quantity = NumberFormat('#,##0.###', 'en');

  /// كمية لحد 3 أرقام عشرية: `1.5` → `1.5`، `2.125` → `2.125`.
  static String quantity(num? value) =>
      value == null ? '-' : _quantity.format(value);

  /// تاريخ من غير وقت → الساعة 12 الضهر **محلي** → UTC ISO:
  /// `2026-12-24` → `2026-12-24T10:00:00.000Z` (في مصر). الضهر بيمنع إن
  /// اليوم يتزحلق لما السيرفر يحوّل الـ timezone.
  static String apiNoonUtc(DateTime value) =>
      DateTime(value.year, value.month, value.day, 12)
          .toUtc()
          .toIso8601String();

  /// رقم كقيمة أولية في حقل نص قابل للتعديل — من غير فواصل آلاف عشان
  /// [parseNumber] يقراه تاني: `1500.0` → `1500`، `12.5` → `12.5`،
  /// و`null` → فاضي.
  static String editable(num? value) {
    if (value == null) return '';
    final rounded = round2(value);
    return rounded == rounded.truncateToDouble()
        ? '${rounded.toInt()}'
        : '$rounded';
  }

  /// بيحوّل نص من حقل أرقام (ممكن يكون بأرقام عربية) لرقم، و`null` لو فاضي
  /// أو مش رقم.
  static num? parseNumber(String? text) {
    final raw = text?.trim().toEnglishDigits.replaceAll('٫', '.') ?? '';
    if (raw.isEmpty) return null;
    return num.tryParse(raw);
  }

  /// بتحوّل أي قيمة جاية من الـ API لـ [DateTime]، و`null` لو مش صالحة.
  static DateTime? parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  /// رقم موبايل للعرض: من غيرها `+966...` بتظهر في الـ RTL و`+` على
  /// اليمين بعد الرقم.
  static String phone(String? value) {
    final text = value?.trim() ?? '';
    return text.startsWith('+') ? '\u200E$text' : text;
  }

  /// رقم الموبايل بصيغة واتساب الدولية من غير `+`. بيشيل أي رموز أو
  /// مسافات الأول.
  ///
  /// - المصري: `01012345678` → `201012345678`.
  /// - الدولي: `+966512345678` أو `00966512345678` → `966512345678`.
  static String whatsappNumber(String? phone) {
    if (phone == null) return '';
    final raw = phone.toEnglishDigits.trim();
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    if (raw.startsWith('+')) return digits;
    if (digits.startsWith('00')) return digits.substring(2);
    if (digits.startsWith('0')) return '20${digits.substring(1)}';
    // مصري من غير الصفر: 1012345678.
    if (RegExp(r'^1[0125]\d{8}$').hasMatch(digits)) return '20$digits';
    // 11 رقم أو أكتر من غير صفر في الأول = كود الدولة موجود بالفعل.
    if (digits.length >= 11) return digits;
    return '20$digits';
  }

  /// أول حرف من الاسم، للـ avatar اللي مفيش ليها صورة.
  static String initial(String? name) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) return '؟';
    return trimmed.characters.first;
  }
}

/// بيحوّل الأرقام العربية لإنجليزية أثناء الكتابة.
///
/// حطه في `inputFormatters` لأي حقل أرقام (تليفون، رقم قومي...) عشان
/// المستخدم يقدر يكتب بالكيبورد العربي من غير ما الـ validation تفشل.
class EnglishDigitsInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // "٫" (الفاصلة العشرية العربية) → "." — نفس الطول، فالمؤشر مبيتحركش.
    final converted = newValue.text.toEnglishDigits.replaceAll('٫', '.');
    if (converted == newValue.text) return newValue;

    // التحويل حرف بحرف، فطول النص وموضع المؤشر مبيتغيروش.
    return newValue.copyWith(text: converted);
  }
}

/// بيقبل رقم عشري موجب بس: أرقام وعلامة عشرية واحدة، و[decimals] أرقام
/// بعدها بالكتير. أي إدخال تاني بيترفض والنص بيفضل زي ما هو.
///
/// حطه **بعد** [EnglishDigitsInputFormatter] عشان الأرقام العربية تتحوّل الأول.
class DecimalInputFormatter extends TextInputFormatter {
  DecimalInputFormatter({this.decimals = 2})
      : _pattern = RegExp('^\\d*\\.?\\d{0,$decimals}\$');

  final int decimals;
  final RegExp _pattern;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // الكيبورد العربي بيكتب "٫" كعلامة عشرية — نفس الطول، فالمؤشر مبيتأثرش.
    final text = newValue.text.replaceAll('٫', '.');
    if (!_pattern.hasMatch(text)) return oldValue;
    return text == newValue.text ? newValue : newValue.copyWith(text: text);
  }
}

/// بيسيب الأرقام و`+` واحدة في الأول، ويشيل المسافات والشرط (عشان لصق رقم
/// زي `+966 51 234 5678` يشتغل).
///
/// الحد 17 = `00` + أطول رقم دولي (15).
class PhoneInputFormatter extends TextInputFormatter {
  static const int maxLength = 17;

  static String _clean(String text) {
    // اللصق من جهات الاتصال ممكن يجيب علامات اتجاه مخفية قبل الـ `+`.
    final kept = text.replaceAll(RegExp(r'[^0-9+]'), '');
    final digits = kept.replaceAll('+', '');
    return kept.startsWith('+') ? '+$digits' : digits;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = _clean(newValue.text);
    if (text.length > maxLength) return oldValue;
    if (text == newValue.text) return newValue;

    final end = newValue.selection.end;
    final cursor = end < 0
        ? text.length
        : _clean(newValue.text.substring(0, end)).length.clamp(0, text.length);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

/// فورماترات جاهزة لحقول الأرقام في كل الفورمز.
abstract final class AppInputFormatters {
  const AppInputFormatters._();

  /// موبايل: أرقام إنجليزية بس مع `+` اختيارية في الأول لكود الدولة.
  static List<TextInputFormatter> phone() => [
        EnglishDigitsInputFormatter(),
        PhoneInputFormatter(),
      ];

  /// الرقم القومي: أرقام إنجليزية بس، 14 رقم.
  static List<TextInputFormatter> nationalId() => [
        EnglishDigitsInputFormatter(),
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(14),
      ];

  /// عدد صحيح موجب (كمية، عدد أقساط...).
  static List<TextInputFormatter> integer({int maxLength = 6}) => [
        EnglishDigitsInputFormatter(),
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(maxLength),
      ];

  /// مبلغ أو نسبة برقمين عشريين بالكتير.
  static List<TextInputFormatter> decimal({int decimals = 2}) => [
        EnglishDigitsInputFormatter(),
        DecimalInputFormatter(decimals: decimals),
        LengthLimitingTextInputFormatter(12),
      ];
}
