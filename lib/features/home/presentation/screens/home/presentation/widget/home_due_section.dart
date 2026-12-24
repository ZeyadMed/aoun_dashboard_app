import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/params/params.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../models/due_installment_model.dart';
import '../../../../shared/due_installment_tile.dart';
import '../logic/home_blocs.dart';
import 'home_section_frame.dart';

/// القسم 4: أول 5 أقساط مستحقة هذا الأسبوع، وزرار "عرض الكل ({count})".
class HomeDueSection extends StatelessWidget {
  const HomeDueSection({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeSectionBuilder<HomeDueInstallmentsBloc,
        PaginatedResponse<DueInstallment>>(
      header: HomeSectionHeader(title: 'home.due.title'.tr()),
      loading: Column(
        children: [
          for (var i = 0; i < 2; i++) ...[
            if (i > 0) SizedBox(height: 10.h),
            const HomeShimmerBox(height: 150),
          ],
        ],
      ),
      builder: (context, page) {
        if (page.isEmpty) {
          return HomeCard(
            child: HomeSectionEmpty(
              icon: Icons.event_available_outlined,
              title: 'home.due.empty_title'.tr(),
              subtitle: 'home.due.empty_sub'.tr(),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in page.data) ...[
              DueInstallmentTile(item: item),
              SizedBox(height: 10.h),
            ],
            OutlinedButton(
              onPressed: () => context.push(AppRouter.dueInstallments),
              child: Text(
                'home.see_all'.tr(namedArgs: {'count': '${page.count}'}),
              ),
            ),
          ],
        );
      },
    );
  }
}
