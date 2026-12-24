import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/product_model.dart';

/// سعر الشراء والبيع، وتحتهم نص لايف "نسبة الربح: 40% (6,000 ج.م)".
///
/// البيع أقل من الشراء → تحذير بس (الحفظ مش ممنوع). في التعديل: "تعديل
/// سعر البيع هيأثر على العقود الجديدة فقط".
class ProductPricesFields extends StatelessWidget {
  const ProductPricesFields({
    super.key,
    required this.purchase,
    required this.selling,
    required this.isEdit,
  });

  final TextEditingController purchase;
  final TextEditingController selling;
  final bool isEdit;

  static String? _validate(String? value) {
    final n = AppFormat.parseNumber(value);
    if (n == null) return 'common.required_field'.tr();
    if (n < 0) return 'products.negative_price'.tr();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8.h,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppFormField(
                label: 'products.purchase_price',
                controller: purchase,
                required: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: AppInputFormatters.decimal(),
                validator: _validate,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: AppFormField(
                label: 'products.selling_price',
                controller: selling,
                required: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: AppInputFormatters.decimal(),
                validator: _validate,
              ),
            ),
          ],
        ),
        ListenableBuilder(
          listenable: Listenable.merge([purchase, selling]),
          builder: (context, _) => _ProfitHint(
            purchase: AppFormat.parseNumber(purchase.text),
            selling: AppFormat.parseNumber(selling.text),
          ),
        ),
        if (isEdit)
          _Note(
            icon: Icons.info_outline,
            text: 'products.selling_price_note'.tr(),
            color: AppColors.info,
          ),
      ],
    );
  }
}

class _ProfitHint extends StatelessWidget {
  const _ProfitHint({required this.purchase, required this.selling});

  final num? purchase;
  final num? selling;

  @override
  Widget build(BuildContext context) {
    final p = purchase;
    final s = selling;
    if (p == null || s == null) return const SizedBox.shrink();

    final profit = profitOf(p, s);
    final loss = s < p;
    final amount = AppFormat.money(profit.amount);
    final text = profit.percent == null
        ? 'products.profit_live_no_rate'.tr(namedArgs: {'amount': amount})
        : 'products.profit_live'.tr(
            namedArgs: {
              'percent': AppFormat.percent(profit.percent),
              'amount': amount,
            },
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6.h,
      children: [
        Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(
            color: loss ? AppColors.error : AppColors.success,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (loss)
          _Note(
            icon: Icons.warning_amber_rounded,
            text: 'products.selling_below_purchase'.tr(),
            color: AppColors.warning,
          ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16.sp, color: color),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
