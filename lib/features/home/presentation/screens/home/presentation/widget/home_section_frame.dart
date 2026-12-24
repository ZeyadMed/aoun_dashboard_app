import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/home_section_bloc.dart';

/// عنوان القسم، وعنوان فرعي و[trailing] اختياريين.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  /// نص مترجم جاهز.
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.h4,
              ),
              if (subtitle != null) ...[
                SizedBox(height: 2.h),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption,
                ),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// الكارت الأبيض اللي بيلف محتوى القسم.
class HomeCard extends StatelessWidget {
  const HomeCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

/// مستطيل رمادي بيلمع مكان المحتوى أثناء التحميل الأول.
class HomeShimmerBox extends StatelessWidget {
  const HomeShimmerBox({super.key, required this.height});

  /// الارتفاع قبل التحجيم (بيتحجّم بـ `.r`).
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: CustomShimmerWidget(height: height.r),
    );
  }
}

/// خطأ صغير جوه القسم، مع زرار إعادة المحاولة — باقي الشاشة بيفضل شغّال.
class HomeSectionError extends StatelessWidget {
  const HomeSectionError({super.key, this.message, required this.onRetry});

  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return HomeCard(
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 22.sp, color: AppColors.error),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message ?? 'home.section_error'.tr(),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: onRetry,
            icon: Icon(Icons.refresh, size: 16.sp),
            label: Text('common.retry'.tr(), style: AppTextTheme.caption),
          ),
        ],
      ),
    );
  }
}

/// حالة فاضية صغيرة جوه القسم: أيقونة ونص.
class HomeSectionEmpty extends StatelessWidget {
  const HomeSectionEmpty({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Column(
        children: [
          Icon(icon, size: 36.sp, color: AppColors.textHint),
          SizedBox(height: 8.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
          ),
          if (subtitle != null) ...[
            SizedBox(height: 4.h),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption,
            ),
          ],
        ],
      ),
    );
  }
}

/// بيبني قسم من أقسام الرئيسية بكل حالاته من [B]:
///
/// * 403 ([ForbiddenFailure]) → القسم بيختفي خالص.
/// * أول تحميل → [loading].
/// * خطأ ومفيش بيانات → [HomeSectionError] بزرار إعادة المحاولة.
/// * فيه بيانات → [builder] (حتى لو التحديث فشل — الـ listener بيعرض
///   SnackBar، والبيانات القديمة تفضل ظاهرة).
class HomeSectionBuilder<B extends HomeSectionBloc<T>, T>
    extends StatelessWidget {
  const HomeSectionBuilder({
    super.key,
    required this.header,
    required this.loading,
    required this.builder,
  });

  final Widget header;
  final Widget loading;
  final Widget Function(BuildContext context, T data) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<B, BaseState<T>>(
      builder: (context, state) {
        if (state.failure is ForbiddenFailure) return const SizedBox.shrink();

        final data = state.data;
        final Widget content;
        if (data != null) {
          content = builder(context, data);
        } else if (state.status == Status.failure) {
          content = HomeSectionError(
            message: state.errorMessage,
            onRetry: () =>
                context.read<B>().add(const LoadHomeSectionEvent()),
          );
        } else {
          content = loading;
        }

        return Padding(
          padding: EdgeInsets.only(bottom: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [header, SizedBox(height: 10.h), content],
          ),
        );
      },
    );
  }
}
