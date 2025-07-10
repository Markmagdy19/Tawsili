// lib/domain/models/FAQ/FAQData.dart
import 'package:json_annotation/json_annotation.dart';
import 'FAQItem.dart'; // Assuming FAQItem is your individual FAQ object

part 'FAQData.g.dart'; // For json_serializable

@JsonSerializable()
class FAQData {
  @JsonKey(name: 'faq') // Map 'faq' key from JSON to 'faqs' property
  final List<FAQItem> faqs;
  // You can also add pagination if needed
  // final Map<String, dynamic> pagination; // or a dedicated Pagination model

  FAQData({required this.faqs});

  factory FAQData.fromJson(Map<String, dynamic> json) => _$FAQDataFromJson(json);
  Map<String, dynamic> toJson() => _$FAQDataToJson(this);
}