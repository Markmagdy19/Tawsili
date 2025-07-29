import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../resources/color_manager.dart';
import 'package:google_fonts/google_fonts.dart'; // Import for GoogleFonts

import '../curves&edges.dart';

class ComplaintConfirmationScreen extends StatelessWidget {
  final Map<String, dynamic> complaintDetails;

  const ComplaintConfirmationScreen({super.key, required this.complaintDetails});

  @override
  Widget build(BuildContext context) {
    // Use the correct keys that are passed from ComplaintSupportScreen
    final String serviceType = complaintDetails['subscription_type']; // Changed from 'serviceType'
    final String subscriptionId = complaintDetails['subscription_id']; // Changed from 'subscriptionId'
    final String subject = complaintDetails['subject'];
    // For 'complainAbout', you'll need to reverse the mapping if you want the string name
    // For now, we'll display the category_id, or you can pass the string directly from the previous screen.
    final String complainAbout = complaintDetails['category_id'].toString(); // Changed from 'complainAbout'
    final String description = complaintDetails['description'];
    final List<PlatformFile> attachments =
        complaintDetails['attachments'] ?? [];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildConfirmationHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top:16.0,left: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.topLeft,
                      child: Container(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center, // Adjust as needed for horizontal alignment
                                  children: [
                                    Icon(
                                      Icons.check,
                                      color: ColorManager.blue,
                                      size: 30,
                                    ),
                                    const SizedBox(width: 8), // Add some spacing between the icon and text
                                    Text(
                                      'Your Complaint Was Submitted',
                                      style: GoogleFonts.poppins(
                                        color: ColorManager.blue,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                ),
                                // The SizedBox for vertical spacing is now inside this Column (between the two text lines)
                                const SizedBox(height: 5),
                                Text(
                                  '         Successfully!', // This text is now under the first line
                                  style: GoogleFonts.poppins(
                                    color: ColorManager.blue,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    Text(
                      'You\'ll be notified. Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempore.',
                      style: GoogleFonts.poppins(
                        color: ColorManager.darkGray,
                        fontSize: 13,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    SizedBox(height: 15),
                    Text(
                      'Our Support team will respond to your complaint\nwithin the next _',
                      style: GoogleFonts.poppins(
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '00 Hrs : 00 Mins', // Placeholder for timer
                      style: GoogleFonts.poppins(
                        color:ColorManager.darkGray,
                        fontWeight: FontWeight.w300,
                        fontSize: 18,
                      ),
                    ),


                    SizedBox(height: 17),

                    const Divider(
                      height: 23,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),


                    SizedBox(height: 25),
                    // Complaint Details Section
                    _buildComplaintDetailsExpansionTile(
                      serviceType: serviceType,
                      subscriptionId: subscriptionId,
                      subject: subject,
                      complainAbout: complainAbout,
                      description: description,
                      attachments: attachments,
                      context: context,
                    ),
                    SizedBox(height: 15), // Space at the bottom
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
    final double screenWidth = MediaQuery.of(context).size.width;
    const double headerHeight = 200.0;
    const double tabBarHeight = 63.0;
    const double outerBorderRadius = 70.5;
    const double selectedTabWidth = 311.0;

    return SizedBox(
      height: headerHeight,
      child: Stack(
        children: [
          CustomPaint(
            size: Size(screenWidth, headerHeight),
            painter: HeaderCurvePainter(),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(15.0, 30.0, 42.0, 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),

                    Text(
                      'Complaint & Support',
                      style: GoogleFonts.poppins(
                        color: ColorManager.darkGray,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Screen subtitle
                Padding(
                  padding: const EdgeInsets.only(left: 20.0),
                  child: Text(
                    'Help & Support.',
                    style: GoogleFonts.poppins(color: Colors.black54, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            left: -25,
            right: 0,
            bottom: -13,
            child: Container(
              height: tabBarHeight,
              width: screenWidth,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(outerBorderRadius),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,

                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  SizedBox(
                    width: selectedTabWidth,
                    child: _buildTab(
                      isSelected: true,
                      onTap: () {
                      },
                      iconPath: 'assets/images/png/file-dislike.png',
                      label: 'Submit a ',
                      boldLabel: 'Complaint',
                    ),
                  ),

                  Expanded(
                    child: _buildTab(
                      isSelected: false,
                      onTap: () {
// Navigator.push(context, MaterialPageRoute(builder: (context) => ComplainChatScreen()));
                      }


                      ,
                      iconPath: 'assets/images/png/headset.png',
                      label: '',
                      boldLabel: 'Chat',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab({
    required bool isSelected,
    required VoidCallback onTap,
    required String iconPath,
    required String label,
    required String boldLabel,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter:
        isSelected
            ? TCustomIndicatorPainter()
            : TSelectedCategoryPainter(isCategorySelected: isSelected),
        child: SizedBox(
          height: 63,
          child:
          isSelected
              ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                iconPath,
                color: isSelected ? ColorManager.blue : Colors.black,
                width: 40,
                height: 40,
              ),
              const SizedBox(width: 4),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: label,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color:
                        isSelected
                            ? ColorManager.blue
                            : Colors.black,
                      ),
                    ),
                    TextSpan(
                      text: boldLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color:
                        isSelected
                            ? ColorManager.blue
                            : Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
              : Padding(

            padding: const EdgeInsets.only(right: 30.0),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  iconPath,
                  color: isSelected ? ColorManager.blue : Colors.black,
                  width: 40,
                  height: 40,
                ),
                const SizedBox(width: 4),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: label,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color:
                          isSelected
                              ? ColorManager.blue
                              : Colors.black,
                        ),
                      ),
                      TextSpan(
                        text: boldLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color:
                          isSelected
                              ? ColorManager.blue
                              : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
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

        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: true,

          tilePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),

          title: Row(
            children: [
              Image.asset('assets/images/png/Path.png', color: Colors.black87,width: 24,height: 31),
              SizedBox(width: 10),
              Text(
                'Complaint Details',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow('Date Of Complaint', '12th June 2025', hideLabel: true),
                  const Divider(
                    height: 23,
                    thickness: 1,
                    indent: 20,
                    endIndent: 20,
                    color: ColorManager.divider,
                  ),
                  _buildDetailRow('Service Type', serviceType, hideLabel: true),
                  const Divider(
                    height: 23,
                    thickness: 1,
                    indent: 20,
                    endIndent: 20,
                    color: ColorManager.divider,
                  ),
                  _buildDetailRow('Subscription ID No.', subscriptionId, isAligned: true),
                  const Divider(
                    height: 23,
                    thickness: 1,
                    indent: 20,
                    endIndent: 20,
                    color: ColorManager.divider,
                  ),
                  _buildDetailRow('Subject', subject),
                  const Divider(
                    height: 23,
                    thickness: 1,
                    indent: 20,
                    endIndent: 20,
                    color: ColorManager.divider,
                  ),
                  _buildDetailRow('Complain About', complainAbout),
                  const Divider(
                    height: 23,
                    thickness: 1,
                    indent: 20,
                    endIndent: 20,
                    color: ColorManager.divider,
                  ),
                  _buildDetailRow(
                    'Description',
                    description,
                    isDescription: true,
                  ),
                  _buildAttachmentsList(attachments),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
      String label,
      String value, {
        bool isDescription = false,
        bool hideLabel = false,
        bool isAligned = false, // New parameter for alignment
      }) {
    if (isAligned && !hideLabel && !isDescription) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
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
            SizedBox(width: 90), // Add some space between title and value
            Expanded(
              child: Text(
                value,
                style: GoogleFonts.poppins(
                  color: Colors.black,
                  fontSize: 15,
                  fontWeight: FontWeight.bold, // Make it bold
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
          ],
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!hideLabel) // Conditionally display the label
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                  fontSize: 15,
                ),
              ),
            if (!hideLabel)
              SizedBox(height: 4),
            if (isDescription)
              Text(
                value,
                style: GoogleFonts.poppins(color: Colors.black87, fontSize: 13),
              )
            else
              Row(
                children: [

                  Expanded(
                    child: Text(
                      value,
                      style: hideLabel
                          ? GoogleFonts.poppins( // Different style for hidden labels' values
                        color: ColorManager.black, // Example: different color
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      )
                          : GoogleFonts.poppins(
                        color: ColorManager.darkGray,
                        fontSize: 13,
                      ),
                      maxLines: 6,
                    ),
                  ),
                ],
              ),
          ],
        ),
      );
    }
  }

  Widget _buildAttachmentsList(List<PlatformFile> attachments) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Attachments',
            style: GoogleFonts.poppins(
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
                style: GoogleFonts.poppins(color: Colors.grey.shade600, fontSize: 13),
              ),
            ),
          ...attachments.asMap().entries.map((entry) {
            int index = entry.key;
            PlatformFile file = entry.value;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                children: [
                  Image.asset('assets/images/png/file-upload.png', color: Colors.black87,width: 24,height: 31),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Uploaded Document #${index + 1} (${file.name})',
                      style: GoogleFonts.poppins(color: Colors.black87, fontSize: 13),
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

class HeaderCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE0F7FA), Color(0xFFBBDEFB)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0.1, 0.7],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}