import '../../domain/entities/bbm_entity.dart';

class ResponseModelGetListBbm {
  final bool? status;
  final String? message;
  final Data? data;

  ResponseModelGetListBbm({this.status, this.message, this.data});

  factory ResponseModelGetListBbm.fromMap(Map<String, dynamic> json) =>
      ResponseModelGetListBbm(
        status: json["status"],
        message: json["message"],
        data: Data.fromMap(json),
      );
}

class Data {
  List<BbmEntity>? entity;

  Data({this.entity});

  Data copyWith({List<BbmEntity>? entity}) =>
      Data(entity: entity ?? this.entity);

  factory Data.fromMap(Map<String, dynamic> json) => Data(
    entity: json["data"] == null
        ? []
        : json["data"]['content'] == null || json["data"]['content'].isEmpty
        ? []
        : (json["data"]['content'] as List)
              .map((e) => BbmEntity.fromJson(e))
              .toList(),
  );

  List<BbmEntity> toEntity() {
    if (entity == null) {
      return [];
    }
    return entity!;
  }
}
