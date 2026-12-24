import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/permissions/permissions.dart';
import '../../../../../core/service_locator/init/init.dart';
import '../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../models/treasury_transfer_model.dart';
import 'logic/treasury_transfers_bloc.dart';
import 'transfer_card.dart';

/// ليستة التحويلات بكل حالاتها. محتاج [TreasuryTransfersBloc] و
/// `TreasuryActionsBloc` فوقه.
class TransfersBody extends StatelessWidget {
  const TransfersBody({
    super.key,
    this.bottomPadding = 24,
    this.filterAware = false,
  });

  /// مساحة تحت آخر كارت (للـ FAB) قبل التحجيم.
  final double bottomPadding;

  /// الحالة الفاضية بتقول "مفيش نتايج للفلاتر" لو فيه فلاتر (شاشة
  /// التحويلات). في شاشة الخزنة الفلتر ثابت فبتتعرض الرسالة العادية.
  final bool filterAware;

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canManageTreasury;
    final filtered =
        filterAware &&
        !context.select((TreasuryTransfersBloc b) => b.filter.isEmpty);

    return PagedSearchBody<TreasuryTransfersBloc, TreasuryTransfer>(
      emptyTitle: 'transfers.empty_title'.tr(),
      emptySubtitle:
          (filtered ? 'transfers.empty_filtered_sub' : 'transfers.empty_sub')
              .tr(),
      emptyIcon: Icons.sync_alt_rounded,
      bottomPadding: bottomPadding,
      itemBuilder: (context, transfer) =>
          TransferCard(transfer: transfer, canManage: canManage),
    );
  }
}
