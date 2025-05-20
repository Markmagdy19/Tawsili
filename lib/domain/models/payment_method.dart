import 'package:json_annotation/json_annotation.dart';

part 'payment_method.g.dart';

@JsonSerializable()
class PaymentMethod {
  final String id;
  final String type;
  final String lastFourDigits;
  final String provider;

  PaymentMethod({
    required this.id,
    required this.type,
    required this.lastFourDigits,
    required this.provider,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) =>
      _$PaymentMethodFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentMethodToJson(this);
}
