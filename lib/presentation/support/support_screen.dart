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
        titleSpacing: 0, // Remove default title spacing
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Support',
              style: TextStyle(
                color: Colors.black,
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              'How we can help you.',
              style: TextStyle(
                color: Colors.blue[600],
                fontSize: 14.0,
              ),
            ),
          ],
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
    required String imagePath, // Changed from IconData to String for image path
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
              width: 28.0, // Set the desired width for your image
              height: 28.0, // Set the desired height for your image
               color: Colors.black,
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
            const Icon(Icons.arrow_forward_ios, size: 16.0, color: Colors.grey), // Arrow icon
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1, // Height of the divider line
      thickness: 1, // Thickness of the divider line
      color: Colors.grey, // Color of the divider line
    );
  }
}