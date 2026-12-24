import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/extensions/extensions.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/permissions/permissions.dart';
import '../../../../../core/service_locator/init/init.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../models/treasury_operation_model.dart';
import '../treasury_widgets.dart';
import 'operation_tile.dart';

/// اللي المستخدم اختاره من شيت التفاصيل — الليستة اللي وراه هي اللي
/// بتنفّذه (عشان الـ blocs بتاعتها).
enum OperationDetailsAction { edit, delete, openContract }

/// BottomSheet تفاصيل حركة خزنة.
abstract final class OperationDetailsSheet {
  const OperationDetailsSheet._();

  static Future<OperationDetailsAction?> show(
    BuildContext context,
    TreasuryOperation operation,
  ) => showModalBottomSheet<OperationDetailsAction>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _OperationDetails(operation: operation),
  );
}

class _OperationDetails extends StatelessWidget {
  const _OperationDetails({required this.operation});

  final TreasuryOperation operation;

  @override
  Widget build(BuildContext context) {
    final op = operation;
    final permissions = getIt<PermissionsService>();
    final allowed = permissions.canChangeTreasuryEntry(op.referenceType);
    final canEdit = op.canEdit && allowed;
    final canDelete = op.canDelete && allowed;
    final canOpenContract =
        op.referenceType.isContract && op.referenceId != null;
    final party = op.displayPartyName;

    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: context.isTablet ? 600 : double.infinity,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetHeader(title: 'operations.details_title'.tr()),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12.h,
                  children: [
                    _AmountHeader(operation: op),
                    _DetailRow(
                      label: 'operations.description'.tr(),
                      value: op.description.isEmpty ? '-' : op.description,
                    ),
                    _DetailRow(
                      label: 'treasury_common.treasury'.tr(),
                      value: op.treasuryName,
                    ),
                    _DetailRow(
                      label: 'operations.date_time'.tr(),
                      value: AppFormat.dateTime(op.date),
                    ),
                    _DetailRow(
                      label: 'operations.user'.tr(),
                      value: op.userName ?? '-',
                    ),
                    _DetailRow(
                      label: 'operations.reference_type'.tr(),
                      value: op.referenceType.label,
                    ),
                    _DetailRow(
                      label: 'operations.party'.tr(),
                      value: party == null
                          ? '-'
                          : '${op.partyType.label} · $party',
                    ),
                    _DetailRow(
                      label: 'treasury_common.amount'.tr(),
                      value: AppFormat.money(op.amount),
                    ),
                    _DetailRow(
                      label: 'operations.balance_after'.tr(),
                      valueWidget: SignedMoneyText(
                        op.balanceAfter,
                        positiveColor: AppColors.textPrimary,
                        style: AppTextTheme.body2.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        alignment: AlignmentDirectional.centerEnd,
                      ),
                    ),
                    if (!op.canEdit)
                      TreasuryBanner.info(
                        message: 'treasury_common.edited_from_origin'.tr(),
                      ),
                    if (canOpenContract)
                      OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.of(context)
                                .pop(OperationDetailsAction.openContract),
                        icon: Icon(Icons.description_outlined, size: 18.sp),
                        label: Text('treasury_common.open_contract'.tr()),
                      ),
                    if (canEdit || canDelete)
                      Row(
                        spacing: 10.w,
                        children: [
                          if (canEdit)
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () =>
                                    Navigator.of(context)
                                        .pop(OperationDetailsAction.edit),
                                icon: Icon(Icons.edit_outlined, size: 18.sp),
                                label: Text('common.edit'.tr()),
                              ),
                            ),
                          if (canDelete)
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.error,
                                  side: const BorderSide(
                                    color: AppColors.error,
                                  ),
                                ),
                                onPressed: () =>
                                    Navigator.of(context)
                                        .pop(OperationDetailsAction.delete),
                                icon: Icon(Icons.delete_outline, size: 18.sp),
                                label: Text('common.delete'.tr()),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// السهم والمبلغ بإشارته بخط كبير.
class _AmountHeader extends StatelessWidget {
  const _AmountHeader({required this.operation});

  final TreasuryOperation operation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: operation.isReceipt
            ? AppColors.successLight
            : AppColors.errorLight,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          OperationDirectionIcon(isReceipt: operation.isReceipt, size: 40),
          SizedBox(width: 12.w),
          Expanded(
            child: SignedMoneyText(
              operation.signedAmount,
              showSign: true,
              style: AppTextTheme.h3,
            ),
          ),
          SizedBox(width: 8.w),
          VoucherTypeChip(type: operation.direction),
        ],
      ),
    );
  }
}

/// سطر "العنوان ......... القيمة".
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, this.value, this.valueWidget});

  final String label;
  final String? value;
  final Widget? valueWidget;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          flex: 3,
          child:
              valueWidget ??
              Text(
                value ?? '-',
                textAlign: TextAlign.end,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
              ),
        ),
      ],
    );
  }
}
