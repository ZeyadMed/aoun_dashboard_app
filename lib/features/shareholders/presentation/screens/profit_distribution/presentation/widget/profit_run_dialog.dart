import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/presentation/shared/picker_fields.dart';
import '../../../../../models/profit_settlement_model.dart';
import '../../../../shared/notice_banner.dart';

/// ديالوج قبل التنفيذ: بيشرح الفرق بين التسوية والرسملة، ويختار التاريخ
/// والملاحظات. بيرجع `null` لو المستخدم لغى.
abstract final class ProfitRunDialog {
  const ProfitRunDialog._();

  static Future<ProfitRunRequest?> show(
    BuildContext context, {
    required ProfitRunKind kind,
    required ProfitSettlementPreview preview,
  }) => showDialog<ProfitRunRequest>(
    context: context,
    builder: (_) => _ProfitRunDialog(kind: kind, preview: preview),
  );
}

class _ProfitRunDialog extends StatefulWidget {
  const _ProfitRunDialog({required this.kind, required this.preview});

  final ProfitRunKind kind;
  final ProfitSettlementPreview preview;

  @override
  State<_ProfitRunDialog> createState() => _ProfitRunDialogState();
}

class _ProfitRunDialogState extends State<_ProfitRunDialog> {
  final _notes = TextEditingController();
  DateTime _date = DateTime.now();

  bool get _isSettlement => widget.kind == ProfitRunKind.settlement;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.preview;
    final color = _isSettlement ? AppColors.mainAppColor : AppColors.violet;
    final amounts = {
      'total': AppFormat.money(p.totalAmount),
      'shareholders': AppFormat.money(p.totalShareholdersShare),
      'company': AppFormat.money(p.companyTotal),
    };

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      title: Text(
        (_isSettlement
                ? 'shareholders.run_settlement_title'
                : 'shareholders.run_capitalize_title')
            .tr(),
        style: AppTextTheme.h4,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12.h,
          children: [
            Text(
              (_isSettlement
                      ? 'shareholders.run_settlement_body'
                      : 'shareholders.run_capitalize_body')
                  .tr(namedArgs: amounts),
              style: AppTextTheme.body2,
            ),
            NoticeBanner(
              text:
                  (_isSettlement
                          ? 'shareholders.run_settlement_vs'
                          : 'shareholders.run_capitalize_vs')
                      .tr(),
            ),
            DatePickerField(
              label: 'shareholders.date',
              value: _date,
              required: true,
              onChanged: (d) => setState(() => _date = d),
            ),
            AppFormField(
              label: 'shareholders.notes',
              controller: _notes,
              maxLines: 2,
            ),
          ],
        ),
      ),
      actionsPadding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 12.h),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'common.cancel'.tr(),
            style: AppTextTheme.body2.copyWith(color: AppColors.textSecondary),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: color),
          onPressed: () =>
              Navigator.of(context)
                  .pop(ProfitRunRequest(date: _date, notes: _notes.text)),
          child: Text('common.confirm'.tr(), style: AppTextTheme.buttonSmall),
        ),
      ],
    );
  }
}
