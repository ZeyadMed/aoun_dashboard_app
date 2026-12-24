import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/http/either.dart';
import '../../../../../../../core/http/failure.dart';
import '../../../../../../../core/params/params.dart';
import '../../../../../data/warehouses_data_source.dart';
import '../../../../../models/inventory_change.dart';
import '../../../../../models/inventory_model.dart';
import 'inventory_event.dart';

export 'inventory_event.dart';

/// جرد المخزون (`warehouses/inventory`): بحث في اسم المنتج (400ms)،
/// وفلتر بالمخزن والكمية، وتحميل صفحات.
///
/// مع أول صفحة بيطلب `inventory/totals` **بنفس الفلاتر بالظبط** في نفس
/// الوقت (`Future.wait`)، و[totals] بيتحدّث قبل ما الـ state الجديدة تطلع.
/// لو الإجماليات فشلت، الليستة بتظهر عادي و[totals] بيبقى `null`.
///
/// بيستخدمه الجرد العام وتفاصيل المخزن (بمخزن ثابت).
class InventoryBloc extends PagedSearchBloc<InventoryRow> {
  final WarehousesDataSource _dataSource;

  InventoryBloc(
    this._dataSource,
    InventoryChangeNotifier changes, {
    InventoryFilter initialFilter = const InventoryFilter(),
  }) : _filter = initialFilter,
       super(
         refreshOn: changes.where({
           InventoryChange.warehouse,
           InventoryChange.product,
           InventoryChange.stock,
         }),
       ) {
    on<ChangeInventoryFilterEvent>(_onFilter);
  }

  InventoryFilter _filter;
  InventoryTotalsResponse? _totals;

  InventoryFilter get filter => _filter;

  InventoryTotalsResponse? get totals => _totals;

  void _onFilter(
    ChangeInventoryFilterEvent event,
    Emitter<PagedState<InventoryRow>> emit,
  ) {
    if (event.filter == _filter) return;
    _filter = event.filter;
    add(const LoadPageEvent());
  }

  @override
  Future<Either<Failure, PaginatedResponse<InventoryRow>>> fetch(
    PageParams page,
    String search,
  ) async {
    final filter = _filter;
    if (page.pageIndex != 1) {
      return _dataSource.getInventory(
        page: page,
        filter: filter,
        search: search,
      );
    }

    final (rows, totals) = await (
      _dataSource.getInventory(page: page, filter: filter, search: search),
      _dataSource.getInventoryTotals(filter: filter, search: search),
    ).wait;
    _totals = totals.fold((_) => null, (t) => t);
    return rows;
  }

  @override
  Object? keyOf(InventoryRow item) => item.key;
}
