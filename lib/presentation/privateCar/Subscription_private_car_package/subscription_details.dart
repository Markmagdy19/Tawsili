import 'package:flutter/material.dart';

import 'API_service.dart';
import 'models.dart'; // Assuming this file defines Constants.baseUrl








class SubscriptionDetailsScreen extends StatefulWidget {
  const SubscriptionDetailsScreen({super.key});

  @override
  State<SubscriptionDetailsScreen> createState() => _SubscriptionDetailsScreenState();
}

class _SubscriptionDetailsScreenState extends State<SubscriptionDetailsScreen> {
  Future<Subscription>? _subscriptionFuture;
  final ApiService _apiService = ApiService(); // Instantiate ApiService

  @override
  void initState() {
    super.initState();
    _subscriptionFuture = _apiService.fetchSubscriptionDetails(); // Use ApiService to fetch data
  }

  // Helper function to format date strings
  String _formatDate(String dateTimeString) {
    // Example: "2025-06-01 11:20:00" -> "1st June, 2025"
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
      return dateTimeString; // Return original if parsing fails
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
    // Example: "2025-06-01 09:00:00" -> "9:00 AM"
    try {
      DateTime dateTime = DateTime.parse(dateTimeString);
      String period = dateTime.hour < 12 ? 'AM' : 'PM';
      int hour = dateTime.hour % 12;
      if (hour == 0) hour = 12; // 12 AM or 12 PM
      String minute = dateTime.minute.toString().padLeft(2, '0');
      return '$hour:$minute $period';
    } catch (e) {
      return dateTimeString; // Return original if parsing fails
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // Light grey background
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0, // No shadow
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
                color: Colors.black,
                fontSize: 18,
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
                    // Your Subscription Details & Receipt Section
                    Row(
                      children: [
                        Icon(Icons.description, color: Colors.blue[700]), // Document icon
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Subscription',
                              style: TextStyle(
                                color: Colors.blue[700],
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Details & Receipt',
                              style: TextStyle(
                                color: Colors.blue[700],
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Subscription ID No.
                    _buildDetailRow('Subscription ID No.', subscription.code, isMainDetail: true),
                    const SizedBox(height: 10),

                    // Subscription Date
                    _buildDetailRow('Subscription Date', _formatDate(subscription.subscriptionDate), isMainDetail: true),
                    _buildDetailRow('Renewal Date', _formatDate(subscription.subscriptionRenewalDate), isSubDetail: true),
                    const SizedBox(height: 20),

                    const Divider(color: Colors.grey),
                    const SizedBox(height: 20),

                    // Subscription Plan Details Section
                    const Text(
                      'Subscription Plan Details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Destination
                    const Text(
                      'Destination',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Display addresses from API
                    ...subscription.addresses.map((address) =>
                        _buildBulletPoint('${address.title ?? 'Address'}: ${address.address}')
                    ).toList(),
                    const SizedBox(height: 15),

                    // Selected Days per Week
                    const Text(
                      'Selected Days per Week',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Display weekdays from API
                    ...subscription.weekdays.map((day) =>
                        _buildBulletPoint(day.substring(0, 1).toUpperCase() + day.substring(1)) // Capitalize first letter
                    ).toList(),
                    const SizedBox(height: 15),

                    // Scheduled Ride
                    const Text(
                      'Scheduled Ride',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Display scheduled times from API
                    ...subscription.time.map((timeEntry) {
                      final address = subscription.addresses.firstWhere(
                              (addr) => addr.id == timeEntry.addressId,
                          orElse: () => Address(id: -1, address: 'Unknown', lng: 0, lat: 0)); // Fallback
                      return _buildBulletPoint('${address.title ?? address.address}: ${_formatTime(timeEntry.time)}');
                    }).toList(),
                    const SizedBox(height: 20),

                    const Divider(color: Colors.grey),
                    const SizedBox(height: 20),

                    // Subscription Paid Amount Section
                    _buildDetailRow('Subscription Paid Amount', '${subscription.total.toStringAsFixed(2)} SR', isMainDetail: true),
                    _buildDetailRow('Payment Method', 'By Card', isSubDetail: true), // Payment method is not in API, keeping static
                    const SizedBox(height: 40), // More space before the button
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
            backgroundColor: Colors.red[600], // Red background
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10), // Rounded corners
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

  // Helper widget to build detail rows (label and value)
  Widget _buildDetailRow(String label, String value, {bool isMainDetail = false, bool isSubDetail = false}) {
    return Padding(
      padding: EdgeInsets.only(left: isSubDetail ? 20.0 : 0.0), // Indent sub-details
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isMainDetail ? Colors.black54 : Colors.grey[700], // Lighter for main labels, even lighter for sub
              fontWeight: FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isMainDetail ? FontWeight.bold : FontWeight.normal, // Bold for main values
              color: isMainDetail ? Colors.black : Colors.grey[700], // Black for main values, grey for sub
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget to build bullet points
  Widget _buildBulletPoint(String text, {bool isSubBullet = false}) {
    return Padding(
      padding: EdgeInsets.only(left: isSubBullet ? 20.0 : 0.0, bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ', // Bullet character
            style: TextStyle(fontSize: 14, color: Colors.black),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: isSubBullet ? Colors.grey[700] : Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
