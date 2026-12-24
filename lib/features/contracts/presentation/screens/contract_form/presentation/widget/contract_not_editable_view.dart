import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';

/// العقد مينفعش يتعدّل (ملغي، أو اتحصّل فيه قسط، أو مكتمل) — نفس قواعد
/// السيرفر، عشان المستخدم ميملاش فورم كامل وفي الآخر ياخد 400.
class ContractNotEditableView extends StatelessWidget {
  const ContractNotEditableView({super.key, required this.details});

  final ContractDetails details;

  String get _reason {
    if (details.contract.status == ContractStatus.cancelled) {
      return 'contracts.not_editable_cancelled';
    }
    if (details.hasInstallmentPayments) return 'contracts.not_editable_paid';
    return 'contracts.not_editable_completed';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: AppEmptyView(
          icon: Icons.lock_outline,
          title: 'contracts.not_editable_title'.tr(),
          subtitle: _reason.tr(),
          action: context.canPop()
              ? TextButton(
                  onPressed: () => context.pop(),
                  child: Text('common.back'.tr()),
                )
              : null,
        ),
      ),
    );
  }
}
