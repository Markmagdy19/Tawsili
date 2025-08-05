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

UniSubscription _$UniSubscriptionFromJson(Map<String, dynamic> json) =>
    UniSubscription(
      id: (json['id'] as num).toInt(),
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
      subscriptionFees: (json['subscription_fees'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      total: (json['total'] as num?)?.toDouble(),
      invoiceUrl: json['invoice_url'] as String?,
      cancelledAt: json['cancelled_at'] as String?,
    );

Map<String, dynamic> _$UniSubscriptionToJson(UniSubscription instance) =>
    <String, dynamic>{
      'id': instance.id,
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
      'cancelled_at': instance.cancelledAt,
    };

RouteDetails _$RouteDetailsFromJson(Map<String, dynamic> json) => RouteDetails(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  points:
      (json['points'] as List<dynamic>)
          .map((e) => RoutePoint.fromJson(e as Map<String, dynamic>))
          .toList(),
  schedule: Schedule.fromJson(json['schedule'] as Map<String, dynamic>),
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
  lng: (json['lng'] as num?)?.toDouble(),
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
  alAhad: json['الأحد'] as String?,
  alIthnain: json['الإثنين'] as String?,
  athThulatha: json['الثلاثاء'] as String?,
  alArbaa: json['الأربعاء'] as String?,
  alKhamis: json['الخميس'] as String?,
  alJumah: json['الجمعة'] as String?,
  asSabt: json['السبت'] as String?,
);

Map<String, dynamic> _$ScheduleToJson(Schedule instance) => <String, dynamic>{
  'الأحد': instance.alAhad,
  'الإثنين': instance.alIthnain,
  'الثلاثاء': instance.athThulatha,
  'الأربعاء': instance.alArbaa,
  'الخميس': instance.alKhamis,
  'الجمعة': instance.alJumah,
  'السبت': instance.asSabt,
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
