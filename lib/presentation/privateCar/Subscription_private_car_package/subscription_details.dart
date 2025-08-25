import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';

import '../API/API_service.dart';
import 'models.dart'; // Assuming this file defines Constants.baseUrl

class PrivateCarSubscriptionDetailsScreen extends StatefulWidget {
  final String subscriptioncode;
  final String subscriptionID;


  const PrivateCarSubscriptionDetailsScreen({super.key, required this.subscriptioncode,required this.subscriptionID});
  @override
  State<PrivateCarSubscriptionDetailsScreen> createState() => _PrivateCarSubscriptionDetailsScreenState();
}

class _PrivateCarSubscriptionDetailsScreenState extends State<PrivateCarSubscriptionDetailsScreen> {
  Future<Subscription>? _subscriptionFuture;
  final ApiServiceDetails _apiService = ApiServiceDetails();

  @override
  void initState() {
    super.initState();
    _subscriptionFuture = _apiService.getSubscriptionDetails( widget.subscriptionID);
  }

  // Helper function to format date strings
  String _formatDate(String dateTimeString) {
    try {
      DateTime dateTime = DateTime.parse(dateTimeString);
      String day = dateTime.day.toString();
      if (day.endsWith('1') && day != '11') day += 'st';
      else if (day.endsWith('2') && day != '12') day += 'nd';
      else if (day.endsWith('3') && day != '13') day += 'rd';
      else day += 'th';

      String month = _getMonthName(dateTime.month);
      return '$day $month, ${dateTime.year}';
    } catch (e) {
      return dateTimeString;
    }
  }

  // Helper function to get month name
  String _getMonthName(int month) {
    switch (month) {
      case 1: return 'January';
      case 2: return 'February';
      case 3: return 'March';
      case 4: return 'April';
      case 5: return 'May';
      case 6: return 'June';
      case 7: return 'July';
      case 8: return 'August';
      case 9: return 'September';
      case 10: return 'October';
      case 11: return 'November';
      case 12: return 'December';
      default: return '';
    }
  }

  // Helper function to format time strings
  String _formatTime(String dateTimeString) {
    try {
      DateTime dateTime = DateTime.parse(dateTimeString);
      String period = dateTime.hour < 12 ? 'AM' : 'PM';
      int hour = dateTime.hour % 12;
      if (hour == 0) hour = 12;
      String minute = dateTime.minute.toString().padLeft(2, '0');
      return '$hour:$minute $period';
    } catch (e) {
      return dateTimeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Private Car Service',
              style: TextStyle(
                color: ColorManager.darkGray,
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Active Subscriptions / Package# 1',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: FutureBuilder<Subscription>(
        future: _subscriptionFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final subscription = snapshot.data!;
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/images/png/Shape.png',width:25.6 ,height: 33,),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Subscription',
                              style: TextStyle(
                                color: ColorManager.blue,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Details & Receipt',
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
                    const SizedBox(height: 10),
                    Text("Private Car Service", style: TextStyle(
                      color: ColorManager.darkGray,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),),
                    const SizedBox(height: 10),
                    const Divider(
                      height: 23,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),
                    _buildDetailRow('Subscription ID No.', subscription.code, isMainDetail: true),
                    const SizedBox(height: 10),
                    const Divider(
                      height: 23,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),
                    _buildDetailRow('Subscription Date', _formatDate(subscription.subscriptionDate!), isMainDetail: true),
                    const SizedBox(height: 5),
                    _buildDetailRow('Renewal Date', _formatDate(subscription.subscriptionRenewalDate!), isSubDetail: true),
                    const SizedBox(height: 20),
                    const Divider(color: Colors.grey),
                    const SizedBox(height: 20),
                    const Text(
                      'Subscription Plan Details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 17),
                    const Text(
                      'Destination',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...subscription.addresses.map((address) =>
                        _checkDaysPoint('${address.title ?? 'Address'}: ${address.address}')
                    ).toList(),
                    const SizedBox(height: 5),
                    const Divider(
                      height: 23,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Selected Days ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...subscription.weekdays.map((day) =>
                        _checkDaysPoint(day.substring(0, 1).toUpperCase() + day.substring(1))
                    ).toList(),
                    const SizedBox(height: 15),
                    const Text(
                      'Scheduled Ride',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...subscription.time.map((timeEntry) {
                      final address = subscription.addresses.firstWhere(
                              (addr) => addr.id == timeEntry.addressId,
                          orElse: () => Address(id: -1, address: 'Unknown', lng: 0, lat: 0));
                      return _buildBoldPoint('${address.title ?? address.address}: ${_formatTime(timeEntry.time)}', isPickup: false);
                    }).toList(),
                    const SizedBox(height: 5),
                    const Divider(
                      height: 23,
                      thickness: 1,
                      indent: 20,
                      endIndent: 20,
                      color: ColorManager.divider,
                    ),
                    const SizedBox(height: 20),
                    _buildDetailRow('Subscription Paid Amount', '${subscription.total.toStringAsFixed(2)} SR', isMainDetail: true),
                    _buildDetailRow('Payment Method', 'By Card', isSubDetail: true),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            );
          } else {
            return const Center(child: Text('No subscription data available.'));
          }
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: () {
            // Handle cancel subscription
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red[600],
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Cancel My Subscription',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isMainDetail = false, bool isSubDetail = false}) {
    return Padding(
      padding: EdgeInsets.only(left: isSubDetail ? 10.0 : 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: isMainDetail ? ColorManager.black : ColorManager.darkGray,
              fontWeight:isMainDetail ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isMainDetail ? FontWeight.bold : FontWeight.normal,
              color: isMainDetail ?  ColorManager.darkGray : ColorManager.darkGray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _checkDaysPoint(String text, {bool isSubBullet = false}) {
    return Padding(
      padding: EdgeInsets.only(left: isSubBullet ? 30.0 : 0.0, bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check, size: 16.0, color: ColorManager.blue),
          const SizedBox(width:10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: isSubBullet ?  ColorManager.darkGray :  ColorManager.darkGray,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoldPoint(String text, {bool isSubBullet = false, required bool isPickup}) {
    return Padding(
      padding: EdgeInsets.only(left: isSubBullet ? 20.0 : 0.0, bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isPickup ? Icons.circle_outlined : Icons.circle,
            size: 10.0,
            color: ColorManager.black,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: ColorManager.darkGray,
              ),
            ),
          ),
        ],
      ),
    );
  }
}