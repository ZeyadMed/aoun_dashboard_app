part of 'params.dart';

/// بيلفّ على كل صفحات [fetch] ويرجّع العناصر كلها — للتقارير اللي محتاجة
/// كل البيانات (PDF، تذكير العميل...). أي صفحة تفشل → الكل بيفشل، عشان
/// ميطلعش تقرير ناقص.
///
/// حد أقصى 200 صفحة احتياطي لو السيرفر رجّع `totalPages` غلط.
Future<Either<Failure, List<T>>> fetchAllPages<T>(
  Future<Either<Failure, PaginatedResponse<T>>> Function(PageParams page)
  fetch, {
  int pageSize = 50,
}) async {
  final items = <T>[];
  var page = PageParams(pageSize: pageSize);
  while (true) {
    final result = await fetch(page);
    final failure = result.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) return Left(failure);

    final data = result.fold((_) => null, (r) => r)!;
    items.addAll(data.data);
    if (!data.hasMore || data.isEmpty || page.pageIndex >= 200) {
      return Right(items);
    }
    page = page.next;
  }
}
