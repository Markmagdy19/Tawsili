import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart'; // Import the dio package

import '../../app/constants.dart';
import '../resources/color_manager.dart'; // Import file_picker


class UniversityBusPaymentContent extends StatefulWidget {
  final VoidCallback onPayNow;

  const UniversityBusPaymentContent({super.key, required this.onPayNow});

  @override
  State<UniversityBusPaymentContent> createState() => _UniversityBusPaymentContentState();
}

class _UniversityBusPaymentContentState extends State<UniversityBusPaymentContent> {

  bool? _isOnlinePaymentSelected;
  String _uploadedFileName = ''; // To store the selected file name

  // Method to call the API and create a subscription
  Future<void> _createSubscription() async {
    final Dio dio = Dio();

    try {
      // Make the GET request
      final Response response = await dio.get('${Constants.baseUrl}/v1/subscription/client/uni_bus');

      // Print the response data
      print('Subscription API Response: ${response.data}');

      // You can also show a success message to the user
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Subscription created successfully! Check console for details.')),
      );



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
                  _buildInputField(hintText: 'Name on card'),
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
                  _buildInputField(hintText: 'Surname on card'),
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
                  _buildInputField(hintText: 'MM'),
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
                  _buildInputField(hintText: 'YY'),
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
                  _buildInputField(hintText: 'CVV'),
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
          child: const TextField(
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

  Widget _buildInputField({String? hintText, IconData? suffixIcon}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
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
        onPressed: _createSubscription, // Call the new API method
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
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
      // You can also access the file path: result.files.single.path
    } else {
      // User canceled the picker
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File picking canceled.')),
      );
    }
  }
}
