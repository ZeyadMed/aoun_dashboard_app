import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/due_installment_model.dart';
import '../../../../../models/home_summary_model.dart';
import '../../../../../models/profit_month_model.dart';
import '../../../../../models/top_client_model.dart';
import '../logic/home_blocs.dart';

/// بيعرض SnackBar لو تحديث قسم فشل والبيانات القديمة لسه ظاهرة.
///
/// لو القسم فاضي الخطأ بيتعرض جواه، ولو 403 القسم بيختفي — فمفيش SnackBar
/// في الحالتين دول.
class HomeListener extends StatelessWidget {
  const HomeListener({super.key, required this.child});

  final Widget child;

  static BlocListener<B, BaseState<T>> _listener<B extends HomeSectionBloc<T>, T>() =>
      BlocListener<B, BaseState<T>>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == Status.failure &&
            current.data != null &&
            current.failure is! ForbiddenFailure,
        listener: (context, state) => AppSnack.error(
          context,
          state.errorMessage ?? 'common.error'.tr(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        _listener<HomeSummaryBloc, HomeSummary>(),
        _listener<HomeProfitsChartBloc, List<ProfitMonth>>(),
        _listener<HomeTopClientsBloc, List<TopClient>>(),
        _listener<HomeDueInstallmentsBloc, PaginatedResponse<DueInstallment>>(),
      ],
      child: child,
    );
  }
}
