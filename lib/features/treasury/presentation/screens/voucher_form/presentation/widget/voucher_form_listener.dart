import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../shared/treasury_actions_listener.dart';

/// نتيجة الحفظ: رسالة السيرفر ("تم إنشاء السند بنجاح.") والرجوع، أو
/// رسالة الخطأ ("اختر الحساب الفرعي."، 403...) في SnackBar.
class VoucherFormListener extends StatelessWidget {
  const VoucherFormListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TreasuryActionsListener(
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
