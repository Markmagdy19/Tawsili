import 'package:googleapis/gkebackup/v1.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:tawsilii/domain/models/payment_receipt.dart';
part 'subscription.g.dart';

@JsonSerializable()
class Subscription {
  final String id;
  final String serviceType;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final Schedule schedule;
  final PaymentReceipt receipt;

  final DateTime cancellationDate;

  Subscription({
    required this.cancellationDate,
    required this.id,
    required this.serviceType,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.schedule,
    required this.receipt,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionFromJson(json);
  Map<String, dynamic> toJson() => _$SubscriptionToJson(this);
}
