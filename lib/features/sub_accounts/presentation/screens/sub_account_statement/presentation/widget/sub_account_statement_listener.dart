import 'package:flutter/material.dart';

import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/sub_account_voucher_model.dart';
import '../../../../shared/sub_account_actions_listener.dart';
import '../logic/sub_account_statement_bloc.dart';

/// - حذف حساب / سند → رسالة، وبعد حذف الحساب الشاشة بترجع.
/// - التحديث فشل والكشف القديم ظاهر → SnackBar.
class SubAccountStatementListener extends StatelessWidget {
  const SubAccountStatementListener({
    super.key,
    required this.child,
    required this.onAccountDeleted,
  });

  final Widget child;
  final VoidCallback onAccountDeleted;

  @override
  Widget build(BuildContext context) {
    return SubAccountActionsListener(
      onAccountDeleted: onAccountDeleted,
      child: PagedSearchListener<SubAccountStatementBloc, SubAccountVoucher>(
        child: child,
      ),
    );
  }
}
