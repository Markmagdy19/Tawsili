import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// import 'API_service_logs.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';

import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_filex/open_filex.dart';

import 'API_service_logs.dart';

class RideDetailsScreen extends StatelessWidget {
  final RideLog rideLog;

  const RideDetailsScreen({
    required this.rideLog,
  }); // Require it in the constructor

  Future<void> _generateAndSavePdf(BuildContext context) async {
    final pdfDoc = pw.Document();

    final status = await Permission.storage.request();
    if (status.isGranted) {
      pdfDoc.addPage(
        pw.MultiPage(
          build:
              (pw.Context context) => [
            pw.Text(
              'Ride Detailed Report',
              style: pw.TextStyle(fontSize: 24),
            ),
            pw.SizedBox(height: 10),
            pw.Text('Subscription Plan ID: ${rideLog.planId}'),
            pw.Text('Date of Ride: ${_formatDate(rideLog.date)}'),
            pw.Text('Pickup Location: ${rideLog.pickupLocation}'),
            if (rideLog.dropOffLocation != null)
              pw.Text('Dropoff Location: ${rideLog.dropOffLocation}'),
            pw.Text(
              'Pick-Up Time: ${_formatTime(rideLog.pickUpTime ?? 'N/A')}',
            ),
            pw.Text(
              'Drop-Off Time: ${_formatTime(rideLog.dropOffTime ?? 'N/A')}',
            ),
            pw.Text('Driver: ${rideLog.driverName ?? 'N/A'}'),
            pw.Text('Car Plate: ${rideLog.carPlate ?? 'N/A'}'),
            pw.Text('Car Details: ${rideLog.carDetails ?? 'N/A'}'),
            pw.SizedBox(height: 10),
            pw.Text('Driver Notes:'),
            pw.Text(rideLog.driverNotes ?? 'No notes.'),
            pw.SizedBox(height: 10),
            pw.Text('Complaints:'),
            pw.Text(rideLog.complaints ?? 'No complaints.'),
          ],
        ),
      );

      // Determine the directory to save the PDF
      Directory? externalDir;
      if (Platform.isAndroid) {
        externalDir =
        await getExternalStorageDirectory(); // This is typically the app-specific external storage
        // For a more public "Downloads" folder, you might need a different approach or a package like `path_provider_android`
        // or `downloads_path_provider`. For now, getExternalStorageDirectory is safer.
      } else if (Platform.isIOS) {
        externalDir =
        await getApplicationDocumentsDirectory(); // On iOS, this is often the recommended place for user-generated content
      }

      if (externalDir != null) {
        final String path =
            '${externalDir.path}/Ride_Report_${DateTime.now().millisecondsSinceEpoch}.pdf';
        final file = File(path);
        await file.writeAsBytes(await pdfDoc.save());

        // Open the PDF automatically after saving
        await OpenFilex.open(file.path);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF saved to ${file.path}'),
            // Removed the "Open" action as it's now opened automatically
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not find a suitable directory to save the PDF.',
            ),
          ),
        );
      }
    } else if (status.isDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Storage permission denied. Please enable it in settings.',
          ),
        ),
      );
      // Optionally, you can open app settings to allow the user to grant permission
      openAppSettings();
    } else if (status.isPermanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Storage permission permanently denied. Please enable it in settings.',
          ),
        ),
      );
      openAppSettings();
    }
  }

  // Helper function to format date strings
  String _formatDate(String dateTimeString) {
    // Example: "2025-06-01" -> "1st June, 2025"
    try {
      DateTime dateTime = DateTime.parse(dateTimeString);
      String day = dateTime.day.toString();
      if (day.endsWith('1') && day != '11')
        day += 'st';
      else if (day.endsWith('2') && day != '12')
        day += 'nd';
      else if (day.endsWith('3') && day != '13')
        day += 'rd';
      else
        day += 'th';

      String month = _getMonthName(dateTime.month);
      return '$day $month, ${dateTime.year}';
    } catch (e) {
      return dateTimeString; // Return original if parsing fails
    }
  }

  // Helper function to get month name
  String _getMonthName(int month) {
    switch (month) {
      case 1:
        return 'January';
      case 2:
        return 'February';
      case 3:
        return 'March';
      case 4:
        return 'April';
      case 5:
        return 'May';
      case 6:
        return 'June';
      case 7:
        return 'July';
      case 8:
        return 'August';
      case 9:
        return 'September';
      case 10:
        return 'October';
      case 11:
        return 'November';
      case 12:
        return 'December';
      default:
        return '';
    }
  }

  // Helper function to format time strings
  String _formatTime(String timeString) {
    // Example: "09:00:00" -> "9:00 AM" or "14:30:00" -> "2:30 PM"
    try {
      List<String> parts = timeString.split(':');
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);

      String period = hour < 12 ? 'AM' : 'PM';
      if (hour == 0)
        hour = 12; // 12 AM
      else if (hour > 12)
        hour -= 12; // Convert to 12-hour format

      String minuteStr = minute.toString().padLeft(2, '0');
      return '$hour:$minuteStr $period';
    } catch (e) {
      return timeString; // Return original if parsing fails
    }
  }

  @override
  Widget build(BuildContext context) {
    bool hasDropOff =
        rideLog.dropOffLocation != null && rideLog.dropOffLocation!.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0, // No shadow
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ride Logs History',
              style: GoogleFonts.poppins(
                color: ColorManager.darkGray,
                fontSize: 22, // Adjusted to fit the app bar better
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Your Ride Detailed Report Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/png/Shape.png',
                        width: 25.6,
                        height: 33,
                      ),
                      const SizedBox(width: 8),

                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Ride',
                            style: TextStyle(
                              color: ColorManager.blue,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Detailed Report',
                            style: TextStyle(
                              color: ColorManager.blue,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () => _generateAndSavePdf(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Image.asset(
                        'assets/images/png/download.png',
                        width: 25.6,
                        height: 33,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // const Divider(
              //   height: 23,
              //   thickness: 1,
              //   indent: 20,
              //   endIndent: 20,
              //   color: ColorManager.divider,
              // ),
              const SizedBox(height: 10),

              Text(
                rideLog.serviceType,
                style: TextStyle(
                  color: ColorManager.darkGray,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),





              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              const SizedBox(height: 8),

              _buildDetailRow(
                'Subscription Plan ID',
                rideLog.planId,
                isMainDetail: true,
              ),
              const SizedBox(height: 8),
              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              const SizedBox(height: 8),

              _buildDetailRow(
                'Date of Ride',
                _formatDate(rideLog.date),
                isMainDetail: true,
              ),
              const SizedBox(height: 10),

              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              const SizedBox(height: 20),

              const Text(
                'Time & Destination',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 17),

              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              const SizedBox(height: 10),

              const Text(
                'Destination',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 17),

              _buildLocationPoint(
                rideLog.pickupLocation,
                isFirst: true,
                hasDropOff: hasDropOff,
              ),
              if (hasDropOff)
                _buildLocationPoint(
                  rideLog.dropOffLocation!,
                  isFirst: false,
                  hasDropOff: false,
                ),
              if (rideLog.dropOffLocation != null &&
                  rideLog.dropOffLocation!.isNotEmpty)
              // _buildLocationPoint(isFirst: false,rideLog.dropOffLocation!),
                const SizedBox(height: 10),

              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Image.asset(
                    'assets/images/png/route.png',
                    color: ColorManager.black,
                    width: 20,
                    height: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Route: ${rideLog.routeName ?? 'N/A'}',
                    // Use proper label and null-check
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),

              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              const SizedBox(height: 10),

              _buildDetailRow(
                'Pick-Up Time',
                _formatTime(rideLog.pickUpTime ?? 'N/A'),
                isMainDetail: false,
              ),
              const SizedBox(height: 10),

              // Drop-Off Time
              _buildDetailRow(
                'Drop-Off Time',
                _formatTime(rideLog.dropOffTime ?? 'N/A'),
                isMainDetail: false,
              ),
              const SizedBox(height: 8),

              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              const SizedBox(height: 10),              const Text(
                'Driver & Car details',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: ColorManager.blue, // Blue outline color
                        width: 2.0,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 30,
                      backgroundImage:
                      (rideLog.driverPictureUrl != null &&
                          rideLog.driverPictureUrl!.isNotEmpty)
                          ? NetworkImage(rideLog.driverPictureUrl!)
                          : const AssetImage(
                        'assets/images/png/profile_pic.png',
                      )
                      as ImageProvider, // Use dynamic driver picture
                    ),
                  ),
                  const SizedBox(width: 15.0),
                  Text(
                    rideLog.driverName ?? 'Mark Magdy',
                    // Use dynamic driver name
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset(
                    rideLog.serviceType == 'university' || rideLog.serviceType == 'school'
                        ? 'assets/images/png/BusKeber.png'
                        : (rideLog.serviceType == 'car'
                        ? 'assets/images/png/car_model.png'
                        : 'assets/images/placeholder.png'),
                    width: 100,
                    height: 60,
                    fit: BoxFit.contain,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        rideLog.carPlate ?? 'N/A', // Use dynamic car plate
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: ColorManager.darkGray,
                        ),
                        textAlign: TextAlign.right,
                      ),
                      Text(
                        rideLog.carDetails ?? 'N/A', // Use dynamic car details
                        style: TextStyle(
                          fontSize: 14,
                          color: ColorManager.darkGray,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),

              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              const SizedBox(height: 10),              const Text(
                'Driver Notes',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  rideLog.driverNotes ?? 'No driver notes provided.',
                  // Use dynamic notes
                  style: TextStyle(fontSize: 14, color: ColorManager.darkGray),
                ),
              ),
              const SizedBox(height: 15),
              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),
              const SizedBox(height: 10),
              // Your Complaints Section (dynamic)
              const Text(
                'Your Complaints',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                rideLog.complaints ??
                    '___',
                style: TextStyle(
                  fontSize: 14,
                  color: ColorManager.grey5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // Only show the "Is there a complaint..." if no complaints exist
              if (rideLog.complaints == null ||
                  rideLog.complaints!.isEmpty ||
                  rideLog.complaints! ==
                      'You\'ve written no complaints on this ride.')
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    '',
                    style: TextStyle(
                      fontSize: 14,
                      color: ColorManager.darkGray,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),


              const SizedBox(height: 40), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
      String label,
      String value, {
        bool isMainDetail = false,
        bool isSubDetail = false,
      }) {
    return Padding(
      padding: EdgeInsets.only(left: isSubDetail ? 10.0 : 0.0),
      // Indent sub-details
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: isMainDetail ? ColorManager.black : ColorManager.darkGray,
              fontWeight: isMainDetail ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isMainDetail ? FontWeight.bold : FontWeight.normal,
              color:
              isMainDetail ? ColorManager.darkGray : ColorManager.darkGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationPoint(
      String text, {
        required bool isFirst,
        bool hasDropOff = false,
      }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24, // Adjust based on your icon size
            child: Column(
              children: [
                if (isFirst)
                  Icon(
                    Icons.radio_button_off,
                    size: 10.0,
                    color: ColorManager.black,
                  ),
                // Hollow circle for first location
                if (isFirst && hasDropOff)
                  Expanded(
                    child: SizedBox(
                      height: 30,
                      child: CustomPaint(painter: DashedLinePainter()),
                    ),
                  ),
                if (!isFirst)
                  Icon(
                    Icons.fiber_manual_record,
                    size: 16.0,
                    color: ColorManager.black,
                  ),
                // Filled circle for second
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14, color: ColorManager.darkGray),
            ),
          ),
        ],
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5, dashSpace = 3, startY = 1;
    final paint =
    Paint()
      ..color = Colors.black
      ..strokeWidth = 2;
    while (startY < size.height + 3) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashWidth), paint);
      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}