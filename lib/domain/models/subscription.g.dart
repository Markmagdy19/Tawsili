// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Subscription _$SubscriptionFromJson(Map<String, dynamic> json) => Subscription(
  cancellationDate: DateTime.parse(json['cancellationDate'] as String),
  id: json['id'] as String,
  serviceType: json['serviceType'] as String,
  startDate: DateTime.parse(json['startDate'] as String),
  endDate: DateTime.parse(json['endDate'] as String),
  status: json['status'] as String,
  schedule: Schedule.fromJson(json['schedule'] as Map<String, dynamic>),
  receipt: PaymentReceipt.fromJson(json['receipt'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SubscriptionToJson(Subscription instance) =>
    <String, dynamic>{
      'id': instance.id,
      'serviceType': instance.serviceType,
      'startDate': instance.startDate.toIso8601String(),
      'endDate': instance.endDate.toIso8601String(),
      'status': instance.status,
      'schedule': instance.schedule,
      'receipt': instance.receipt,
      'cancellationDate': instance.cancellationDate.toIso8601String(),
    };
