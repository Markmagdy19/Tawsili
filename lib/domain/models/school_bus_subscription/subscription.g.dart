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
      (json['route_points'] as List<dynamic>?)
          ?.map((e) => RoutePoint.fromJson(e as Map<String, dynamic>))
          .toList(),
  departureTime: json['departure_time'] as String?,
  returnTime: json['return_time'] as String?,
  bus:
      json['bus'] == null
          ? null
          : Bus.fromJson(json['bus'] as Map<String, dynamic>),
  invoiceUrl: json['invoice_url'] as String?,
);

Map<String, dynamic> _$SubscriptionToJson(Subscription instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'subscription_date': instance.subscriptionDate,
      'child': instance.child,
      'route_points': instance.routePoints,
      'departure_time': instance.departureTime,
      'return_time': instance.returnTime,
      'bus': instance.bus,
      'invoice_url': instance.invoiceUrl,
    };
