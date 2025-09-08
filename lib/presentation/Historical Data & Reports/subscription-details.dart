import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_filex/open_filex.dart';
import '../privateCar/cancel-private-car-subscription/cancel subscription_screen.dart';
import '../university_bus/cancel-subscription/cancel subscription_screen.dart';
import 'API_service-subscriptions.dart';

class SubscriptionDetailsScreen extends StatelessWidget {
  final subscriptionHistorie subscriptionLog;

  const SubscriptionDetailsScreen({super.key, required this.subscriptionLog});

  Future<void> _generateAndSavePdf(BuildContext context) async {
    final pdfDoc = pw.Document();

    final status = await Permission.storage.request();
    if (status.isGranted) {
      pdfDoc.addPage(
        pw.MultiPage(
          build:
              (pw.Context context) => [
                pw.Text(
                  'Your Subscription Details & Receipt',
                  style: pw.TextStyle(fontSize: 24),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Private Car Service',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text('Subscription ID No.: ${subscriptionLog.planId}'),
                pw.Text(
                  'Subscription Date: ${_formatDate(subscriptionLog.date)}',
                ),
                if (subscriptionLog.renewalDate != null)
                  pw.Text(
                    'Renewal Date: ${_formatDate(subscriptionLog.renewalDate!)}',
                  ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Subscription Plan Details',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text('Destination:'),
                pw.Text('  Pickup Location: ${subscriptionLog.pickupLocation}'),
                if (subscriptionLog.dropOffLocation != null)
                  pw.Text(
                    '  Dropoff Location: ${subscriptionLog.dropOffLocation}',
                  ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Selected Days: ${subscriptionLog.selectedDays?.join(', ') ?? 'N/A'}',
                ),
                // Assuming selectedDays is a List<String>
                pw.SizedBox(height: 10),
                pw.Text('Scheduled Ride:'),
                pw.Text(
                  '  Pick-Up Time: ${_formatTime(subscriptionLog.pickUpTime ?? 'N/A')}',
                ),
                pw.Text(
                  '  Drop-Off Time: ${_formatTime(subscriptionLog.dropOffTime ?? 'N/A')}',
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'Subscription Paid Amount: ${subscriptionLog.paidAmount?.toStringAsFixed(2) ?? 'N/A'} SR',
                ),
                // Assuming paidAmount is double/int
                pw.Text('Payment Method: By Card'),

                // Hardcoded as per image
              ],
        ),
      );

      Directory? externalDir;
      if (Platform.isAndroid) {
        externalDir = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        externalDir = await getApplicationDocumentsDirectory();
      }

      if (externalDir != null) {
        final String path =
            '${externalDir.path}/Subscription_Details_${DateTime.now().millisecondsSinceEpoch}.pdf';
        final file = File(path);
        await file.writeAsBytes(await pdfDoc.save());

        await OpenFilex.open(file.path);

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('PDF saved to ${file.path}')));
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

  String _formatDate(String dateTimeString) {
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

  String _formatTime(String timeString) {
    try {
      List<String> parts = timeString.split(':');
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);

      String period = hour < 12 ? 'AM' : 'PM';
      if (hour == 0)
        hour = 12;
      else if (hour > 12)
        hour -= 12;

      String minuteStr = minute.toString().padLeft(2, '0');
      return '$hour:$minuteStr $period';
    } catch (e) {
      return timeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCancelled = subscriptionLog.status == 'cancelled';
    final Color statusColor = isCancelled ? Colors.red : ColorManager.black;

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
              subscriptionLog.serviceType,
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
              Row(
                children: [
                  Image.asset(
                    'assets/images/png/Shape.png',
                    width: 25.6,
                    height: 33,
                    color: statusColor,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your_Subscription'.tr(),
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Details_Receipt'.tr(),
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const SizedBox(width: 10),
              Text(
                subscriptionLog.serviceType,
                style: TextStyle(
                  color: ColorManager.darkGray,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),

              Text(
                'Monthly_Package'.tr(),
                style: TextStyle(
                  color: ColorManager.grey5,
                  fontSize: 13,
                  fontWeight: FontWeight.w300,
                ),
              ),

              const Divider(
                height: 23,
                thickness: 1,
                indent: 20,
                endIndent: 20,
                color: ColorManager.divider,
              ),

              _buildDetailRow(
                'Subscription_ID_No'.tr(),
                subscriptionLog.planId,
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
              _buildDetailRow(
                'Subscription_Date'.tr(),
                _formatDate(subscriptionLog.date),
                isMainDetail: true,
              ),

              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //   children: [
              //     Text(
              //       'Subscription Date',
              //       style: TextStyle(
              //         fontSize: 16,
              //         color: ColorManager.darkGray,
              //       ),
              //     ),
              //     Text(
              //       _formatDate(subscriptionLog.date),
              //       style: TextStyle(
              //         fontSize: 14,
              //         color: ColorManager.darkGray,
              //       ),
              //     ),
              //   ],
              // ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Renewal_Date'.tr(),
                    style: TextStyle(
                      fontSize: 16,
                      color: ColorManager.darkGray,
                    ),
                  ),
                  Text(
                    _formatDate(subscriptionLog.renewalDate ?? 'N/A'),
                    style: TextStyle(
                      fontSize: 14,
                      color: ColorManager.darkGray,
                    ),
                  ),
                ],
              ),

              if (subscriptionLog.status == 'cancelled' &&
                  subscriptionLog.cancelledAt != null)
                Padding(
                  padding: const EdgeInsets.only(top: 5.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Cancellation_Date'.tr(),
                        // Make sure to add this to your localization files
                        style: TextStyle(
                          fontSize: 16,
                          color: ColorManager.darkGray,
                        ),
                      ),
                      Text(
                        _formatDate(subscriptionLog.cancelledAt!),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.red,
                          // Optionally make the date red for emphasis
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),
              const Divider(color: Colors.grey),
              const SizedBox(height: 20),

              Text(
                'Subscription_Plan_Details'.tr(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 17),
              Text(
                'Destination'.tr(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 10),

              _buildLocationPoint(
                subscriptionLog.pickupLocation,
                isFirst: true,
                hasDropOff:
                    subscriptionLog.dropOffLocation != null &&
                    subscriptionLog.dropOffLocation!.isNotEmpty,
              ),
              if (subscriptionLog.dropOffLocation != null &&
                  subscriptionLog.dropOffLocation!.isNotEmpty)
                _buildLocationPoint(
                  subscriptionLog.dropOffLocation!,
                  isFirst: false,
                ),
              const SizedBox(height: 20),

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
                    '${'Route'.tr()} ${subscriptionLog.pickupLocation ?? 'N/A'}',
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

              Text(
                'Selected_Days_Times'.tr(),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 17),

              _buildScheduleSection(),
              const SizedBox(height: 10),

              //
              // const Text(
              //   'Scheduled Ride',
              //   style: TextStyle(
              //     fontSize: 16,
              //     fontWeight: FontWeight.w700,
              //     color: Colors.black,
              //   ),
              // ),
              // const SizedBox(height: 10),
              // _buildDetailRow(
              //   'Pick-Up Time',
              //   isMainDetail: true,
              //   _formatTime(subscriptionLog.pickUpTime ?? 'N/A'),
              // ),
              // const SizedBox(height: 5),
              // _buildDetailRow(
              //   'Drop-Off Time',
              //   isMainDetail: true,
              //   _formatTime(subscriptionLog.dropOffTime ?? 'N/A'),
              // ),
              const SizedBox(height: 20),

              const Divider(color: Colors.grey),
              const SizedBox(height: 20),

              _buildDetailRow(
                'Subscription_Paid_Amount'.tr(),
                '${subscriptionLog.paidAmount?.toStringAsFixed(2) ?? 'N/A'} SR',
                isMainDetail: true,
              ),
              const SizedBox(height: 5),
              _buildDetailRow('Payment_Method'.tr(), 'By_Card'.tr()),
              const SizedBox(height: 40),
              if (subscriptionLog.status != 'cancelled')
                Center(
                  child: SizedBox(
                    width: 283,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: () {
                        if (subscriptionLog.serviceType == 'car') {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) => CancellationScreen(
                                    subscriptionId: subscriptionLog.planId,
                                    subscriptionTitle:
                                        subscriptionLog.serviceType,
                                  ),
                            ),
                          );
                        } else if (subscriptionLog.serviceType ==
                            'university') {
                          // Navigate to the university service screen
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) => UniBusCancellationScreen(
                                    subscriptionId: subscriptionLog.planId,
                                    subscriptionTitle:
                                        subscriptionLog.serviceType,
                                  ),
                            ),
                          );
                        } else {

                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: Text(
                        'Cancel_My_Subscription'.tr(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /////////////////////////////////////////////////////////////

  Widget _buildWeekDayItem(
    String day,
    String departureTime,
    String returnTime,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.check, size: 18, color: ColorManager.black),
              const SizedBox(width: 8),
              Text(
                day,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 26.0),
            child: Column(
              children: [
                _buildTimeDetailRow(
                  'Departure'.tr(),
                  departureTime,
                  'assets/images/png/Departure.png',
                ),
                _buildTimeDetailRow(
                  'Return',
                  returnTime,
                  'assets/images/png/return.png',
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  //////////////////////////////

  Widget _buildTimeDetailRow(String label, String time, String imagePath) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Image.asset(
            imagePath,
            width: 15,
            height: 15,
            color: ColorManager.black,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black,
              fontWeight: FontWeight.normal,
            ),
          ),
          const Spacer(),
          Text(
            time,
            style: TextStyle(
              fontSize: 14,
              color: ColorManager.black,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////////

  Widget _buildScheduleSection() {
    if (subscriptionLog.selectedDays == null ||
        subscriptionLog.selectedDays!.isEmpty) {
      return const SizedBox.shrink();
    }

    List<Widget> scheduleItems = [];

    final String departureTime = subscriptionLog.pickUpTime ?? 'N/A';
    final String returnTime = subscriptionLog.dropOffTime ?? 'N/A';

    for (var i = 0; i < subscriptionLog.selectedDays!.length; i++) {
      final day = subscriptionLog.selectedDays![i];

      scheduleItems.add(
        _buildWeekDayItem(
          day.substring(0, 1).toUpperCase() + day.substring(1),
          _formatTime(departureTime),
          _formatTime(returnTime),
        ),
      );

      if (i < subscriptionLog.selectedDays!.length - 1) {
        scheduleItems.add(
          const Divider(
            height: 35,
            thickness: 1,
            indent: 20,
            endIndent: 20,
            color: ColorManager.divider,
          ),
        );
      }
    }

    return Column(children: scheduleItems);
  }

  ///////////////////////////////////////////////////////////////////
  Widget _buildDetailRow(
    String label,
    String value, {
    bool isMainDetail = false,
  }) {
    return Row(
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
            color: isMainDetail ? ColorManager.darkGray : ColorManager.darkGray,
          ),
        ),
      ],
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
