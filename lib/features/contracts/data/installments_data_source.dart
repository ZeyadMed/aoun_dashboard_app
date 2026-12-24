import 'package:easy_localization/easy_localization.dart';

import '../../../core/helpers/helpers.dart';
import '../../../core/http/either.dart';
import '../../../core/http/failure.dart';
import '../../../core/http/http.dart';
import '../models/installment_payment_models.dart';

/// الأقساط والتحصيل — `/api/installments`.
///
/// كلها محتاجة `Clients.FullAccess`. المندوب بيحصّل في عقوده هو بس، وفي
/// خزنه أو الخزن المشتركة، وإلا السيرفر بيرجّع 403.
///
/// بعد أي تعديل أو حذف السيرفر بيعيد توزيع كل الدفعات من الأول بترتيب
/// التاريخ، فالشاشات لازم تحمّل تفاصيل العقد من جديد.
abstract interface class InstallmentsDataSource {
  /// تحصيل دفعة على العقد.
  Future<Either<Failure, PaymentResult>> pay(PaymentRequest request);

  /// تعديل دفعة (المبلغ، الخزنة، التاريخ، الملاحظات) — لو `canEdit`.
  Future<Either<Failure, PaymentResult>> updatePayment(
    int voucherId,
    PaymentRequest request,
  );

  /// حذف دفعة — الفلوس بترجع من الخزنة، والعقد المكتمل بيرجع Active.
  Future<Either<Failure, void>> deletePayment(int voucherId);

  /// إلغاء **كل** الدفعات اللي لمست القسط ده، حتى لو كانت مغطية أقساط
  /// تانية، وبعدين الباقي بيتوزع من جديد.
  Future<Either<Failure, void>> cancelInstallmentPayments(int installmentId);
}

class InstallmentsDataSourceImpl implements InstallmentsDataSource {
  final GenericDataSource genericDataSource;

  InstallmentsDataSourceImpl(this.genericDataSource);

  @override
  Future<Either<Failure, PaymentResult>> pay(PaymentRequest request) async {
    final result = await genericDataSource.postData<PaymentResult>(
      endpoint: Endpoints.installmentsPay,
      data: request.toPayJson(),
      fromJson: _parse,
    );

    return result.fold((fail) => Left(_localize(fail)), (res) => Right(res));
  }

  @override
  Future<Either<Failure, PaymentResult>> updatePayment(
    int voucherId,
    PaymentRequest request,
  ) async {
    final result = await genericDataSource.updateData<PaymentResult>(
      endpoint: Endpoints.installmentPayment(voucherId),
      data: request.toUpdateJson(),
      fromJson: _parse,
    );

    return result.fold((fail) => Left(_localize(fail)), (res) => Right(res));
  }

  @override
  Future<Either<Failure, void>> deletePayment(int voucherId) async {
    final result = await genericDataSource.deleteData<Null>(
      endpoint: Endpoints.installmentPayment(voucherId),
    );

    return result.fold((fail) => Left(_localize(fail)), (_) => const Right(null));
  }

  @override
  Future<Either<Failure, void>> cancelInstallmentPayments(
    int installmentId,
  ) async {
    final result = await genericDataSource.postData<Null>(
      endpoint: Endpoints.installmentCancelPayment(installmentId),
    );

    return result.fold((fail) => Left(_localize(fail)), (_) => const Right(null));
  }

  static PaymentResult _parse(dynamic json) =>
      PaymentResult.fromJson(AppJson.map(json) ?? const {});

  /// رسالة السيرفر للعقد المكتمل/الملغي بالإنجليزي
  /// ("Contract is Completed and cannot receive payments.")، فبنعرض
  /// مكانها رسالة عربي. باقي الرسايل عربي من السيرفر وبتتعرض زي ما هي.
  static Failure _localize(Failure failure) {
    if (failure.message.contains('cannot receive payments')) {
      return ServerFailure(message: 'installments.errors.contract_closed'.tr());
    }
    return failure;
  }
}
