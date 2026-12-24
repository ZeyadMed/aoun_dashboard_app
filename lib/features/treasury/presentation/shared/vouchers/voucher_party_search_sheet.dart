import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/enum/app_enums.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/extensions/extensions.dart';
import '../../../../../core/service_locator/init/init.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../models/voucher_model.dart';
import 'logic/voucher_party_search_bloc.dart';

/// BottomSheet البحث عن طرف السند (عميل، مورد، مساهم، حساب فرعي، مندوب)
/// بالاسم أو التليفون. بترجع الطرف المختار، و`null` لو اتقفلت.
abstract final class VoucherPartySearchSheet {
  const VoucherPartySearchSheet._();

  static Future<VoucherParty?> show(
    BuildContext context, {
    required TreasuryPartyType type,
    int? selectedId,
  }) {
    return showModalBottomSheet<VoucherParty>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.bgPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => BlocProvider<VoucherPartySearchBloc>(
        create: (_) =>
            getIt<VoucherPartySearchBloc>()..add(LoadVoucherPartiesEvent(type)),
        child: _PartySearchContent(type: type, selectedId: selectedId),
      ),
    );
  }
}

class _PartySearchContent extends StatefulWidget {
  const _PartySearchContent({required this.type, this.selectedId});

  final TreasuryPartyType type;
  final int? selectedId;

  @override
  State<_PartySearchContent> createState() => _PartySearchContentState();
}

class _PartySearchContentState extends State<_PartySearchContent> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<VoucherPartySearchBloc>();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: context.screenHeight * 0.8,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: context.isTablet ? 600 : double.infinity,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSheetHeader(
                  title: 'vouchers.choose_party'.tr(
                    namedArgs: {'type': widget.type.label},
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 8.h),
                  child: AppSearchBar(
                    controller: _controller,
                    autofocus: true,
                    hintText: 'vouchers.party_search_hint'.tr(),
                    onChanged: (v) => bloc.add(SearchVoucherPartiesEvent(v)),
                    onClear: () {
                      _controller.clear();
                      bloc.add(const SearchVoucherPartiesEvent(''));
                    },
                  ),
                ),
                Expanded(child: _PartyResults(selectedId: widget.selectedId)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PartyResults extends StatelessWidget {
  const _PartyResults({this.selectedId});

  final int? selectedId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VoucherPartySearchBloc, VoucherPartySearchState>(
      builder: (context, state) {
        final items = state.data ?? const <VoucherParty>[];
        final loading =
            state.status == Status.loading || state.status == Status.initial;

        if (items.isEmpty) {
          if (loading) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          if (state.status == Status.failure) {
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
            );
          }
          return AppEmptyView(
            title: 'vouchers.no_parties_title'.tr(),
            subtitle: 'vouchers.no_parties_sub'.tr(),
            icon: Icons.person_search_outlined,
          );
        }

        return Column(
          children: [
            if (loading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: AppColors.border),
                itemBuilder: (context, index) => _PartyTile(
                  party: items[index],
                  selected: items[index].id == selectedId,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PartyTile extends StatelessWidget {
  const _PartyTile({required this.party, required this.selected});

  final VoucherParty party;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final phone = party.phone?.trim() ?? '';

    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 4.w),
      onTap: () => Navigator.of(context).pop(party),
      leading: CircleAvatar(
        radius: 18.r,
        backgroundColor: AppColors.mainLight,
        child: Icon(
          Icons.person_outline,
          size: 18.sp,
          color: AppColors.mainAppColor,
        ),
      ),
      title: Text(
        party.name.isEmpty ? '-' : party.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: phone.isEmpty
          ? null
          : Text(
              phone,
              maxLines: 1,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.end,
              style: AppTextTheme.caption,
            ),
      trailing: selected
          ? Icon(Icons.check_circle, size: 20.sp, color: AppColors.success)
          : null,
    );
  }
}
