// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين بتاعة Flutter.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/service_locator/init/init.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../representatives/presentation/shared/paged_search_body.dart';
import '../../models/sub_account_model.dart';
import '../screens/sub_accounts_list/presentation/logic/sub_accounts_list_bloc.dart';
import 'sub_account_widgets.dart';

/// BottomSheet اختيار حساب فرعي: بحث بالاسم أو الموبايل (من السيرفر)،
/// وجنب كل حساب رصيده. المندوب بيشوف حساباته بس.
abstract final class SubAccountPickerSheet {
  const SubAccountPickerSheet._();

  /// [excludeId] = حساب متتعرضش (المصدر في اختيار الهدف).
  static Future<SubAccount?> show(
    BuildContext context, {
    required String title,
    int? selectedId,
    int? excludeId,
  }) => showModalBottomSheet<SubAccount>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider<SubAccountsListBloc>(
      create: (_) => getIt<SubAccountsListBloc>()..add(const LoadPageEvent()),
      child: _PickerView(
        title: title,
        selectedId: selectedId,
        excludeId: excludeId,
      ),
    ),
  );
}

class _PickerView extends StatelessWidget {
  const _PickerView({required this.title, this.selectedId, this.excludeId});

  final String title;
  final int? selectedId;
  final int? excludeId;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.screenHeight * 0.8,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: context.sheetBottomInset,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetHeader(title: title),
            PagedSearchToolbar<SubAccountsListBloc>(
              hintText: 'sub_accounts.search_hint'.tr(),
            ),
            Expanded(
              child: PagedSearchBody<SubAccountsListBloc, SubAccount>(
                emptyTitle: 'sub_accounts.empty_title'.tr(),
                emptySubtitle: '',
                emptyIcon: Icons.account_tree_outlined,
                loadingHeight: 64,
                itemBuilder: (context, account) => account.id == excludeId
                    ? const SizedBox.shrink()
                    : _AccountOption(
                        account: account,
                        selected: account.id == selectedId,
                        onTap: () => Navigator.of(context).pop(account),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountOption extends StatelessWidget {
  const _AccountOption({
    required this.account,
    required this.selected,
    required this.onTap,
  });

  final SubAccount account;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.mainLight : AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: selected ? AppColors.mainAppColor : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2.h,
                  children: [
                    Text(
                      account.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      AppFormat.phone(account.phoneNumber),
                      maxLines: 1,
                      textDirection: TextDirection.ltr,
                      style: AppTextTheme.caption,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: SubAccountBalance(
                  balance: account.balance,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
