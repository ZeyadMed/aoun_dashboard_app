import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../models/product_model.dart';
import '../../../../shared/product_image.dart';
import '../../../../shared/product_image_viewer.dart';

/// الصورة كبيرة (مربع، بأقصى ارتفاع 40% من الشاشة)، والضغط بيكبّرها.
class ProductDetailsImage extends StatelessWidget {
  const ProductDetailsImage({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final url = product.imageUrl;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: context.screenHeight * 0.4),
        child: AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Material(
              child: InkWell(
                onTap: url == null || url.isEmpty
                    ? null
                    : () => ProductImageViewer.show(context, url),
                child: ProductImage(imageUrl: url, iconSize: 64),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
