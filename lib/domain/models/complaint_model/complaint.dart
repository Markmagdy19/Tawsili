import 'package:json_annotation/json_annotation.dart';

part 'complaint.g.dart';

@JsonSerializable()
class Complaint {
  final String id;
  final String rideId;
  final String message;
  final DateTime submittedAt;
  final String status;
  final List<String> attachments;

  Complaint({
    required this.id,
    required this.rideId,
    required this.message,
    required this.submittedAt,
    required this.status,
    this.attachments = const [],
  });

  factory Complaint.fromJson(Map<String, dynamic> json) =>
      _$ComplaintFromJson(json);
  Map<String, dynamic> toJson() => _$ComplaintToJson(this);
}
