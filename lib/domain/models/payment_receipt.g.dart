// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_receipt.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentReceipt _$PaymentReceiptFromJson(Map<String, dynamic> json) =>
    PaymentReceipt(
      id: json['id'] as String,
      paymentDate: DateTime.parse(json['paymentDate'] as String),
      amount: (json['amount'] as num).toDouble(),
      method: json['method'] as String,
      pdfUrl: json['pdfUrl'] as String,
    );

Map<String, dynamic> _$PaymentReceiptToJson(PaymentReceipt instance) =>
    <String, dynamic>{
      'id': instance.id,
      'paymentDate': instance.paymentDate.toIso8601String(),
      'amount': instance.amount,
      'method': instance.method,
      'pdfUrl': instance.pdfUrl,
    };
