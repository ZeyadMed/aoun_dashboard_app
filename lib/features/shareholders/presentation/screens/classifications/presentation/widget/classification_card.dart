import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../inventory/presentation/shared/inventory_card.dart';
import '../../../../../../treasury/models/voucher_model.dart';
import '../../../../shared/classification_form_sheet.dart';
import '../../../../shared/logic/classification_actions_bloc.dart';

/// تصنيف في القائمة: الاسم وعدد العمليات والملاحظات. الضغط بيفتح كشفه،
/// والقايمة فيها تعديل وحذف (الحذف مقفول لو عليه عمليات).
class ClassificationCard extends StatelessWidget {
  const ClassificationCard({
    super.key,
    required this.classification,
    required this.canEdit,
  });

  final CapitalClassification classification;
  final bool canEdit;

  Future<void> _onAction(BuildContext context, _Action action) async {
    final c = classification;
    switch (action) {
      case _Action.edit:
        await ClassificationFormSheet.show(context, classification: c);
      case _Action.delete:
        final bloc = context.read<ClassificationActionsBloc>();
        final confirmed = await AppConfirmDialog.show(
          context,
          title: 'shareholders.delete_classification'.tr(),
          message: 'shareholders.delete_classification_body'.tr(
            namedArgs: {'name': c.name},
          ),
          confirmLabel: 'common.delete'.tr(),
        );
        if (confirmed) bloc.add(DeleteClassificationEvent(c.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = classification;
    final notes = c.notes;
    final hasTransactions = c.transactionsCount > 0;

    return InventoryCard(
      onTap: () =>
          context.push(AppRouter.capitalClassificationStatementPath(c.id)),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: AppColors.violetLight,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.label_outline_rounded,
              size: 20.sp,
              color: AppColors.violet,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  [
                    'shareholders.transactions_count'.tr(
                      namedArgs: {'count': '${c.transactionsCount}'},
                    ),
                    if (c.createdAt != null) AppFormat.date(c.createdAt),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                ),
                if (notes != null)
                  Text(
                    notes,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
              ],
            ),
          ),
          if (canEdit)
            PopupMenuButton<_Action>(
              icon: Icon(Icons.more_vert, size: 20.sp),
              onSelected: (a) => _onAction(context, a),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _Action.edit,
                  child: Text('common.edit'.tr(), style: AppTextTheme.body2),
                ),
                PopupMenuItem(
                  value: _Action.delete,
                  enabled: !hasTransactions,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'common.delete'.tr(),
                        style: AppTextTheme.body2.copyWith(
                          color: hasTransactions
                              ? AppColors.textHint
                              : AppColors.error,
                        ),
                      ),
                      if (hasTransactions)
                        Text(
                          'shareholders.classification_in_use'.tr(),
                          style: AppTextTheme.caption.copyWith(fontSize: 10.sp),
                        ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

enum _Action { edit, delete }
