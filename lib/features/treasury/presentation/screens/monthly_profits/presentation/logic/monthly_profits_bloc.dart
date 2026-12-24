import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../data/treasury_reports_data_source.dart';
import '../../../../../models/monthly_profits_model.dart';
import '../../../../../models/treasury_change.dart';
import 'monthly_profits_event.dart';

export 'monthly_profits_event.dart';

typedef MonthlyProfitsState = BaseState<MonthlyProfits>;

/// الأرباح الشهرية (`treasuries/monthly-profits`).
///
/// الفلاتر (السنة والمندوب) في الـ bloc نفسه، ومنسوخة في `metadata`
/// (`year`, `representativeId`, `representativeName`) عشان الـ UI يتحدّث.
/// المندوب مبيبعتش `representativeId` خالص — السيرفر بيفرض عليه نفسه.
///
/// لازم [LoadMonthlyProfitsEvent] بعد الإنشاء.
class MonthlyProfitsBloc
    extends Bloc<MonthlyProfitsEvent, MonthlyProfitsState> {
  final TreasuryReportsDataSource _dataSource;
  late final StreamSubscription<TreasuryChange> _changesSub;

  int _year = DateTime.now().year;
  int? _representativeId;
  String? _representativeName;

  MonthlyProfitsBloc(this._dataSource, TreasuryChangeNotifier changes)
    : super(BaseState(metadata: {'year': DateTime.now().year})) {
    on<MonthlyProfitsEvent>(_onEvent, transformer: restartable());

    // أي سند أو مصروف أو إيراد بيغيّر الأرباح.
    _changesSub = changes.changes.listen(
      (_) => add(const LoadMonthlyProfitsEvent()),
    );
  }

  int get year => _year;

  /// `null` = الكل، و0 = الإدارة.
  int? get representativeId => _representativeId;

  Map<String, dynamic> get _filters => {
    'year': _year,
    'representativeId': _representativeId,
    'representativeName': _representativeName,
  };

  Future<void> _onEvent(
    MonthlyProfitsEvent event,
    Emitter<MonthlyProfitsState> emit,
  ) async {
    switch (event) {
      case LoadMonthlyProfitsEvent():
        break;
      case ChangeProfitsYearEvent(:final year):
        if (year == _year) return;
        _year = year;
      case ChangeProfitsRepresentativeEvent(
        :final representativeId,
        :final representativeName,
      ):
        if (representativeId == _representativeId) return;
        _representativeId = representativeId;
        _representativeName = representativeName;
    }

    // البيانات القديمة بتفضل ظاهرة أثناء التحميل (مؤشر فوق بس).
    emit(state.copyWith(status: Status.loading, metadata: _filters));

    final result = await _dataSource.getMonthlyProfits(
      year: _year,
      representativeId: _representativeId,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (data) => emit(state.copyWith(status: Status.success, data: data)),
    );
  }

  @override
  Future<void> close() async {
    await _changesSub.cancel();
    return super.close();
  }
}
