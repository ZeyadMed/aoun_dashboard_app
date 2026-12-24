import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../core/enum/status.dart';
import '../../../../../core/http/either.dart';
import '../../../../../core/http/failure.dart';
import '../../../data/contract_lookups_data_source.dart';
import '../../../models/lookup_models.dart';
import 'contract_lookups_event.dart';

export 'contract_lookups_event.dart';

typedef ContractLookupsState = BaseState<ContractLookups>;

/// القوايم المنسدلة (منتجات، مخازن، خزن، مناديب، موردين).
///
/// الأنواع المطلوبة بتتحمّل مع بعض. لو نوع فشل، الباقي بيفضل متاح،
/// و`metadata['failed']` (`Set<LookupType>`) بيقول مين اللي فشل عشان
/// قايمته بس تعرض الخطأ وزرار إعادة المحاولة.
class ContractLookupsBloc
    extends Bloc<LoadContractLookupsEvent, ContractLookupsState> {
  final ContractLookupsDataSource _dataSource;

  ContractLookupsBloc(this._dataSource)
      : super(const BaseState(data: ContractLookups())) {
    on<LoadContractLookupsEvent>(_onLoad, transformer: sequential());
  }

  /// الأنواع اللي فشلت في آخر تحميل.
  Set<LookupType> get failedTypes =>
      (state.metadata['failed'] as Set<LookupType>?) ?? const {};

  Future<void> _onLoad(
    LoadContractLookupsEvent event,
    Emitter<ContractLookupsState> emit,
  ) async {
    if (event.types.isEmpty) return;

    emit(state.copyWith(status: Status.loading));

    final types = event.types.toList();
    final results = await Future.wait([
      for (final type in types) _load(type, refresh: event.refresh),
    ]);

    var lookups = state.data ?? const ContractLookups();
    final failed = {...failedTypes}..removeAll(types);
    Failure? firstFailure;

    for (var i = 0; i < types.length; i++) {
      results[i].fold(
        (failure) {
          failed.add(types[i]);
          firstFailure ??= failure;
        },
        (list) => lookups = _merge(lookups, types[i], list),
      );
    }

    final failure = firstFailure;
    emit(
      state.copyWith(
        status: failure == null ? Status.success : Status.failure,
        data: lookups,
        failure: failure,
        errorMessage: failure?.message,
        metadata: {'failed': failed},
      ),
    );
  }

  Future<Either<Failure, List<Object>>> _load(
    LookupType type, {
    required bool refresh,
  }) =>
      switch (type) {
        LookupType.products => _dataSource.products(refresh: refresh),
        LookupType.warehouses => _dataSource.warehouses(refresh: refresh),
        LookupType.treasuries => _dataSource.treasuries(refresh: refresh),
        LookupType.representatives =>
          _dataSource.representatives(refresh: refresh),
        LookupType.suppliers => _dataSource.suppliers(refresh: refresh),
      };

  static ContractLookups _merge(
    ContractLookups lookups,
    LookupType type,
    List<Object> list,
  ) =>
      switch (type) {
        LookupType.products =>
          lookups.copyWith(products: list.cast<LookupItem>()),
        LookupType.warehouses =>
          lookups.copyWith(warehouses: list.cast<LookupItem>()),
        LookupType.treasuries =>
          lookups.copyWith(treasuries: list.cast<TreasuryLookup>()),
        LookupType.representatives =>
          lookups.copyWith(representatives: list.cast<LookupItem>()),
        LookupType.suppliers =>
          lookups.copyWith(suppliers: list.cast<LookupItem>()),
      };
}
