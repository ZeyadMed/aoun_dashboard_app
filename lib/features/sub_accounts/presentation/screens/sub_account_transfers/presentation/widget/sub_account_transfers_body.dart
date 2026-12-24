import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/sub_account_transfer_model.dart';
import '../../../../shared/sub_account_dialogs.dart';
import '../../../../shared/sub_account_item_actions.dart';
import '../../../../shared/sub_account_transfer_sheet.dart';
import '../logic/sub_account_transfers_bloc.dart';
import 'sub_account_transfer_card.dart';

/// ليستة التحويلات. السحب أو الضغط المطوّل على الكارت → تعديل / حذف.
class SubAccountTransfersBody extends StatelessWidget {
  const SubAccountTransfersBody({super.key, required this.canManage});

  final bool canManage;

  void _showActions(BuildContext context, SubAccountTransfer transfer) =>
      SubAccountItemActions.show(
        context,
        title: '${transfer.fromSubAccountName} ← ${transfer.toSubAccountName}',
        onEdit: () => SubAccountTransferSheet.show(context, transfer: transfer),
        onDelete: () => SubAccountDialogs.deleteTransfer(context, transfer),
      );

  @override
  Widget build(BuildContext context) {
    final filtered = !context.select(
      (SubAccountTransfersBloc b) => b.filter.isEmpty,
    );

    return PagedSearchBody<SubAccountTransfersBloc, SubAccountTransfer>(
      emptyTitle: 'sub_accounts.transfers_empty_title'.tr(),
      emptySubtitle:
          (filtered
                  ? 'sub_accounts.transfers_empty_filtered_sub'
                  : 'sub_accounts.transfers_empty_sub')
              .tr(),
      emptyIcon: Icons.swap_horiz_rounded,
      loadingHeight: 100,
      bottomPadding: canManage ? 96 : 24,
      itemBuilder: (context, transfer) => SubAccountSwipeActions(
        itemKey: 'sa-transfer-${transfer.id}',
        enabled: canManage,
        onSwipe: () => _showActions(context, transfer),
        child: SubAccountTransferCard(
          transfer: transfer,
          onLongPress: canManage ? () => _showActions(context, transfer) : null,
        ),
      ),
    );
  }
}
