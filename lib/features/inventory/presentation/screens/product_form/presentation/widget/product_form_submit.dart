import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/product_form_bloc.dart';

/// زرار الحفظ تحت، وأثناء الحفظ نسبة الرفع (`onSendProgress`) فوقه.
class ProductFormSubmit extends StatelessWidget {
  const ProductFormSubmit({super.key, required this.onSubmit});

  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductFormBloc, ProductFormState>(
      builder: (context, state) {
        final busy =
            state.status == Status.loading || state.status == Status.success;
        final progress = context.read<ProductFormBloc>().progress;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (busy) ...[
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4.r),
                      child: LinearProgressIndicator(
                        value: progress > 0 ? progress : null,
                        minHeight: 6.h,
                        backgroundColor: AppColors.bgTertiary,
                        color: AppColors.mainAppColor,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'products.uploading'.tr(
                      namedArgs: {
                        'percent': AppFormat.percent((progress * 100).round()),
                      },
                    ),
                    style: AppTextTheme.caption,
                  ),
                ],
              ),
              SizedBox(height: 8.h),
            ],
            AppSubmitButton(
              label: 'common.save'.tr(),
              loading: busy,
              onPressed: onSubmit,
            ),
          ],
        );
      },
    );
  }
}
