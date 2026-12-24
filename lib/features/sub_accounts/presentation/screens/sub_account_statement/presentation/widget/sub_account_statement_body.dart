import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import 'sub_account_statement_actions.dart';
import 'sub_account_statement_header.dart';
import 'sub_account_statement_vouchers.dart';

/// الـ Header والأزرار بيتحركوا مع الـ scroll، وتحتهم السندات.
class SubAccountStatementBody extends StatelessWidget {
  const SubAccountStatementBody({super.key});

  @override
  Widget build(BuildContext context) {
    final padding = context.contentHorizontalPadding(16.w);
    return NestedScrollView(
      headerSliverBuilder: (context, _) => [
        SliverPadding(
          padding: EdgeInsetsDirectional.fromSTEB(padding, 8.h, padding, 12.h),
          sliver: const SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SubAccountStatementHeader(),
                SubAccountStatementActions(),
              ],
            ),
          ),
        ),
      ],
      body: const SubAccountStatementVouchers(),
    );
  }
}
