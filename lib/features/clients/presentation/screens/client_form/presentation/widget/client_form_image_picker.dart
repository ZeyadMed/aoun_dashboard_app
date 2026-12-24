import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/client_avatar.dart';

/// صورة العميل: معاينة دائرية، والضغط بيفتح اختيار الكاميرا/المعرض
/// (`ImagePickerHelper` الموجود في core).
///
/// الضغط قبل الرفع بيحصل في الـ data source.
class ClientFormImagePicker extends StatelessWidget {
  const ClientFormImagePicker({
    super.key,
    required this.name,
    required this.onPicked,
    this.image,
    this.imageUrl,
  });

  /// الاسم الحالي — لأول حرف لو مفيش صورة.
  final String name;
  final ValueChanged<File> onPicked;

  /// الصورة الجديدة اللي اتختارت (لو فيه).
  final File? image;

  /// الصورة الحالية من السيرفر (في التعديل).
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final size = 96.r;

    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: () => ImagePickerHelper.showImagePicker(context, (file) {
              if (file != null) onPicked(file);
            }),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (image != null)
                  ClipOval(
                    child: Image.file(
                      image!,
                      width: size,
                      height: size,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  ClientAvatar(name: name, imageUrl: imageUrl, size: 96),
                PositionedDirectional(
                  bottom: 0,
                  end: 0,
                  child: Container(
                    padding: EdgeInsets.all(6.r),
                    decoration: BoxDecoration(
                      color: AppColors.mainAppColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Icon(
                      Icons.camera_alt,
                      size: 16.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Text('clients.image'.tr(), style: AppTextTheme.caption),
        ],
      ),
    );
  }
}
