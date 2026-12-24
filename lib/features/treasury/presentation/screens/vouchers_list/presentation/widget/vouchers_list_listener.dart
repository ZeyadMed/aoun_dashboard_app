import 'package:flutter/material.dart';

import '../../../../../models/voucher_model.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../logic/vouchers_bloc.dart';

/// رسالة لو تحديث الليستة فشل والبيانات القديمة لسه ظاهرة.
class VouchersListListener extends StatelessWidget {
  const VouchersListListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PagedSearchListener<VouchersBloc, Voucher>(child: child);
  }
}
