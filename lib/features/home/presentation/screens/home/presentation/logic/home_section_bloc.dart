import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../contracts/models/contract_change.dart';
import 'home_section_event.dart';

export 'home_section_event.dart';

/// الأساس لكل أقسام الشاشة الرئيسية.
///
/// كل قسم له bloc مستقل بحالته (تحميل / خطأ / فاضي)، فلو قسم فشل الباقي
/// بيفضل شغّال. لو السيرفر رجّع 403 الـ `failure` بيبقى [ForbiddenFailure]
/// والـ UI بيخفي القسم.
///
/// بيسمع لـ [ContractsChangeNotifier]: أي تحصيل أو عقد جديد أو إلغاء بيغيّر
/// أرقام الرئيسية، فالقسم بيتحدّث لوحده من غير ما يفضّي اللي ظاهر.
abstract class HomeSectionBloc<T>
    extends Bloc<HomeSectionEvent, BaseState<T>> {
  late final StreamSubscription<ContractChange> _changesSub;

  HomeSectionBloc(ContractsChangeNotifier changes) : super(const BaseState()) {
    on<LoadHomeSectionEvent>(_onLoad, transformer: restartable());
    _changesSub = changes.changes
        .listen((_) => add(const LoadHomeSectionEvent(reset: false)));
  }

  /// الطلب الفعلي للقسم.
  Future<Either<Failure, T>> fetch();

  Future<void> _onLoad(
    LoadHomeSectionEvent event,
    Emitter<BaseState<T>> emit,
  ) async {
    emit(
      event.reset
          ? BaseState<T>(status: Status.loading)
          : state.copyWith(status: Status.loading),
    );

    final result = await fetch();

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      // `BaseState` جديدة عشان الـ failure القديم ميفضلش متخزّن.
      (data) => emit(BaseState<T>(status: Status.success, data: data)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
