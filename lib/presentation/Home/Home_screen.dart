import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';

import '../../domain/models/user.dart';
import '../Historical Data & Reports/Historical_data_screen.dart';
import '../Notifications/Notification_screen.dart';
import '../base/Navigation_Bottom/navigation_bottom.dart';
import '../customer_service/customer_service_screen.dart';
import '../privateCar/PrivateCar_subscription/private_car.dart';
import '../privateCar/Subscription_private_car_package/subscription_screen.dart';
import '../profile_setup/profile_setup/profile_side_menu.dart';
import '../resources/routes_manager.dart';
import '../resources/strings_manager.dart';
import 'package:tawsilii/presentation/profile_setup/welcome_profile/api_service.dart';
import 'Api_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;
  late List<Widget> _widgetOptions;
  bool _showProfileSideMenuOverlay = false;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _showProfileSideMenuOverlay = false;
    });
  }

  void _toggleProfileSideMenuOverlay(bool show) {
    setState(() {
      _showProfileSideMenuOverlay = show;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProfileAsyncValue = ref.watch(userProfileProvider);

    _widgetOptions = <Widget>[
      _HomeScreenContent(
        userProfileAsyncValue: userProfileAsyncValue,
        onProfileTap: () => _toggleProfileSideMenuOverlay(true),
      ),
      ProfileSideMenu(),
      NotificationScreen(),
      CustomerServiceScreen(),
      HistoricalDataScreen(),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          _widgetOptions[_selectedIndex],

          if (_showProfileSideMenuOverlay) ...[
            // Blur + dark overlay
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                ),
              ),
            ),
            // Fully centered overlay content
            Positioned.fill(
              child: SafeArea(
                child: Opacity(
                  opacity: 0.98,
                  child: ProfileSideMenu(), // Must cover entire screen
                ),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: _showProfileSideMenuOverlay
          ? null
          : NavigationBottom(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
      extendBody: true,
    );
  }
}

class _HomeScreenContent extends ConsumerStatefulWidget {
  final AsyncValue<User> userProfileAsyncValue;
  final VoidCallback onProfileTap; // New callback for profile picture tap

  const _HomeScreenContent({Key? key, required this.userProfileAsyncValue, required this.onProfileTap}) : super(key: key);

  @override
  ConsumerState<_HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends ConsumerState<_HomeScreenContent> {
  bool _showOfferCard = true;

  @override
  Widget build(BuildContext context) {
    // Watch the subscribedPackagesProvider
    final subscribedPackagesAsyncValue = ref.watch(subscribedPackagesProvider);

    return SingleChildScrollView(
      // Removed the Padding widget here to make it full screen
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // This is the moved header content
          _buildHeader(widget.userProfileAsyncValue),
          const SizedBox(height: 20.0), // Spacing after the header
          if (_showOfferCard) ...[
            _buildOfferCard(),
            const SizedBox(height: 20.0),
          ],
          _buildServicesSection(subscribedPackagesAsyncValue), // Pass the subscribed packages data
        ],
      ),
    );
  }

  Widget _buildHeader(AsyncValue<User> userProfileAsyncValue) {
    return Padding( // Added padding back for the header specifically
      padding: const EdgeInsets.only(top: 20.0, left: 20.0, right: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector( // Wrap the profile picture area with GestureDetector
            onTap: widget.onProfileTap, // Call the passed callback on tap
            child: Row(
              children: [
                userProfileAsyncValue.when(
                  data: (user) => CircleAvatar(
                    radius: 30,
                    backgroundImage: user.profilePictureUrl != null && user.profilePictureUrl!.isNotEmpty
                        ? NetworkImage(user.profilePictureUrl!)
                        : const AssetImage('assets/images/png/profile_pic.png')
                    as ImageProvider,
                  ),
                  loading: () => const CircleAvatar(
                      radius: 30, child: CircularProgressIndicator()),
                  error: (err, stack) => const CircleAvatar(
                    radius: 30,
                    backgroundImage:
                    AssetImage('assets/images/png/profile_pic.png'),
                  ),
                ),
                const SizedBox(width: 15.0),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello,',
                      style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                    ),
                    userProfileAsyncValue.when(
                      data: (user) => Text(
                        user.first_name ?? 'User Name',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      loading: () => const Text(
                        'Loading...',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      error: (err, stack) => const Text(
                        'User Name',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Text(
                      'Online',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings, size: 30),
            onPressed: () {
              Navigator.pushNamed(context, Routes.settingsRoute);
            },
          ),
        ],
      ),
    );
  }


  Widget _buildOfferCard() {
    return Padding( // Added padding back for the offer card specifically
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.homeMessage,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 10.0),
                Text(
                  AppStrings.homesubmessage,
                  style: TextStyle(
                    fontSize: 14,
                    color: ColorManager.black,
                  ),
                ),
              ],
            ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _showOfferCard = false;
                  });
                },
                child: Icon(
                  Icons.close,
                  color: Colors.grey[600],
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServicesSection(AsyncValue<int> subscribedPackagesAsyncValue) {
    return Padding( // Added padding back for the services section specifically
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tawsili Services',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15.0),
          // Pass the async value to the service card for Private Car
          _buildServiceCard('Private Car', 'Employees', subscribedPackagesAsyncValue),
          const SizedBox(height: 15.0),
          _buildServiceCard('University Bus', 'Students', null),
        ],
      ),
    );
  }

  Widget _buildServiceCard(String title, String subtitle, AsyncValue<int>? subscribedPackagesAsyncValue) {
    return GestureDetector(
      onTap: () {
        if (title == 'Private Car') {
          subscribedPackagesAsyncValue?.when(
            data: (count) {
              if (count > 0) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SubscriptionScreen()), // Navigate to active subscriptions
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PrivateCarServiceScreen()), // Navigate to subscribe screen
                );
              }
            },
            loading: () {
              // Optionally show a loading indicator or disable the tap
              print('Loading subscription count, tap ignored.');
            },
            error: (err, stack) {
              // Optionally show an error message
              print('Error loading subscription count, tap ignored. Error: $err');
              // Maybe navigate to a generic error screen or subscription screen
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SubscriptionScreen()),
              );
            },
          );
        } else {

        }
      },
      child: Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 20.0, vertical: 25.0),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column( // Use a Column to stack title and package count
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                if (title == 'Private Car' && subscribedPackagesAsyncValue != null)
                  subscribedPackagesAsyncValue.when(
                    data: (count) => Text(
                      '$count Active Subscriptions',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    loading: () => Text(
                      'Loading subscriptions...',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    error: (err, stack) => Text(
                      'Error loading subscriptions',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.red,
                      ),
                    ),
                  ),
              ],
            ),
            Row(
              children: [
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 5.0),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey[600],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
