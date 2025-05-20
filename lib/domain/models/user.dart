import 'package:json_annotation/json_annotation.dart';
import 'package:tawsilii/domain/models/payment_method.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final String? profilePictureUrl;
  final String? preferredLanguage;
  final List<PaymentMethod>? paymentMethods;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    this.profilePictureUrl,
    this.preferredLanguage,
    this.paymentMethods,
  });

  factory User.fromJson(Map<String, dynamic> json) =>
      _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);
}
