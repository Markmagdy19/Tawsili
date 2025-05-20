// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_code.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionCode _$SubscriptionCodeFromJson(Map<String, dynamic> json) =>
    SubscriptionCode(
      code: json['code'] as String,
      isRedeemed: json['isRedeemed'] as bool,
      issuedAt: DateTime.parse(json['issuedAt'] as String),
    );

Map<String, dynamic> _$SubscriptionCodeToJson(SubscriptionCode instance) =>
    <String, dynamic>{
      'code': instance.code,
      'isRedeemed': instance.isRedeemed,
      'issuedAt': instance.issuedAt.toIso8601String(),
    };
