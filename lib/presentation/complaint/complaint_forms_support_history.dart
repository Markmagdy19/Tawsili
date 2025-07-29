import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/complaint/curves&edges.dart';
// import 'package:tawsilii/presentation/complaint/curves&edges.dart'; // Uncomment if needed
import 'package:tawsilii/presentation/privateCar/Subscription_private_car_package/cancelled_subscription/cancelled_subscription_details.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';

import '../chat/chat_Response/chat_Screen_History.dart';
import 'complaint_details/complain_details.dart';


class ComplaintFormSupportScreenHistory extends StatefulWidget {
  const ComplaintFormSupportScreenHistory({super.key});

  @override
  State<ComplaintFormSupportScreenHistory> createState() => _ComplaintFormSupportScreenHistoryState();
}

class _ComplaintFormSupportScreenHistoryState extends State<ComplaintFormSupportScreenHistory> {
  int _selectedIndex = 0; // Default to 'Complaint Forms' tab
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (_selectedIndex == index) {
      return; // Do nothing if the same tab is tapped
    }

    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:ColorManager.BlueNotification,

      body: Column(
        children: [
          HeaderSection(
            selectedIndex: _selectedIndex,
            onTabTapped: _onTabTapped,
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.all(20),
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                children: [
                  // Page for Complaint Forms
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 30),
                        SubscriptionTile(
                          title: "Private Car Plan # 1",
                          id: "12KH769U",
                          isCancelled: false,
                          selectedIndex: _selectedIndex, // Pass selectedIndex
                        ),
                        SubscriptionTile(
                          title: "Private Car Plan # 2",
                          id: "04BK0768U",
                          isCancelled: false,
                          selectedIndex: _selectedIndex, // Pass selectedIndex
                        ),
                      ],
                    ),
                  ),
                  // Page for Chat History
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 30),
                        ...List.generate(7, (index) =>
                            SubscriptionTile(
                              title: "Private Car Plan # ${index + 1}",
                              id: "04BK0768U",
                              isCancelled: true,
                              selectedIndex: _selectedIndex, // Pass selectedIndex
                            )
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderSection extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabTapped;

  const HeaderSection({
    super.key,
    required this.selectedIndex,
    required this.onTabTapped,
  });

  @override
  Widget build(BuildContext context) {
    const double headerHeight = 200.0;
    return SizedBox(
      height: headerHeight,
      child: Stack(
        children: [
          CustomPaint(
            size: Size(MediaQuery.of(context).size.width, headerHeight),
            painter: HeaderCurvePainter(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15.0, 30.0, 42.0, 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.black,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Support History',
                      style: TextStyle(
                        color: ColorManager.darkGray,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Add the "Help & Support." text if desired, based on the complaint.dart structure
                // const Padding(
                //   padding: EdgeInsets.only(left: 20.0),
                //   child: Text(
                //     'Help & Support.',
                //     style: TextStyle(color: Colors.black, fontSize: 13),
                //   ),
                // ),
              ],
            ),
          ),
          Positioned(
            left:20,
            right: 17,
            bottom: 0,
            child: SizedBox(
              height: 50, // Adjusted height to match complaint.dart
              child: Row(
                mainAxisAlignment: selectedIndex == 1
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (selectedIndex == 0)
                    SizedBox(
                      width: MediaQuery.of(context).size.width  * 0.5,
                      child: _buildTab(
                        isSelected: true,
                        onTap: () => onTabTapped(0),
                        iconPath: 'assets/images/png/file-dislike.png',
                        // label: 'Complaint ',
                        boldLabel: 'Complaint',
                        selectedColor: ColorManager.blue,
                      ),
                    )
                  else
                    Expanded(
                      child: _buildTab(
                        isSelected: false,
                        onTap: () => onTabTapped(0),
                        iconPath: 'assets/images/png/file-dislike.png',
                        // label: 'Complaint ',
                        boldLabel: 'Complaint',
                        selectedColor: ColorManager.blue,
                      ),
                    ),
                  const SizedBox(width: 0),
                  if (selectedIndex == 1)
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.5,
                      child: _buildTab(
                        isSelected: true,
                        onTap: () => onTabTapped(1),
                        iconPath: 'assets/images/png/brand-hipchat.png',
                        label: ' ',
                        boldLabel: 'Chat',
                        selectedColor: ColorManager.blue,
                      ),
                    )
                  else
                    Expanded(
                      child: _buildTab(
                        isSelected: false,
                        onTap: () => onTabTapped(1),
                        iconPath: 'assets/images/png/brand-hipchat.png',
                        label: ' ',
                        boldLabel: 'Chat',
                        selectedColor: ColorManager.blue,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(
      {required bool isSelected,
        required VoidCallback onTap,
        required String iconPath,
        String label = '', // Added default empty string to match complaint.dart
        required String boldLabel,
        required Color selectedColor, // Added selectedColor parameter
      }) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: isSelected
            ? TCustomIndicatorPainter()
            : TSelectedCategoryPainter(isCategorySelected: isSelected),
        child: SizedBox(
          height: 70, // Adjusted height to match complaint.dart
          child: isSelected
              ? Padding(
            padding: const EdgeInsets.only(left: 40.0,top: 8,right: 10.0), // Adjusted padding to match complaint.dart
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center, // Changed to center
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 0.0),
                  child: Image.asset(iconPath,
                      color: isSelected ? selectedColor : Colors.black,
                      width: 40,
                      height: 40),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: label, style: TextStyle(fontSize: 16, // Font size 16 for selected
                            color: isSelected ? selectedColor : Colors
                                .black)),
                        TextSpan(text: boldLabel, style: TextStyle(fontSize: 16, // Font size 16 for selected
                            fontWeight: FontWeight.bold,
                            color: isSelected ? selectedColor : Colors
                                .black)),
                      ],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )
              : Padding(
            padding: const EdgeInsets.only(right: 30.0,left:15 ), // Adjusted padding to match complaint.dart
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center, // Changed to center
              children: [
                Image.asset(iconPath,
                    color: isSelected ? selectedColor : Colors.black,
                    width: 40,
                    height: 40),
                const SizedBox(width: 4),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: label,
                          style: TextStyle(fontSize: 14, // Font size 14 for unselected
                              color: isSelected ? selectedColor : Colors
                                  .black)),
                      TextSpan(text: boldLabel,
                          style: TextStyle(fontSize: 14, // Font size 14 for unselected
                              fontWeight: FontWeight.bold,
                              color: isSelected ? selectedColor : Colors
                                  .black)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SubscriptionTile extends StatefulWidget {
  final String title;
  final String id;
  final bool isCancelled;
  final int selectedIndex; // Added this line

  const SubscriptionTile({
    super.key,
    required this.title,
    required this.id,
    this.isCancelled = false,
    required this.selectedIndex, // Added this line
  });

  @override
  State<SubscriptionTile> createState() => _SubscriptionTileState();
}

class _SubscriptionTileState extends State<SubscriptionTile> {
  bool _isTapped = false;

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    Color iconColor;

    if (_isTapped) {
      backgroundColor = ColorManager.lightBlueBackground;
      textColor = Colors.black;
      iconColor = Colors.white;
    } else if (widget.isCancelled) {
      backgroundColor =ColorManager.lightBlueBackground;
      textColor = Colors.black;
      iconColor = Colors.white;
    } else {
      backgroundColor =  ColorManager.lightBlueBackground;
      textColor = Colors.black;
      iconColor = Colors.white;
    }

    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _isTapped = true;
        });
      },
      onTapUp: (_) {
        setState(() {
          _isTapped = false;
        });

        // Conditional navigation based on selectedIndex
        if (widget.selectedIndex == 1) { // If 'Chat' tab is selected
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ChatScreen(), // Navigate to ChatScreen
            ),
          );
        } else { // Otherwise, navigate to CancelledSubscriptionDetailsScreen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>  CancelledSubscriptionDetailsScreen(subscriptionId: widget.id,),
            ),
          );
        }
      },
      onTapCancel: () {
        setState(() {
          _isTapped = false;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: ListTile(
          title: Text(
            widget.title,
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
          ),
          subtitle: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Subscription ID Number"),
              Text(
                widget.id,
                style: TextStyle(color: ColorManager.darkGray, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          trailing: Icon(Icons.chevron_right, color: ColorManager.darkGray),
          isThreeLine: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        ),
      ),
    );
  }
}





