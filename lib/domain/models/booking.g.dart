// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Booking _$BookingFromJson(Map<String, dynamic> json) => Booking(
  id: json['id'] as String,
  dateTime: DateTime.parse(json['dateTime'] as String),
  serviceType: json['serviceType'] as String,
  pickupLocation: json['pickupLocation'] as String,
  dropoffLocation: json['dropoffLocation'] as String,
  status: json['status'] as String,
  driver:
      json['driver'] == null
          ? null
          : Driver.fromJson(json['driver'] as Map<String, dynamic>),
  summary:
      json['summary'] == null
          ? null
          : RideSummary.fromJson(json['summary'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BookingToJson(Booking instance) => <String, dynamic>{
  'id': instance.id,
  'dateTime': instance.dateTime.toIso8601String(),
  'serviceType': instance.serviceType,
  'pickupLocation': instance.pickupLocation,
  'dropoffLocation': instance.dropoffLocation,
  'status': instance.status,
  'driver': instance.driver,
  'summary': instance.summary,
};
