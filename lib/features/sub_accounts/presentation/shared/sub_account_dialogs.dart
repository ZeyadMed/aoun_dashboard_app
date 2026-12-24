import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/sub_account_model.dart';
import '../../models/sub_account_transfer_model.dart';
import '../../models/sub_account_voucher_model.dart';
import 'logic/sub_account_actions_bloc.dart';

/// ديالوجات تأكيد الحذف، وبعد التأكيد بتبعت لـ [SubAccountActionsBloc]
/// اللي فوق في الشجرة.
abstract final class SubAccountDialogs {
  const SubAccountDialogs._();

  /// الحذف مسموح بس لو الرصيد صفر (الزرار بيبقى disabled غير كده).
  static Future<void> deleteAccount(
    BuildContext context,
    SubAccount account,
  ) async {
    final bloc = context.read<SubAccountActionsBloc>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'sub_accounts.delete_title'.tr(),
      message: 'sub_accounts.delete_body'.tr(namedArgs: {'name': account.name}),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed) bloc.add(DeleteSubAccountEvent(account.id));
  }

  /// صرف (Receipt) → المبلغ بيرجع للخزنة. توريد (Payment) → بيتخصم منها.
  static Future<void> deleteVoucher(
    BuildContext context,
    SubAccountVoucher voucher,
  ) async {
    final bloc = context.read<SubAccountActionsBloc>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'treasury_common.delete_confirm_title'.tr(),
      message:
          (voucher.isReceipt
                  ? 'sub_accounts.voucher_delete_body_receipt'
                  : 'sub_accounts.voucher_delete_body_payment')
              .tr(
                namedArgs: {
                  'amount': AppFormat.number(voucher.amount),
                  'treasury': voucher.treasuryName ?? '',
                },
              ),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed) bloc.add(DeleteSubAccountVoucherEvent(voucher.id));
  }

  static Future<void> deleteTransfer(
    BuildContext context,
    SubAccountTransfer transfer,
  ) async {
    final bloc = context.read<SubAccountActionsBloc>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'treasury_common.delete_confirm_title'.tr(),
      message: 'sub_accounts.transfer_delete_body'.tr(
        namedArgs: {
          'amount': AppFormat.number(transfer.amount),
          'from': transfer.fromSubAccountName,
          'to': transfer.toSubAccountName,
        },
      ),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed) bloc.add(DeleteSubAccountTransferEvent(transfer.id));
  }
}
