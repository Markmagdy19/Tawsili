import 'package:json_annotation/json_annotation.dart';
import 'package:tawsilii/domain/models/payment_method.dart'; // Ensure this path is correct

part 'user.g.dart';

@JsonSerializable()
class User {
  final String? id;
  final String? first_name;
  final String? last_name;

  final String? email;
  final String? phoneNumber; // This property name is correct
  final String? profilePictureUrl;
  final String? preferredLanguage;
  final List<PaymentMethod>? paymentMethods;

  User({
    this.id,
    this.first_name,
    this.last_name,
    this.email,
    this.phoneNumber,
    this.profilePictureUrl,
    this.preferredLanguage,
    this.paymentMethods,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Safely parse String? fields, converting int to String if necessary
    return User(
      id: json['id']?.toString(), // Safely convert to String
      first_name: json['first_name']?.toString(), // <--- CHANGED: Use 'first_name' key from API
      email: json['email']?.toString(), // Safely convert to String
      phoneNumber: json['phone']?.toString(), // <--- CHANGED: Use 'phone' key from API
      profilePictureUrl: json['profile_picture']?.toString(), // <--- CHANGED: Use 'profile_picture' key from API
      preferredLanguage: json['preferred_language']?.toString(), // <--- CHANGED: Use 'preferred_language' if applicable
      // For lists of complex objects, JsonSerializable handles them correctly,
      // but ensure PaymentMethod.fromJson is robust if its fields also have type issues.
      paymentMethods: json['paymentMethods'] is List
          ? (json['paymentMethods'] as List)
          .map((e) => PaymentMethod.fromJson(e as Map<String, dynamic>))
          .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() => _$UserToJson(this);
}