import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../shared/treasury_actions_listener.dart';

/// بعد حذف السند: رسالة النجاح والرجوع. الخطأ (`editHint` أو رسالة السند
/// المجمّع) بيظهر في SnackBar.
class VoucherDetailsListener extends StatelessWidget {
  const VoucherDetailsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TreasuryActionsListener(
      onlyDeletes: true,
      onSuccess: (context, _) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRouter.vouchers);
        }
      },
      child: child,
    );
  }
}
