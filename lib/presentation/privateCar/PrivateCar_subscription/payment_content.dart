import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart'; // Import file_picker

import '../../resources/color_manager.dart';
import '../API/api_service.dart';

class PrivateCarPaymentContent extends StatefulWidget {
  final VoidCallback onPayNow;
  // New parameters to receive from SubscriptionPlanPrivateCarContent
  final String pickUpAddress;
  final double pickUpLat;
  final double pickUpLng;
  final String dropOffAddress;
  final double dropOffLat;
  final double dropOffLng;
  final String pickUpTime;
  final String dropOffTime;
  final List<String> selectedDaysOfWeek;
  final int packageId; // Assuming packageId is passed from previous screen or is fixed for this plan

  const PrivateCarPaymentContent({
    Key? key,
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
    this.packageId = 1, // Default or pass an actual package ID
  }) : super(key: key);

  @override
  State<PrivateCarPaymentContent> createState() => _PrivateCarPaymentContentState();
}

class _PrivateCarPaymentContentState extends State<PrivateCarPaymentContent> {
  bool? _isOnlinePaymentSelected;
  String _uploadedFileName = '';
  final TextEditingController _voucherCodeController = TextEditingController();

  // State variables for voucher discount
  double _voucherDiscountAmount = 0.0;
  String _voucherDiscountType = '';

  // Placeholder for monthly subscription fees
  final double _monthlySubscriptionFees = 500.0;

  @override
  void dispose() {
    _voucherCodeController.dispose();
    super.dispose();
  }

  // Method to update voucher discount (called after API success)
  void _updateVoucherDiscount(double amount, String type) {
    setState(() {
      _voucherDiscountAmount = amount;
      _voucherDiscountType = type;
    });
  }

  // Method to clear voucher discount
  void _clearVoucherDiscount() {
    setState(() {
      _voucherDiscountAmount = 0.0;
      _voucherDiscountType = '';
    });
  }

  // New method to handle subscribe button press and API call
  void _handleSubscribePressed() async {
    final double totalAmount = _monthlySubscriptionFees - _voucherDiscountAmount;
    final String paymentMethod;
    if (_isOnlinePaymentSelected == true) {
      paymentMethod = 'online';
    } else if (_isOnlinePaymentSelected == false) {
      paymentMethod = 'wire_transfer';
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method.')),
      );
      return;
    }

    // Construct the addresses list as required by subscribeToService
    final List<Map<String, dynamic>> addresses = [
      {
        "id": 1, // Assuming fixed IDs for pick-up/drop-off or retrieve from a source
        "address": widget.pickUpAddress,
        "lat": widget.pickUpLat,
        "lng": widget.pickUpLng,
      },
      {
        "id": 2, // Assuming fixed IDs for pick-up/drop-off
        "address": widget.dropOffAddress,
        "lat": widget.dropOffLat,
        "lng": widget.dropOffLng,
      },
    ];

    // Construct the schedule list. The requirement was "array of strings" like ["08:30:00", "18:00:00"]
    final List<String> schedule = [
      widget.pickUpTime,
      widget.dropOffTime,
    ];

    // Call the subscribe API from api_service.dart
    await subscribeToService(
      context,
      totalAmount,
      paymentMethod,
      widget.packageId, // Pass packageId
      addresses,      // Pass constructed addresses
      schedule,       // Pass constructed schedule
      _voucherDiscountAmount, // Pass discount
    );

    widget.onPayNow();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'All_transactions_are_secure_and_encrypted'.tr(),
          style: TextStyle(color: ColorManager.darkGray, fontSize: 12),
        ),
        const SizedBox(height: 30),
        _buildVoucherSection(context),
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
        _buildPaymentMethodSelector(),
        const SizedBox(height: 40),
        _buildPayNowButton(),
      ],
    );
  }

  Widget _buildPaymentMethodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose_your_payment_method'.tr(),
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
                  'Online_Payment'.tr(),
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
            if (_isOnlinePaymentSelected == true) _buildOnlinePaymentForm(),
          ],
        ),
        const SizedBox(height: 15),
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Wire_Transfer'.tr(),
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
                    'First_name',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                  ),
                  const SizedBox(height: 5),
                  _buildInputField(hintText: 'Name_on_card'.tr()),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Surname'.tr(),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                  ),
                  const SizedBox(height: 5),
                  _buildInputField(hintText: 'Surname_on_card'.tr()),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text(
          'Card_Number'.tr(),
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
                  Text(
                    'MM'.tr(),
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
                  Text(
                    'YY'.tr(),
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
        _buildInfoRow('Bank_Name'.tr(), 'Bank QNB'),
        const SizedBox(height: 15),
        // Account No.
        _buildInfoRow('Account_No'.tr(), '0123456789012345'),
        const SizedBox(height: 15),
        // IBAN No.
        _buildInfoRow('IBAN_No', '0123456789012345'),
        const SizedBox(height: 15),
        // Swift Code
        _buildInfoRow('Swift_Code', '0123456789012345'),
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
        Text(
          'Leave_Comment'.tr(),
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

  Widget _buildVoucherSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Voucher_Code'.tr(),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: ColorManager.blue,
              ),
            ),
            GestureDetector(
              onTap: () {
                _voucherCodeController.clear();
                _clearVoucherDiscount(); // Clear applied voucher discount
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Voucher input cleared and discount removed.')),
                );
              },
              child: Text(
                'Cancel'.tr(),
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
            controller: _voucherCodeController,
            decoration: InputDecoration(
              hintText: '---',
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              border: InputBorder.none,
              suffixIcon: TextButton(
                onPressed: () async {
                  await applyVoucher(context, _voucherCodeController.text, _updateVoucherDiscount);
                },
                child: Text(
                  'submit_Code'.tr(),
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
    double totalSubscriptionFees = _monthlySubscriptionFees - _voucherDiscountAmount;

    return Column(
      children: [
        _buildSummaryRow('Monthly_Subscription_Fees'.tr(), '${_monthlySubscriptionFees.toStringAsFixed(2)} SAR', Colors.black87),
        const SizedBox(height: 10),
        _buildSummaryRow('Voucher_Discount'.tr(), '-${_voucherDiscountAmount.toStringAsFixed(2)} SAR', Colors.black),
        Divider(height: 30, thickness: 0.7, color: ColorManager.darkGray),
        _buildSummaryRow('Total_Subscription_Fees'.tr(), '${totalSubscriptionFees.toStringAsFixed(2)} SAR', Colors.black, isBold: true),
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
        onPressed: _handleSubscribePressed, // Call the new handler method
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 15),
        ),
        child: Text(
          'Subscribe'.tr(),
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