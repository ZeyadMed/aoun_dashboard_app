import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/helpers/validators.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/treasury_model.dart';
import '../../../../shared/treasury_widgets.dart';
import 'treasury_form_controller.dart';
import 'treasury_form_switches.dart';
import 'treasury_representative_field.dart';
import 'treasury_type_selector.dart';

/// أقسام الفورم: البيانات (الاسم والرصيد الافتتاحي في الإضافة بس)، والنوع
/// (والمندوب لو النوع "مندوب")، والإعدادات (مفعّلة / تظهر لكل المناديب).
class TreasuryFormFields extends StatelessWidget {
  const TreasuryFormFields({
    super.key,
    required this.controller,
    required this.initial,
  });

  final TreasuryFormController controller;

  /// `null` في الإضافة.
  final Treasury? initial;

  bool get _isEdit => initial != null;

  @override
  Widget build(BuildContext context) {
    final c = controller;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16.h,
      children: [
        AppFormSection(
          title: 'treasuries.section_basic'.tr(),
          icon: Icons.account_balance_outlined,
          children: [
            AppFormField(
              label: 'treasuries.name',
              controller: c.name,
              required: true,
              validator: (v) => Validators.validateEmpty(v?.trim()),
              prefixIcon: Icons.edit_note_outlined,
            ),
            if (!_isEdit)
              AppFormField(
                label: 'treasuries.initial_balance',
                controller: c.initialBalance,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: AppInputFormatters.decimal(),
                prefixIcon: Icons.payments_outlined,
                helperText: 'treasuries.initial_balance_hint'.tr(),
              ),
          ],
        ),
        AppFormSection(
          title: 'treasuries.type'.tr(),
          icon: Icons.category_outlined,
          children: [
            ListenableBuilder(
              listenable: c,
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14.h,
                children: [
                  TreasuryTypeSelector(
                    selected: c.type,
                    onChanged: (type) => c.type = type,
                  ),
                  // تغيير النوع لغير "مندوب" بيلغي الربط بالمندوب.
                  if (_isEdit &&
                      initial!.representativeId != null &&
                      !c.showsRepresentative)
                    TreasuryBanner(message: 'treasuries.type_change_hint'.tr()),
                  if (c.showsRepresentative)
                    TreasuryRepresentativeField(
                      selectedId: c.representativeId,
                      initialName: initial?.representativeName,
                      onChanged: (id) => c.representativeId = id,
                    ),
                ],
              ),
            ),
          ],
        ),
        AppFormSection(
          title: 'treasuries.section_settings'.tr(),
          icon: Icons.tune_outlined,
          children: [TreasuryFormSwitches(controller: c)],
        ),
      ],
    );
  }
}
