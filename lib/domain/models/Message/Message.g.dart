// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'Message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Message _$MessageFromJson(Map<String, dynamic> json) => Message(
  text: json['text'] as String,
  time: json['time'] as String,
  isSender: json['isSender'] as bool,
  senderName: json['senderName'] as String?,
);

Map<String, dynamic> _$MessageToJson(Message instance) => <String, dynamic>{
  'text': instance.text,
  'time': instance.time,
  'isSender': instance.isSender,
  'senderName': instance.senderName,
};
