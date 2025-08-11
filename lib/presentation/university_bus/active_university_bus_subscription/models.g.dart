// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionsResponse _$SubscriptionsResponseFromJson(
  Map<String, dynamic> json,
) => SubscriptionsResponse(
  message: json['message'] as String,
  status: json['status'] as bool,
  data: UniSubscription.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SubscriptionsResponseToJson(
  SubscriptionsResponse instance,
) => <String, dynamic>{
  'message': instance.message,
  'status': instance.status,
  'data': instance.data,
};

UniSubscription _$UniSubscriptionFromJson(Map<String, dynamic> json) =>
    UniSubscription(
      id: (json['id'] as num).toInt(),
      serviceType: json['service_type'] as String,
      code: json['code'] as String,
      status: json['status'] as String,
      subscriptionDate: json['subscription_date'] as String,
      subscriptionRenewalDate: json['subscription_renewal_date'] as String,
      departureRoute: RouteDetails.fromJson(
        json['departure_route'] as Map<String, dynamic>,
      ),
      returnRoute: RouteDetails.fromJson(
        json['return_route'] as Map<String, dynamic>,
      ),
      subscriptionFees: (json['subscription_fees'] as num).toInt(),
      discount: (json['discount'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      invoiceUrl: json['invoice_url'] as String,
    );

Map<String, dynamic> _$UniSubscriptionToJson(UniSubscription instance) =>
    <String, dynamic>{
      'id': instance.id,
      'service_type': instance.serviceType,
      'code': instance.code,
      'status': instance.status,
      'subscription_date': instance.subscriptionDate,
      'subscription_renewal_date': instance.subscriptionRenewalDate,
      'departure_route': instance.departureRoute,
      'return_route': instance.returnRoute,
      'subscription_fees': instance.subscriptionFees,
      'discount': instance.discount,
      'total': instance.total,
      'invoice_url': instance.invoiceUrl,
    };

RouteDetails _$RouteDetailsFromJson(Map<String, dynamic> json) => RouteDetails(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  points:
      (json['points'] as List<dynamic>)
          .map((e) => RoutePoint.fromJson(e as Map<String, dynamic>))
          .toList(),
  schedule: Map<String, String>.from(json['schedule'] as Map),
);

Map<String, dynamic> _$RouteDetailsToJson(RouteDetails instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'points': instance.points,
      'schedule': instance.schedule,
    };

RoutePoint _$RoutePointFromJson(Map<String, dynamic> json) => RoutePoint(
  id: (json['id'] as num).toInt(),
  address: json['address'] as String,
  lng: (json['lng'] as num).toDouble(),
  lat: (json['lat'] as num).toDouble(),
);

Map<String, dynamic> _$RoutePointToJson(RoutePoint instance) =>
    <String, dynamic>{
      'id': instance.id,
      'address': instance.address,
      'lng': instance.lng,
      'lat': instance.lat,
    };
