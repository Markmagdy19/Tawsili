import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart'; // Ensure this is imported for PlatformFile

// --- Complaint Confirmation Screen (Unchanged) ---
class ComplaintConfirmationScreen extends StatelessWidget {
  final Map<String, dynamic> complaintDetails;

  ComplaintConfirmationScreen({required this.complaintDetails});

  @override
  Widget build(BuildContext context) {
    // Extract details for display
    final String serviceType = complaintDetails['serviceType'];
    final String subscriptionId = complaintDetails['subscriptionId'];
    final String subject = complaintDetails['subject'];
    final String complainAbout = complaintDetails['complainAbout'];
    final String description = complaintDetails['description'];
    final List<PlatformFile> attachments = complaintDetails['attachments'] ?? [];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Confirmation Header (simplified version of ComplaintSupportHeader)
            _buildConfirmationHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Success Message
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50, // Very light blue
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.blue.shade200, width: 1.5),
                        ),
                        child: Text(
                          'Your Complaint Was Submitted successfully!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.blue.shade800,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    // Support Team Response Info
                    Text(
                      'You\'ll be notified. Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempore.',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                    SizedBox(height: 15),
                    Text(
                      'Our Support team will respond to your complaint\nwithin the next _',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '00 Hrs : 00 Mins', // Placeholder for timer
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 25),
                    // Complaint Details Section
                    _buildComplaintDetailsExpansionTile(
                      serviceType: serviceType,
                      subscriptionId: subscriptionId,
                      subject: subject,
                      complainAbout: complainAbout,
                      description: description,
                      attachments: attachments, context: context,
                    ),
                    SizedBox(height: 20), // Space at the bottom
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfirmationHeader(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.25, // Slightly shorter header for confirmation
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE0F7FA), Color(0xFFBBDEFB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 40,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 40.0, 16.0, 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios, color: Colors.black),
                      onPressed: () => Navigator.pop(context), // Back to previous screen
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Complaint & Support',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: Text(
                    'Help & Support.',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ),
                Spacer(), // Push content up
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComplaintDetailsExpansionTile({
    required String serviceType,
    required BuildContext context,
    required String subscriptionId,
    required String subject,
    required String complainAbout,
    required String description,
    required List<PlatformFile> attachments,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: Offset(0, 3), // changes position of shadow
          ),
        ],
      ),
      child: Theme(
        // Remove default expansion tile divider
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true, // Make it expanded by default as in the image
          tilePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 0), // Adjust padding
          title: Row(
            children: [
              Icon(Icons.description, color: Colors.blue.shade700), // Icon for complaint details
              SizedBox(width: 10),
              Text(
                'Complaint Details',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow('Date Of Complaint', '12th June 2025'),
                  _buildDetailRow('Service Type', serviceType),
                  _buildDetailRow('Subscription ID No.', subscriptionId),
                  _buildDetailRow('Subject', subject),
                  _buildDetailRow('Complain About', complainAbout),
                  _buildDetailRow('Description', description, isDescription: true),
                  _buildAttachmentsList(attachments),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isDescription = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
              fontSize: 13,
            ),
          ),
          SizedBox(height: 4),
          if (isDescription)
            Text(
              value,
              style: TextStyle(color: Colors.black87, fontSize: 13),
            )
          else
            Row(
              children: [
                Icon(Icons.circle, size: 5, color: Colors.grey),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(color: Colors.black87, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildAttachmentsList(List<PlatformFile> attachments) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Attachments',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black,
              fontSize: 13,
            ),
          ),
          SizedBox(height: 8),
          if (attachments.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 13.0),
              child: Text(
                'No attachments uploaded.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ),
          ...attachments.asMap().entries.map((entry) {
            int index = entry.key;
            PlatformFile file = entry.value;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                children: [
                  Icon(Icons.insert_drive_file, size: 16, color: Colors.grey.shade700),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Uploaded Document #${index + 1} (${file.name})', // Show original file name too
                      style: TextStyle(color: Colors.black87, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}

