import 'package:json_annotation/json_annotation.dart';
import 'FAQData.dart';
part 'FAQResponse.g.dart';

@JsonSerializable()
class FAQResponse {
  final String message;
  final bool status;
  final FAQData data;

  FAQResponse({required this.message, required this.status, required this.data});


  factory FAQResponse.fromJson(Map<String, dynamic> json) =>
      _$FAQResponseFromJson(json);
  Map<String, dynamic> toJson() => _$FAQResponseToJson(this);
}
