import 'package:json_annotation/json_annotation.dart';
part 'knoweldge-base-details.g.dart';

@JsonSerializable()
class KnowledgeBaseDetail  {
  final int id;
  final String title;
  final String description;
  final String? image;



  KnowledgeBaseDetail({
    required this.id,
    required this.title,
    required this.description,
    this.image,
  });

  factory KnowledgeBaseDetail.fromJson(Map<String, dynamic> json) =>
      _$KnowledgeBaseDetailFromJson(json);
  Map<String, dynamic> toJson() => _$KnowledgeBaseDetailToJson(this);
}
