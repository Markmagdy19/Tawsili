import 'package:flutter/material.dart';
import '../Home/Home_screen.dart';
import '../customer_service/customer_service_screen.dart';
import '../personal_data/personal_data_screen.dart';
class NavigationBottom extends StatefulWidget {
  const NavigationBottom({super.key});

  @override
  _NavigationBottomState createState() => _NavigationBottomState();
}

class _NavigationBottomState extends State<NavigationBottom> {
  int _selectedIndex = 0;


  final List<String> _iconImagePaths = [
    'assets/images/png/home.png', // Make sure these paths are correct
    'assets/images/png/person_icon.png',
    'assets/images/png/notification.png',
    'assets/images/png/brand-hipchat.png',
    'assets/images/png/list-search.png',
  ];

  static const List<Widget> _widgetOptions = <Widget>[
     HomeScreen() ,
     PersonalDataScreen(),
    /// NotificationScreen(message:,),
     CustomerServiceScreen(),

  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Custom Bottom Navigation Bar'),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: Container(
        height: 72.0, // Height of the navigation bar
        width: 324,
        margin: EdgeInsets.only(left: 54, right: 54, bottom: 26), // Margin from edges
        decoration: BoxDecoration(
          color: Colors.black87, // Dark background color
          borderRadius: BorderRadius.circular(30.0), // Rounded corners
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_iconImagePaths.length, (index) {
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedIndex = index;
                });
              },
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: _selectedIndex == index
                    ? EdgeInsets.all(16) // Increased padding for a larger circle
                    : EdgeInsets.symmetric(horizontal: 8, vertical: 0), // Original padding for unselected
                decoration: _selectedIndex == index
                    ? BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                )
                    : null,
                child: Image.asset(
                  _iconImagePaths[index],
                  color: _selectedIndex == index ? Colors.blue : Colors.white, // White for selected, lighter white for unselected
                  width: 26,
                  height: 26,
                ),
              ),
            );
          }),
        ),
      ),
      extendBody: true, // This is crucial to allow the body to extend behind the floating bottom bar
    );
  }
}