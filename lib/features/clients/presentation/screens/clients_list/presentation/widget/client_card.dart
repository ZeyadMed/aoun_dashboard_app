// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين
// بتاعة Flutter، فبنخفيها من هنا.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/client_avatar.dart';
import '../../../../shared/client_badges.dart';
import '../../../../shared/client_contact_actions.dart';
import '../../data/clients_list_model_request.dart';

/// كارت العميل في الليستة.
///
/// السحب ناحية البداية بيتصل، وناحية النهاية بيفتح واتساب. الكارت بيرجع
/// مكانه بعد السحب (مش بيتمسح).
class ClientCard extends StatelessWidget {
  const ClientCard({
    super.key,
    required this.client,
    required this.onTap,
    this.onRemind,
    this.onUnavailable,
  });

  final ClientListItem client;
  final VoidCallback onTap;

  /// لو مش `null` بيظهر زرار "تذكير" — في فلتر المتأخرين بس.
  final VoidCallback? onRemind;

  /// بتتنادى لو تطبيق الاتصال أو الواتساب مش متاح.
  final VoidCallback? onUnavailable;

  Future<bool> _onSwipe(DismissDirection direction) async {
    final ok = direction == DismissDirection.startToEnd
        ? await AppLauncher.call(client.phoneNumber)
        : await AppLauncher.whatsapp(client.phoneNumber);
    if (!ok) onUnavailable?.call();

    // `false` = الكارت يرجع مكانه، السحب أكشن مش حذف.
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('client-${client.id}'),
      confirmDismiss: _onSwipe,
      background: const _SwipeBackground(
        icon: Icons.phone,
        color: AppColors.info,
        background: AppColors.infoLight,
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: const _SwipeBackground(
        icon: Icons.chat,
        color: AppColors.whatsapp,
        background: AppColors.whatsappLight,
        alignment: AlignmentDirectional.centerEnd,
      ),
      // العميل المعطّل بيبهت شوية عشان يبان إنه مش نشط.
      child: Opacity(
        opacity: client.isActive ? 1 : 0.6,
        child: Material(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(14.r),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14.r),
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(client: client),
                  if (client.goods != null) ...[
                    SizedBox(height: 10.h),
                    _Goods(goods: client.goods!),
                  ],
                  if (client.progress != null) ...[
                    SizedBox(height: 10.h),
                    _Progress(client: client),
                  ],
                  if (client.hasOverdue) ...[
                    SizedBox(height: 10.h),
                    _OverdueBanner(client: client),
                  ],
                  if (onRemind != null && client.hasOverdue) ...[
                    SizedBox(height: 10.h),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: ClientRemindButton(onTap: onRemind!),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// الخلفية اللي بتظهر تحت الكارت أثناء السحب.
class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.icon,
    required this.color,
    required this.background,
    required this.alignment,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Icon(icon, color: color, size: 26.sp),
    );
  }
}

/// الصورة والاسم والتليفون، والتقييم والحالة.
class _Header extends StatelessWidget {
  const _Header({required this.client});

  final ClientListItem client;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClientAvatar(name: client.fullName, imageUrl: client.imageUrl),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      client.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.h4,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  ClientRatingBadge(rating: client.rating),
                ],
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Icon(
                    Icons.phone_outlined,
                    size: 13.sp,
                    color: AppColors.textHint,
                  ),
                  SizedBox(width: 4.w),
                  Flexible(
                    child: Text(
                      AppFormat.phone(client.phoneNumber),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      // الأرقام بتتقري من الشمال لليمين حتى في الواجهة العربية.
                      textDirection: TextDirection.ltr,
                      style: AppTextTheme.caption,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              Wrap(
                spacing: 6.w,
                runSpacing: 4.h,
                children: [
                  ClientStatusChip(status: client.status),
                  if (!client.isActive) const ClientInactiveBadge(),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// أسماء المنتجات في سطر واحد.
class _Goods extends StatelessWidget {
  const _Goods({required this.goods});

  final String goods;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.inventory_2_outlined,
          size: 14.sp,
          color: AppColors.textHint,
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            goods,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption,
          ),
        ),
      ],
    );
  }
}

/// شريط التقدّم في السداد، وجنبه المبلغ الباقي.
class _Progress extends StatelessWidget {
  const _Progress({required this.client});

  final ClientListItem client;

  @override
  Widget build(BuildContext context) {
    final installment = client.installmentAmount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              client.installmentProgress ?? '',
              textDirection: TextDirection.ltr,
              style: AppTextTheme.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            // قيمة القسط ونوع السداد في العقد الرئيسي — بتتقص الأول لو
            // المساحة ضيقة، و"الباقي" يفضل ظاهر.
            Expanded(
              child: installment == null
                  ? const SizedBox.shrink()
                  : Text(
                      ' · ${AppFormat.money(installment)} · '
                      '${client.paymentFrequency.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.mainAppColor,
                      ),
                    ),
            ),
            SizedBox(width: 6.w),
            Text(
              'clients.remaining'.tr(
                namedArgs: {'amount': AppFormat.money(client.remainingAmount)},
              ),
              maxLines: 1,
              style: AppTextTheme.caption.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: LinearProgressIndicator(
            value: client.progress,
            minHeight: 6.h,
            backgroundColor: AppColors.bgTertiary,
            valueColor: AlwaysStoppedAnimation(
              client.hasOverdue ? AppColors.warning : AppColors.success,
            ),
          ),
        ),
      ],
    );
  }
}

/// الشريط الأحمر اللي بيلخّص الأقساط المتأخرة.
class _OverdueBanner extends StatelessWidget {
  const _OverdueBanner({required this.client});

  final ClientListItem client;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 14.sp,
            color: AppColors.error,
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              'clients.overdue_banner'.tr(
                namedArgs: {
                  'count': '${client.overdueInstallmentsCount}',
                  'amount': AppFormat.money(client.overdueInstallmentsAmount),
                  'days': '${client.maxDelayDays}',
                },
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.error,
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
