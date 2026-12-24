import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../../../core/params/params.dart';
import '../../treasury/data/treasury_response.dart';
import '../../treasury/models/voucher_model.dart';
import '../models/statement_models.dart';

/// تصنيفات رأس المال: القائمة، والإضافة والتعديل والحذف، وكشف الحساب.
///
/// ⚠️ أول 50 تصنيف لاختيار التصنيف في الفورمز في
/// `VouchersDataSource.getCapitalClassifications` — متعملهوش هنا تاني.
abstract interface class CapitalClassificationsDataSource {
  Future<Either<Failure, PaginatedResponse<CapitalClassification>>>
  getClassifications({required PageParams page, String search = ''});

  /// "اسم التصنيف مطلوب." / "يوجد تصنيف بنفس الاسم بالفعل.".
  Future<Either<Failure, CapitalClassification>> createClassification(
    ClassificationRequest request,
  );

  Future<Either<Failure, CapitalClassification>> updateClassification(
    int id,
    ClassificationRequest request,
  );

  /// "لا يمكن حذف التصنيف لأنه مستخدم في عمليات رأس مال.".
  Future<Either<Failure, String?>> deleteClassification(int id);

  Future<Either<Failure, ClassificationStatement>> getStatement(
    int id, {
    required PageParams page,
    StatementPeriod period = const StatementPeriod(),
  });
}

class CapitalClassificationsDataSourceImpl
    implements CapitalClassificationsDataSource {
  final GenericDataSource genericDataSource;

  CapitalClassificationsDataSourceImpl(this.genericDataSource);

  /// لو الرد مفيهوش الـ object، التصنيف زي ما اتبعت.
  static CapitalClassification _parse(
    Map<String, dynamic> body,
    ClassificationRequest request, {
    int id = 0,
  }) {
    final json = TreasuryResponse.object(body);
    if (!json.containsKey('id')) {
      final notes = request.notes.trim();
      return CapitalClassification(
        id: id,
        name: request.name.trim(),
        notes: notes.isEmpty ? null : notes,
      );
    }
    return CapitalClassification.fromJson(json);
  }

  @override
  Future<Either<Failure, PaginatedResponse<CapitalClassification>>>
  getClassifications({required PageParams page, String search = ''}) =>
      genericDataSource.sendRaw<PaginatedResponse<CapitalClassification>>(
        method: HttpMethod.get,
        endpoint: Endpoints.capitalClassifications,
        queryParameters: {
          ...page.toJson(),
          if (search.trim().isNotEmpty) 'search': search.trim(),
        },
        parse: (body) => PaginatedResponse<CapitalClassification>.fromJson(
          TreasuryResponse.unwrap(body),
          CapitalClassification.fromJson,
        ),
      );

  @override
  Future<Either<Failure, CapitalClassification>> createClassification(
    ClassificationRequest request,
  ) => genericDataSource.sendRaw<CapitalClassification>(
    method: HttpMethod.post,
    endpoint: Endpoints.capitalClassifications,
    data: request.toJson(),
    parse: (body) => _parse(body, request),
  );

  @override
  Future<Either<Failure, CapitalClassification>> updateClassification(
    int id,
    ClassificationRequest request,
  ) => genericDataSource.sendRaw<CapitalClassification>(
    method: HttpMethod.put,
    endpoint: Endpoints.capitalClassification(id),
    data: request.toJson(),
    parse: (body) => _parse(body, request, id: id),
  );

  @override
  Future<Either<Failure, String?>> deleteClassification(int id) =>
      genericDataSource.sendRaw<String?>(
        method: HttpMethod.delete,
        endpoint: Endpoints.capitalClassification(id),
        parse: TreasuryResponse.message,
      );

  @override
  Future<Either<Failure, ClassificationStatement>> getStatement(
    int id, {
    required PageParams page,
    StatementPeriod period = const StatementPeriod(),
  }) => genericDataSource.sendRaw<ClassificationStatement>(
    method: HttpMethod.get,
    endpoint: Endpoints.capitalClassificationStatement(id),
    queryParameters: {...page.toJson(), ...period.toQuery()},
    parse: (body) =>
        ClassificationStatement.fromJson(TreasuryResponse.object(body)),
  );
}
