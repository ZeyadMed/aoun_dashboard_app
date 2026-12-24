part of 'helpers.dart';

/// نتيجة [ImageCropHelper.pickSquare].
enum PickedImageStatus { picked, cancelled, unsupported }

/// اختيار صورة (كاميرا أو معرض) وقصّها مربع 1:1 — لصور المنتجات.
///
/// - الأنواع المسموحة: jpg و png و webp بس ([allowedExtensions]).
/// - القص بيطلّع JPEG مضغوط بأقصى مقاس [maxSide]، فالصورة جاهزة للرفع
///   من غير ضغط تاني.
abstract final class ImageCropHelper {
  const ImageCropHelper._();

  static const Set<String> allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};
  static const int maxSide = 1080;
  static const int quality = 80;

  static Future<({PickedImageStatus status, File? file})> pickSquare(
    BuildContext context,
  ) async {
    final source = await _chooseSource(context);
    if (source == null) return (status: PickedImageStatus.cancelled, file: null);

    // `imageQuality` بيخلّي iOS يحوّل HEIC لـ JPEG.
    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 95,
    );
    if (picked == null) return (status: PickedImageStatus.cancelled, file: null);

    final ext = picked.path.split('.').last.toLowerCase();
    if (!allowedExtensions.contains(ext)) {
      return (status: PickedImageStatus.unsupported, file: null);
    }

    final title = 'image.crop_title'.tr();
    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      maxWidth: maxSide,
      maxHeight: maxSide,
      compressQuality: quality,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: title,
          toolbarColor: AppColors.mainAppColor,
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: AppColors.mainAppColor,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
          aspectRatioPresets: const [CropAspectRatioPreset.square],
        ),
        IOSUiSettings(
          title: title,
          doneButtonTitle: 'common.confirm'.tr(),
          cancelButtonTitle: 'common.cancel'.tr(),
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          aspectRatioPickerButtonHidden: true,
          aspectRatioPresets: const [CropAspectRatioPreset.square],
        ),
      ],
    );
    if (cropped == null) return (status: PickedImageStatus.cancelled, file: null);
    return (status: PickedImageStatus.picked, file: File(cropped.path));
  }

  static Future<ImageSource?> _chooseSource(BuildContext context) =>
      showModalBottomSheet<ImageSource>(
        context: context,
        useSafeArea: true,
        builder: (sheetContext) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppSheetHeader(title: 'image.choose'.tr()),
            ListTile(
              leading: Icon(
                Icons.photo_camera_outlined,
                size: 22.sp,
                color: AppColors.mainAppColor,
              ),
              title: Text('image.camera'.tr(), style: AppTextTheme.body2),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
            ),
            ListTile(
              leading: Icon(
                Icons.photo_library_outlined,
                size: 22.sp,
                color: AppColors.mainAppColor,
              ),
              title: Text('image.gallery'.tr(), style: AppTextTheme.body2),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
            ),
            SizedBox(height: 12.h),
          ],
        ),
      );
}
