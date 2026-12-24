part of '../widgets.dart';

/// حقل البحث فوق الليستات.
///
/// الـ debounce نفسه متعمول في الـ bloc، فالـ widget دي بتبعت كل تغيير
/// على طول من غير تأخير محلي.
class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
    this.autofocus = false,
  });

  final TextEditingController controller;

  /// نص مترجم جاهز.
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      style: AppTextTheme.body2,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: AppTextTheme.caption.copyWith(color: AppColors.textHint),
        prefixIcon: Icon(Icons.search, size: 20.sp, color: AppColors.textHint),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              onPressed: onClear,
              icon: Icon(Icons.close, size: 18.sp),
              color: AppColors.textHint,
            );
          },
        ),
        filled: true,
        fillColor: AppColors.bgSecondary,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.mainAppColor),
        ),
      ),
    );
  }
}
