// payment-content.dart
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart'; // Import the dio package
import 'package:pretty_dio_logger/pretty_dio_logger.dart'; // Added PrettyDioLogger import
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences
import 'dart:convert'; // Import for jsonEncode
import 'package:intl/intl.dart'; // Import for DateFormat

import '../../app/constants.dart';
import '../resources/color_manager.dart'; // Import file_picker


class UniversityBusPaymentContent extends StatefulWidget {
  final VoidCallback onPayNow;
  // Add the new parameters
  final String pickUpAddress;
  final double pickUpLat;
  final double pickUpLng;
  final String dropOffAddress;
  final double dropOffLat;
  final double dropOffLng;
  final String pickUpTime;
  final String dropOffTime;
  final List<String> selectedDaysOfWeek;
  final int packageId; // Add packageId

  const UniversityBusPaymentContent({
    super.key,
    required this.onPayNow,
    required this.pickUpAddress,
    required this.pickUpLat,
    required this.pickUpLng,
    required this.dropOffAddress,
    required this.dropOffLat,
    required this.dropOffLng,
    required this.pickUpTime,
    required this.dropOffTime,
    required this.selectedDaysOfWeek,
    required this.packageId,
  });

  @override
  State<UniversityBusPaymentContent> createState() => _UniversityBusPaymentContentState();
}

class _UniversityBusPaymentContentState extends State<UniversityBusPaymentContent> {

  bool? _isOnlinePaymentSelected;
  String _uploadedFileName = ''; // To store the selected file name

  // Controllers for online payment fields
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _mmController = TextEditingController();
  final TextEditingController _yyController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();

  // Controller for wire transfer comment
  final TextEditingController _wireTransferCommentController = TextEditingController();

  // Add a boolean to control button visibility
  bool _canSubscribe = false;


  // Helper function to map day abbreviations to full day names
  String _getDayFullName(String dayAbbreviation) {
    switch (dayAbbreviation.toUpperCase()) {
      case 'SUN':
        return 'sunday';
      case 'MON':
        return 'monday';
      case 'TUE':
        return 'tuesday';
      case 'WED':
        return 'wednesday';
      case 'THU':
        return 'thursday';
      case 'FRI':
        return 'friday';
      case 'SAT':
        return 'saturday';
      default:
        return ''; // Return an empty string or handle error
    }
  }

