// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ride_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RideSummary _$RideSummaryFromJson(Map<String, dynamic> json) => RideSummary(
  rideId: json['rideId'] as String,
  notes: json['notes'] as String,
  receiptUrl: json['receiptUrl'] as String,
  complaint:
      json['complaint'] == null
          ? null
          : Complaint.fromJson(json['complaint'] as Map<String, dynamic>),
);

Map<String, dynamic> _$RideSummaryToJson(RideSummary instance) =>
    <String, dynamic>{
      'rideId': instance.rideId,
      'notes': instance.notes,
      'receiptUrl': instance.receiptUrl,
      'complaint': instance.complaint,
    };
