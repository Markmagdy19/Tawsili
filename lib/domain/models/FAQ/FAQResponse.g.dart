// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'FAQResponse.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FAQResponse _$FAQResponseFromJson(Map<String, dynamic> json) => FAQResponse(
  message: json['message'] as String,
  status: json['status'] as bool,
  data: FAQData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$FAQResponseToJson(FAQResponse instance) =>
    <String, dynamic>{
      'message': instance.message,
      'status': instance.status,
      'data': instance.data,
    };
