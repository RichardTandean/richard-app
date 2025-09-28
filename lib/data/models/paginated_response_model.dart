import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';

part 'paginated_response_model.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class PaginatedResponseModel<T> {
  final List<T> data;
  final PaginationMeta meta;

  const PaginatedResponseModel({
    required this.data,
    required this.meta,
  });

  factory PaginatedResponseModel.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$PaginatedResponseModelFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) =>
      _$PaginatedResponseModelToJson(this, toJsonT);
}

@JsonSerializable()
class PaginationMeta {
  final int page;
  final int limit;
  final int total;
  @JsonKey(name: 'totalPages')
  final int totalPages;
  @JsonKey(name: 'hasNext')
  final bool hasNext;
  @JsonKey(name: 'hasPrev')
  final bool hasPrev;

  const PaginationMeta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrev,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) =>
      _$PaginationMetaFromJson(json);

  Map<String, dynamic> toJson() => _$PaginationMetaToJson(this);
}

// Specific type for paginated users
typedef PaginatedUsersResponse = PaginatedResponseModel<UserModel>;
