import 'package:flutter/material.dart';
import '../../Historical Data & Reports/Historical_data_screen.dart';
import '../../Home/Home_screen.dart';
import '../../Notifications/Notification_screen.dart';
import '../../complaint/support/support_screen.dart';
import '../../profile_setup/profile_setup/profile_side_menu.dart';
import '../Navigation_Bottom/navigation_bottom.dart';


class SuccessfullySubscribedScreen extends StatefulWidget {
  const SuccessfullySubscribedScreen({super.key});

  @override
  State<SuccessfullySubscribedScreen> createState() => _SuccessfullySubscribedScreenState();
}

class _SuccessfullySubscribedScreenState extends State<SuccessfullySubscribedScreen> {
  int _selectedIndex = -1;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Add logic here for what happens when an item is tapped
    // e.g., navigate to a different screen
    switch (index) {
      case 0:
      // Navigate to the Home screen
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
        break;
      case 1:
      // Navigate to the Search screen
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProfileSideMenu()),
        );
        break;
      case 2:
      // Navigate to the Search screen
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => NotificationScreen()),
        );
        break;

      case 3:
      // Navigate to the Search screen
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => SupportPage()),
        );
        break;

      case 4:
      // Navigate to the Search screen
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => HistoricalDataScreen()),
        );
        break;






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
            // Handle back button press
            Navigator.pop(context);
          },
        ),
      ),
      body: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    child: Image.asset('assets/images/png/right.png'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "You are successfully subscribed",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "to university Bus Service Plan#1",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 80),
                  SizedBox(
                    width: 266,
                    height: 60,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1976D2),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        // Handle button press
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text(
                            "Check plan Summary",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 26,
            left: 0,
            right: 0,
            child: NavigationBottom(
              selectedIndex: _selectedIndex,
              onItemTapped: _onItemTapped,
            ),
          ),
        ],
      ),
    );
  }
}