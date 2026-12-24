import 'package:flutter/material.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/stock_alert_model.dart';

/// ألوان مستويات المخزون: أحمر نافد، برتقالي حرج، أصفر مراقبة، أخضر كافي.
abstract final class StockLevelColors {
  const StockLevelColors._();

  /// (لون النص، لون الخلفية).
  static (Color, Color) of(StockLevel level) => switch (level) {
    StockLevel.outOfStock => (AppColors.error, AppColors.errorLight),
    StockLevel.critical => (AppColors.orange, AppColors.orangeLight),
    StockLevel.needsMonitoring => (AppColors.warning, AppColors.secondaryLight),
    StockLevel.sufficient => (AppColors.success, AppColors.successLight),
  };
}

/// Chip مستوى المخزون ("نافد" / "حرج" / "مراقبة" / "كافي").
class StockLevelChip extends StatelessWidget {
  const StockLevelChip({super.key, required this.level});

  final StockLevel level;

  @override
  Widget build(BuildContext context) {
    final (color, background) = StockLevelColors.of(level);
    return AppChip(label: level.label, color: color, background: background);
  }
}

/// Chip الكمية المتاحة بلون حسب الكمية (نفس حدود [StockLevel]).
class QuantityChip extends StatelessWidget {
  const QuantityChip({super.key, required this.quantity, this.icon});

  final num quantity;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (color, background) = StockLevelColors.of(
      StockLevel.ofQuantity(quantity),
    );
    return AppChip(
      label: AppFormat.number(quantity),
      icon: icon ?? Icons.inventory_2_outlined,
      color: color,
      background: background,
    );
  }
}
