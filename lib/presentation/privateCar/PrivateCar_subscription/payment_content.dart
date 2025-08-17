// payment_content.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../../resources/color_manager.dart';
import '../Subscription_private_car_package/API_service.dart';


class PrivateCarPaymentContent extends StatefulWidget {
  final void Function(String subscriptionId) onPayNow;
  final String pickUpID;
  final String dropOffID;
  final String pickUpAddress;
  final double pickUpLat;
  final double pickUpLng;
  final String dropOffAddress;
  final double dropOffLat;
  final double dropOffLng;
  final String pickUpTime;
  final String dropOffTime;
  final List<String> selectedDaysOfWeek;
  final int packageId;

  const PrivateCarPaymentContent({
    super.key,
    required this.pickUpID,
    required this.dropOffID,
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
    this.packageId = 1,
  });

  @override
  State<PrivateCarPaymentContent> createState() => _PrivateCarPaymentContentState();
}

class _PrivateCarPaymentContentState extends State<PrivateCarPaymentContent> {
  bool? _isOnlinePaymentSelected;
  String _uploadedFileName = '';
  final TextEditingController _voucherCodeController = TextEditingController();
  final ApiServiceDetails _apiService = ApiServiceDetails();

  double _voucherDiscountAmount = 0.0;
  final double _monthlySubscriptionFees = 500.0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _voucherCodeController.dispose();
    super.dispose();
  }

  // This method is now properly called with the returned values
  void _updateVoucherDiscount(double amount, String type) {
    setState(() {
      _voucherDiscountAmount = amount;
    });
  }

  void _clearVoucherDiscount() {
    setState(() {
      _voucherDiscountAmount = 0.0;
    });
  }

  // The _applyVoucher method now correctly calls the modified applyVoucher from ApiServiceDetails
  Future<void> _applyVoucher(BuildContext context, String code) async {
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a voucher code.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _apiService.applyVoucher(context, code);
      // The response is now a Map<String, dynamic> containing 'amount' and 'type'
      _updateVoucherDiscount(response['amount'], response['type']);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Voucher applied successfully! Discount: ${response['amount']} SAR')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to apply voucher: ${e.toString()}')),
      );
      _clearVoucherDiscount();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }


  // The _handleSubscribePressed method now correctly calls the modified subscribeToService from ApiServiceDetails
  void _handleSubscribePressed() async {
    if (_isOnlinePaymentSelected == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method.')),
      );
      return;
    }

    final double totalAmount = _monthlySubscriptionFees - _voucherDiscountAmount;
    final String paymentMethod = _isOnlinePaymentSelected! ? 'online' : 'wire_transfer';

    String formatTime(String time) {
      if (time.isEmpty) return "00:00:00";
      if (time.length == 8 && time.split(':').length == 3) return time;
      if (time.length == 5 && time.split(':').length == 2) return "$time:00";
      return "00:00:00";
    }

    final String formattedPickUpTime = formatTime(widget.pickUpTime);
    final String formattedDropOffTime = formatTime(widget.dropOffTime);

    final List<Map<String, dynamic>> addresses = [
      {widget.pickUpID: formattedPickUpTime},
      {widget.dropOffID: formattedDropOffTime},
    ];

    final List<String> schedule = widget.selectedDaysOfWeek;

    setState(() {
      _isLoading = true;
    });

    try {
      final String newSubscriptionId = await _apiService.subscribeToService(
        context,
        totalAmount,
        paymentMethod,
        widget.packageId,
        addresses,
        schedule,
        _voucherDiscountAmount,
      );
      widget.onPayNow(newSubscriptionId);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Subscription failed: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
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
            if (_isOnlinePaymentSelected == false) _buildWireTransferForm(),
          ],
        ),
      ],
    );
  }

  Widget _buildOnlinePaymentForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
        _buildInfoRow('Bank_Name'.tr(), 'Bank QNB'),
        const SizedBox(height: 15),
        _buildInfoRow('Account_No'.tr(), '0123456789012345'),
        const SizedBox(height: 15),
        _buildInfoRow('IBAN_No', '0123456789012345'),
        const SizedBox(height: 15),
        _buildInfoRow('Swift_Code', '0123456789012345'),
        const SizedBox(height: 20),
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
            controller: TextEditingController(text: _uploadedFileName),
            decoration: InputDecoration(
              hintText: '--',
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              border: InputBorder.none,
              suffixIcon: IconButton(
                icon: Icon(Icons.cloud_upload_outlined, color: Colors.grey),
                onPressed: _pickFile,
              ),
            ),
            readOnly: true,
            style: const TextStyle(fontSize: 14),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Leave_Comment'.tr(),
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        const SizedBox(height: 5),
        Container(
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: const TextField(
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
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
              } else if (suffixIcon == Icons.keyboard_arrow_down) {
                // Implement bank selection dropdown
              }
            },
          )
              : null,
        ),
        keyboardType: TextInputType.text,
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
                _clearVoucherDiscount();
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
                onPressed: _isLoading ? null : () => _applyVoucher(context, _voucherCodeController.text),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.blue)
                    : Text(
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
        onPressed: _isLoading ? null : _handleSubscribePressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 15),
        ),
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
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

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      setState(() {
        _uploadedFileName = result.files.single.name;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('File selected: $_uploadedFileName')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File picking canceled.')),
      );
    }
  }
}