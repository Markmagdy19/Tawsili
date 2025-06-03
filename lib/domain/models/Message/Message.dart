import 'package:json_annotation/json_annotation.dart';

part 'Message.g.dart';

@JsonSerializable()
class Message {
  final String text;
  final String time;
  final bool isSender;
  final String? senderName;

  Message({
    required this.text,
    required this.time,
    required this.isSender,
    this.senderName,
  });

  factory Message.fromJson(Map<String, dynamic> json) =>
      _$MessageFromJson(json);
  Map<String, dynamic> toJson() => _$MessageToJson(this);


}