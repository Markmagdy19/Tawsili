import 'package:flutter/material.dart';
import '../../complaint/test.dart';
import '../../resources/color_manager.dart';
import 'active_subscriptions.dart';
import 'cancelled_subscription/cancelled_subscription.dart';



class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _showSubscriptionBanner = true;
  int selectedIndex = 0;
  int currentIndex = 0;

  void onItemTapped(int index) {
    if (selectedIndex == index) return;
    setState(() {
      selectedIndex = index; // Update the selected tab index
    });

    if (index == 0) {
      // No navigation needed if staying on the same screen (Active Subscriptions)
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => CancelledSubscriptionScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FF),
      body: Column(
        children: [
          HeaderSection(
            showSubscriptionBanner: _showSubscriptionBanner,
            onCloseBanner: () {
              setState(() {
                _showSubscriptionBanner = false; // Hide the banner when close is tapped
              });
            },
            selectedIndex: selectedIndex, // Pass selected index to HeaderSection
            onTabTapped: (index) {
              // Call onItemTapped here to handle navigation and state update
              onItemTapped(index);
            },
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20), // Add spacing for the tabs from the curved edge
                  const Text(
                    "Here you can view\nYour subscription details & Manage your Rides.",
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 20),
                  SubscriptionTile(
                    title: "Private Car Plan # 1",
                    id: "12KH769U",
                  ),
                  SubscriptionTile(
                    title: "Private Car Plan # 2",
                    id: "04BK0768U",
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
  final bool showSubscriptionBanner;
  final VoidCallback onCloseBanner;
  final int selectedIndex; // Added for tab selection
  final ValueChanged<int> onTabTapped; // Callback for tab tap

  const HeaderSection({
    super.key,
    required this.showSubscriptionBanner,
    required this.onCloseBanner,
    required this.selectedIndex,
    required this.onTabTapped,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    const double headerHeight = 300.0; // Adjusted height to accommodate tabs and banner
    const double tabBarHeight = 63.0;
    const double outerBorderRadius = 70.5;
    const double selectedTabWidth = 311.0; // From complaint_chat_screen.dart

    return SizedBox(
      height: headerHeight,
      child: Stack(
        children: [
          // Background gradient
          Container(
            padding: const EdgeInsets.fromLTRB(16, 50, 16, 20),
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFEEF6FF), Color(0xFF1877F2)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Private Car Service',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 25,
                        color: ColorManager.darkGray,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (showSubscriptionBanner)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: ColorManager.lightBlueBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check, color: ColorManager.blue, size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "You're currently subscribed to 2 monthly Plans.",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: ColorManager.blue,
                                  fontSize: 18,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "You'll be notified on the upcoming renewal date for each subscription.",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: ColorManager.darkGray,
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: onCloseBanner,
                          child: const Icon(Icons.close, color: Colors.black54, size: 20),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          Positioned(
            left: -20,
            right: 20,
            bottom: -13, // Adjusted to align correctly with the design
            child: Container(
              height: tabBarHeight,
              width: screenWidth,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(outerBorderRadius)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (selectedIndex == 0)
                    SizedBox(
                      width: selectedTabWidth,
                      child: _buildTab(
                        isSelected: true,
                        onTap: () => onTabTapped(0),
                        iconPath: 'assets/images/png/recycle.png', // Placeholder, use your asset
                        label: 'Active ',
                        boldLabel: 'Subscriptions',
                      ),
                    )
                  else
                    Expanded(
                      child: _buildTab(
                        isSelected: false,
                        onTap: () => onTabTapped(0),
                        iconPath: 'assets/images/png/recycle.png', // Placeholder, use your asset
                        label: 'Active ',
                        boldLabel: 'Subscriptions',
                      ),
                    ),
                  const SizedBox(width: 0),
                  if (selectedIndex == 1)
                    SizedBox(
                      width: selectedTabWidth,
                      child: _buildTab(
                        isSelected: true,
                        onTap: () => onTabTapped(1),
                        iconPath: 'assets/images/png/cancelled.png', // Placeholder, use your asset
                        label: '',
                        boldLabel: 'Cancelled',
                      ),
                    )
                  else
                    Expanded(
                      child: _buildTab(
                        isSelected: false,
                        onTap: () => onTabTapped(1),
                        iconPath: 'assets/images/png/cancelled.png', // Placeholder, use your asset
                        label: '',
                        boldLabel: 'Cancelled',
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

  Widget _buildTab({required bool isSelected, required VoidCallback onTap, required String iconPath, required String label, required String boldLabel}) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: isSelected ? TCustomIndicatorPainter() : TSelectedCategoryPainter(isSelected: isSelected),
        child: Container(
          height: 63,
          child: isSelected
              ? Padding(
            padding: const EdgeInsets.only(left: 44.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 0.0),
                  child: Image.asset(iconPath, color: isSelected ? ColorManager.blue : Colors.black, width: 40, height: 40),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: label, style: TextStyle(fontSize: 16, color: isSelected ? ColorManager.blue : Colors.black)),
                        TextSpan(text: boldLabel, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isSelected ? ColorManager.blue : Colors.black)),
                      ],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )
              : Padding( // Added Padding only for unselected tabs
            padding: const EdgeInsets.only(right: 70.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(iconPath, color: isSelected ? ColorManager.blue : Colors.black, width: 40, height: 40),
                const SizedBox(width: 4),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: label, style: TextStyle(fontSize: 14, color: isSelected ? ColorManager.blue : Colors.black)),
                      TextSpan(text: boldLabel, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isSelected ? ColorManager.blue : Colors.black)),
                    ],
                  ),
                ),
              ],),

          ),
        ),
      ),
    );
  }
}

class SubscriptionTile extends StatelessWidget {
  final String title;
  final String id;

  const SubscriptionTile({super.key, required this.title, required this.id});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text("Subscription ID Number\n$id"),
      trailing: const Icon(Icons.chevron_right),
      isThreeLine: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ActivePrivateCarSubscription(
              subscriptionTitle: title,
              subscriptionId: id,
            ),
          ),
        );
      },
    );
  }
}