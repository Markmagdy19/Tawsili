// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'private_car_subscription.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PrivateCarSubscription _$PrivateCarSubscriptionFromJson(
  Map<String, dynamic> json,
) => PrivateCarSubscription(
  pickupLocation: json['pickupLocation'] as String,
  dropoffLocation: json['dropoffLocation'] as String,
  timeSlot: json['timeSlot'] as String,
);

Map<String, dynamic> _$PrivateCarSubscriptionToJson(
  PrivateCarSubscription instance,
) => <String, dynamic>{
  'pickupLocation': instance.pickupLocation,
  'dropoffLocation': instance.dropoffLocation,
  'timeSlot': instance.timeSlot,
};
