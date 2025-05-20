import 'package:json_annotation/json_annotation.dart';

part 'subscription_code.g.dart';

@JsonSerializable()
class SubscriptionCode {
  final String code;
  final bool isRedeemed;
  final DateTime issuedAt;

  SubscriptionCode({
    required this.code,
    required this.isRedeemed,
    required this.issuedAt,
  });

  factory SubscriptionCode.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionCodeFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionCodeToJson(this);
}
