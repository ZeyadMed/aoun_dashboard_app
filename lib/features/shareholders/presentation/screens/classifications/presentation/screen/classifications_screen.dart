import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../../treasury/models/voucher_model.dart';
import '../../../../shared/classification_form_sheet.dart';
import '../../../../shared/logic/classification_actions_bloc.dart';
import '../logic/classifications_list_bloc.dart';
import '../widget/classification_card.dart';
import '../widget/classifications_listener.dart';

/// تصنيفات رأس المال: بحث، وإضافة، وتعديل، وحذف (لو مفيش عمليات)،
/// والضغط بيفتح كشف التصنيف.
class ClassificationsScreen extends StatelessWidget {
  const ClassificationsScreen({super.key});

  static const _title = 'shareholders.classifications_title';

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    if (!permissions.canViewShareholders) {
      return const Scaffold(
        appBar: CustomAppBar(title: _title),
        body: NoPermissionView(),
      );
    }
    final canEdit = permissions.canEditShareholders;

    return MultiBlocProvider(
      providers: [
        BlocProvider<ClassificationsListBloc>(
          create: (_) =>
              getIt<ClassificationsListBloc>()..add(const LoadPageEvent()),
        ),
        BlocProvider<ClassificationActionsBloc>(
          create: (_) => getIt<ClassificationActionsBloc>(),
        ),
      ],
      child: ClassificationsListener(
        child:
            PagedSearchListener<ClassificationsListBloc, CapitalClassification>(
              child: Scaffold(
                appBar: const CustomAppBar(title: _title),
                floatingActionButton: canEdit
                    ? Builder(
                        builder: (context) => FloatingActionButton.extended(
                          onPressed: () =>
                              ClassificationFormSheet.show(context),
                          icon: Icon(Icons.add, size: 20.sp),
                          label: Text(
                            'shareholders.add_classification'.tr(),
                            style: AppTextTheme.buttonSmall,
                          ),
                        ),
                      )
                    : null,
                body: Column(
                  children: [
                    PagedSearchToolbar<ClassificationsListBloc>(
                      hintText: 'shareholders.classifications_search'.tr(),
                    ),
                    Expanded(
                      child:
                          PagedSearchBody<
                            ClassificationsListBloc,
                            CapitalClassification
                          >(
                            bottomPadding: 96,
                            emptyTitle: 'shareholders.no_classifications_title'
                                .tr(),
                            emptySubtitle: 'shareholders.no_classifications_sub'
                                .tr(),
                            emptyIcon: Icons.label_outline_rounded,
                            itemBuilder: (context, c) => ClassificationCard(
                              classification: c,
                              canEdit: canEdit,
                            ),
                          ),
                    ),
                  ],
                ),
              ),
            ),
      ),
    );
  }
}
