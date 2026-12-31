import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/http/either.dart';
import '../../../../../../core/http/failure.dart';
import '../../../../../../core/http/http.dart';
import 'direct_contract_model_request.dart';

/// الـ endpoints بتاعة العقد المباشر.
///
/// ⛔ مفيش هنا أي نداء لـ `supplier-purchase-invoices/direct` — فاتورة
/// المورد بتتبعت جوه body العقد في نفس الطلب.
abstract interface class DirectContractDataSource {
  /// `POST dashboard/contracts/direct`.
  ///
  /// [idempotencyKey]: إعادة الإرسال بنفس المفتاح بترجّع نفس العقد
  /// (`replayed`) من غير حفظ جديد، والطلب الفاشل مش بيستهلكه.
  Future<Either<Failure, DirectContractSaveResult>> create(
    DirectContractRequest request, {
    required String idempotencyKey,
  });

  /// `PUT dashboard/contracts/direct/{id}`.
  Future<Either<Failure, DirectContractSaveResult>> update(
    int id,
    DirectContractRequest request, {
    required String idempotencyKey,
  });

  /// كل العملاء (`includeCashOnly=true` عشان عملاء الكاش يظهروا) — بيلف
  /// على كل الصفحات.
  Future<Either<Failure, List<DirectClientOption>>> allClients();

  /// `profitRatePercent` بتاع المندوب (النسبة الافتراضية).
  Future<Either<Failure, num?>> representativeRate(int id);
}

class DirectContractDataSourceImpl implements DirectContractDataSource {
  final GenericDataSource genericDataSource;

  DirectContractDataSourceImpl(this.genericDataSource);

  static const int _pageSize = 200;
  static const int _maxPages = 50;
  static const String _idempotencyHeader = 'Idempotency-Key';

  @override
  Future<Either<Failure, DirectContractSaveResult>> create(
    DirectContractRequest request, {
    required String idempotencyKey,
  }) => genericDataSource.sendRaw<DirectContractSaveResult>(
    method: HttpMethod.post,
    endpoint: Endpoints.directContracts,
    data: request.toJson(),
    headers: {_idempotencyHeader: idempotencyKey},
    parse: _parseSaved,
  );

  @override
  Future<Either<Failure, DirectContractSaveResult>> update(
    int id,
    DirectContractRequest request, {
    required String idempotencyKey,
  }) async {
    final result = await genericDataSource.sendRaw<DirectContractSaveResult>(
      method: HttpMethod.put,
      endpoint: Endpoints.directContract(id),
      data: request.toJson(),
      headers: {_idempotencyHeader: idempotencyKey},
      parse: _parseSaved,
    );
    // رقم العقد معروف في التعديل حتى لو الرد مرجّعهوش.
    return result.fold(
      (fail) => Left(fail),
      (res) => Right(res.id == 0 ? res.withId(id) : res),
    );
  }

  /// بيبدأ بصفحة 1 و200، ويكمّل لحد ما: الصفحة ترجع فاضية، أو `next >
  /// totalPages`، أو اللي اتجمع `>= count`، أو 50 صفحة. لو السيرفر رجّع
  /// `pageSize` أصغر، بيتعامل بيه (مبيقفش بدري).
  @override
  Future<Either<Failure, List<DirectClientOption>>> allClients() async {
    final clients = <int, DirectClientOption>{};

    for (var page = 1; page <= _maxPages; page++) {
      final result = await genericDataSource.sendRaw<_ClientsPage>(
        method: HttpMethod.get,
        endpoint: Endpoints.clients,
        queryParameters: {
          'PageIndex': page,
          'PageSize': _pageSize,
          'includeCashOnly': true,
        },
        parse: _ClientsPage.parse,
      );

      Failure? failure;
      final data = result.fold((fail) {
        failure = fail;
        return null;
      }, (page) => page);

      // أول صفحة فشلت = فشل؛ بعد كده بنرجّع اللي اتجمع.
      if (data == null) {
        if (page == 1) return Left(failure!);
        break;
      }

      if (data.items.isEmpty) break;
      for (final client in data.items) {
        clients[client.id] = client;
      }

      final total = data.count;
      if (total != null && clients.length >= total) break;
      final totalPages = data.totalPages;
      if (totalPages != null && page + 1 > totalPages) break;
      // من غير count ولا totalPages: صفحة ناقصة = آخر صفحة.
      if (total == null &&
          totalPages == null &&
          data.items.length < (data.pageSize ?? _pageSize)) {
        break;
      }
    }

    return Right(clients.values.toList());
  }

  @override
  Future<Either<Failure, num?>> representativeRate(int id) =>
      genericDataSource.sendRaw<num?>(
        method: HttpMethod.get,
        endpoint: Endpoints.representative(id),
        parse: (body) => AppJson.toNum(_unwrap(body)['profitRatePercent']),
      );

  /// `replayed` ممكن تبقى جوه العقد أو جنبه في الـ root.
  static DirectContractSaveResult _parseSaved(Map<String, dynamic> body) {
    final data = _unwrap(body);
    return DirectContractSaveResult.fromJson({
      ...data,
      'replayed': data['replayed'] ?? body['replayed'],
    });
  }

  /// الرد ممكن يبقى في الـ root أو جوه `data`.
  static Map<String, dynamic> _unwrap(Map<String, dynamic> body) {
    final data = AppJson.map(body['data']);
    if (data != null && (data.containsKey('id') || body['id'] == null)) {
      return data;
    }
    return body;
  }
}

/// صفحة عملاء — parsing دفاعي لأن الرد ممكن ييجي متغلّف مرة أو مرتين:
/// `{ clients: { pageIndex, ..., data: [] } }` أو `{ data: { clients: ... } }`
/// أو `{ data: { data: { ..., data: [] } } }`.
class _ClientsPage {
  final List<DirectClientOption> items;
  final int? count;
  final int? totalPages;
  final int? pageSize;

  const _ClientsPage(this.items, {this.count, this.totalPages, this.pageSize});

  static _ClientsPage parse(Map<String, dynamic> body) {
    Map<String, dynamic>? node = body;
    for (var depth = 0; depth < 4 && node != null; depth++) {
      final list = node['data'] ?? node['items'];
      if (list is List) {
        return _ClientsPage(
          AppJson.list(list, DirectClientOption.fromJson),
          count: AppJson.toInt(node['count'] ?? node['totalCount']),
          totalPages: AppJson.toInt(node['totalPages']),
          pageSize: AppJson.toInt(node['pageSize']),
        );
      }
      node = AppJson.map(node['clients']) ?? AppJson.map(node['data']);
    }
    return const _ClientsPage([]);
  }
}
