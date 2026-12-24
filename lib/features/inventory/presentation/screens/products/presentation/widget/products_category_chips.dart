import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/category_model.dart';
import '../../../../../models/product_model.dart';
import '../../../../shared/logic/categories_bloc.dart';
import '../logic/products_list_bloc.dart';

/// شريط Chips أفقي للتصنيفات (`categories?pageSize=50`)، وأوله "الكل".
class ProductsCategoryChips extends StatelessWidget {
  const ProductsCategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = context.select<CategoriesBloc, List<ProductCategory>>(
      (b) => b.all,
    );
    final hPadding = context.contentHorizontalPadding(16.w);

    return BlocBuilder<ProductsListBloc, PagedState<Product>>(
      builder: (context, _) {
        final bloc = context.read<ProductsListBloc>();
        final selected = bloc.categoryId;

        return SizedBox(
          height: 40.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsetsDirectional.only(start: hPadding, end: hPadding),
            itemCount: categories.length + 1,
            separatorBuilder: (_, _) => SizedBox(width: 8.w),
            itemBuilder: (context, i) {
              final category = i == 0 ? null : categories[i - 1];
              return _Chip(
                label: category?.name ?? 'products.all'.tr(),
                selected: selected == category?.id,
                onTap: () =>
                    bloc.add(SelectProductsCategoryEvent(category?.id)),
              );
            },
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ChoiceChip(
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        backgroundColor: AppColors.bgSecondary,
        selectedColor: AppColors.mainLight,
        side: BorderSide(
          color: selected ? AppColors.mainAppColor : AppColors.border,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        label: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 160.w),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              color: selected
                  ? AppColors.mainAppColor
                  : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
