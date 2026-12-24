import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/inventory_model.dart';
import '../../../../../models/warehouse_model.dart';
import '../../../../shared/logic/warehouses_bloc.dart';
import '../../../../shared/warehouse_status_chip.dart';
import '../logic/inventory_bloc.dart';
import 'inventory_stock_segments.dart';

/// فلاتر الجرد: المخزن (من `GET warehouses` — للمندوب مخازنه بس) والكمية.
/// "تطبيق" بيبعت الفلتر لـ [InventoryBloc]، والليستة والإجماليات
/// بيتحمّلوا من جديد بنفس الفلاتر.
abstract final class InventoryFilterSheet {
  const InventoryFilterSheet._();

  static Future<void> show(BuildContext context) async {
    final inventory = context.read<InventoryBloc>();
    final warehouses = context.read<WarehousesBloc>();
    if (warehouses.state.data == null &&
        warehouses.state.status != Status.loading) {
      warehouses.add(const LoadWarehousesEvent());
    }

    final picked = await showModalBottomSheet<InventoryFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: warehouses,
        child: _FilterView(initial: inventory.filter),
      ),
    );
    if (picked != null) inventory.add(ChangeInventoryFilterEvent(picked));
  }
}

class _FilterView extends StatefulWidget {
  const _FilterView({required this.initial});

  final InventoryFilter initial;

  @override
  State<_FilterView> createState() => _FilterViewState();
}

class _FilterViewState extends State<_FilterView> {
  late InventoryFilter _filter = widget.initial;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: context.screenHeight * 0.8),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.isTablet ? 600 : double.infinity,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSheetHeader(
                title: 'inventory.filters'.tr(),
                trailing: TextButton(
                  onPressed: () =>
                      setState(() => _filter = const InventoryFilter()),
                  child: Text(
                    'inventory.reset'.tr(),
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10.h,
                    children: [
                      AppFieldLabel(label: 'inventory.stock'.tr()),
                      _StockSegments(
                        value: _filter.stock,
                        onChanged: (v) => setState(
                          () => _filter = _filter.copyWith(stock: v),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      AppFieldLabel(label: 'inventory.warehouse'.tr()),
                      _WarehouseOptions(
                        selectedId: _filter.warehouseId,
                        onSelected: (w) => setState(
                          () => _filter = _filter.withWarehouse(
                            w?.id,
                            name: w?.name,
                          ),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      AppSubmitButton(
                        label: 'inventory.apply'.tr(),
                        onPressed: () => Navigator.of(context).pop(_filter),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// نفس شكل [InventoryStockSegments] بس محلي (لحد "تطبيق").
class _StockSegments extends StatelessWidget {
  const _StockSegments({required this.value, required this.onChanged});

  final InventoryStockFilter value;
  final ValueChanged<InventoryStockFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<InventoryStockFilter>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      selected: {value},
      onSelectionChanged: (set) => onChanged(set.first),
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AppColors.mainLight,
        selectedForegroundColor: AppColors.mainAppColor,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
      segments: [
        for (final f in InventoryStockFilter.values)
          ButtonSegment<InventoryStockFilter>(
            value: f,
            label: Text(
              InventoryStockSegments.labelOf(f),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(fontSize: 12.sp),
            ),
          ),
      ],
    );
  }
}

class _WarehouseOptions extends StatelessWidget {
  const _WarehouseOptions({required this.selectedId, required this.onSelected});

  final int? selectedId;
  final ValueChanged<Warehouse?> onSelected;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WarehousesBloc, WarehousesState>(
      builder: (context, state) {
        final list = state.data ?? const <Warehouse>[];
        if (list.isEmpty && state.status == Status.loading) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: const Center(child: CircularProgressIndicator.adaptive()),
          );
        }
        if (list.isEmpty && state.status == Status.failure) {
          return AppErrorView(
            message: state.errorMessage ?? 'common.error'.tr(),
            onRetry: () =>
                context.read<WarehousesBloc>().add(const LoadWarehousesEvent()),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _Option(
                title: 'inventory.all_warehouses'.tr(),
                selected: selectedId == null,
                onTap: () => onSelected(null),
              ),
              for (final w in list)
                _Option(
                  title: w.name,
                  selected: w.id == selectedId,
                  trailing: w.isActive
                      ? null
                      : const WarehouseStatusChip(isActive: false),
                  onTap: () => onSelected(w),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.title,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      dense: true,
      contentPadding: EdgeInsetsDirectional.symmetric(horizontal: 12.w),
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        size: 20.sp,
        color: selected ? AppColors.mainAppColor : AppColors.textHint,
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.body2.copyWith(
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: trailing,
    );
  }
}
