import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/blacklist_bloc.dart';
import '../widget/blacklist_body.dart';
import '../widget/blacklist_listener.dart';

/// القائمة السوداء (العملاء المتعثرين).
///
/// ⚠️ الـ endpoint مش بيتفلتر للمندوب على السيرفر، فالشاشة بتتقفل عليه
/// حتى لو وصلها بلينك مباشر.
class BlacklistScreen extends StatelessWidget {
  const BlacklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewBlacklist) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'clients.blacklist_title'),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<BlacklistBloc>(
      create: (_) => getIt<BlacklistBloc>()..add(const LoadBlacklistEvent()),
      child: const _BlacklistView(),
    );
  }
}

class _BlacklistView extends StatefulWidget {
  const _BlacklistView();

  @override
  State<_BlacklistView> createState() => _BlacklistViewState();
}

class _BlacklistViewState extends State<_BlacklistView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<BlacklistBloc>();

    return BlacklistListener(
      child: Scaffold(
        appBar: const CustomAppBar(title: 'clients.blacklist_title'),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: context.contentHorizontalPadding(16.w),
                end: context.contentHorizontalPadding(16.w),
                top: 8.h,
                bottom: 12.h,
              ),
              child: AppSearchBar(
                controller: _searchController,
                hintText: 'clients.search_hint'.tr(),
                onChanged: (value) => bloc.add(SearchBlacklistEvent(value)),
                onClear: () {
                  _searchController.clear();
                  bloc.add(const SearchBlacklistEvent(''));
                },
              ),
            ),
            const Expanded(child: BlacklistBody()),
          ],
        ),
      ),
    );
  }
}
