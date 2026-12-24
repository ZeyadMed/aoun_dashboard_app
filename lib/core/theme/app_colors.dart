import 'package:flutter/material.dart';

class AppColors {
  /// الوضع الحالي — بيتظبط تلقائي من `MaterialApp.builder` في main.dart
  /// (متغيّرهوش يدوي). الألوان المحايدة تحت بتتقلب حسبه.
  static bool isDark = false;

  static AppPalette get palette => isDark ? AppPalette.dark : AppPalette.light;

  // ─── Main Colors ─────────────────────────────────
  static Color get mainAppColor => palette.primary; // primary — أخضر لوجو عون
  static const Color brandGreen = Color(0xff0A4632); // أخضر لوجو عون للتقسيط
  static const Color brandGold = Color(0xffCF9A2E); // دهبي لوجو عون للتقسيط
  static const Color secondaryColor = brandGold; // secondary — دهبي اللوجو
  static const Color accentGreen = Color(0xff3B6D11);
  static const Color accentTeal = Color(0xff0F6E56);
  static const Color accentRed = Color(0xffA32D2D);
  static Color get accentPurple => mainAppColor;

  // ─── Light variants ───────────────────────────────
  static Color get mainLight => palette.primarySoft;
  static const Color secondaryLight = Color(0xffFBF1DC);
  static const Color greenLight = Color(0xffEAF3DE);
  static const Color tealLight = Color(0xffE1F5EE);
  static const Color redLight = Color(0xffFCEBEB);
  static Color get purpleLight => mainLight;

  // ─── Background ───────────────────────────────────
  static Color get bgPrimary => palette.bgPrimary;
  static Color get bgSecondary => palette.bgSecondary;
  static Color get bgTertiary => palette.bgTertiary;

  // ─── Text ─────────────────────────────────────────
  static Color get textPrimary => palette.textPrimary;
  static Color get textSecondary => palette.textSecondary;
  static Color get textHint => palette.textHint;

  // ─── Border ───────────────────────────────────────
  static Color get border => palette.border;
  static Color get borderDark => palette.borderDark;

  // ─── Status ───────────────────────────────────────
  static const Color success = Color(0xff3B6D11);
  static const Color successLight = Color(0xffEAF3DE);
  static const Color warning = Color(0xff854F0B);
  static const Color warningLight = Color(0xffFAEEDA);
  static const Color error = Color(0xffA32D2D);
  static const Color errorLight = Color(0xffFCEBEB);

  /// مستوى "حرج" في تنبيهات المخزون (بين الأحمر والأصفر).
  static const Color orange = Color(0xffC2410C);
  static const Color orangeLight = Color(0xffFFEDD5);

  /// رسملة الأرباح في موديول المساهمين.
  static const Color violet = Color(0xff6D28D9);
  static const Color violetLight = Color(0xffEDE9FE);
  static const Color info = Color(0xff0C447C);
  static const Color infoLight = Color(0xffE6F1FB);

  // ─── WhatsApp ──────────────────────────────────────
  static const Color whatsapp = Color(0xff25D366);
  static const Color whatsappLight = Color(0xffE8F9F1);

  // ─── Gradients ────────────────────────────────────
  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xff0A4632), Color(0xff17704F)],
  );

  /// زرار فاتورة المورد في العقد المباشر (زي الداشبورد) — 135°.
  static const LinearGradient invoiceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xffFF9F43), Color(0xffEE5A24)],
  );
  static const Color invoiceShadow = Color(0x59EE5A24); // rgba(238,90,36,.35)

  // ─── Legacy aliases (text_styles compatibility) ───
  static const Color semiBlackColor = Color(0xff2D2D2D);
  static Color get darkTextColor => textPrimary;
  static const Color greyColor = Color(0xff6B7280);
  static const Color greyColor4 = Color(0xff9CA3AF);
  static Color get lightBlueColor2 => palette.highlight;
  static const Color orangeColor = secondaryColor;
  static const Color whiteColor = Color(0xffFFFFFF);
  static Color get primaryColor => mainAppColor;
  static const Color greenColor = success;
  static const Color blackColor = Color(0xff000000);
  static Color get lightTextColor => textHint;
  static Color get hintTextColor => textHint;

  // ─── Aliases used by feature screens ──────────────
  static const Color amber = secondaryColor;
  static const Color amberLight = secondaryLight;
  static const Color teal = accentTeal;
  static const Color tealAccent = accentTeal;
  static const Color green = success;
}

/// الألوان المحايدة (خلفيات، كروت، نصوص، حدود، اللون الأساسي) للوضعين.
/// الشاشات متستخدمهاش مباشرة — بتستخدم `AppColors.*` اللي بيختار منها.
class AppPalette {
  const AppPalette({
    required this.primary,
    required this.primarySoft,
    required this.bgPrimary,
    required this.bgSecondary,
    required this.bgTertiary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.border,
    required this.borderDark,
    required this.highlight,
  });

  final Color primary;
  final Color primarySoft;
  final Color bgPrimary;
  final Color bgSecondary;
  final Color bgTertiary;
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;
  final Color border;
  final Color borderDark;
  final Color highlight;

  static const AppPalette light = AppPalette(
    primary: Color(0xff0A4632),
    primarySoft: Color(0xffE4F0EA),
    bgPrimary: Color(0xffF8F7F5),
    bgSecondary: Color(0xffffffff),
    bgTertiary: Color(0xffF1EFE8),
    textPrimary: Color(0xff1A1A18),
    textSecondary: Color(0xff5F5E5A),
    textHint: Color(0xff888780),
    border: Color(0xffE0DDD6),
    borderDark: Color(0xffC8C4BC),
    highlight: Color(0xffBFDCCD),
  );

  /// الوضع الغامق: كحلي (navy) بدل الأسود، ونصوص فاتحة.
  static const AppPalette dark = AppPalette(
    primary: Color(0xff2E9E6E),
    primarySoft: Color(0xff1B3A3E),
    bgPrimary: Color(0xff0F1B2D),
    bgSecondary: Color(0xff1A2942),
    bgTertiary: Color(0xff22344F),
    textPrimary: Color(0xffEEF2F8),
    textSecondary: Color(0xffB6C0D1),
    textHint: Color(0xff8494AD),
    border: Color(0xff2C3F5E),
    borderDark: Color(0xff3A5078),
    highlight: Color(0xff24504A),
  );
}
