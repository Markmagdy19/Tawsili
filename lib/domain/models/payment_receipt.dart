import 'package:json_annotation/json_annotation.dart';

part 'payment_receipt.g.dart';

@JsonSerializable()
class PaymentReceipt {
  final String id;
  final DateTime paymentDate;
  final double amount;
  final String method;
  final String pdfUrl;

  PaymentReceipt({
    required this.id,
    required this.paymentDate,
    required this.amount,
    required this.method,
    required this.pdfUrl,
  });

  factory PaymentReceipt.fromJson(Map<String, dynamic> json) =>
      _$PaymentReceiptFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentReceiptToJson(this);
}
