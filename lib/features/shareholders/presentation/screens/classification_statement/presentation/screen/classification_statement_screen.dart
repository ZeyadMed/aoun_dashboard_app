import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/classification_statement_bloc.dart';
import '../widget/classification_statement_body.dart';

/// كشف حساب تصنيف رأس مال.
class ClassificationStatementScreen extends StatelessWidget {
  const ClassificationStatementScreen({
    super.key,
    required this.classificationId,
  });

  final int classificationId;

  static const _title = 'shareholders.classification_statement_title';

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewShareholders) {
      return const Scaffold(
        appBar: CustomAppBar(title: _title),
        body: NoPermissionView(),
      );
    }
    return BlocProvider<ClassificationStatementBloc>(
      create: (_) =>
          getIt<ClassificationStatementBloc>(param1: classificationId)
            ..add(const LoadReportEvent()),
      child: const Scaffold(
        appBar: CustomAppBar(title: _title),
        body: ClassificationStatementBody(),
      ),
    );
  }
}
