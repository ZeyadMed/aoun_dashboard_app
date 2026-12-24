import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/permissions/permissions.dart';
import '../../../../core/service_locator/init/init.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../contracts/models/lookup_models.dart';
import '../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../models/sub_account_model.dart';
import 'logic/sub_account_form_bloc.dart';
import 'sub_account_form_view.dart';

/// BottomSheet إضافة حساب فرعي ([account] = `null`) أو تعديله.
///
/// بترجع الحساب بعد الحفظ، و`null` لو اتقفلت من غير حفظ. الليستة والكشف
/// بيتحدّثوا لوحدهم.
abstract final class SubAccountFormSheet {
  const SubAccountFormSheet._();

  static Future<SubAccount?> show(
    BuildContext context, {
    SubAccount? account,
  }) async {
    final canAssignOwner = getIt<PermissionsService>().canAssignSubAccountOwner;

    final saved = await showModalBottomSheet<SubAccount>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<SubAccountFormBloc>(
            create: (_) => getIt<SubAccountFormBloc>(),
          ),
          // المناديب لاختيار "تابع لـ" — للأدمن بس.
          BlocProvider<ContractLookupsBloc>(
            create: (_) {
              final bloc = getIt<ContractLookupsBloc>();
              if (canAssignOwner) {
                bloc.add(
                  const LoadContractLookupsEvent({LookupType.representatives}),
                );
              }
              return bloc;
            },
          ),
        ],
        child: SubAccountFormView(
          account: account,
          canAssignOwner: canAssignOwner,
        ),
      ),
    );

    if (saved != null && context.mounted) {
      AppSnack.success(
        context,
        (account == null ? 'sub_accounts.created' : 'sub_accounts.updated')
            .tr(),
      );
    }
    return saved;
  }
}
