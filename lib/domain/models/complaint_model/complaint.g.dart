// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'complaint.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Complaint _$ComplaintFromJson(Map<String, dynamic> json) => Complaint(
  id: json['id'] as String,
  rideId: json['rideId'] as String,
  message: json['message'] as String,
  submittedAt: DateTime.parse(json['submittedAt'] as String),
  status: json['status'] as String,
  attachments:
      (json['attachments'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
);

Map<String, dynamic> _$ComplaintToJson(Complaint instance) => <String, dynamic>{
  'id': instance.id,
  'rideId': instance.rideId,
  'message': instance.message,
  'submittedAt': instance.submittedAt.toIso8601String(),
  'status': instance.status,
  'attachments': instance.attachments,
};
