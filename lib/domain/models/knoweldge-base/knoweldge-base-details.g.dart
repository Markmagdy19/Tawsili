// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'knoweldge-base-details.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

KnowledgeBaseDetail _$KnowledgeBaseDetailFromJson(Map<String, dynamic> json) =>
    KnowledgeBaseDetail(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      image: json['image'] as String?,
    );

Map<String, dynamic> _$KnowledgeBaseDetailToJson(
  KnowledgeBaseDetail instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'image': instance.image,
};
