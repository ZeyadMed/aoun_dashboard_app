part of 'params.dart';

class PaginationParams extends Equatable {
  final int page;
  final int limit;
  const PaginationParams({required this.limit, required this.page});

  Map<String, dynamic> toJson() => {'page': page, 'limit': limit};

  Map<String, dynamic> toMap() => toJson();

  PaginationParams copyWith({int? page, int? limit}) =>
      PaginationParams(page: page ?? this.page, limit: limit ?? this.limit);

  @override
  List<Object?> get props => [page, limit];
}
