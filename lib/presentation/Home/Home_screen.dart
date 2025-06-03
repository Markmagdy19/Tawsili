import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';

import '../../domain/models/user.dart';
import '../Navigation_Bottom/navigation_bottom.dart';
import '../customer_service/customer_service_screen.dart';
import '../personal_data/personal_data_screen.dart';
import '../privateCar/privateCar1/PrivateCar_subscription/private_car.dart';
import '../privateCar/privateCar1/Subscription_private_car_package/subscription_screen.dart';
import '../resources/routes_manager.dart';
import '../resources/strings_manager.dart';
import '../settings/settings_page.dart';
import 'package:tawsilii/presentation/profile_setup/welcome_profile/api_service.dart'; // Import api_service

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    _HomeScreenContent(),
    PersonalDataScreen(),
    const Center(
        child: Text('Notifications Screen',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
    CustomerServiceScreen(),
    const Center(
        child: Text('Search Screen',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProfileAsyncValue = ref.watch(
        userProfileProvider); // Watch the provider

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120.0),
        child: Padding(
          padding:
          const EdgeInsets.only(top: 40.0, left: 20.0, right: 20.0),
          child: _buildTopSection(
              userProfileAsyncValue), // Pass the AsyncValue
        ),
      ),
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: NavigationBottom(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
      extendBody: true,
    );
  }

  Widget _buildTopSection(AsyncValue<User> userProfileAsyncValue) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            userProfileAsyncValue.when(

              data: (user) => CircleAvatar(
                radius: 30,
                backgroundImage: user.profilePictureUrl != null
                    ? NetworkImage(
                    user.profilePictureUrl!)
                    : const AssetImage('assets/images/png/profile_pic.png')
                as ImageProvider,
              ),
              loading: () => const CircleAvatar(
                  radius: 30,
                  child:
                  CircularProgressIndicator()), // Loading indicator
              error: (err, stack) => const CircleAvatar(
                radius: 30,
                backgroundImage:
                AssetImage('assets/images/png/profile_pic.png'), // Default image on error
              ),
            ),
            const SizedBox(width: 15.0),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello,',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                ),
                userProfileAsyncValue.when(
                  // Use .when to display the user's name
                  data: (user) => Text(
                    user.first_name ??
                        'User Name', // Display first_name or default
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
                    'User Name', // Default on error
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
        IconButton(
          icon: const Icon(Icons.settings, size: 30),
          onPressed: () {
            Navigator.pushNamed(context, Routes.settingsRoute);
          },
        ),
      ],
    );
  }
}

class _HomeScreenContent extends StatefulWidget {
  const _HomeScreenContent({Key? key}) : super(key: key);

  @override
  State<_HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends State<_HomeScreenContent> {
  bool _showOfferCard = true;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_showOfferCard) ...[
              _buildOfferCard(),
              const SizedBox(height: 20.0),
            ],
            _buildServicesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferCard() {
    return Container(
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
    );
  }

  Widget _buildServicesSection() {
    return Column(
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
        _buildServiceCard('Private Car', 'Employees'),
        const SizedBox(height: 15.0),
        _buildServiceCard('University Bus', 'Students'),
      ],
    );
  }

  Widget _buildServiceCard(String title, String subtitle) {
    return GestureDetector(
      onTap: () {
        print('$title tapped!');
        if (title == 'Private Car') {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => SubscriptionScreen()),
          );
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
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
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