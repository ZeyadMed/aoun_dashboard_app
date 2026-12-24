import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../models/capital_transaction_model.dart';
import '../../models/statement_models.dart';

/// لون الربح المعلّق: أخضر لو موجب، أحمر لو سالب، رمادي لو صفر.
Color profitColor(num value) => value > 0
    ? AppColors.success
    : value < 0
    ? AppColors.error
    : AppColors.textHint;

/// مبلغ بالإشارة: `+50,000 ج.م` / `-20,000 ج.م`.
String signedMoney(num value) =>
    value > 0 ? '+${AppFormat.money(value)}' : AppFormat.money(value);

/// "ربح معلّق: X".
String accruedProfitLabel(num value) => 'shareholders.accrued_profit_value'.tr(
  namedArgs: {'amount': AppFormat.money(value)},
);

/// أيقونة ولون كل حركة: ↓ أخضر للإيداع، ↑ أحمر للسحب، ★ بنفسجي للرسملة،
/// و💰 للتسوية.
class MovementStyle {
  const MovementStyle(this.icon, this.color, this.background);

  final IconData icon;
  final Color color;
  final Color background;

  static const MovementStyle deposit = MovementStyle(
    Icons.arrow_downward_rounded,
    AppColors.success,
    AppColors.successLight,
  );
  static const MovementStyle withdrawal = MovementStyle(
    Icons.arrow_upward_rounded,
    AppColors.error,
    AppColors.errorLight,
  );
  static const MovementStyle capitalization = MovementStyle(
    Icons.star_rounded,
    AppColors.violet,
    AppColors.violetLight,
  );
  static const MovementStyle distribution = MovementStyle(
    Icons.payments_outlined,
    AppColors.info,
    AppColors.infoLight,
  );
  static const MovementStyle neutral = MovementStyle(
    Icons.swap_vert_rounded,
    AppColors.textSecondary,
    AppColors.bgTertiary,
  );

  static MovementStyle ofDirection(CapitalDirection direction) =>
      switch (direction) {
        CapitalDirection.deposit => deposit,
        CapitalDirection.withdrawal => withdrawal,
        CapitalDirection.capitalization => capitalization,
        CapitalDirection.unknown => neutral,
      };

  static MovementStyle ofEntry(ShareholderEntryType type) => switch (type) {
    ShareholderEntryType.capitalDeposit => deposit,
    ShareholderEntryType.capitalWithdrawal => withdrawal,
    ShareholderEntryType.profitCapitalization => capitalization,
    ShareholderEntryType.profitDistribution => distribution,
    ShareholderEntryType.unknown => neutral,
  };
}
