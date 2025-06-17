/// A data model class representing complaint details.
/// This class helps in deserializing JSON responses from the API.
class ComplaintDetails {
  final String id;
  final String serviceType;
  final String subscriptionId;
  final String subject;
  final String complainAbout;
  final String description;
  final List<String> attachments; // Assuming attachments are list of URLs or names
  final String dateOfComplaint; // Added date field

  ComplaintDetails({
    required this.id,
    required this.serviceType,
    required this.subscriptionId,
    required this.subject,
    required this.complainAbout,
    required this.description,
    this.attachments = const [], // Default to empty list
    required this.dateOfComplaint,
  });

  /// Factory constructor to create a [ComplaintDetails] object from a JSON map.
  factory ComplaintDetails.fromJson(Map<String, dynamic> json) {
    return ComplaintDetails(
      id: json['id'] as String,
      serviceType: json['serviceType'] as String,
      subscriptionId: json['subscriptionId'] as String,
      subject: json['subject'] as String,
      complainAbout: json['complainAbout'] as String,
      description: json['description'] as String,
      // Handle attachments as a list of strings. If null, default to empty list.
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((item) => item as String)
          .toList() ??
          [],
      dateOfComplaint: json['dateOfComplaint'] as String,
    );
  }

  /// Method to convert a [ComplaintDetails] object to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceType': serviceType,
      'subscriptionId': subscriptionId,
      'subject': subject,
      'complainAbout': complainAbout,
      'description': description,
      'attachments': attachments,
      'dateOfComplaint': dateOfComplaint,
    };
  }
}