  // Method to call the API and create a subscription
  Future<void> _createSubscription() async {
    final Dio _dio = Dio(
      BaseOptions(
        followRedirects: true,
        maxRedirects: 5,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    )..interceptors.add(PrettyDioLogger( // Pretty Dio Logger added here
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));

    const String _tokenKey = 'client_token'; // Key for the client token

    // Helper method to retrieve the token
    Future<String?> _getToken() async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    }

    final int departureRouteId = 1; // Replace with actual valid departure route ID
    final int departurePickUpId = 16; // Replace with actual valid departure pick up ID
    final int returnRouteId = 4;     // Replace with actual valid return route ID
    final int returnPickUpId = 19;    // Replace with actual valid return pick up ID
    final int returnDropOffId = 20;   // Replace with actual valid return drop off ID

    // Parse the time and format it to "HH:mm:ss"
    String formatTime(String time) {
      try {
        final inputFormat = DateFormat('h:mm a'); // e.g., 7:04 AM
        final outputFormat = DateFormat('HH:mm:ss'); // e.g., 07:04:00
        final dateTime = inputFormat.parse(time);
        return outputFormat.format(dateTime);
      } catch (e) {
        // Handle the case where the time is already in HH:mm:ss format
        final outputFormat = DateFormat('HH:mm:ss');
        final dateTime = outputFormat.parse(time);
        return outputFormat.format(dateTime);
      }
    }


    final formattedPickUpTime = formatTime(widget.pickUpTime);
    final formattedDropOffTime = formatTime(widget.dropOffTime);


    Map<String, String> departureDays = {};
    for (String day in widget.selectedDaysOfWeek) {
      // Use the helper function to get the full day name
      departureDays[_getDayFullName(day)] = formattedPickUpTime;
    }

    Map<String, String> returnDays = {};
    for (String day in widget.selectedDaysOfWeek) {
      // Use the helper function to get the full day name
      returnDays[_getDayFullName(day)] = formattedDropOffTime;
    }

    final String departureScheduleJson = jsonEncode(departureDays);
    final String returnScheduleJson = jsonEncode(returnDays);


    // Prepare the data to be sent to the API
    final Map<String, dynamic> requestData = {
      "pick_up_address": widget.pickUpAddress,
      "pick_up_lat": widget.pickUpLat,
      "pick_up_lng": widget.pickUpLng,
      "drop_off_address": widget.dropOffAddress,
      "drop_off_lat": widget.dropOffLat,
      "drop_off_lng": widget.dropOffLng,
      "pick_up_time": widget.pickUpTime,
      "drop_off_time": widget.dropOffTime,
      "selected_days_per_week": widget.selectedDaysOfWeek,
      "package_id": widget.packageId,

      // Use the actual JSON strings and valid IDs here
      "departure_schedule": departureScheduleJson,
      "departure_route_id": departureRouteId,
      "departure_pick_up_id": departurePickUpId,
      "return_schedule": returnScheduleJson,
      "return_route_id": returnRouteId,
      "return_pick_up_id": returnPickUpId,
      "return_drop_off_id": returnDropOffId,

      "payment_method": _isOnlinePaymentSelected == true ? "online_payment" : "wire_transfer",
      if (_isOnlinePaymentSelected == true) ...{
        "card_first_name": _firstNameController.text,
        "card_surname": _surnameController.text,
        "card_number": _cardNumberController.text,
        "card_expiry_month": _mmController.text,
        "card_expiry_year": _yyController.text,
        "card_cvv": _cvvController.text,
      } else if (_isOnlinePaymentSelected == false) ...{
        "wire_transfer_comment": _wireTransferCommentController.text,
        "uploaded_file_name": _uploadedFileName, // Include the uploaded file name
        // In a real app, you would also send the actual file.
      }
    };
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }
    try {
      // Make the POST request
      final Response response = await _dio.post(
        '${Constants.baseUrl1}/client/subscriptions/university/submit',
        data: requestData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token', // Add the Authorization header
          },
        ),
      );

      // Print the response data
      print('Subscription API Response: ${response.data}');

      // You can also show a success message to the user
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Subscription created successfully! Check console for details.')),
      );

      // Call the onPayNow callback to expand the next tile
      widget.onPayNow();


    } on DioException catch (e) {

      if (e.response != null) {
        print('Subscription API Error Response Data: ${e.response?.data}');
        print('Subscription API Error Response Headers: ${e.response?.headers}');
        print('Subscription API Error Response Request Options: ${e.response?.requestOptions}');
      } else {

        print('Subscription API Error Request: ${e.requestOptions}');
        print('Subscription API Error Message: ${e.message}');
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create subscription: ${e.message}')),
      );
    } catch (e) {
      // Handle any other unexpected errors
      print('An unexpected error occurred: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An unexpected error occurred: $e')),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    // Add listeners to all text controllers
    _firstNameController.addListener(_checkFormValidity);
    _surnameController.addListener(_checkFormValidity);
    _cardNumberController.addListener(_checkFormValidity);
    _mmController.addListener(_checkFormValidity);
    _yyController.addListener(_checkFormValidity);
    _cvvController.addListener(_checkFormValidity);
    _wireTransferCommentController.addListener(_checkFormValidity);
    _checkFormValidity(); // Initial check
  }

  @override
  void dispose() {
    // Dispose all text controllers
    _firstNameController.dispose();
    _surnameController.dispose();
    _cardNumberController.dispose();
    _mmController.dispose();
    _yyController.dispose();
    _cvvController.dispose();
    _wireTransferCommentController.dispose();
    super.dispose();
  }

  void _checkFormValidity() {
    setState(() {
      if (_isOnlinePaymentSelected == true) {
        _canSubscribe = _firstNameController.text.isNotEmpty &&
            _surnameController.text.isNotEmpty &&
            _cardNumberController.text.isNotEmpty &&
            _mmController.text.isNotEmpty &&
            _yyController.text.isNotEmpty &&
            _cvvController.text.isNotEmpty;
      } else if (_isOnlinePaymentSelected == false) {
        _canSubscribe = _uploadedFileName.isNotEmpty &&
            _wireTransferCommentController.text.isNotEmpty;
      } else {
        _canSubscribe = false; // No payment method selected
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'All transactions are secure and encrypted.',
          style: TextStyle(color: ColorManager.darkGray, fontSize: 12),
        ),
        const SizedBox(height: 30),
        _buildVoucherSection(),
        Divider(
          height: 40,
          thickness: 1,
          color: ColorManager.blue,
        ),
        _buildPaymentSummary(),
        Divider(
          height: 40,
          thickness: 1,
          color: ColorManager.blue,
        ),
        const SizedBox(height: 30),
        _buildPaymentMethodSelector(), // This will now handle the display of forms
        const SizedBox(height: 40),
        _buildPayNowButton(),
      ],
    );
  }

  Widget _buildPaymentMethodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose your payment method',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 10),
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Online Payment',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _isOnlinePaymentSelected == true ? Colors.blue : Colors.black87,
                  ),
                ),
                Radio<bool>(
                  value: true,
                  groupValue: _isOnlinePaymentSelected,
                  onChanged: (bool? value) {
                    setState(() {
                      _isOnlinePaymentSelected = value;
                    });
                    _checkFormValidity();
                  },
                  activeColor: Colors.blue,
                ),
              ],
            ),
            // Only display if online payment is explicitly selected
            if (_isOnlinePaymentSelected == true) _buildOnlinePaymentForm(),
          ],
        ),
        const SizedBox(height: 15), // Add some space between the two payment methods
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Wire Transfer',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _isOnlinePaymentSelected == false ? Colors.blue : Colors.black87,
                  ),
                ),
                Radio<bool>(
                  value: false,
                  groupValue: _isOnlinePaymentSelected,
                  onChanged: (bool? value) {
                    setState(() {
                      _isOnlinePaymentSelected = value;
                    });
                    _checkFormValidity();
                  },
                  activeColor: Colors.blue,
                ),
              ],
            ),
            // Only display if wire transfer is explicitly selected
            if (_isOnlinePaymentSelected == false) _buildWireTransferForm(),
          ],
        ),
      ],
    );
  }

  Widget _buildOnlinePaymentForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start, // Align titles to the start
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'First name',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                  ),
                  const SizedBox(height: 5),
                  _buildInputField(hintText: 'Name on card', controller: _firstNameController),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Surname',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                  ),
                  const SizedBox(height: 5),
                  _buildInputField(hintText: 'Surname on card', controller: _surnameController),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        const Text(
          'Card Number',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        const SizedBox(height: 5),
        _buildInputField(
          hintText: '1789 9365 0012 8964',
          suffixIcon: Icons.credit_card,
          controller: _cardNumberController,
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MM',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                  ),
                  const SizedBox(height: 5),
                  _buildInputField(hintText: 'MM', controller: _mmController),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'YY',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                  ),
                  const SizedBox(height: 5),
                  _buildInputField(hintText: 'YY', controller: _yyController),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CVV',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                  ),
                  const SizedBox(height: 5),
                  _buildInputField(hintText: 'CVV', controller: _cvvController),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWireTransferForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bank Name
        _buildInfoRow('Bank Name', 'Bank QNB'),
        const SizedBox(height: 15),
        // Account No.
        _buildInfoRow('Account No.', '0123456789012345'),
        const SizedBox(height: 15),
        // IBAN No.
        _buildInfoRow('IBAN No.', '0123456789012345'),
        const SizedBox(height: 15),
        // Swift Code
        _buildInfoRow('Swift Code', '0123456789012345'),
        const SizedBox(height: 20), // Space before upload
        // Upload Section
        const Text(
          'Upload',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        const SizedBox(height: 5),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            controller: TextEditingController(text: _uploadedFileName), // Display selected file name
            decoration: InputDecoration(
              hintText: '--',
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              border: InputBorder.none,
              suffixIcon: IconButton(
                icon: Icon(Icons.cloud_upload_outlined, color: Colors.grey),
                onPressed: _pickFile, // Call the file picker method
              ),
            ),
            readOnly: true, // Make it read-only as it's for file selection
            style: const TextStyle(fontSize: 14),
          ),
        ),
        const SizedBox(height: 20), // Space before Leave Comment
        // Leave Comment Section
        const Text(
          'Leave Comment',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        const SizedBox(height: 5),
        Container(
          height: 100, // Adjust height as needed for a multi-line input
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            controller: _wireTransferCommentController,
            maxLines: null, // Allows multiple lines
            expands: true, // Allows the TextField to expand vertically
            textAlignVertical: TextAlignVertical.top, // Align hint text to top
            decoration: InputDecoration(
              hintText: '--',
              contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              border: InputBorder.none,
            ),
            keyboardType: TextInputType.multiline,
            style: TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  // New helper widget for displaying info rows without copy icon
  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildInputField({String? hintText, IconData? suffixIcon, TextEditingController? controller}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hintText,
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          border: InputBorder.none,
          suffixIcon: suffixIcon != null
              ? IconButton(
            icon: Icon(suffixIcon, color: Colors.grey),
            onPressed: () {
              if (suffixIcon == Icons.copy) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$hintText copied to clipboard!')),
                );
                // In a real app, you'd copy the actual value
              } else if (suffixIcon == Icons.keyboard_arrow_down) {
                // Implement bank selection dropdown
              }
            },
          )
              : null,
        ),
        keyboardType: TextInputType.text, // Adjust keyboard type as needed
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  Widget _buildVoucherSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Voucher Code',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: ColorManager.blue,
              ),
            ),
            GestureDetector(
              onTap: () {
                // Handle Cancel
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            decoration: InputDecoration(
              hintText: '---',
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              border: InputBorder.none,
              suffixIcon: TextButton(
                onPressed: () {
                  // Handle submit Code
                },
                child: const Text(
                  'submit Code',
                  style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSummary() {
    return Column(
      children: [
        _buildSummaryRow('Monthly Subscription Fees', '500 SAR', Colors.black87),
        const SizedBox(height: 10),
        _buildSummaryRow('Voucher Discount', '-100 SAR', Colors.black),
        Divider(height: 30, thickness: 0.7, color: ColorManager.darkGray),
        _buildSummaryRow('Total Subscription Fees', '400 SAR', Colors.black, isBold: true),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, Color valueColor, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            color: Colors.black87,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            color: ColorManager.black,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildPayNowButton() {
    return Center(
      child: ElevatedButton(
        onPressed: _canSubscribe ? _createSubscription : null, // Disable if _canSubscribe is false
        style: ElevatedButton.styleFrom(
          backgroundColor: _canSubscribe ? Colors.blue : Colors.grey, // Change color when disabled
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 15),
        ),
        child: const Text(
          'Subscribe',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // Method to handle file picking
  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      setState(() {
        _uploadedFileName = result.files.single.name;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('File selected: $_uploadedFileName')),
      );
      _checkFormValidity(); // Call after state change
      // You can also access the file path: result.files.single.path
    } else {
      // User canceled the picker
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File picking canceled.')),
      );
    }
  }
}