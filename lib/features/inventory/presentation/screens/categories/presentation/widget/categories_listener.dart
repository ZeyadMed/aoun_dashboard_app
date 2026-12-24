import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/category_model.dart';
import '../../../../shared/logic/category_actions_bloc.dart';
import '../logic/categories_list_bloc.dart';

/// الحذف نجح/فشل → رسالة (الليستة بتتحدّث لوحدها). التحديث فشل والليستة
/// القديمة ظاهرة → SnackBar.
class CategoriesListener extends StatelessWidget {
  const CategoriesListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<CategoryActionsBloc, CategoryActionsState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        switch (state.status) {
          case Status.success:
            AppSnack.success(
              context,
              state.metadata['message'] as String? ?? 'categories.deleted'.tr(),
            );
          case Status.failure:
            AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
          default:
            break;
        }
      },
      child: PagedSearchListener<CategoriesListBloc, ProductCategory>(
        child: child,
      ),
    );
  }
}
