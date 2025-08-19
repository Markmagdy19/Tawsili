// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Subscription _$SubscriptionFromJson(Map<String, dynamic> json) => Subscription(
  id: (json['id'] as num).toInt(),
  code: json['code'] as String?,
  subscriptionDate: json['subscription_date'] as String?,
  child:
      json['child'] == null
          ? null
          : Child.fromJson(json['child'] as Map<String, dynamic>),
  routePoints:
      (json['points'] as List<dynamic>?)
          ?.map((e) => RoutePoint.fromJson(e as Map<String, dynamic>))
          .toList(),
  time:
      (json['time'] as List<dynamic>?)
          ?.map((e) => TimeInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
  bus: _busFromJson(json['bus']),
  invoiceUrl: json['invoice_url'] as String?,
);

Map<String, dynamic> _$SubscriptionToJson(Subscription instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'subscription_date': instance.subscriptionDate,
      'child': instance.child,
      'points': instance.routePoints,
      'time': instance.time,
      'bus': instance.bus,
      'invoice_url': instance.invoiceUrl,
    };
