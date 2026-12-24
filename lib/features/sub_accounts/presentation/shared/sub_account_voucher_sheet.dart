import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enum/app_enums.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/service_locator/init/init.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../contracts/models/lookup_models.dart';
import '../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../models/sub_account_model.dart';
import '../../models/sub_account_voucher_model.dart';
import 'logic/sub_account_voucher_bloc.dart';
import 'sub_account_voucher_form.dart';

/// BottomSheet سند صرف للحساب أو توريد للخزنة — جديد ([type] هو النوع
/// المبدئي) أو تعديل [voucher].
///
/// بعد النجاح: SnackBar "تم إنشاء السند بنجاح • رصيد الخزنة: X"، والكشف
/// بيتحدّث لوحده.
abstract final class SubAccountVoucherSheet {
  const SubAccountVoucherSheet._();

  static Future<void> show(
    BuildContext context, {
    required SubAccount account,
    VoucherType type = VoucherType.receipt,
    SubAccountVoucher? voucher,
  }) async {
    final saved = await showModalBottomSheet<SubAccountVoucher>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<SubAccountVoucherBloc>(
            create: (_) => getIt<SubAccountVoucherBloc>(),
          ),
          // `refresh`: الأرصدة جنب كل خزنة لازم تبقى الحالية.
          BlocProvider<ContractLookupsBloc>(
            create: (_) => getIt<ContractLookupsBloc>()
              ..add(
                const LoadContractLookupsEvent({
                  LookupType.treasuries,
                }, refresh: true),
              ),
          ),
        ],
        child: SubAccountVoucherForm(
          account: account,
          initialType: voucher?.type ?? type,
          voucher: voucher,
        ),
      ),
    );

    if (saved == null || !context.mounted) return;
    final message =
        (voucher == null
                ? 'sub_accounts.voucher_created'
                : 'sub_accounts.voucher_updated')
            .tr();
    final treasuryBalance = saved.treasuryBalanceAfter;
    AppSnack.success(
      context,
      treasuryBalance == null
          ? message
          : '$message • ${'sub_accounts.treasury_balance'.tr(namedArgs: {'amount': AppFormat.number(treasuryBalance)})}',
    );
  }
}
