// lib/common_widgets/common_header.dart
import 'package:flutter/material.dart';
import '../chat/chat_screen.dart';
import '../complaint/complaint.dart'; // Import the ComplaintSupportScreen

class CommonHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final String selectedTab; // 'complaint' or 'chat'
  final VoidCallback? onBackButtonPressed;

  const CommonHeader({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.selectedTab,
    this.onBackButtonPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Determine colors based on selectedTab
    final Color complaintBgColor =
    selectedTab == 'complaint' ? Color(0xFFBBDEFB) : Color(0xFFE3F2FD);
    final Color complaintTextColor =
    selectedTab == 'complaint' ? Color(0xFF1976D2) : Color(0xFF42A5F5);
    final Color complaintIconColor =
    selectedTab == 'complaint' ? Color(0xFF1976D2) : Color(0xFF42A5F5);


    final Color chatBgColor =
    selectedTab == 'chat' ? Color(0xFFBBDEFB) : Color(0xFFE3F2FD);
    final Color chatTextColor =
    selectedTab == 'chat' ? Color(0xFF1976D2) : Color(0xFF42A5F5);
    final Color chatIconColor =
    selectedTab == 'chat' ? Color(0xFF1976D2) : Color(0xFF42A5F5);


    return Container(
      height: preferredSize.height,
      child: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE0F7FA), Color(0xFFBBDEFB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 40,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 40.0, 16.0, 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios, color: Colors.black),
                      onPressed: onBackButtonPressed ?? () => Navigator.pop(context),
                    ),
                    SizedBox(width: 8),
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ),
                Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (selectedTab != 'complaint') {
                            Navigator.pushReplacement( // Use pushReplacement to avoid stacking
                              context,
                              MaterialPageRoute(
                                builder: (context) => ComplaintSupportScreen(),
                              ),
                            );
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: complaintBgColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.description, color: complaintIconColor),
                              SizedBox(width: 8),
                              Text(
                                'Submit a Complaint',
                                style: TextStyle(
                                  color: complaintTextColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (selectedTab != 'chat') {
                            Navigator.pushReplacement( // Use pushReplacement to avoid stacking
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatScreen(),
                              ),
                            );
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: chatBgColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.chat_bubble, color: chatIconColor),
                              SizedBox(width: 8),
                              Text(
                                'Chat',
                                style: TextStyle(
                                  color: chatTextColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(200); // Set to your desired height
}