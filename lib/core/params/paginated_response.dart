part of 'params.dart';

/// غلاف الصفحات اللي السيرفر بيرجعه:
/// `{ pageIndex, pageSize, count, totalPages, data: [...] }`.
class PaginatedResponse<T> extends Equatable {
  final int pageIndex;
  final int pageSize;

  /// إجمالي عدد العناصر على كل الصفحات، مش عدد الصفحة الحالية.
  final int count;
  final int totalPages;
  final List<T> data;

  const PaginatedResponse({
    this.pageIndex = 1,
    this.pageSize = 20,
    this.count = 0,
    this.totalPages = 0,
    this.data = const [],
  });

  /// بتقرا الغلاف من `json`، وبتحوّل كل عنصر في `data` بـ [fromJsonT].
  ///
  /// بتقبل كمان الحالة اللي بيرجع فيها الـ API ليستة مباشرة من غير غلاف.
  factory PaginatedResponse.fromJson(
    dynamic json,
    T Function(Map<String, dynamic> json) fromJsonT,
  ) {
    if (json is List) {
      final items = json
          .whereType<Map>()
          .map((e) => fromJsonT(Map<String, dynamic>.from(e)))
          .toList();
      return PaginatedResponse<T>(
        pageIndex: 1,
        pageSize: items.length,
        count: items.length,
        totalPages: 1,
        data: items,
      );
    }

    if (json is! Map) return PaginatedResponse<T>(data: const []);

    final map = Map<String, dynamic>.from(json);
    final rawList = map['data'];
    final items = rawList is List
        ? rawList
            .whereType<Map>()
            .map((e) => fromJsonT(Map<String, dynamic>.from(e)))
            .toList()
        : <T>[];

    return PaginatedResponse<T>(
      pageIndex: _toInt(map['pageIndex']) ?? 1,
      pageSize: _toInt(map['pageSize']) ?? items.length,
      count: _toInt(map['count']) ?? items.length,
      totalPages: _toInt(map['totalPages']) ?? 1,
      data: items,
    );
  }

  /// فيه صفحات بعد الصفحة الحالية؟
  bool get hasMore => pageIndex < totalPages;

  bool get isEmpty => data.isEmpty;

  /// بتدمج صفحة جديدة على اللي اتحمّل قبل كده، وبتحتفظ بميتاداتا الصفحة الجديدة.
  ///
  /// لو [keyOf] موجودة، العناصر المكررة بتتشال. ده بيحصل في الـ pagination
  /// بالـ offset لما عنصر جديد يتضاف أثناء التصفح فكل حاجة تتزحزح خطوة.
  PaginatedResponse<T> appended(
    PaginatedResponse<T> next, {
    Object? Function(T item)? keyOf,
  }) {
    final Iterable<T> incoming;
    if (keyOf == null) {
      incoming = next.data;
    } else {
      final seen = data.map(keyOf).toSet();
      incoming = next.data.where((item) => seen.add(keyOf(item)));
    }

    return PaginatedResponse<T>(
      pageIndex: next.pageIndex,
      pageSize: next.pageSize,
      count: next.count,
      totalPages: next.totalPages,
      data: [...data, ...incoming],
    );
  }

  PaginatedResponse<T> copyWith({
    int? pageIndex,
    int? pageSize,
    int? count,
    int? totalPages,
    List<T>? data,
  }) =>
      PaginatedResponse<T>(
        pageIndex: pageIndex ?? this.pageIndex,
        pageSize: pageSize ?? this.pageSize,
        count: count ?? this.count,
        totalPages: totalPages ?? this.totalPages,
        data: data ?? this.data,
      );

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  @override
  List<Object?> get props => [pageIndex, pageSize, count, totalPages, data];
}
