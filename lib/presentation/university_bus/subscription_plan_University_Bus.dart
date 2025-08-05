import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../resources/color_manager.dart';
import 'API/package-API.dart'; // Ensure this import is correct for ColorManager

class SubscriptionPlanUniversityBusContent extends StatefulWidget {
  // Callback to notify the parent about the selected package ID
  final Function({
  required int selectedSubscriptionId,
  String? subscriptionPlanName,
  List<Map<String, String>>? selectedFrequency,
  }) onNext;

  // List of packages to display, fetched from API
  final List<Package>? packages;

  const SubscriptionPlanUniversityBusContent({
    super.key,
    required this.onNext,
    this.packages,
  });

  @override
  _SubscriptionPlanUniversityBusContentState createState() =>
      _SubscriptionPlanUniversityBusContentState();
}

class _SubscriptionPlanUniversityBusContentState
    extends State<SubscriptionPlanUniversityBusContent> {
  int? _selectedPackageId; // To hold the ID of the currently selected package

  @override
  void initState() {
    super.initState();
    // Pre-select the first package if available when the widget initializes
    if (widget.packages != null && widget.packages!.isNotEmpty) {
      _selectedPackageId = widget.packages!.first.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show a loading indicator or message if packages are not yet available
    if (widget.packages == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: CircularProgressIndicator(), // Or a loading text
        ),
      );
    }

    // Show a message if no packages are available after fetching
    if (widget.packages!.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'No subscription plans available.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < 600.0; // Assuming 600.0 as small screen breakpoint

    final double horizontalPadding = 20.0;
    final double verticalPadding = isSmallScreen ? 12.0 : 20.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding, vertical: verticalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose_your_subscription_plan'.tr(),
            style: TextStyle(
              fontSize: isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 15),
          // Dynamically build subscription options from the fetched packages
          ListView.builder(
            shrinkWrap: true, // Important for nested list views
            physics: const NeverScrollableScrollPhysics(), // Disable internal scrolling
            itemCount: widget.packages!.length,
            itemBuilder: (context, index) {
              final package = widget.packages![index];
              return _buildSubscriptionPlanOption(
                context: context,
                package: package, // Pass the entire package object
                isSmallScreen: isSmallScreen,
              );
            },
          ),
          const SizedBox(height: 24), // Adjusted space
          _buildNoteSection(isSmallScreen),
          const SizedBox(height: 26),
          _buildNextButton(isSmallScreen),
          const SizedBox(height: 26),
        ],
      ),
    );
  }

  Widget _buildSubscriptionPlanOption({
    required BuildContext context,
    required Package package, // Now accepts a Package object
    required bool isSmallScreen,
  }) {
    final double titleFontSize = isSmallScreen ? 15 : 17;
    final double priceFontSize = 16;
    final double iconSize = isSmallScreen ? 20 : 24;

    final isSelected = _selectedPackageId == package.id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPackageId = package.id; // Update selected package ID
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? ColorManager.blue : ColorManager.divider, // Highlight selected
              width: 1,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  package.title, // Use package title
                  style: TextStyle(
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? ColorManager.blue : Colors.black,
                  ),
                ),
                Text(
                  '${package.days} days'.tr(), // Display days from package
                  style: TextStyle(
                    fontSize: priceFontSize,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? ColorManager.blue : Colors.black,
                  ),
                ),
              ],
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSelected
                  ? ColorManager.blue
                  : Colors.grey,
              size: iconSize,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteSection(bool isSmallScreen) {
    final double contentFontSize = 16;

    return Center(
      child: Text(
        'Set_your_Days_Destination_points_up_next'.tr(),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: contentFontSize,
          color: Colors.black,
          fontWeight: FontWeight.w700,
        ),
        softWrap: true,
      ),
    );
  }

  Widget _buildNextButton(bool isSmallScreen) {
    final double horizontalPadding = isSmallScreen ? 40 : 50;
    final double verticalPadding = isSmallScreen ? 12 : 15;
    final double fontSize = isSmallScreen ? 16 : 18;
    final double borderRadius = isSmallScreen ? 12 : 15;

    return Center(
      child: SizedBox(
        height: 60,
        width: 168,
        child: ElevatedButton(
          onPressed: _selectedPackageId != null
              ? () {
            // Call the onNext callback with the selected package ID
            widget.onNext(selectedSubscriptionId: _selectedPackageId!);
          }
              : null, // Disable button if no package is selected
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding, vertical: verticalPadding),
          ),
          child: Text(
            'Next',
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
