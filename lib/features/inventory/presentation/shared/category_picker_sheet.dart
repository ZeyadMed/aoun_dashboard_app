import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/category_model.dart';
import 'logic/categories_bloc.dart';

/// اختيار تصنيف المنتج من [CategoriesBloc] اللي فوق في الشجرة، وفيه
/// "بدون تصنيف" في الأول و"➕ تصنيف جديد" في الآخر.
///
/// بترجع `null` لو اتقفلت، و`(value: null)` لـ "بدون تصنيف"، و
/// `(value: null, create: true)` لو المستخدم اختار "تصنيف جديد".
abstract final class CategoryPickerSheet {
  const CategoryPickerSheet._();

  static Future<({ProductCategory? value, bool create})?> show(
    BuildContext context, {
    int? selectedId,
  }) {
    final bloc = context.read<CategoriesBloc>();
    if (bloc.state.status == Status.failure || bloc.state.data == null) {
      bloc.add(const LoadCategoriesEvent());
    }

    return showModalBottomSheet<({ProductCategory? value, bool create})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: _PickerView(selectedId: selectedId),
      ),
    );
  }
}

class _PickerView extends StatefulWidget {
  const _PickerView({this.selectedId});

  final int? selectedId;

  @override
  State<_PickerView> createState() => _PickerViewState();
}

class _PickerViewState extends State<_PickerView> {
  static const int _searchThreshold = 8;

  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _pop(ProductCategory? value, {bool create = false}) =>
      Navigator.of(context).pop((value: value, create: create));

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: context.screenHeight * 0.75),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: BlocBuilder<CategoriesBloc, CategoriesState>(
          builder: (context, state) {
            final all = state.data ?? const <ProductCategory>[];
            final q = _query.trim().toLowerCase();
            final options = q.isEmpty
                ? all
                : all.where((c) => c.name.toLowerCase().contains(q)).toList();

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSheetHeader(title: 'products.category'.tr()),
                if (all.length > _searchThreshold)
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 8.h),
                    child: AppSearchBar(
                      controller: _search,
                      hintText: 'common.search'.tr(),
                      onChanged: (v) => setState(() => _query = v),
                      onClear: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
                  ),
                Flexible(child: _body(state, all, options)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _body(
    CategoriesState state,
    List<ProductCategory> all,
    List<ProductCategory> options,
  ) {
    if (all.isEmpty && state.status == Status.loading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 40.h),
        child: const Center(child: CircularProgressIndicator.adaptive()),
      );
    }
    if (all.isEmpty && state.status == Status.failure) {
      return AppErrorView(
        message: state.errorMessage ?? 'common.error'.tr(),
        onRetry: () =>
            context.read<CategoriesBloc>().add(const LoadCategoriesEvent()),
      );
    }

    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.only(bottom: 16.h),
      children: [
        if (_query.isEmpty)
          _Tile(
            title: 'products.no_category'.tr(),
            selected: widget.selectedId == null,
            muted: true,
            onTap: () => _pop(null),
          ),
        for (final c in options)
          _Tile(
            title: c.name,
            selected: c.id == widget.selectedId,
            onTap: () => _pop(c),
          ),
        _Tile(
          title: 'categories.add_short'.tr(),
          icon: Icons.add_circle_outline,
          selected: false,
          onTap: () => _pop(null, create: true),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.title,
    required this.selected,
    required this.onTap,
    this.muted = false,
    this.icon,
  });

  final String title;
  final bool selected;
  final bool muted;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isAction = icon != null;
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
      leading: isAction
          ? Icon(icon, size: 20.sp, color: AppColors.mainAppColor)
          : null,
      title: Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.body2.copyWith(
          color: isAction
              ? AppColors.mainAppColor
              : muted
              ? AppColors.textSecondary
              : AppColors.textPrimary,
          fontWeight: selected || isAction
              ? FontWeight.bold
              : FontWeight.normal,
        ),
      ),
      trailing: selected
          ? Icon(Icons.check_circle, size: 20.sp, color: AppColors.mainAppColor)
          : null,
    );
  }
}
