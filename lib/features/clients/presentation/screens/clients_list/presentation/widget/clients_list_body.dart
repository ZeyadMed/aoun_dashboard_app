import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../shared/client_contact_actions.dart';
import '../../data/clients_list_model_request.dart';
import '../logic/clients_list_bloc.dart';
import 'client_card.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// محتوى الليستة بكل حالاته: تحميل، خطأ، فاضي، وبيانات.
class ClientsListBody extends StatelessWidget {
  const ClientsListBody({super.key});

  /// بيستنى لحد ما التحديث يخلص عشان مؤشر السحب يختفي في الوقت الصح.
  Future<void> _refresh(ClientsListBloc bloc) async {
    bloc.add(const LoadClientsEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientsListBloc, BaseState<ClientsListResponse>>(
      builder: (context, state) {
        final bloc = context.read<ClientsListBloc>();
        final clients = state.data?.clients.data ?? const <ClientListItem>[];

        if (clients.isEmpty) {
          return switch (state.status) {
            Status.initial || Status.loading => const AppLoadingListView(),
            Status.failure => AppErrorView(
                message: state.errorMessage ?? 'common.error'.tr(),
                onRetry: () => bloc.add(const LoadClientsEvent()),
              ),
            _ => RefreshIndicator(
                onRefresh: () => _refresh(bloc),
                child: _ScrollableEmpty(params: bloc.params),
              ),
          };
        }

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: _ClientsList(
            clients: clients,
            state: state,
            onlyOverdue: bloc.params.onlyOverdue,
          ),
        );
      },
    );
  }
}

class _ClientsList extends StatelessWidget {
  const _ClientsList({
    required this.clients,
    required this.state,
    required this.onlyOverdue,
  });

  final List<ClientListItem> clients;
  final BaseState<ClientsListResponse> state;
  final bool onlyOverdue;

  bool get _hasMore => state.data?.clients.hasMore ?? false;

  /// بيطلب الصفحة اللي بعدها لما المستخدم يقرّب من الآخر.
  ///
  /// مش بيعيد المحاولة لوحده بعد الفشل — المستخدم بيدوس "إعادة المحاولة"،
  /// عشان منفضلش نضرب السيرفر مع كل حركة scroll.
  bool _onScroll(BuildContext context, ScrollNotification notification) {
    if (notification.metrics.extentAfter < 400 &&
        _hasMore &&
        state.status != Status.isLoadingMoreFailure) {
      context.read<ClientsListBloc>().add(const LoadMoreClientsEvent());
    }
    return false;
  }

  void _remind(BuildContext context, ClientListItem client) async {
    final ok = await AppLauncher.whatsapp(
      client.phoneNumber,
      message: ClientReminder.message(
        name: client.fullName,
        overdueCount: client.overdueInstallmentsCount,
        overdueAmount: client.overdueInstallmentsAmount,
        delayDays: client.maxDelayDays,
      ),
    );
    if (!ok && context.mounted) {
      AppSnack.error(context, 'common.app_not_installed'.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final showFooter = _hasMore ||
        state.status == Status.isLoadingMore ||
        state.status == Status.isLoadingMoreFailure;

    return NotificationListener<ScrollNotification>(
      onNotification: (n) => _onScroll(context, n),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsetsDirectional.only(
          start: context.contentHorizontalPadding(16.w),
          end: context.contentHorizontalPadding(16.w),
          top: 4.h,
          // مساحة للـ FAB عشان ميغطيش آخر كارت.
          bottom: 96.h,
        ),
        itemCount: clients.length + (showFooter ? 1 : 0),
        separatorBuilder: (_, _) => SizedBox(height: 12.h),
        itemBuilder: (context, index) {
          if (index >= clients.length) {
            return LoadMoreIndicator(
              failed: state.status == Status.isLoadingMoreFailure,
              onRetry: () => context
                  .read<ClientsListBloc>()
                  .add(const LoadMoreClientsEvent()),
            );
          }

          final client = clients[index];
          return ClientCard(
            client: client,
            onTap: () => context.push(AppRouter.clientDetailsPath(client.id)),
            onRemind: onlyOverdue ? () => _remind(context, client) : null,
            onUnavailable: () =>
                AppSnack.error(context, 'common.app_not_installed'.tr()),
          );
        },
      ),
    );
  }
}

/// الحالة الفاضية جوه scroll، عشان السحب للتحديث يشتغل عليها.
class _ScrollableEmpty extends StatelessWidget {
  const _ScrollableEmpty({required this.params});

  final ClientsListParams params;

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, icon) = switch (params) {
      ClientsListParams(search: final s) when s.isNotEmpty => (
          'clients.empty_search_title'.tr(),
          'clients.empty_search_sub'.tr(),
          Icons.search_off,
        ),
      ClientsListParams(onlyOverdue: true) => (
          'clients.empty_overdue_title'.tr(),
          'clients.empty_overdue_sub'.tr(),
          Icons.verified_outlined,
        ),
      _ => (
          'clients.empty_title'.tr(),
          'clients.empty_sub'.tr(),
          Icons.people_outline,
        ),
    };

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: AppEmptyView(title: title, subtitle: subtitle, icon: icon),
        ),
      ),
    );
  }
}
