import 'dart:convert';
import 'dart:typed_data';

import 'package:aoun_dashboard_app/core/enum/app_enums.dart';
import 'package:aoun_dashboard_app/core/enum/status.dart';
import 'package:aoun_dashboard_app/core/helpers/helpers.dart';
import 'package:aoun_dashboard_app/core/helpers/validators.dart';
import 'package:aoun_dashboard_app/core/http/either.dart';
import 'package:aoun_dashboard_app/core/http/failure.dart';
import 'package:aoun_dashboard_app/core/http/http.dart';
import 'package:aoun_dashboard_app/core/params/params.dart';
import 'package:aoun_dashboard_app/features/contracts/data/contract_lookups_data_source.dart';
import 'package:aoun_dashboard_app/features/contracts/models/contract_change.dart';
import 'package:aoun_dashboard_app/features/contracts/models/contract_details_model.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/contract_details/data/contract_details_data_source.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/data/direct_contract_data_source.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/data/direct_contract_model_request.dart';
import 'package:aoun_dashboard_app/features/contracts/presentation/screens/direct_contract/presentation/logic/direct_contract_bloc.dart';
import 'package:aoun_dashboard_app/features/shareholders/data/shareholder_profits_data_source.dart';
import 'package:aoun_dashboard_app/features/shareholders/models/statement_models.dart';
import 'package:aoun_dashboard_app/features/suppliers/models/supplier_change.dart';
import 'package:aoun_dashboard_app/features/treasury/models/treasury_change.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// سيرفر وهمي: بيسجّل الطلبات وبيرد بالردود بالترتيب (`null` = النت قطع).
class _Server implements HttpClientAdapter {
  _Server(this.responses);

  final List<Map<String, dynamic>?> responses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final body = responses[requests.length - 1];
    if (body == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}

  GenericDataSource get source => GenericDataSource(
    ApiConsumerImpl(
      dio: Dio(BaseOptions(baseUrl: 'https://test.local'))
        ..httpClientAdapter = this,
    ),
  );
}

class _Details implements ContractDetailsDataSource {
  @override
  Future<Either<Failure, ContractDetails>> getDetails({
    required int id,
  }) async => Left(ServerFailure(message: 'x'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Lookups implements ContractLookupsDataSource {
  @override
  void clearCache() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DirectContractRequest _request(num price) => DirectContractRequest(
  clientId: 1,
  items: const [],
  paymentType: PaymentType.values.firstWhere((t) => t.isCash),
  dateOfSale: DateTime(2026, 12, 31),
  cashPrice: price,
  treasuryId: 3,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('العقد المباشر: Idempotency-Key', () {
    DirectContractBloc build(_Server server) => DirectContractBloc(
      DirectContractDataSourceImpl(server.source),
      _Details(),
      _Lookups(),
      ContractsChangeNotifier(),
      SupplierChangeNotifier(),
      TreasuryChangeNotifier(),
    );

    Future<DirectContractState> submit(
      DirectContractBloc bloc,
      num price, {
      int? id,
    }) {
      final done = bloc.stream.firstWhere((s) => s.status != Status.loading);
      bloc.add(SubmitDirectContractEvent(_request(price), contractId: id));
      return done;
    }

    String? key(RequestOptions r) => r.headers['Idempotency-Key'] as String?;

    test('إعادة المحاولة بنفس المفتاح، والتغيير اللي ضاع بيتبلّغ', () async {
      final server = _Server([
        null,
        {
          'data': {'id': 5, 'replayed': true},
        },
      ]);
      final bloc = build(server);
      expect((await submit(bloc, 100)).status, Status.failure);
      final state = await submit(bloc, 200);

      expect(state.data!.id, 5);
      expect(state.metadata['changesIgnored'], isTrue);
      expect(key(server.requests[0]), isNotEmpty);
      expect(key(server.requests[1]), key(server.requests[0]));
    });

    test('إعادة نفس الطلب من غير تغيير = نجاح عادي', () async {
      final server = _Server([
        null,
        {
          'data': {'id': 5},
          'replayed': true,
        },
      ]);
      final bloc = build(server);
      await submit(bloc, 100);
      final state = await submit(bloc, 100);
      expect(state.data!.replayed, isTrue);
      expect(state.metadata['changesIgnored'], isFalse);
    });

    test('كل شاشة ليها مفتاح، والتعديل مفتاحه جديد كل مرة', () async {
      final ok = {
        'data': {'id': 5},
      };
      final first = _Server([ok]);
      final second = _Server([ok, ok, ok]);
      await submit(build(first), 1);
      final bloc = build(second);
      await submit(bloc, 1);
      await submit(bloc, 1, id: 5);
      await submit(bloc, 2, id: 5);
      final keys = [...first.requests, ...second.requests].map(key).toSet();
      expect(keys, hasLength(4));
      expect(keys, isNot(contains(null)));
    });
  });

  test('كشف الشركة: الفلتر بيتبعت والإجمالي من السيرفر', () async {
    final server = _Server([
      {
        'data': {
          'totalDeposits': 5000,
          'totalWithdrawals': 1000,
          'totalProfit': 700,
          'entries': {
            'pageIndex': 1,
            'count': 1,
            'totalPages': 1,
            'data': [
              {'id': 3, 'voucherType': 'Payment', 'amount': 1000},
            ],
          },
        },
      },
      {'data': <String, dynamic>{}},
    ]);
    final source = ShareholderProfitsDataSourceImpl(server.source);
    final result = await source.getCompanyStatement(
      page: const PageParams(),
      filter: const CompanyStatementFilter(kind: CompanyEntryKind.withdrawal),
    );
    final statement = result.fold((_) => null, (s) => s)!;
    expect(server.requests.single.queryParameters['transactionType'], 'Withdrawal');
    expect(statement.totalOf(CompanyEntryKind.withdrawal), 1000);
    expect(statement.totalOf(CompanyEntryKind.profit), 700);
    expect(statement.entries.count, 1);

    await source.getCompanyStatement(page: const PageParams());
    expect(
      server.requests.last.queryParameters,
      isNot(contains('transactionType')),
    );
  });

  test('الرقم القديم بيعدّي في التعديل طالما متغيّرش', () {
    expect(Validators.phoneNumberValidator('0233445566'), isNotNull);
    expect(
      Validators.phoneNumberValidator('0233445566', original: '0233445566'),
      isNull,
    );
    expect(
      Validators.phoneNumberValidator('0233445567', original: '0233445566'),
      isNotNull,
    );
    expect(Validators.phoneNumberValidator('', original: ''), isNotNull);
  });
}
