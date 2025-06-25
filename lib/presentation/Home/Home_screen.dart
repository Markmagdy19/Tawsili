import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/user.dart';
import '../Historical Data & Reports/Historical_data_screen.dart';
import '../Notifications/Notification_screen.dart';
import '../base/Navigation_Bottom/navigation_bottom.dart';
import '../privateCar/PrivateCar_subscription/private_car.dart';
import '../privateCar/Subscription_private_car_package/subscription_screen.dart';
import '../profile_setup/profile_setup/profile_side_menu.dart';
import '../resources/color_manager.dart';
import '../resources/routes_manager.dart';
import 'package:tawsilii/presentation/profile_setup/welcome_profile/api_service.dart';
import '../support/support_screen.dart';
import '../university_bus/package_selection.dart';
import 'Api_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;
  late List<Widget> _widgetOptions;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProfileAsyncValue = ref.watch(userProfileProvider);

    _widgetOptions = <Widget>[
      _HomeScreenContent(
        userProfileAsyncValue: userProfileAsyncValue,
      ),
      const ProfileSideMenu(),
      const NotificationScreen(),
      const SupportPage(),
      const HistoricalDataScreen(),
    ];

    return Scaffold(
      backgroundColor: ColorManager.white,
      drawer: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: const ProfileSideMenu(),
      ),
      body: _widgetOptions[_selectedIndex],
      bottomNavigationBar: NavigationBottom(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
      extendBody: true,
    );
  }
}

class _HomeScreenContent extends ConsumerStatefulWidget {
  final AsyncValue<User> userProfileAsyncValue;

  const _HomeScreenContent({Key? key, required this.userProfileAsyncValue})
      : super(key: key);

  @override
  ConsumerState<_HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends ConsumerState<_HomeScreenContent> {
  bool _showTawsiliOffer = true;

  @override
  Widget build(BuildContext context) {
    final subscribedPackagesAsyncValue = ref.watch(subscribedPackagesProvider);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(widget.userProfileAsyncValue),
          const SizedBox(height: 20.0),
          if (_showTawsiliOffer)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.0),
              child: SizedBox(
                width: double.infinity,
                height: 145,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: ColorManager.lightBlue1,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tawsili Offers you\na list of services for your convenience!',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C3E50),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'You can easily Subscribe to a service or two, if you\'re\nboth an Employee and a Parent.',
                            style: TextStyle(
                              fontSize: 13,
                              color: ColorManager.darkGray,
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        bottom: 70,
                        right: -6,
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.black),
                          onPressed: () {
                            setState(() {
                              _showTawsiliOffer = false;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 30),
          _buildServicesSection(subscribedPackagesAsyncValue),
        ],
      ),
    );
  }

  Widget _buildHeader(AsyncValue<User> userProfileAsyncValue) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0, left: 20.0, right: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Builder(
            builder: (context) => GestureDetector(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: Row(
                children: [
                  userProfileAsyncValue.when(
                    data: (user) => Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.blue,
                          width: 2.0,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 30,
                        backgroundImage: user.profilePictureUrl != null &&
                            user.profilePictureUrl!.isNotEmpty
                            ? NetworkImage(user.profilePictureUrl!)
                            : const AssetImage(
                          'assets/images/png/profile_pic.png',
                        ) as ImageProvider,
                      ),
                    ),
                    loading: () => Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.blue,
                          width: 2.0,
                        ),
                      ),
                      child: const CircleAvatar(
                        radius: 30,
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (err, stack) => Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.blue,
                          width: 5.0,
                        ),
                      ),
                      child: const CircleAvatar(
                        radius: 30,
                        backgroundImage:
                        AssetImage('assets/images/png/profile_pic.png'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15.0),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hello,',
                        style: TextStyle(fontSize: 25, color: Colors.black),
                      ),
                      userProfileAsyncValue.when(
                        data: (user) => Text(
                          user.first_name ?? 'User Name',
                          style: const TextStyle(
                            fontSize: 25,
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
                            fontSize: 25,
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

  Widget _buildServicesSection(AsyncValue<int> subscribedPackagesAsyncValue) {
    return Padding(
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
          _buildServiceCard(
              'Private Car', 'Employees', subscribedPackagesAsyncValue),
          const SizedBox(height: 15.0),
          _buildServiceCard('University Bus', 'Students', null),
        ],
      ),
    );
  }

  Widget _buildServiceCard(
      String title,
      String subtitle,
      AsyncValue<int>? subscribedPackagesAsyncValue,
      ) {
    return GestureDetector(
      onTap: () {
        if (title == 'Private Car') {
          subscribedPackagesAsyncValue?.when(
            data: (count) {
              if (count > 0) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SubscriptionScreen(),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PrivateCarServiceScreen(),
                  ),
                );
              }
            },
            loading: () =>
                debugPrint('Loading subscription count, tap ignored.'),
            error: (err, stack) {
              debugPrint(
                  'Error loading subscription count: $err. Redirecting...');
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SubscriptionScreen(),
                ),
              );
            },
          );
        } else if (title == 'University Bus') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const PackageSelectionScreen(),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 25.0),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(15.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: ColorManager.black,
              ),
            ),
            Row(
              children: [
                if (title == 'Private Car' &&
                    subscribedPackagesAsyncValue != null)
                  subscribedPackagesAsyncValue.when(
                    data: (count) => Text(
                      '$count Active Subscriptions',
                      style: TextStyle(
                        fontSize: 14,
                        color: ColorManager.blue,
                        fontWeight: FontWeight.w700,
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
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.red,
                      ),
                    ),
                  )
                else if (title == 'University Bus')
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: ColorManager.darkGray,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                const SizedBox(width: 5.0),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.black,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
