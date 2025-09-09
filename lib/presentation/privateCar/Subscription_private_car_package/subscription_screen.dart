import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../complaint/curves&edges.dart';
import '../../resources/color_manager.dart';
import '../PrivateCar_subscription/private_car.dart';
import 'active_subscriptions.dart';
import '../API/api-service-time.dart';
import 'cancelled_subscription/cancelled_subscription_details.dart';

class PrivateSubscriptionScreen extends StatefulWidget {
  const PrivateSubscriptionScreen({super.key});

  @override
  State<PrivateSubscriptionScreen> createState() => _PrivateSubscriptionScreenState();
}

class _PrivateSubscriptionScreenState extends State<PrivateSubscriptionScreen> {
  bool _showSubscriptionBanner = true;
  int selectedIndex = 0;
  PageController _pageController = PageController();
  List<dynamic> activeSubscriptions = [];
  List<dynamic> cancelledSubscriptions = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: selectedIndex);
    _fetchSubscriptions();
  }

  Future<void> _fetchSubscriptions() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final apiService = ApiServicesTime(Dio());
      // Fetch active subscriptions (assuming status 1 is for active)
      final activeResponse = await apiService.fetchAllSubscriptions(status: 1);
      // Fetch cancelled subscriptions (assuming status 0 is for cancelled)
      final cancelledResponse = await apiService.fetchAllSubscriptions(status: 0);

      setState(() {
        // Safely access the subscriptions list
        activeSubscriptions = (activeResponse['data']?['subscriptions'] as List?) ?? [];
        cancelledSubscriptions = (cancelledResponse['data']?['subscriptions'] as List?) ?? [];
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
      debugPrint('Error fetching subscriptions: $e');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void onItemTapped(int index) {
    if (selectedIndex == index) return;
    setState(() {
      selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }


  @override
  Widget build(BuildContext context) {
    final List<Color> gradientColors = selectedIndex == 1
        ? [const Color(0xfffeef6ff), const Color(0xFF2C2C2C)] // Colors for Cancelled tab
        : [const Color(0xFFEEF6FF), const Color(0xFF1877F2)]; // Original colors for Active tab

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors, // Use the dynamic gradientColors
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.1, 0.7],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            HeaderSection(
              showSubscriptionBanner: _showSubscriptionBanner,
              onCloseBanner: () {
                setState(() {
                  _showSubscriptionBanner = false;
                });
              },
              selectedIndex: selectedIndex,
              onTabTapped: (index) {
                onItemTapped(index);
              },
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    selectedIndex = index;
                  });
                },
                itemCount: 2,
                itemBuilder: (context, index) {
                  if (isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (errorMessage != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Error loading subscriptions'),
                          Text(errorMessage!),
                          ElevatedButton(
                            onPressed: _fetchSubscriptions,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: index == 1
                          ? const BorderRadius.only(topLeft: Radius.circular(30.0))
                          : const BorderRadius.only(topRight: Radius.circular(30.0)),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              const SizedBox(width: 8),
                              Text(
                                index == 0
                                    ? "Here_you_can_view_Your_subscription_details_Manage_your_Rides".tr()
                                    : "Here_you_can_view_Your_canceled_subscriptions_details".tr(),
                                style: const TextStyle(fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          if (index == 0) ...[ // Active Subscriptions content
                            GestureDetector(
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const PrivateCarServiceScreen(),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  Image.asset('assets/images/png/Group.png', width: 25.6, height: 33),
                                  const SizedBox(width: 8),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Add_another'.tr(),
                                        style: TextStyle(
                                          color: ColorManager.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        'plan_subscription'.tr(),
                                        style: TextStyle(
                                          color: ColorManager.black,
                                          fontSize: 16,
                                          fontWeight: FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (activeSubscriptions.isEmpty)
                              const Center(child: Text('No active subscriptions')),
                            ...activeSubscriptions.map((subscription) => SubscriptionTile(
                              title: "${subscription['service_type']?.toString().toTitleCase() ?? 'Private Car'} Plan",
                              id: subscription['code'].toString(),
                              code: subscription['id'].toString(),
                              isCancelled: false,
                            )).toList(),
                          ] else ...[ // Cancelled Subscriptions content
                            if (cancelledSubscriptions.isEmpty)
                              Center(child: Text('No_cancelled_subscriptions'.tr())),
                            ...cancelledSubscriptions.map((subscription) => SubscriptionTile(
                              title: "${subscription['service_type']?.toString().toTitleCase() ?? 'Private Car'} Plan",
                              id: subscription['code'].toString(),
                              code: subscription['id'].toString(),
                              isCancelled: true,
                            )).toList(),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HeaderSection extends StatelessWidget {
  final bool showSubscriptionBanner;
  final VoidCallback onCloseBanner;
  final int selectedIndex;
  final ValueChanged<int> onTabTapped;

  const HeaderSection({
    super.key,
    required this.showSubscriptionBanner,
    required this.onCloseBanner,
    required this.selectedIndex,
    required this.onTabTapped,
  });

  @override
  Widget build(BuildContext context) {
    final double headerHeight = selectedIndex == 1 ? 250.0 : 350.0;
    return SizedBox(
      height: headerHeight,
      child: Column(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 50, 16, 20),
              width: double.infinity,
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
                        'Private_Car_Service'.tr(),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 25,
                          color: ColorManager.darkGray,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  if (showSubscriptionBanner && selectedIndex == 0)
                    SizedBox(
                      width: double.infinity,
                      height: 145,
                      child: Container(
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
                                    "You_currently_subscribed_to_2_monthly_Plans".tr(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: ColorManager.blue,
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "You_be_notified_on_the_upcoming_renewal_date_for_each_subscription".tr(),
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
                              child: const Icon(
                                  Icons.close, color: Colors.black54, size: 20),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 50,
            child: Row(
              mainAxisAlignment: selectedIndex == 1
                  ? MainAxisAlignment.end // Align to end if 'Cancelled' is selected
                  : MainAxisAlignment.start, // Align to start otherwise
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (selectedIndex == 0)
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5,
                    child: _buildTab(
                      isSelected: true,
                      onTap: () => onTabTapped(0),
                      iconPath: 'assets/images/png/recycle.png',
                      boldLabel: 'Active'.tr(),
                      label: ' ',
                      selectedColor: ColorManager.blue,
                    ),
                  )
                else
                  Expanded(
                    child: _buildTab(
                      isSelected: false,
                      onTap: () => onTabTapped(0),
                      iconPath: 'assets/images/png/recycle.png',
                      boldLabel: 'Active'.tr(),
                      selectedColor: ColorManager.blue,
                    ),
                  ),
                const SizedBox(width: 0),
                if (selectedIndex == 1)
                // When "Cancelled" is selected, control its width more precisely
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.5, // You can adjust this factor
                    child: _buildTab(
                      isSelected: true,
                      onTap: () => onTabTapped(1),
                      iconPath: 'assets/images/png/cancelled.png',
                      label: ' ',
                      boldLabel: 'Cancelled'.tr(),
                      selectedColor: ColorManager.red,
                    ),
                  )
                else
                  Expanded(
                    child: _buildTab(
                      isSelected: false,
                      onTap: () => onTabTapped(1),
                      iconPath: 'assets/images/png/cancelled.png',
                      label: ' ',
                      boldLabel: 'Cancelled'.tr(),
                      selectedColor: ColorManager.red,
                    ),
                  ),
              ],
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
        String label = '',
        required String boldLabel,
        required Color selectedColor,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: isSelected
            ? TCustomIndicatorPainter()
            : TSelectedCategoryPainter(isCategorySelected: isSelected),
        child: SizedBox(
          height: 70,
          child: isSelected
              ? Padding(
            padding: const EdgeInsets.only(left: 50.0,top: 8,right: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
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
                        TextSpan(text: label, style: TextStyle(fontSize: 16,
                            color: isSelected ? selectedColor : Colors
                                .black)),
                        TextSpan(text: boldLabel, style: TextStyle(fontSize: 16,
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
            padding: const EdgeInsets.only(right: 30.0,left:15 ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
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
                          style: TextStyle(fontSize: 14,
                              color: isSelected ? selectedColor : Colors
                                  .black)),
                      TextSpan(text: boldLabel,
                          style: TextStyle(fontSize: 14,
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
  final String code;
  final bool isCancelled;

  const SubscriptionTile({
    super.key,
    required this.title,
    required this.id,
    required this.code,
    this.isCancelled = false,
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

    if (_isTapped) {
      backgroundColor = ColorManager.redNotification;
      textColor = Colors.red;
    } else if (widget.isCancelled) {
      backgroundColor = ColorManager.white;
      textColor = Colors.red;
    } else {
      backgroundColor = Colors.white;
      textColor = Colors.black;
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
        if (widget.isCancelled) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CancelledSubscriptionDetailsScreen(subscriptionId: widget.code,subscriptionCode: widget.code.toString(),),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ActivePrivateCarSubscription(
                subscriptionTitle: widget.title,
                subscriptionId: widget.id,
                subscriptionCode: widget.code.toString(),
              ),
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

extension StringExtension on String {
  String toTitleCase() {
    return "${this[0].toUpperCase()}${this.substring(1).toLowerCase()}";
  }
}
