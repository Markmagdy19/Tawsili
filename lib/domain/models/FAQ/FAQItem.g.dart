// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'FAQItem.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FAQItem _$FAQItemFromJson(Map<String, dynamic> json) => FAQItem(
  id: (json['id'] as num).toInt(),
  question: json['question'] as String,
  answer: json['answer'] as String,
);

Map<String, dynamic> _$FAQItemToJson(FAQItem instance) => <String, dynamic>{
  'id': instance.id,
  'question': instance.question,
  'answer': instance.answer,
};
