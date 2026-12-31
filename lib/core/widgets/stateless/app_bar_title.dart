part of '../widgets.dart';

/// عنوان الـ AppBar الموحّد: سطر واحد في النص، ولو طويل بيصغر لحد ما يبان
/// كله بدل ما يتقص من الجنب أو من فوق وتحت.
class AppBarTitle extends StatelessWidget {
  const AppBarTitle(this.text, {super.key, this.style});

  /// نص مترجم جاهز.
  final String text;
  final TextStyle? style;

  /// ألوان أيقونات الـ status bar فوق AppBar خلفيته بلون الشاشة (مش ملوّن):
  /// غامقة في الوضع الفاتح وفاتحة في الغامق.
  static SystemUiOverlayStyle overlayStyle(BuildContext context) {
    final isDark = context.isDarkMode;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        textAlign: TextAlign.center,
        style: style ?? TextStyles.darkBold20,
      ),
    );
  }
}
