import 'package:flutter/material.dart';

class PaymentContent extends StatefulWidget {
  final VoidCallback onPayNow;

  const PaymentContent({Key? key, required this.onPayNow}) : super(key: key);

  @override
  State<PaymentContent> createState() => _PaymentContentState();
}

class _PaymentContentState extends State<PaymentContent> {
  // Assuming these are for a radio button group
  bool _isOnlinePaymentSelected = true; // Default to Online Payment

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPaymentMethodSelector(),
        const SizedBox(height: 15),
        // Conditionally display the relevant payment form
        if (_isOnlinePaymentSelected)
          _buildOnlinePaymentForm()
        else
          _buildWireTransferForm(), // New Wire Transfer form
        const SizedBox(height: 20),
        _buildVoucherSection(),
        const SizedBox(height: 20),
        _buildPaymentSummary(),
        const SizedBox(height: 30),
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Online Payment',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _isOnlinePaymentSelected ? Colors.blue : Colors.black87,
              ),
            ),
            Radio<bool>(
              value: true,
              groupValue: _isOnlinePaymentSelected,
              onChanged: (bool? value) {
                setState(() {
                  _isOnlinePaymentSelected = value!;
                });
              },
              activeColor: Colors.blue,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Wire Transfer',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: !_isOnlinePaymentSelected ? Colors.blue : Colors.black87,
              ),
            ),
            Radio<bool>(
              value: false,
              groupValue: _isOnlinePaymentSelected,
              onChanged: (bool? value) {
                setState(() {
                  _isOnlinePaymentSelected = value!;
                });
              },
              activeColor: Colors.blue,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOnlinePaymentForm() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildInputField(hintText: 'Name on card'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInputField(hintText: 'Surname on card'),
            ),
          ],
        ),
        const SizedBox(height: 15),
        _buildInputField(
          hintText: '1789 9365 0012 8964',
          suffixIcon: Icons.credit_card,
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _buildInputField(hintText: 'MM'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInputField(hintText: 'YY'),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInputField(hintText: 'CVV'),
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
        _buildInputField(
          hintText: 'Select Bank Name',
          suffixIcon: Icons.keyboard_arrow_down, // Dropdown arrow
        ),
        const SizedBox(height: 15),
        _buildInputField(
          hintText: 'Account Number',
          suffixIcon: Icons.copy, // Copy icon
        ),
        const SizedBox(height: 15),
        _buildInputField(
          hintText: 'IBAN Number',
          suffixIcon: Icons.copy, // Copy icon
        ),
        const SizedBox(height: 15),
        _buildInputField(
          hintText: 'Swift Code',
          suffixIcon: Icons.copy, // Copy icon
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
              // Implement copy to clipboard or dropdown logic here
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
            const Text(
              'Voucher Code',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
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
        _buildSummaryRow('Monthly Subscription Fees', '500 SR', Colors.black87),
        const SizedBox(height: 10),
        _buildSummaryRow('Voucher Discount', '-0 SR', Colors.black),
        const Divider(height: 30, thickness: 1, color: Colors.black),
        _buildSummaryRow('Total Subscription Fees', '500 SR', Colors.black, isBold: true),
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
            color: valueColor,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildPayNowButton() {
    return Center(
      child: ElevatedButton(
        onPressed: widget.onPayNow, // Use the provided callback
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 15),
        ),
        child: const Text(
          'Pay now',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}