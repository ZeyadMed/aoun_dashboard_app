import 'dart:io';

import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// المنتج — عنصر `GET products` ورد `GET/POST/PUT products/{id}`.
///
/// مفيهوش كمية ولا باركود. [purchasePrice] سعر الكتالوج (مش متوسط التكلفة
/// في المخزن)، و[profitRatePercent] بيحسبه السيرفر.
class Product extends Equatable {
  final int id;
  final String name;
  final String? description;
  final num purchasePrice;
  final num sellingPrice;
  final num profitRatePercent;
  final String? imageUrl;
  final bool isActive;
  final int? categoryId;
  final String? categoryName;
  final DateTime? createdAt;

  const Product({
    required this.id,
    this.name = '',
    this.description,
    this.purchasePrice = 0,
    this.sellingPrice = 0,
    this.profitRatePercent = 0,
    this.imageUrl,
    this.isActive = true,
    this.categoryId,
    this.categoryName,
    this.createdAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: AppJson.toInt(json['id']) ?? 0,
    name: AppJson.string(json['name']) ?? '',
    description: AppJson.string(json['description']),
    purchasePrice: AppJson.toNum(json['purchasePrice']) ?? 0,
    sellingPrice: AppJson.toNum(json['sellingPrice']) ?? 0,
    profitRatePercent: AppJson.toNum(json['profitRatePercent']) ?? 0,
    imageUrl: AppJson.string(json['imageUrl']),
    isActive: AppJson.toBool(json['isActive']) ?? true,
    categoryId: AppJson.toInt(json['categoryId']),
    categoryName: AppJson.string(json['categoryName']),
    createdAt: AppFormat.parseDate(json['createdAt']),
  );

  /// الربح للوحدة بسعر الكتالوج.
  num get profit => sellingPrice - purchasePrice;

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    purchasePrice,
    sellingPrice,
    profitRatePercent,
    imageUrl,
    isActive,
    categoryId,
    categoryName,
    createdAt,
  ];
}

/// Body إضافة منتج أو تعديله (multipart/form-data).
///
/// ⚠️ التعديل بيستبدل المنتج كله: كل الحقول بتتبعت بقيمها الحالية (وإلا
/// الوصف والتصنيف بيتمسحوا والأسعار بتبقى 0). [image] بيتبعت بس لو المستخدم
/// اختار صورة جديدة (مفيش طريقة لمسح الصورة).
class ProductFormRequest extends Equatable {
  final String name;
  final String description;
  final num purchasePrice;
  final num sellingPrice;
  final bool isActive;

  /// `null` = من غير تصنيف — والحقل مبيتبعتش خالص.
  final int? categoryId;
  final File? image;

  const ProductFormRequest({
    required this.name,
    required this.purchasePrice,
    required this.sellingPrice,
    this.description = '',
    this.isActive = true,
    this.categoryId,
    this.image,
  });

  /// نفس بيانات المنتج (لإيقافه بدل الحذف) — من غير صورة.
  factory ProductFormRequest.from(Product p, {bool? isActive}) =>
      ProductFormRequest(
        name: p.name,
        description: p.description ?? '',
        purchasePrice: p.purchasePrice,
        sellingPrice: p.sellingPrice,
        isActive: isActive ?? p.isActive,
        categoryId: p.categoryId,
      );

  static const int nameMaxLength = 250;
  static const int descriptionMaxLength = 1000;

  /// الأرقام بأرقام إنجليزية ونقطة عشرية.
  Map<String, dynamic> toFields() {
    final description = this.description.trim();
    return {
      'name': name.trim(),
      if (description.isNotEmpty) 'description': description,
      'purchasePrice': AppFormat.editable(purchasePrice),
      'sellingPrice': AppFormat.editable(sellingPrice),
      'isActive': isActive.toString(),
      if (categoryId != null) 'categoryId': '$categoryId',
    };
  }

  @override
  List<Object?> get props => [
    name,
    description,
    purchasePrice,
    sellingPrice,
    isActive,
    categoryId,
    image?.path,
  ];
}

/// نسبة الربح لايف في الفورم: `(البيع − الشراء) ÷ الشراء × 100`.
///
/// `percent` = `null` لو سعر الشراء صفر (القسمة مش معرّفة).
({num? percent, num amount}) profitOf(num purchase, num selling) => (
  percent: purchase > 0
      ? AppFormat.round2((selling - purchase) / purchase * 100)
      : null,
  amount: selling - purchase,
);
