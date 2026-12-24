import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/permissions/permissions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/service_locator/init/init.dart';
import '../../models/due_installment_model.dart';
import 'due_installment_card.dart';

/// [DueInstallmentCard] بالتنقّل: الضغط بيفتح تفاصيل العقد، و"تحصيل"
/// (مع `Clients.FullAccess` بس) بيفتح شاشة التحصيل بقيمة القسط.
class DueInstallmentTile extends StatelessWidget {
  const DueInstallmentTile({super.key, required this.item});

  final DueInstallment item;

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();

    return DueInstallmentCard(
      item: item,
      onTap: permissions.canViewContracts
          ? () => context.push(AppRouter.contractDetailsPath(item.contractId))
          : null,
      onCollect: permissions.canManageContracts
          ? () => context.push(
                AppRouter.contractCollectPath(
                  item.contractId,
                  amount: item.amount,
                ),
              )
          : null,
    );
  }
}
