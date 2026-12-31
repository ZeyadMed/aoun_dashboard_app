import 'dart:convert';
import 'dart:io';

import 'package:aoun_dashboard_app/core/enum/app_enums.dart';
import 'package:aoun_dashboard_app/core/enum/status.dart';
import 'package:aoun_dashboard_app/core/http/either.dart';
import 'package:aoun_dashboard_app/core/http/failure.dart';
import 'package:aoun_dashboard_app/core/params/params.dart';
import 'package:aoun_dashboard_app/features/clients/models/client_details_model.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_details/data/client_details_data_source.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/screens/client_details/data/client_details_model_request.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/shared/reminder/client_reminder_group.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/shared/reminder/client_reminder_message.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/shared/reminder/client_reminders.dart';
import 'package:aoun_dashboard_app/features/clients/presentation/shared/reminder/client_reminders_bloc.dart';
import 'package:aoun_dashboard_app/features/treasury/data/treasuries_data_source.dart';
import 'package:aoun_dashboard_app/features/treasury/models/treasury_change.dart';
import 'package:aoun_dashboard_app/features/treasury/models/treasury_operation_model.dart';
import 'package:aoun_dashboard_app/features/treasury/presentation/shared/operations/logic/treasury_operations_bloc.dart';
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _Clients implements ClientDetailsDataSource {
  _Clients({this.failStatement = false});

  final bool failStatement;
  final List<int?> statements = [];

  static ClientContract _contract(
    int id,
    int? rep,
    ContractStatus status, {
    num remaining = 1000,
    num? overdue,
  }) => ClientContract(
    id: id,
    representativeId: rep,
    representativeName: rep == null ? null : 'مندوب $rep',
    status: status,
    remainingAmount: remaining,
    overdueAmount: overdue,
    items: const [ContractItem(productId: 1, productName: 'ثلاجة')],
  );

  @override
  Future<Either<Failure, ClientDetailsResponse>> getDetails({
    required int id,
  }) async => const Right(
    ClientDetailsResponse(
      client: ClientDetails(
        id: 1,
        fullName: 'محمد',
        phoneNumber: '01012345678',
        whatsappNumber: '+966512345678',
      ),
    ),
  );

  @override
  Future<Either<Failure, ClientContractsResponse>> getContracts({
    required int clientId,
    required ClientContractsParams params,
  }) async {
    final first = params.page.pageIndex == 1;
    return Right(
      ClientContractsResponse(
        items: PaginatedResponse(
          pageIndex: params.page.pageIndex,
          totalPages: 2,
          data: first
              ? [
                  _contract(1, 7, ContractStatus.active),
                  _contract(2, null, ContractStatus.active, overdue: 0),
                  _contract(3, 7, ContractStatus.cancelled),
                ]
              : [
                  _contract(4, 7, ContractStatus.active, overdue: 300),
                  _contract(5, 7, ContractStatus.active, remaining: 0),
                ],
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, ClientStatement?>> getStatement({
    required int clientId,
    int? contractId,
  }) async {
    statements.add(contractId);
    if (failStatement) return Left(ServerFailure(message: 'x'));
    return Right(
      ClientStatement(clientId: 1, contractId: contractId!, overdueAmount: 200),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Treasuries implements TreasuriesDataSource {
  final List<int?> requested = [];

  @override
  Future<Either<Failure, PaginatedResponse<TreasuryOperation>>> getOperations({
    required PageParams page,
    int? treasuryId,
  }) async {
    requested.add(treasuryId);
    return const Right(
      PaginatedResponse(totalPages: 1, data: [TreasuryOperation(id: 1)]),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    final json = jsonDecode(
      File('assets/translations/ar.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    Localization.load(const Locale('ar'), translations: Translations(json));
  });

  Future<ClientRemindersState> load(_Clients source, {int? contractId}) {
    final bloc = ClientRemindersBloc(source)
      ..add(LoadClientRemindersEvent(1, contractId: contractId));
    return bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  group('تذكير العميل', () {
    test('كل الصفحات، النشط بس، ومجمّع بالمندوب', () async {
      final source = _Clients();
      final data = (await load(source)).data!;

      expect(data.phone, '+966512345678');
      expect(data.groups, hasLength(2));
      final rep = data.groups.firstWhere((g) => g.representativeId == 7);
      expect(rep.contracts.map((c) => c.contractId), [1, 4]);
      expect(rep.overdue, 500);
      expect(rep.remaining, 2000);
      expect(
        data.groups.firstWhere((g) => g.representativeId == null).overdue,
        0,
      );
      // الكشف بيتطلب بس للعقد اللي المتأخر مش راجع فيه.
      expect(source.statements, [1]);
    });

    test('عقد واحد بس', () async {
      final data = (await load(_Clients(), contractId: 4)).data!;
      expect(data.groups.single.contracts.single.contractId, 4);
    });

    test('كشف فشل → مفيش رسالة بمبلغ ناقص', () async {
      final state = await load(_Clients(failStatement: true));
      expect(state.status, Status.failure);
      expect(state.data, isNull);
    });

    test('نص الرسايل', () {
      const a = ContractReminder(
        contractId: 12,
        productNames: 'ثلاجة',
        representativeId: 7,
        representativeName: 'أحمد',
        overdue: 500,
        remaining: 3000,
      );
      const b = ContractReminder(
        contractId: 13,
        representativeId: 7,
        representativeName: 'أحمد',
        remaining: 1000,
      );
      final one = ClientReminderMessage.contract(clientName: 'محمد', contract: a);
      expect(one, contains('عقد رقم 12 (ثلاجة)'));
      expect(one, contains('المبلغ المتأخر: 500 ج.م'));
      expect(one, contains('المبلغ المتبقي: 3,000 ج.م'));
      expect(one, contains('المندوب: أحمد'));

      expect(
        ClientReminderMessage.contract(clientName: 'محمد', contract: b),
        isNot(contains('المتأخر')),
      );

      final total = ClientReminderMessage.total(
        clientName: 'محمد',
        group: const RepresentativeReminder(
          representativeId: 7,
          representativeName: 'أحمد',
          contracts: [a, b],
        ),
      );
      expect(total, contains('إجمالي المتأخر: 500 ج.م'));
      expect(total, contains('إجمالي المتبقي: 4,000 ج.م'));
      expect(total, isNot(contains('عقد رقم 13')));
    });
  });

  test('حركات الخزنة: طلب واحد بالخزنة المختارة', () async {
    for (final id in [null, 9]) {
      final source = _Treasuries();
      final bloc = TreasuryOperationsBloc(source, TreasuryChangeNotifier())
        ..add(ScopeOperationsEvent(id));
      await bloc.stream.firstWhere((s) => s.status == Status.success);
      expect(source.requested, [id]);
      await bloc.close();
    }
  });

  for (final size in const [Size(320, 568), Size(390, 844), Size(768, 1024)]) {
    testWidgets('كارت التذكير من غير overflow على ${size.width}', (t) async {
      t.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(390, 844),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (_, _) => MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: SingleChildScrollView(
                  child: ClientReminderGroup(
                    group: const RepresentativeReminder(
                      representativeId: 1,
                      representativeName: 'مندوب اسمه طويل جداً جداً جداً جداً',
                      contracts: [
                        ContractReminder(
                          contractId: 123456,
                          productNames: 'ثلاجة توشيبا، غسالة، بوتاجاز، شاشة',
                          overdue: 1234567.5,
                          remaining: 98765432,
                        ),
                      ],
                    ),
                    onSendTotal: () {},
                    onSendContract: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
    });
  }
}
