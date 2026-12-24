import 'package:flutter/material.dart';

import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/treasury_transfer_model.dart';
import '../../../../shared/transfers/logic/treasury_transfers_bloc.dart';
import '../../../../shared/treasury_actions_listener.dart';

/// رسالة الحذف من الكارت، ورسالة لو التحديث فشل والليستة القديمة ظاهرة.
class TreasuryTransfersListener extends StatelessWidget {
  const TreasuryTransfersListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TreasuryActionsListener(
      onlyDeletes: true,
      child: PagedSearchListener<TreasuryTransfersBloc, TreasuryTransfer>(
        child: child,
      ),
    );
  }
}
