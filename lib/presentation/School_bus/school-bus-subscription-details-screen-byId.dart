import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/models/route_point/route_point.dart';
import '../resources/color_manager.dart';

import '../../domain/models/school_bus_subscription/subscription.dart';
import 'Api_service.dart';

class SchoolBusSubscriptionDetailsScreenByID extends ConsumerWidget {
  final String schoolId;
  const SchoolBusSubscriptionDetailsScreenByID({super.key, required this.schoolId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionState = ref.watch(subscriptionDetailsProvider(schoolId));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('School_Bus_Tracking'.tr(), style: GoogleFonts.poppins(color: Colors.black)),
      ),
      body: subscriptionState.when(
        data: (subscriptionDetails) {
          if (subscriptionDetails == null) {
            return Center(
              child: Text(
                'No_subscription_details_available_Please_enter_valid_code'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
            );
          }
          return buildSubscriptionDetails(subscriptionDetails, context);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Text(
            'Error: ${err.toString()}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget buildSubscriptionDetails(Subscription subscriptionDetails, BuildContext context) {

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset('assets/images/png/Shape.png', width: 25.6, height: 33, color: ColorManager.black),
                const SizedBox(width: 8),
                const SizedBox(width: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Subscription'.tr(),
                      style: TextStyle(
                        color: ColorManager.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Details'.tr(),
                      style: TextStyle(
                        color: ColorManager.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10.0),
            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: (subscriptionDetails.child?.profilePicture?.isNotEmpty ?? false)
                      ? NetworkImage(subscriptionDetails.child!.profilePicture!) as ImageProvider<Object>
                      : const AssetImage('assets/images/png/profile_pic.png'),
                ),
                const SizedBox(width: 16.0),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subscriptionDetails.child?.name ?? 'Mark Magdy',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0,
                        color: ColorManager.darkGray,
                      ),
                    ),
                    Text(
                      subscriptionDetails.child?.schoolName ?? 'N/A',
                      style: GoogleFonts.poppins(
                        color: Colors.black,
                        fontSize: 14.0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10.0),
            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            const SizedBox(height: 10.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                 Text(
                  'Subscription_Plan_ID'.tr(),
                  style: TextStyle(fontSize: 16.0, color: Colors.black, fontWeight: FontWeight.bold),
                ),
                Text(
                  subscriptionDetails.code ?? '',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16.0, color: Colors.black),
                ),
              ],
            ),
            const SizedBox(height: 10.0),
            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            Text(
              'Destination'.tr(),
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16.0,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16.0),
            ...(subscriptionDetails.routePoints ?? []).asMap().entries.map((entry) {
              int index = entry.key;
              RoutePoint point = entry.value;
              return Padding(
                padding: EdgeInsets.only(bottom: index == (subscriptionDetails.routePoints?.length ?? 0) - 1 ? 0 : 24.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        SizedBox(height: 5),
                        Icon(
                          index == (subscriptionDetails.routePoints?.length ?? 0) - 1
                              ? Icons.circle
                              : Icons.circle_outlined,
                          size: 10,
                          color: ColorManager.black,
                        ),
                        if (index < (subscriptionDetails.routePoints?.length ?? 0) - 1)
                          SizedBox(
                            height: 50,
                            child: CustomPaint(
                              painter: DashedLinePainter(),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 16.0),
                    Expanded(
                      child: Text(
                        point.address ?? 'N/A',
                        style: GoogleFonts.poppins(fontSize: 15.0, color: Colors.black),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            const SizedBox(height: 10.0),
            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            Text(
              'Scheduled_Bus_Time'.tr(),
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16.0,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                const Icon(Icons.circle_outlined, size: 10, color: Colors.black),
                const SizedBox(width: 10.0),
                 Text('Pick_up_Time'.tr(), style: TextStyle(fontSize: 15.0, color: Colors.black)),
                const Spacer(),
                Text(
                  _formatTime(subscriptionDetails.time?.isNotEmpty == true ? subscriptionDetails.time![0].time : ''),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.0, color: Colors.black),
                ),
              ],
            ),
            const SizedBox(height: 10.0),
            Row(
              children: [
                const Icon(Icons.circle, size: 10, color: Colors.black),
                const SizedBox(width: 10.0),
                 Text('Drop_Off_Time'.tr(), style: TextStyle(fontSize: 15.0, color: Colors.black)),
                const Spacer(),
                Text(
                  _formatTime(subscriptionDetails.time != null && subscriptionDetails.time!.length > 1 ? subscriptionDetails.time![1].time : ''),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15.0, color: Colors.black),
                ),
              ],
            ),
            const SizedBox(height: 24.0),
            Text(
              'Bus_Details'.tr(),
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16.0,
                color: ColorManager.black,
              ),
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                (subscriptionDetails.bus?.picture?.isNotEmpty ?? false)
                    ? Image.network(
                  subscriptionDetails.bus!.picture!,
                  width: 120,
                  height: 80,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    'assets/images/png/BusKeber.png',
                    width: 120,
                    height: 80,
                    fit: BoxFit.contain,
                  ),
                )
                    : Image.asset(
                  'assets/images/png/BusKeber.png',
                  width: 120,
                  height: 80,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${subscriptionDetails.bus?.plateLetter ?? 'ق ب ع'}   ${subscriptionDetails.bus?.plateNumber ?? '2847'}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: ColorManager.black,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${subscriptionDetails.bus?.color ?? ''} ${subscriptionDetails.bus?.make ?? ''} ${subscriptionDetails.bus?.model ?? ''}',
                        style: TextStyle(
                          fontSize: 13,
                          color: ColorManager.darkGray,
                          fontWeight: FontWeight.w300,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  String _formatTime(String dateTimeString) {
    if (dateTimeString.isEmpty) {
      return 'N/A';
    }
    try {
      final DateTime dateTime = DateTime.parse(dateTimeString.replaceFirst(' ', 'T'));
      int hour = dateTime.hour;
      final String ampm = hour >= 12 ? 'PM' : 'AM';
      hour = hour % 12;
      if (hour == 0) {
        hour = 12;
      }
      final String minute = dateTime.minute.toString().padLeft(2, '0');
      return '$hour:$minute $ampm';
    } catch (e) {
      print('Error parsing date/time: $e');
      return dateTimeString;
    }
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5, dashSpace = 3, startY = 1;
    final paint = Paint()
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