import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/lookup_models.dart';
import '../../../../shared/contract_form_validators.dart';
import '../../../../shared/picker_fields.dart';
import 'contract_form_controller.dart';
import 'contract_review_card.dart';

/// آخر خطوة: المندوب والعمولة (للأدمن بس)، والملاحظات، والمراجعة.
class ContractReviewStep extends StatelessWidget {
  const ContractReviewStep({super.key, required this.controller});

  final ContractFormController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: [
        AppFormSection(
          title: 'contracts.section_extra'.tr(),
          icon: Icons.tune,
          children: [
            if (controller.canAssign) ...[
              LookupPickerField(
                label: 'contracts.representative',
                type: LookupType.representatives,
                icon: Icons.badge_outlined,
                selectedId: controller.representativeId,
                fallbackName: _representativeFallback(),
                onSelected: (item) => controller.setRepresentative(item?.id),
              ),
              AppFormField(
                label: 'contracts.commission_percent',
                controller: controller.commission,
                validator: ContractFormValidators.optionalPercent,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: AppInputFormatters.decimal(),
                prefixIcon: Icons.percent,
                helperText: _commissionHint(),
              ),
            ],
            AppFormField(
              label: 'contracts.notes',
              controller: controller.notes,
              maxLines: 3,
            ),
          ],
        ),
        ContractReviewCard(controller: controller),
      ],
    );
  }

  /// قبل ما قايمة المناديب تتحمّل.
  String? _representativeFallback() {
    final id = controller.representativeId;
    if (id == null || id == 0) return 'contracts.management'.tr();
    return controller.initial?.representative?.fullName;
  }

  /// فاضية: في الإنشاء = النسبة الافتراضية للمندوب، وفي التعديل = النسبة
  /// الحالية.
  String _commissionHint() {
    final current = controller.initial?.contract.representativeCommissionPercent;
    if (current == null) return 'contracts.commission_hint'.tr();
    return 'contracts.commission_keep_hint'
        .tr(namedArgs: {'percent': AppFormat.percent(current)});
  }
}
