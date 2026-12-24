import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../../treasury/data/treasury_response.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

/// المنتجات والتصنيفات.
///
/// ⚠️ `products/{id}` وإضافة/تعديل/حذف المنتج ردودهم من غير wrapper، و404
/// بنص عادي — [TreasuryResponse] بيقبل الشكلين، و`ApiConsumer` بيحوّل النص
/// لـ `NotFoundFailure` برسالته.
///
/// ⚠️ `products/lookup` في `ContractLookupsDataSource.products` (متخزّن في
/// الكاش) — متعملهوش هنا تاني.
abstract interface class ProductsDataSource {
  /// البحث في الاسم والوصف. الأحدث الأول. النشط والموقوف.
  Future<Either<Failure, PaginatedResponse<Product>>> getProducts({
    required PageParams page,
    String search = '',
    int? categoryId,
  });

  Future<Either<Failure, Product>> getProduct(int id);

  /// multipart. [onProgress] نسبة الرفع من 0 لـ 1.
  Future<Either<Failure, Product>> createProduct(
    ProductFormRequest request, {
    void Function(double progress)? onProgress,
  });

  /// ⚠️ بيستبدل المنتج كله — [request] لازم يبقى فيه كل الحقول.
  Future<Either<Failure, Product>> updateProduct(
    int id,
    ProductFormRequest request, {
    void Function(double progress)? onProgress,
  });

  /// 409 لأي منتج اتستخدم قبل كده (`ValidationFailure.isConflict`).
  Future<Either<Failure, String?>> deleteProduct(int id);

  /// الترتيب بالاسم.
  Future<Either<Failure, PaginatedResponse<ProductCategory>>> getCategories({
    required PageParams page,
    String search = '',
  });

  /// 400 "الاسم مطلوب."، و409 "يوجد تصنيف بنفس الاسم بالفعل.".
  Future<Either<Failure, ProductCategory>> createCategory(String name);

  /// 409 "يوجد تصنيف آخر بنفس الاسم.".
  Future<Either<Failure, ProductCategory>> updateCategory(int id, String name);

  /// المنتجات اللي تحته بتفضل من غير تصنيف.
  Future<Either<Failure, String?>> deleteCategory(int id);
}

class ProductsDataSourceImpl implements ProductsDataSource {
  final GenericDataSource genericDataSource;

  ProductsDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, PaginatedResponse<Product>>> getProducts({
    required PageParams page,
    String search = '',
    int? categoryId,
  }) => genericDataSource.sendRaw<PaginatedResponse<Product>>(
    method: HttpMethod.get,
    endpoint: Endpoints.products,
    queryParameters: {
      ...page.toJson(),
      if (search.trim().isNotEmpty) 'search': search.trim(),
      'categoryId': ?categoryId,
    },
    parse: (body) => PaginatedResponse<Product>.fromJson(
      TreasuryResponse.unwrap(body),
      Product.fromJson,
    ),
  );

  @override
  Future<Either<Failure, Product>> getProduct(int id) =>
      genericDataSource.sendRaw<Product>(
        method: HttpMethod.get,
        endpoint: Endpoints.product(id),
        parse: (body) => Product.fromJson(TreasuryResponse.object(body)),
      );

  @override
  Future<Either<Failure, Product>> createProduct(
    ProductFormRequest request, {
    void Function(double progress)? onProgress,
  }) => _send(
    endpoint: Endpoints.products,
    method: 'POST',
    request: request,
    onProgress: onProgress,
  );

  @override
  Future<Either<Failure, Product>> updateProduct(
    int id,
    ProductFormRequest request, {
    void Function(double progress)? onProgress,
  }) => _send(
    endpoint: Endpoints.product(id),
    method: 'PUT',
    request: request,
    onProgress: onProgress,
  );

  /// الصورة جاية مقصوصة ومضغوطة من `ImageCropHelper` — مفيش ضغط تاني هنا.
  Future<Either<Failure, Product>> _send({
    required String endpoint,
    required String method,
    required ProductFormRequest request,
    void Function(double progress)? onProgress,
  }) => genericDataSource.sendMultipart<Product>(
    endpoint: endpoint,
    method: method,
    fields: request.toFields(),
    files: {'image': ?request.image},
    onSendProgress: onProgress == null
        ? null
        : (sent, total) {
            if (total > 0) onProgress((sent / total).clamp(0, 1).toDouble());
          },
    fromJson: (json) =>
        Product.fromJson(TreasuryResponse.object(AppJson.map(json) ?? {})),
  );

  @override
  Future<Either<Failure, String?>> deleteProduct(int id) =>
      genericDataSource.sendRaw<String?>(
        method: HttpMethod.delete,
        endpoint: Endpoints.product(id),
        parse: TreasuryResponse.message,
      );

  @override
  Future<Either<Failure, PaginatedResponse<ProductCategory>>> getCategories({
    required PageParams page,
    String search = '',
  }) => genericDataSource.sendRaw<PaginatedResponse<ProductCategory>>(
    method: HttpMethod.get,
    endpoint: Endpoints.categories,
    queryParameters: {
      ...page.toJson(),
      if (search.trim().isNotEmpty) 'search': search.trim(),
    },
    parse: (body) => PaginatedResponse<ProductCategory>.fromJson(
      TreasuryResponse.unwrap(body),
      ProductCategory.fromJson,
    ),
  );

  @override
  Future<Either<Failure, ProductCategory>> createCategory(String name) =>
      genericDataSource.sendRaw<ProductCategory>(
        method: HttpMethod.post,
        endpoint: Endpoints.categories,
        data: {'name': name.trim()},
        parse: (body) => _category(body, name: name),
      );

  @override
  Future<Either<Failure, ProductCategory>> updateCategory(
    int id,
    String name,
  ) => genericDataSource.sendRaw<ProductCategory>(
    method: HttpMethod.put,
    endpoint: Endpoints.category(id),
    data: {'name': name.trim()},
    parse: (body) => _category(body, id: id, name: name),
  );

  /// لو الرد مفيهوش التصنيف، بيرجع اللي اتبعت.
  static ProductCategory _category(
    Map<String, dynamic> body, {
    int id = 0,
    required String name,
  }) {
    final json = TreasuryResponse.object(body);
    if (!json.containsKey('id')) {
      return ProductCategory(id: id, name: name.trim());
    }
    return ProductCategory.fromJson(json);
  }

  @override
  Future<Either<Failure, String?>> deleteCategory(int id) =>
      genericDataSource.sendRaw<String?>(
        method: HttpMethod.delete,
        endpoint: Endpoints.category(id),
        parse: TreasuryResponse.message,
      );
}
