import 'package:json_annotation/json_annotation.dart';

import 'FAQData.dart';
import 'FAQItem.dart';

part 'FAQResponse.g.dart';

@JsonSerializable()
class FAQResponse {
  final String message;
  final bool status;
  final FAQData data; // Change this to FAQData

  FAQResponse({required this.message, required this.status, required this.data});


  factory FAQResponse.fromJson(Map<String, dynamic> json) =>
      _$FAQResponseFromJson(json);
  Map<String, dynamic> toJson() => _$FAQResponseToJson(this);
}
