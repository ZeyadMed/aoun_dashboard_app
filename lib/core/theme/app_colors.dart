import 'package:flutter/material.dart';

class AppColors {
  // ─── Main Colors ─────────────────────────────────
  static const Color mainAppColor = Color(0xff0A4632); // primary — أخضر لوجو عون
  static const Color brandGreen = Color(0xff0A4632); // أخضر لوجو عون للتقسيط
  static const Color brandGold = Color(0xffCF9A2E); // دهبي لوجو عون للتقسيط
  static const Color secondaryColor = brandGold; // secondary — دهبي اللوجو
  static const Color accentGreen = Color(0xff3B6D11);
  static const Color accentTeal = Color(0xff0F6E56);
  static const Color accentRed = Color(0xffA32D2D);
  static const Color accentPurple = mainAppColor;

  // ─── Light variants ───────────────────────────────
  static const Color mainLight = Color(0xffE4F0EA);
  static const Color secondaryLight = Color(0xffFBF1DC);
  static const Color greenLight = Color(0xffEAF3DE);
  static const Color tealLight = Color(0xffE1F5EE);
  static const Color redLight = Color(0xffFCEBEB);
  static const Color purpleLight = mainLight;

  // ─── Background ───────────────────────────────────
  static const Color bgPrimary = Color(0xffF8F7F5);
  static const Color bgSecondary = Color(0xffffffff);
  static const Color bgTertiary = Color(0xffF1EFE8);

  // ─── Text ─────────────────────────────────────────
  static const Color textPrimary = Color(0xff1A1A18);
  static const Color textSecondary = Color(0xff5F5E5A);
  static const Color textHint = Color(0xff888780);

  // ─── Border ───────────────────────────────────────
  static const Color border = Color(0xffE0DDD6);
  static const Color borderDark = Color(0xffC8C4BC);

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

  // ─── Legacy aliases (text_styles compatibility) ───
  static const Color semiBlackColor = Color(0xff2D2D2D);
  static const Color darkTextColor = textPrimary;
  static const Color greyColor = Color(0xff6B7280);
  static const Color greyColor4 = Color(0xff9CA3AF);
  static const Color lightBlueColor2 = Color(0xffBFDCCD);
  static const Color orangeColor = secondaryColor;
  static const Color whiteColor = Color(0xffFFFFFF);
  static const Color primaryColor = mainAppColor;
  static const Color greenColor = success;
  static const Color blackColor = Color(0xff000000);
  static const Color lightTextColor = textHint;
  static const Color hintTextColor = textHint;

  // ─── Aliases used by feature screens ──────────────
  static const Color amber = secondaryColor;
  static const Color amberLight = secondaryLight;
  static const Color teal = accentTeal;
  static const Color tealAccent = accentTeal;
  static const Color green = success;
}
