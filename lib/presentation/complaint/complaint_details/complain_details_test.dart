import 'package:flutter/material.dart';
import '../../resources/color_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../curves&edges.dart';
import 'api_service_complain_details.dart';
import 'complaint_details_model.dart';

class ComplaintDetailsScreen extends StatefulWidget {
  final String complaintId;

  const ComplaintDetailsScreen({super.key, required this.complaintId});

  @override
  State<ComplaintDetailsScreen> createState() => _ComplaintDetailsScreenState();
}

class _ComplaintDetailsScreenState extends State<ComplaintDetailsScreen> {
  final ApiService _apiService = ApiService();
  ComplaintDetails? _complaintDetails;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchComplaintDetails();
  }

  Future<void> _fetchComplaintDetails() async {
    try {
      final details = await _apiService.getComplaintDetails(widget.complaintId);
      setState(() {
        _complaintDetails = details;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Complaint Form',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black,
            fontSize: 25,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                  ? Center(child: Text('Error: $_errorMessage'))
                  : SingleChildScrollView(
                padding: const EdgeInsets.only(top: 16.0, left: 25, right: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 25),
                    _buildComplaintDetailsCard(
                      complaintDetails: _complaintDetails!,
                      context: context,
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComplaintDetailsCard({
    required ComplaintDetails complaintDetails,
    required BuildContext context,
  }) {
    final formattedDate = DateFormat('MMMM d, yyyy').format(
      DateTime.parse(complaintDetails.dateOfComplaint),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Image.asset('assets/images/png/Path.png', color: Colors.black87, width: 35, height: 31),
              const SizedBox(width: 10),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Complaint',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w400,
                          fontSize: 16
                      ),
                    ),
                    TextSpan(
                      text: ' Details',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 16
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // const Divider(height: 1, thickness: 1, color: ColorManager.divider),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 8.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('', formattedDate, isBoldValue: true),
              const Divider(
                height: 5,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              _buildDetailRow('Private Car Service', complaintDetails.serviceType),
              const Divider(
                height: 5,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              _buildAlignedDetailRow('Subscription ID No.', complaintDetails.id),
              const Divider(
                height: 30,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              _buildDetailRow('Subject', complaintDetails.subject),
              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              _buildDetailRow('Complain About', complaintDetails.complainAbout),
              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              _buildDetailRow('Description', complaintDetails.description),
              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),    _buildAttachmentsList(complaintDetails.attachments),
            ],
          )
          ,
        )
        ,
      ]
      ,
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBoldValue = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              color: Colors.black,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.black87,
              fontSize: 13,
              fontWeight: isBoldValue ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlignedDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              color: Colors.black,
              fontSize: 15,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.black,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentsList(List<String> attachments) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Attachments',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              color: Colors.black,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          if (attachments.isEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 13.0),
              child: Text(
                'No attachments uploaded.',
                style: GoogleFonts.poppins(
                    color: Colors.grey.shade600, fontSize: 13),
              ),
            ),
          ...attachments
              .asMap()
              .entries
              .map((entry) {
            int index = entry.key;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                children: [
                  Image.asset('assets/images/png/file-upload.png',
                      color: Colors.black87, width: 24, height: 31),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Uploaded Document #${index + 1}',
                      style: GoogleFonts.poppins(color: Colors.black87,
                          fontSize: 13),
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