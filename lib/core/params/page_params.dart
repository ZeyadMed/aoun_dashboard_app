part of 'params.dart';

/// باراميترات الصفحات بالشكل اللي الـ dashboard API بيستخدمه
/// (`pageIndex` / `pageSize`)، مش `page` / `limit` بتاعة [PaginationParams].
class PageParams extends Equatable {
  final int pageIndex;
  final int pageSize;

  const PageParams({this.pageIndex = 1, this.pageSize = 20});

  Map<String, dynamic> toJson() => {
        'pageIndex': pageIndex,
        'pageSize': pageSize,
      };

  PageParams copyWith({int? pageIndex, int? pageSize}) => PageParams(
        pageIndex: pageIndex ?? this.pageIndex,
        pageSize: pageSize ?? this.pageSize,
      );

  PageParams get next => copyWith(pageIndex: pageIndex + 1);

  @override
  List<Object?> get props => [pageIndex, pageSize];
}
