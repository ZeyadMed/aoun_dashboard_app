import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/contract_details_model.dart';
import '../../../../shared/contract_badges.dart';
import '../logic/contract_actions_bloc.dart';
import 'contract_confirm_dialogs.dart';
import 'contract_tab_empty.dart';

/// تبويب "الأقساط": جدول الأقساط، وكل قسط فيه دفعات بيتفتح يعرضها.
///
/// الضغطة الطويلة على قسط مدفوع منه حاجة بتلغي كل الدفعات اللي لمسته.
///
/// بيرجع sliver لأنه جزء من `CustomScrollView` الشاشة.
class ContractInstallmentsTab extends StatelessWidget {
  const ContractInstallmentsTab({super.key, required this.details});

  final ContractDetails details;

  @override
  Widget build(BuildContext context) {
    final installments = details.installments;

    if (installments.isEmpty) {
      return ContractTabEmpty(
        icon: Icons.event_available_outlined,
        message: details.contract.paymentType.isCash
            ? 'contracts.no_installments_cash'.tr()
            : 'contracts.no_installments'.tr(),
      );
    }

    final horizontal = context.contentHorizontalPadding(16.w);

    return SliverPadding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 12.h, horizontal, 0),
      sliver: SliverList.separated(
        itemCount: installments.length,
        separatorBuilder: (_, _) => SizedBox(height: 8.h),
        itemBuilder: (context, index) => _InstallmentCard(
          installment: installments[index],
          details: details,
        ),
      ),
    );
  }
}

class _InstallmentCard extends StatefulWidget {
  const _InstallmentCard({required this.installment, required this.details});

  final ContractInstallment installment;
  final ContractDetails details;

  @override
  State<_InstallmentCard> createState() => _InstallmentCardState();
}

class _InstallmentCardState extends State<_InstallmentCard> {
  bool _expanded = false;

  ContractInstallment get _installment => widget.installment;

  bool get _hasParts => _installment.parts.isNotEmpty;

  /// "إلغاء دفعات القسط": للقسط اللي اتدفع فيه حاجة، في عقد مش ملغي.
  bool get _canCancelPayments =>
      getIt<PermissionsService>().canManageContracts &&
      _installment.paidAmount > 0 &&
      _installment.parts.isNotEmpty &&
      widget.details.contract.status != ContractStatus.cancelled;

  /// الضغطة الطويلة: قايمة فيها "إلغاء دفعات القسط"، وبعدها تأكيد بيوضّح
  /// السندات اللي هتتلغي.
  Future<void> _showActions() async {
    if (!_canCancelPayments) return;
    final bloc = context.read<ContractActionsBloc>();

    final selected = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.bgPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: ListTile(
            leading: Icon(Icons.undo, size: 22.sp, color: AppColors.error),
            title: Text(
              'contracts.cancel_installment_payments'.tr(),
              style: AppTextTheme.body2.copyWith(color: AppColors.error),
            ),
            onTap: () => Navigator.of(sheetContext).pop(true),
          ),
        ),
      ),
    );

    if (selected != true || !mounted) return;

    final confirmed = await CancelInstallmentPaymentsDialog.show(
      context,
      installment: _installment,
    );
    if (!confirmed) return;

    final details = widget.details;
    bloc.add(
      CancelInstallmentPaymentsEvent(
        details.id,
        installmentId: _installment.id,
        clientId: details.client.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final overdue = _installment.status == InstallmentStatus.overdue;

    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: _hasParts ? () => setState(() => _expanded = !_expanded) : null,
        onLongPress: _canCancelPayments ? _showActions : null,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: overdue
                  ? AppColors.error.withValues(alpha: 0.4)
                  : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Summary(installment: _installment, expanded: _expanded),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                alignment: AlignmentDirectional.topStart,
                child: _expanded
                    ? _Parts(parts: _installment.parts)
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// رقم القسط وتاريخه وقيمته وحالته، والمدفوع والباقي.
class _Summary extends StatelessWidget {
  const _Summary({required this.installment, required this.expanded});

  final ContractInstallment installment;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final hasParts = installment.parts.isNotEmpty;

    return Row(
      children: [
        Container(
          width: 34.r,
          height: 34.r,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.bgTertiary,
            shape: BoxShape.circle,
          ),
          child: Text(
            '${installment.sequence}',
            style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppFormat.date(installment.dueDate),
                maxLines: 1,
                style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 2.h),
              Text(
                'contracts.installment_paid_of'.tr(
                  namedArgs: {
                    'paid': AppFormat.money(installment.paidAmount),
                    'remaining': AppFormat.money(installment.remaining),
                  },
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
              ),
            ],
          ),
        ),
        SizedBox(width: 8.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              AppFormat.money(installment.dueAmount),
              maxLines: 1,
              style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4.h),
            InstallmentStatusChip(status: installment.status),
          ],
        ),
        if (hasParts) ...[
          SizedBox(width: 4.w),
          AnimatedRotation(
            turns: expanded ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            child: Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20.sp,
              color: AppColors.textHint,
            ),
          ),
        ],
      ],
    );
  }
}

/// الدفعات اللي اتسددت على القسط: التاريخ، المبلغ، الخزنة، ورقم السند.
class _Parts extends StatelessWidget {
  const _Parts({required this.parts});

  final List<InstallmentPart> parts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1),
          for (final part in parts)
            Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.receipt_outlined,
                    size: 16.sp,
                    color: AppColors.textHint,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          [
                            AppFormat.date(part.date),
                            ?part.treasuryName,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.caption.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (part.voucherNumber.isNotEmpty)
                          Text(
                            'contracts.voucher_no'.tr(
                              namedArgs: {'no': part.voucherNumber},
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextTheme.caption.copyWith(
                              fontSize: 11.sp,
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    AppFormat.money(part.amount),
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
