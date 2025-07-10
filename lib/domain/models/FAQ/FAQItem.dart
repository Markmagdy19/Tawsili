import 'package:json_annotation/json_annotation.dart';

part 'FAQItem.g.dart';

@JsonSerializable()
class FAQItem {
  final int id;
  final String question;
  final String answer;

  FAQItem({required this.id, required this.question, required this.answer});


  factory FAQItem.fromJson(Map<String, dynamic> json) =>
      _$FAQItemFromJson(json);
  Map<String, dynamic> toJson() => _$FAQItemToJson(this);
}
