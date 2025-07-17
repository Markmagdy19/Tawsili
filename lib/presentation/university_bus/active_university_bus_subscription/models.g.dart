// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionResponse _$SubscriptionResponseFromJson(
  Map<String, dynamic> json,
) => SubscriptionResponse(
  message: json['message'] as String,
  status: json['status'] as bool,
  data: SubscriptionData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SubscriptionResponseToJson(
  SubscriptionResponse instance,
) => <String, dynamic>{
  'message': instance.message,
  'status': instance.status,
  'data': instance.data,
};

SubscriptionData _$SubscriptionDataFromJson(Map<String, dynamic> json) =>
    SubscriptionData(
      subscription: UniSubscription.fromJson(
        json['subscription'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$SubscriptionDataToJson(SubscriptionData instance) =>
    <String, dynamic>{'subscription': instance.subscription};

UniSubscription _$SubscriptionFromJson(Map<String, dynamic> json) => UniSubscription(
  id: (json['id'] as num).toInt(),
  code: json['code'] as String,
  subscriptionDate: json['subscription_date'] as String,
  subscriptionRenewalDate: json['subscription_renewal_date'] as String,
  routeId: (json['route_id'] as num).toInt(),
  routeName: json['route_name'] as String,
  routePoints:
      (json['route_points'] as List<dynamic>)
          .map((e) => RoutePoint.fromJson(e as Map<String, dynamic>))
          .toList(),
  schedule: Schedule.fromJson(json['schedule'] as Map<String, dynamic>),
  subscriptionFees: (json['subscription_fees'] as num).toDouble(),
  discount: (json['discount'] as num).toDouble(),
  total: (json['total'] as num).toDouble(),
  invoiceUrl: json['invoice_url'] as String,
);

Map<String, dynamic> _$SubscriptionToJson(UniSubscription instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'subscription_date': instance.subscriptionDate,
      'subscription_renewal_date': instance.subscriptionRenewalDate,
      'route_id': instance.routeId,
      'route_name': instance.routeName,
      'route_points': instance.routePoints,
      'schedule': instance.schedule,
      'subscription_fees': instance.subscriptionFees,
      'discount': instance.discount,
      'total': instance.total,
      'invoice_url': instance.invoiceUrl,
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

Schedule _$ScheduleFromJson(Map<String, dynamic> json) => Schedule(
  sunday:
      json['sunday'] == null
          ? null
          : DaySchedule.fromJson(json['sunday'] as Map<String, dynamic>),
  monday:
      json['monday'] == null
          ? null
          : DaySchedule.fromJson(json['monday'] as Map<String, dynamic>),
  tuesday:
      json['tuesday'] == null
          ? null
          : DaySchedule.fromJson(json['tuesday'] as Map<String, dynamic>),
  wednesday:
      json['wednesday'] == null
          ? null
          : DaySchedule.fromJson(json['wednesday'] as Map<String, dynamic>),
  thursday:
      json['thursday'] == null
          ? null
          : DaySchedule.fromJson(json['thursday'] as Map<String, dynamic>),
  friday:
      json['friday'] == null
          ? null
          : DaySchedule.fromJson(json['friday'] as Map<String, dynamic>),
  saturday:
      json['saturday'] == null
          ? null
          : DaySchedule.fromJson(json['saturday'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ScheduleToJson(Schedule instance) => <String, dynamic>{
  'sunday': instance.sunday,
  'monday': instance.monday,
  'tuesday': instance.tuesday,
  'wednesday': instance.wednesday,
  'thursday': instance.thursday,
  'friday': instance.friday,
  'saturday': instance.saturday,
};

DaySchedule _$DayScheduleFromJson(Map<String, dynamic> json) => DaySchedule(
  departure: json['departure'] as String,
  returns: json['returns'] as String?,
);

Map<String, dynamic> _$DayScheduleToJson(DaySchedule instance) =>
    <String, dynamic>{
      'departure': instance.departure,
      'returns': instance.returns,
    };
