import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/warehouse_model.dart';
import '../../../inventory/presentation/logic/inventory_bloc.dart';
import '../../../inventory/presentation/widget/inventory_list.dart';
import '../../../inventory/presentation/widget/inventory_stock_segments.dart';
import '../../../inventory/presentation/widget/inventory_totals_card.dart';
import '../logic/warehouse_details_bloc.dart';
import 'warehouse_details_header.dart';

/// فوق (ثابت): الـ Header والبحث والـ SegmentedButton. تحت: إجماليات
/// المخزن (أول عنصر في الليستة) وصفوف الجرد.
///
/// 404 "المخزن غير موجود" (أو المندوب ملوش حركات فيه) بيقفل الشاشة كلها
/// برسالة الخطأ.
class WarehouseDetailsBody extends StatelessWidget {
  const WarehouseDetailsBody({super.key, this.summary});

  final WarehouseSummary? summary;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WarehouseDetailsBloc, WarehouseDetailsState>(
      builder: (context, state) {
        final warehouse = state.data;
        if (warehouse == null) {
          return state.status == Status.failure
              ? AppErrorView(
                  message: state.errorMessage ?? 'common.error'.tr(),
                  onRetry: () => context.read<WarehouseDetailsBloc>().add(
                    const LoadWarehouseDetailsEvent(),
                  ),
                )
              : const AppLoadingListView(height: 90);
        }

        final hPadding = context.contentHorizontalPadding(16.w);
        return Column(
          children: [
            if (!context.isKeyboardVisible)
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  hPadding,
                  4.h,
                  hPadding,
                  0,
                ),
                child: WarehouseDetailsHeader(
                  warehouse: warehouse,
                  summary: summary,
                ),
              ),
            PagedSearchToolbar<InventoryBloc>(
              hintText: 'inventory.search_hint'.tr(),
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                hPadding,
                0,
                hPadding,
                10.h,
              ),
              child: const InventoryStockSegments(),
            ),
            const Expanded(
              child: InventoryList(
                showWarehouse: false,
                header: InventoryTotalsCard(),
              ),
            ),
          ],
        );
      },
    );
  }
}
