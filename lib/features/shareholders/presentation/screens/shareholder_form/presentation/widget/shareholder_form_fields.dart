import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/helpers/validators.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/shareholder_model.dart';
import '../../../../shared/capital_treasury_field.dart';
import '../../../../shared/notice_banner.dart';
import 'company_percentage_field.dart';
import 'shareholder_form_controller.dart';

/// أقسام الفورم: البيانات، ورأس المال (للقراءة بس في التعديل)، ونسبة الشركة.
class ShareholderFormFields extends StatelessWidget {
  const ShareholderFormFields({
    super.key,
    required this.controller,
    required this.initial,
  });

  final ShareholderFormController controller;

  /// `null` في الإضافة.
  final Shareholder? initial;

  String? _validateAmount(String? text) {
    final value = AppFormat.parseNumber(text);
    if (value == null) return 'common.required_field'.tr();
    if (value <= 0) return 'shareholders.amount_positive'.tr();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final edit = initial;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16.h,
      children: [
        AppFormSection(
          title: 'shareholders.section_basic'.tr(),
          icon: Icons.person_outline,
          children: [
            AppFormField(
              label: 'shareholders.name',
              controller: c.name,
              required: true,
              validator: (v) => Validators.validateEmpty(v?.trim()),
              prefixIcon: Icons.badge_outlined,
            ),
            AppFormField(
              label: 'shareholders.phone',
              controller: c.phone,
              required: true,
              validator: (v) => Validators.phoneNumberValidator(
                v?.trim(),
                original: edit?.phoneNumber,
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: AppInputFormatters.phone(),
              helperText: 'common.phone_hint'.tr(),
              prefixIcon: Icons.phone_outlined,
            ),
            AppFormField(
              label: 'shareholders.address',
              controller: c.address,
              prefixIcon: Icons.location_on_outlined,
            ),
          ],
        ),
        AppFormSection(
          title: 'shareholders.section_capital'.tr(),
          icon: Icons.account_balance_wallet_outlined,
          children: [
            if (edit == null) ...[
              AppFormField(
                label: 'shareholders.contributed_amount',
                controller: c.amount,
                required: true,
                validator: _validateAmount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: AppInputFormatters.decimal(),
                prefixIcon: Icons.payments_outlined,
              ),
              ListenableBuilder(
                listenable: c,
                builder: (context, _) => CapitalTreasuryField(
                  label: 'shareholders.capital_treasury',
                  selectedId: c.treasuryId,
                  onChanged: (id) => c.treasuryId = id,
                  helperText: 'shareholders.capital_treasury_hint'.tr(),
                ),
              ),
            ] else ...[
              AppInfoCard(
                rows: [
                  AppInfoRowData(
                    Icons.payments_outlined,
                    'shareholders.contributed_amount'.tr(),
                    AppFormat.money(edit.contributedAmount),
                  ),
                  AppInfoRowData(
                    Icons.account_balance_outlined,
                    'shareholders.capital_treasury'.tr(),
                    edit.capitalTreasuryName,
                  ),
                ],
              ),
              NoticeBanner(text: 'shareholders.capital_edit_note'.tr()),
            ],
          ],
        ),
        AppFormSection(
          title: 'shareholders.company_percentage'.tr(),
          icon: Icons.percent_rounded,
          children: [CompanyPercentageField(controller: c)],
        ),
        AppFormSection(
          title: 'shareholders.notes'.tr(),
          icon: Icons.notes_outlined,
          children: [
            AppFormField(
              label: 'shareholders.notes',
              controller: c.notes,
              maxLines: 3,
            ),
          ],
        ),
      ],
    );
  }
}
