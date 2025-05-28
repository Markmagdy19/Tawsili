import 'package:json_annotation/json_annotation.dart';
import 'complaint_model/complaint.dart';

part 'ride_summary.g.dart';

@JsonSerializable()
class RideSummary {
  final String rideId;
  final String notes;
  final String receiptUrl;
  final Complaint? complaint;

  RideSummary({
    required this.rideId,
    required this.notes,
    required this.receiptUrl,
    this.complaint,
  });

  factory RideSummary.fromJson(Map<String, dynamic> json) =>
      _$RideSummaryFromJson(json);
  Map<String, dynamic> toJson() => _$RideSummaryToJson(this);
}
