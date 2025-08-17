import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:tawsilii/presentation/School_bus/school-bus-tracking.dart';

import '../Historical Data & Reports/subscription-details.dart';
import '../Home/Api_service.dart';
import '../Home/Home_screen.dart';
import '../complaint/complaint.dart';
import '../resources/color_manager.dart';



class SchoolBusTrackingSubscription extends StatelessWidget {
  final Map<String, dynamic> subscription;

  final ApiService _apiService = ApiService();


   SchoolBusTrackingSubscription({super.key, required this.subscription});

  String _findAddressById(List<dynamic> points, int addressId) {
    try {
      final point = points.firstWhere((p) => p['id'] == addressId);
      return point['address'] ?? 'Address not found';
    } catch (e) {
      return 'Address not found';
    }
  }

  String _formatTime(String timeString) {
    try {
      final dateTime = DateTime.parse(timeString);
      return DateFormat('h:mm a').format(dateTime);
    } catch (e) {
      return 'Invalid Time';
    }
  }


  @override
  Widget build(BuildContext context) {
    final List<dynamic> points = subscription['points'] ?? [
      {'id': 1, 'address': 'Loctation#1 Lorem ipsum dolor sit amet..'},
      {'id': 2, 'address': 'Loctation#2 Lorem ipsum dolor sit amet..'},
    ];
    final List<dynamic> times = subscription['time'] ?? [
      {'address_id': 1, 'time': '2025-08-16T06:45:00Z'},
      {'address_id': 2, 'time': '2025-08-16T15:30:00Z'},
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'School Bus Tracking',
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: 25,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildUpcomingPickupCard(
                times.isNotEmpty ? _formatTime(times[0]['time']) : 'N/A'),
            const SizedBox(height: 20),
            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            _buildDestinationSection(points),
            const Divider(
              height: 35,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            _buildScheduledRideSection(times, points),
            const SizedBox(height: 20),
            const Divider(
              height: 35,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            _buildActionButtons(context),
            const Divider(
              height: 35,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),            _buildComplaintSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildUpcomingPickupCard(String pickupTime) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset(
            'assets/images/png/smallBus.png',
            width: 30,
            height: 30,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Upcoming Pick-up',
              style: GoogleFonts.poppins(
                color: Colors.blue,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            pickupTime,
            style: GoogleFonts.poppins(
              color: Colors.blue,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDestinationSection(List<dynamic> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Destination',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 15),
        ...points.asMap().entries.map((entry) {
          final index = entry.key;
          final point = entry.value;
          return _buildLocationItem(
            point['address'] ?? 'Address not found',
            index == 0,
            index == points.length - 1,
          );
        }).toList(),
      ],
    );
  }

  Widget _buildLocationItem(String address, bool isFirst, bool isLast) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                Icon(
                  Icons.circle_outlined,
                  color: ColorManager.black,
                  size: 10,
                ),
                if (!isLast)
                  CustomPaint(
                    painter: DashedLinePainter(),
                    child: const SizedBox(
                      width: 2,
                      height: 40,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              address,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduledRideSection(List<dynamic> times, List<dynamic> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Scheduled Ride',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 15),
        ...times.asMap().entries.map((entry) {
          final index = entry.key;
          final time = entry.value;
          final scheduledTime = _formatTime(time['time']);

          String label;
          if (index == 0) {
            label = 'Pick-Up Time';
          } else if (index == 1) {
            label = 'Drop-Off Time';
          } else {
            label = 'Scheduled Time';
          }

          return _buildScheduledTimeItem(label, scheduledTime);
        }).toList(),
      ],
    );
  }

  Widget _buildScheduledTimeItem(String label, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(
            label == 'Pick-Up Time' ? Icons.circle_outlined : Icons.circle,
            size: 10,
            color: Colors.black,
          ),
          const SizedBox(width: 10.0),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 15.0,
              color: Colors.black,
            ),
          ),
          const Spacer(),
          Text(
            time,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left:50.0),
      child: Center(
        child: Row(
          children: [
            Center(
              child: Expanded(
                child: SizedBox(
                  width:126,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {

                      _showPickDropBottomSheet(context);

                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black87,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text('Manage', style: GoogleFonts.poppins()),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Center(
              child: Expanded(
                child: SizedBox(
                  width:126,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () {
                      _showCancelRideBottomSheet(context);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black26),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text('Cancel', style: GoogleFonts.poppins()),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }







  void _showCancelRideBottomSheet(
      BuildContext context, {
        bool isSchoolBus = false,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter modalSetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.4,
              minChildSize: 0.2,
              maxChildSize: 0.6,
              expand: false,
              builder: (_, scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(25.0),
                    ),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        child: Container(
                          width: 60,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                children: [
                                  const SizedBox(height: 35),
                                  Image.asset(
                                    'assets/images/png/cancel.png',
                                    width: 35,
                                    height: 24,
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Are you sure you wish to cancel your',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    isSchoolBus
                                        ? 'child Upcoming pick-up'
                                        : 'Upcoming Ride?',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 30),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      ElevatedButton(
                                        onPressed: () {
                                          debugPrint(
                                            'User confirmed cancellation.',
                                          );
                                          _showCancelRideBottomSheetConfirmation(
                                            context,
                                            isSchoolBus: isSchoolBus,
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.black87,
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(60, 50),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          'Yes',
                                          style: TextStyle(fontSize: 16),
                                        ),
                                      ),
                                      const SizedBox(width: 20),
                                      OutlinedButton(
                                        onPressed: () {
                                          debugPrint(
                                            'User cancelled cancellation.',
                                          );
                                          Navigator.pop(context);
                                        },
                                        style: OutlinedButton.styleFrom(
                                          side: const BorderSide(
                                            color: Colors.black,
                                          ),
                                          foregroundColor: Colors.black,
                                          minimumSize: const Size(60, 50),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          'No',
                                          style: TextStyle(fontSize: 16),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }




  void _showCancelRideBottomSheetConfirmation(
      BuildContext context, {
        required bool isSchoolBus,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter modalSetState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.4,
              minChildSize: 0.2,
              maxChildSize: 0.6,
              expand: false,
              builder: (_, scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(25.0),
                    ),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        child: Container(
                          width: 60,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                children: [
                                  const SizedBox(height: 35),
                                  Image.asset(
                                    'assets/images/png/cancel.png',
                                    width: 35,
                                    height: 24,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    isSchoolBus
                                        ? 'child Upcoming Pick-up is now \n Cancelled!'
                                        : 'Your Upcoming Ride is now \n Cancelled!',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.red,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 30),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Center(
                                        child: SizedBox(
                                          width: 132,
                                          height: 50,
                                          child: ElevatedButton(
                                            onPressed: () async {
                                              debugPrint(
                                                'User confirmed cancellation.',
                                              );
                                              if (isSchoolBus) {
                                                try {
                                                  await _apiService
                                                      .cancelSchoolBusRide();
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'School bus ride cancelled successfully!',
                                                      ),
                                                    ),
                                                  );
                                                } catch (e) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Failed to cancel school bus ride: $e',
                                                      ),
                                                    ),
                                                  );
                                                }
                                              }
                                              Navigator.pop(
                                                context,

                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.black87,
                                              foregroundColor: Colors.white,
                                              minimumSize: const Size(60, 50),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                BorderRadius.circular(10),
                                              ),
                                            ),
                                            child: const Text(
                                              'Done',
                                              style: TextStyle(fontSize: 16),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 20),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }




















  Widget _buildComplaintSection(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ComplaintSupportScreen(),
          ),
        );
      },
      child: Row(
        children: [
          Image.asset('assets/images/png/file-dislike.png')   ,
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              'Submit a Complaint',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54),
        ],
      ),
    );
  }







  void _showPickDropBottomSheet(BuildContext context) {
    PickDropOption? _selectedOption = PickDropOption.allNotAttending;
    bool _isSubmitted = false;
    const String _dummyChildId = 'child123';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2.5),
                      ),
                    ),
                  ),
                  RadioListTile<PickDropOption>(
                    title: Text(
                      "Child not attending Today's Pick-Up",
                      style: TextStyle(
                        color:
                        _selectedOption == PickDropOption.pickUpNotAttending
                            ? Colors.blue
                            : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: PickDropOption.pickUpNotAttending,
                    groupValue: _selectedOption,
                    onChanged:
                    _isSubmitted
                        ? null
                        : (PickDropOption? value) {
                      setModalState(() {
                        _selectedOption = value;
                      });
                    },
                    activeColor: Colors.blue,
                    controlAffinity: ListTileControlAffinity.trailing,
                  ),
                  RadioListTile<PickDropOption>(
                    title: Text(
                      "Child not attending Today's Drop-Off",
                      style: TextStyle(
                        color:
                        _selectedOption ==
                            PickDropOption.dropOffNotAttending
                            ? Colors.blue
                            : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    value: PickDropOption.dropOffNotAttending,
                    groupValue: _selectedOption,
                    onChanged:
                    _isSubmitted
                        ? null
                        : (PickDropOption? value) {
                      setModalState(() {
                        _selectedOption = value;
                      });
                    },
                    activeColor: Colors.blue,
                    controlAffinity: ListTileControlAffinity.trailing,
                  ),
                  const SizedBox(height: 40),
                  Center(
                    child: SizedBox(
                      width: 157,
                      height: 50,
                      child: ElevatedButton(
                        onPressed:
                        _isSubmitted
                            ? null
                            : () async {
                          setModalState(() {
                            _isSubmitted = true;
                          });
                          print('Submitted option: $_selectedOption');

                          String absenceType = '';
                          switch (_selectedOption) {
                            case PickDropOption.allNotAttending:
                              absenceType = 'all';
                              break;
                            case PickDropOption.pickUpNotAttending:
                              absenceType = 'pickup';
                              break;
                            case PickDropOption.dropOffNotAttending:
                              absenceType = 'dropoff';
                              break;
                            default:
                              break;
                          }

                          if (absenceType.isNotEmpty) {
                            try {
                              final response = await _apiService
                                  .recordChildAbsence(
                                absenceType,
                                _dummyChildId,
                              );
                              if (response['status'] == true) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      response['message'] ??
                                          'Absence recorded successfully!',
                                    ),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      response['message'] ??
                                          'Failed to record absence.',
                                    ),
                                  ),
                                );
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Error recording absence: $e',
                                  ),
                                ),
                              );
                            }
                          }

                          Future.delayed(
                            const Duration(seconds: 2),
                                () {
                              Navigator.pop(context);
                            },
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                          _isSubmitted
                              ? Colors.grey
                              : ColorManager.darkGray,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),
                        child: const Text(
                          'Submit',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Visibility(
                    visible: _isSubmitted,
                    child: const Padding(
                      padding: EdgeInsets.only(top: 10.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check, color: Colors.blue, size: 20),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Your child\'s attendance has been submitted.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: _isSubmitted ? 10 : 30),
                ],
              ),
            );
          },
        );
      },
    );
  }







}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    double dashHeight = 5, dashSpace = 3, startY = 0;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashHeight), paint);
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}