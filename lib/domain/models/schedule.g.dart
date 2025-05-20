// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'schedule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Schedule _$ScheduleFromJson(Map<String, dynamic> json) => Schedule(
  pickupLocation: json['pickupLocation'] as String,
  dropoffLocation: json['dropoffLocation'] as String,
  pickupTime: json['pickupTime'] as String,
  dropoffTime: json['dropoffTime'] as String,
);

Map<String, dynamic> _$ScheduleToJson(Schedule instance) => <String, dynamic>{
  'pickupLocation': instance.pickupLocation,
  'dropoffLocation': instance.dropoffLocation,
  'pickupTime': instance.pickupTime,
  'dropoffTime': instance.dropoffTime,
};
