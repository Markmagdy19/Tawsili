// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'FAQData.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FAQData _$FAQDataFromJson(Map<String, dynamic> json) => FAQData(
  faqs:
      (json['faq'] as List<dynamic>)
          .map((e) => FAQItem.fromJson(e as Map<String, dynamic>))
          .toList(),
);

Map<String, dynamic> _$FAQDataToJson(FAQData instance) => <String, dynamic>{
  'faq': instance.faqs,
};
