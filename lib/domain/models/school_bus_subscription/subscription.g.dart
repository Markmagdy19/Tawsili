// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Subscription _$SubscriptionFromJson(Map<String, dynamic> json) => Subscription(
  id: (json['id'] as num).toInt(),
  code: json['code'] as String?,
  subscriptionDate: json['subscriptionDate'] as String?,
  child:
      json['child'] == null
          ? null
          : Child.fromJson(json['child'] as Map<String, dynamic>),
  routePoints:
      (json['routePoints'] as List<dynamic>?)
          ?.map((e) => RoutePoint.fromJson(e as Map<String, dynamic>))
          .toList(),
  departureTime: json['departureTime'] as String?,
  returnTime: json['returnTime'] as String?,
  bus:
      json['bus'] == null
          ? null
          : Bus.fromJson(json['bus'] as Map<String, dynamic>),
  invoiceUrl: json['invoiceUrl'] as String?,
);

Map<String, dynamic> _$SubscriptionToJson(Subscription instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'subscriptionDate': instance.subscriptionDate,
      'child': instance.child,
      'routePoints': instance.routePoints,
      'departureTime': instance.departureTime,
      'returnTime': instance.returnTime,
      'bus': instance.bus,
      'invoiceUrl': instance.invoiceUrl,
    };
