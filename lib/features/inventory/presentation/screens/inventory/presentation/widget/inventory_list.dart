import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/inventory_model.dart';
import '../logic/inventory_bloc.dart';
import 'inventory_row_card.dart';

/// ليستة الجرد بكل حالاتها (تحميل، خطأ، فاضي، صفحات، سحب للتحديث).
class InventoryList extends StatelessWidget {
  const InventoryList({super.key, this.header, this.showWarehouse = true});

  final Widget? header;
  final bool showWarehouse;

  @override
  Widget build(BuildContext context) {
    return PagedSearchBody<InventoryBloc, InventoryRow>(
      emptyTitle: 'inventory.empty_title'.tr(),
      emptySubtitle: 'inventory.empty_sub'.tr(),
      emptyIcon: Icons.inventory_2_outlined,
      loadingHeight: 72,
      header: header,
      itemBuilder: (context, row) =>
          InventoryRowCard(row: row, showWarehouse: showWarehouse),
    );
  }
}
