import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../core/enum/app_enums.dart';
import '../../../../../../core/enum/status.dart';
import '../../../../data/vouchers_data_source.dart';
import '../../../../models/voucher_model.dart';

sealed class VoucherPartySearchEvent extends Equatable {
  const VoucherPartySearchEvent();

  @override
  List<Object?> get props => [];
}

/// أول تحميل لنوع الطرف (من غير بحث) — على طول.
class LoadVoucherPartiesEvent extends VoucherPartySearchEvent {
  final TreasuryPartyType type;

  const LoadVoucherPartiesEvent(this.type);

  @override
  List<Object?> get props => [type];
}

/// نص البحث — عليه debounce 400ms.
class SearchVoucherPartiesEvent extends VoucherPartySearchEvent {
  final String search;

  const SearchVoucherPartiesEvent(this.search);

  @override
  List<Object?> get props => [search];
}

typedef VoucherPartySearchState = BaseState<List<VoucherParty>>;

/// البحث عن طرف السند (`vouchers/parties`) — 20 نتيجة بالكتير.
class VoucherPartySearchBloc
    extends Bloc<VoucherPartySearchEvent, VoucherPartySearchState> {
  final VouchersDataSource _dataSource;

  VoucherPartySearchBloc(this._dataSource) : super(const BaseState()) {
    on<LoadVoucherPartiesEvent>((event, emit) {
      _type = event.type;
      _search = '';
      return _fetch(emit);
    }, transformer: restartable());
    on<SearchVoucherPartiesEvent>((event, emit) async {
      final search = event.search.trim();
      if (search == _search) return;
      _search = search;
      await _fetch(emit);
    }, transformer: debounce(const Duration(milliseconds: 400)));
  }

  TreasuryPartyType? _type;
  String _search = '';

  /// بيزيد مع كل طلب عشان رد قديم ميكتبش فوق نتيجة أحدث.
  int _generation = 0;

  String get search => _search;

  Future<void> _fetch(Emitter<VoucherPartySearchState> emit) async {
    final generation = ++_generation;
    emit(state.copyWith(status: Status.loading));

    final result = await _dataSource.searchParties(
      search: _search,
      type: _type,
    );
    if (generation != _generation) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: Status.failure,
          failure: failure,
          errorMessage: failure.message,
        ),
      ),
      (list) => emit(
        BaseState(
          status: Status.success,
          // احتياط لو السيرفر رجّع أنواع تانية مع النوع المطلوب.
          data: list
              .where(
                (p) =>
                    _type == null ||
                    p.type == _type ||
                    p.type == TreasuryPartyType.unknown,
              )
              .toList(),
        ),
      ),
    );
  }
}
