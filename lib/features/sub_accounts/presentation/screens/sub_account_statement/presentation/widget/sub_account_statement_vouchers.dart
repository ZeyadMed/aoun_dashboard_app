import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/sub_account_model.dart';
import '../../../../../models/sub_account_transfer_model.dart';
import '../../../../../models/sub_account_voucher_model.dart';
import '../../../../shared/sub_account_dialogs.dart';
import '../../../../shared/sub_account_item_actions.dart';
import '../../../../shared/sub_account_voucher_sheet.dart';
import '../../../../shared/sub_account_voucher_tile.dart';
import '../logic/sub_account_statement_bloc.dart';

/// Timeline السندات (الأحدث الأول).
///
/// - سند بخزنة: السحب أو الضغط المطوّل → تعديل / حذف.
/// - سند تحويل (من غير خزنة): الضغط بيفتح التحويلات متفلترة على الحساب.
class SubAccountStatementVouchers extends StatelessWidget {
  const SubAccountStatementVouchers({super.key});

  void _openTransfers(
    BuildContext context,
    SubAccount account,
    SubAccountVoucher v,
  ) {
    // صرف (TRF-IN) → الحساب هدف. توريد (TRF-OUT) → الحساب مصدر.
    final filter = v.isReceipt
        ? SubAccountTransfersFilter(
            toSubAccountId: account.id,
            toSubAccountName: account.name,
          )
        : SubAccountTransfersFilter(
            fromSubAccountId: account.id,
            fromSubAccountName: account.name,
          );
    context.push(AppRouter.subAccountTransfers, extra: filter);
  }

  void _showActions(
    BuildContext context,
    SubAccount account,
    SubAccountVoucher v,
  ) => SubAccountItemActions.show(
    context,
    title: v.shortNumber,
    onEdit: () =>
        SubAccountVoucherSheet.show(context, account: account, voucher: v),
    onDelete: () => SubAccountDialogs.deleteVoucher(context, v),
  );

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canManageSubAccounts;

    return PagedSearchBody<SubAccountStatementBloc, SubAccountVoucher>(
      emptyTitle: 'sub_accounts.statement_empty_title'.tr(),
      emptySubtitle: 'sub_accounts.statement_empty_sub'.tr(),
      emptyIcon: Icons.receipt_long_outlined,
      loadingHeight: 90,
      itemBuilder: (context, voucher) {
        final account = context.read<SubAccountStatementBloc>().account;
        final editable = canManage && !voucher.isTransfer && account != null;

        return SubAccountSwipeActions(
          itemKey: 'sa-voucher-${voucher.id}',
          enabled: editable,
          onSwipe: () => _showActions(context, account!, voucher),
          child: SubAccountVoucherTile(
            voucher: voucher,
            onTap: voucher.isTransfer && account != null
                ? () => _openTransfers(context, account, voucher)
                : null,
            onLongPress: editable
                ? () => _showActions(context, account, voucher)
                : null,
          ),
        );
      },
    );
  }
}
