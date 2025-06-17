import 'package:flutter/material.dart';

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white, // White app bar
        elevation: 0, // No shadow
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context); // Handle back button
          },
        ),

        titleSpacing: 0, // Remove default spacing to align content properly
        title: Padding( // Apply padding to the entire title block
          padding: const EdgeInsets.only(left: 16.0), // Adjust this value to match your desired horizontal alignment
          child: Column( // This Column will stack "Support" and "How we can help you."
            crossAxisAlignment: CrossAxisAlignment.start, // Align text to the left
            children: [
              const Text(
                'Support',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 20.0, // Adjusted to match image closer
                  fontWeight: FontWeight.bold, // Using bold for clarity as per image
                  // fontFamily: 'poppins' // Keep if you have Poppins font declared in pubspec.yaml
                ),
              ),
              const SizedBox(height: 4.0), // Small gap between title and subtitle
              Text(
                'How we can help you.', // This text is now under "Support"
                style: TextStyle(
                  color: Colors.blue[600],
                  fontSize: 12.0, // Adjusted to match image closer
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        children: [
          _buildListItem(
            imagePath: 'assets/images/png/Group 625772.png',
            title: 'Support History',
            onTap: () {
              print('Support History tapped');
            },
          ),
          _buildDivider(),
          _buildListItem(
            imagePath: 'assets/images/png/brand-hipchat.png', // Replace with your image path
            title: 'Customer Complaint & Support',
            onTap: () {
              // Handle tap for Customer Complaint & Support
              print('Customer Complaint & Support tapped');
            },
          ),
          _buildDivider(), // Optional: Add more list items and dividers if needed
        ],
      ),
    );
  }

  Widget _buildListItem({
    required String imagePath,
    required String title,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          children: [
            Image.asset(
              imagePath,
              width: 28.0,
              height: 28.0,
              color: Colors.black, // Keep or remove based on your image design
            ),
            const SizedBox(width: 16.0),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18.0,
                  color: Colors.black,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16.0, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey,
    );
  }
}