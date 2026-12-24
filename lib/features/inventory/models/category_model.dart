import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// تصنيف المنتجات: `{ id, name }` — الاسم مينفعش يتكرر.
class ProductCategory extends Equatable {
  final int id;
  final String name;

  const ProductCategory({required this.id, this.name = ''});

  factory ProductCategory.fromJson(Map<String, dynamic> json) =>
      ProductCategory(
        id: AppJson.toInt(json['id']) ?? 0,
        name: AppJson.string(json['name']) ?? '',
      );

  static const int nameMaxLength = 200;

  @override
  List<Object?> get props => [id, name];
}
