import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../clients/presentation/screens/clients_list/data/clients_list_model_request.dart';
import '../../../../../../clients/presentation/shared/client_badges.dart';
import '../../../../../models/contract_client_ref.dart';
import '../logic/client_picker_bloc.dart';

/// اختيار عميل العقد: بحث بالاسم أو الموبايل وتحميل صفحات.
///
/// بترجع العميل المختار، و`null` لو المستخدم قفلها.
abstract final class ClientPickerSheet {
  const ClientPickerSheet._();

  static Future<ContractClientRef?> show(
    BuildContext context, {
    int? selectedId,
  }) {
    return showModalBottomSheet<ContractClientRef>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.bgPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => BlocProvider<ClientPickerBloc>(
        create: (_) =>
            getIt<ClientPickerBloc>()..add(const LoadClientPickerEvent()),
        child: _ClientPickerView(selectedId: selectedId),
      ),
    );
  }
}

class _ClientPickerView extends StatefulWidget {
  const _ClientPickerView({required this.selectedId});

  final int? selectedId;

  @override
  State<_ClientPickerView> createState() => _ClientPickerViewState();
}

class _ClientPickerViewState extends State<_ClientPickerView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.extentAfter < 200.h) {
      context.read<ClientPickerBloc>().add(const LoadMoreClientPickerEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ClientPickerBloc>();

    return Padding(
      padding: EdgeInsets.only(bottom: context.sheetBottomInset),
      // ارتفاع ثابت عشان الـ sheet متتنططش مع كل نتيجة بحث.
      child: FractionallySizedBox(
        heightFactor: 0.85,
        child: Column(
          children: [
            AppSheetHeader(title: 'contracts.choose_client'.tr()),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 8.h),
              child: AppSearchBar(
                controller: _searchController,
                hintText: 'contracts.search_client'.tr(),
                onChanged: (value) => bloc.add(SearchClientPickerEvent(value)),
                onClear: () {
                  _searchController.clear();
                  bloc.add(const SearchClientPickerEvent(''));
                },
              ),
            ),
            Expanded(
              child: BlocBuilder<ClientPickerBloc, ClientPickerState>(
                builder: (context, state) => _buildBody(bloc, state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(ClientPickerBloc bloc, ClientPickerState state) {
    final clients = state.data?.data ?? const <ClientListItem>[];

    if (clients.isEmpty) {
      return switch (state.status) {
        Status.initial || Status.loading => const Center(
          child: CircularProgressIndicator.adaptive(),
        ),
        Status.failure => AppErrorView(
          message: state.errorMessage ?? 'common.error'.tr(),
          onRetry: () => bloc.add(const LoadClientPickerEvent()),
        ),
        _ => SingleChildScrollView(
          child: AppEmptyView(
            icon: Icons.person_search_outlined,
            title: 'contracts.no_clients'.tr(),
            subtitle: bloc.search.isEmpty
                ? 'contracts.no_clients_sub'.tr()
                : 'contracts.no_clients_search'.tr(),
          ),
        ),
      };
    }

    final hasFooter =
        state.data?.hasMore == true ||
        state.status == Status.isLoadingMoreFailure;

    return ListView.separated(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(bottom: 16.h),
      itemCount: clients.length + (hasFooter ? 1 : 0),
      separatorBuilder: (_, _) => Divider(
        height: 1,
        indent: 16.w,
        endIndent: 16.w,
        color: AppColors.border,
      ),
      itemBuilder: (context, index) {
        if (index == clients.length) {
          return LoadMoreIndicator(
            failed: state.status == Status.isLoadingMoreFailure,
            onRetry: () => bloc.add(const LoadMoreClientPickerEvent()),
          );
        }
        return _ClientTile(
          client: clients[index],
          selected: clients[index].id == widget.selectedId,
        );
      },
    );
  }
}

class _ClientTile extends StatelessWidget {
  const _ClientTile({required this.client, required this.selected});

  final ClientListItem client;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => Navigator.of(context).pop(
        ContractClientRef(
          id: client.id,
          name: client.fullName,
          phone: client.phoneNumber,
        ),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
      leading: CircleAvatar(
        radius: 20.r,
        backgroundColor: AppColors.mainLight,
        child: Text(
          AppFormat.initial(client.fullName),
          style: AppTextTheme.body2.copyWith(
            color: AppColors.mainAppColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        client.fullName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.body2.copyWith(
          fontWeight: selected ? FontWeight.bold : FontWeight.w600,
        ),
      ),
      subtitle: Text(
        [
          client.phoneNumber,
          client.address,
        ].where((part) => part.trim().isNotEmpty).join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.caption,
      ),
      trailing: selected
          ? Icon(Icons.check_circle, size: 20.sp, color: AppColors.mainAppColor)
          : (client.isActive ? null : const ClientInactiveBadge()),
    );
  }
}
