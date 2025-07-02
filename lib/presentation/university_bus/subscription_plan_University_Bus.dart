import 'package:flutter/material.dart';
import '../resources/color_manager.dart';

enum SubscriptionPlan { monthly, semester }

class SubscriptionPlanUniversityBusContent extends StatefulWidget {

  final VoidCallback onNext;



  const SubscriptionPlanUniversityBusContent({super.key, required this.onNext});

  @override
  State<SubscriptionPlanUniversityBusContent> createState() =>
      _SubscriptionPlanUniversityBusContentState();
}

class _SubscriptionPlanUniversityBusContentState extends State<SubscriptionPlanUniversityBusContent> {
  final TextEditingController _homeAddressController = TextEditingController(
    text: '',
  );


  final TextEditingController _dropOffLocationController =
  TextEditingController();

  static const double _smallScreenBreakpoint = 600.0;

  SubscriptionPlan _selectedSubscriptionPlan = SubscriptionPlan.monthly;


  @override
  void initState() {
    super.initState();
    _homeAddressController.addListener(_validateInputs);
    _dropOffLocationController.addListener(_validateInputs);

  }

  @override
  void dispose() {
    _homeAddressController.removeListener(_validateInputs);
    _dropOffLocationController.removeListener(_validateInputs);
    _homeAddressController.dispose();
    _dropOffLocationController.dispose();
    super.dispose();
  }



  void _validateInputs() {
    setState(() {});
  }


  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < _smallScreenBreakpoint;

    final double horizontalPadding = 20.0; // Adjusted based on image
    final double verticalPadding = isSmallScreen ? 12.0 : 20.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding, vertical: verticalPadding),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Subscription Plan',
            style: TextStyle(
              fontSize: isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 10),
          _buildSubscriptionPlanOption(
            context: context,
            plan: SubscriptionPlan.monthly,
            title: 'Monthly Subscription',
            price: '300 SAR',
            isSmallScreen: isSmallScreen,
          ),
          SizedBox(height: 10), // Space between options
          _buildSubscriptionPlanOption(
            context: context,
            plan: SubscriptionPlan.semester,
            title: 'Semester Subscription',
            price: '900 SAR',
            isSmallScreen: isSmallScreen,
          ),
          SizedBox(height: 241), // Adjusted space to push button down
          _buildNoteSection(isSmallScreen), // This section now contains the "Set your Days..." text.
          SizedBox(height: 26),
          _buildNextButton(isSmallScreen),
          SizedBox(height: 26),

        ],
      ),

    );
  }

  Widget _buildSubscriptionPlanOption({
    required BuildContext context,
    required SubscriptionPlan plan,
    required String title,
    required String price,
    required bool isSmallScreen,
  }) {
    final double titleFontSize = isSmallScreen ? 15 : 17;
    final double priceFontSize = 16;
    final double iconSize = isSmallScreen ? 20 : 24;

    final titleParts = title.split(' ');
    final firstWord = titleParts.first;
    final remainingWords = titleParts.skip(1).join(' ');

    // Determine if this is the second option (Semester)
    final isSecondOption = plan == SubscriptionPlan.semester;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSubscriptionPlan = plan;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              // Use black color for the second option, otherwise use ColorManager.divider
              color: isSecondOption ? ColorManager.darkGray : ColorManager.divider,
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
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w500,
                      color: _selectedSubscriptionPlan == plan
                          ? ColorManager.blue
                          : Colors.black,
                    ),
                    children: [
                      TextSpan(
                        text: firstWord,
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      TextSpan(text: ' $remainingWords'),
                    ],
                  ),
                ),
                Text(
                  price,
                  style: TextStyle(
                    fontSize: priceFontSize,
                    fontWeight: FontWeight.w700,
                    color: _selectedSubscriptionPlan == plan
                        ? ColorManager.blue
                        : Colors.black,
                  ),
                ),
              ],
            ),
            Icon(
              _selectedSubscriptionPlan == plan
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: _selectedSubscriptionPlan == plan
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

    final double contentFontSize =16;

    return Center(
      child: Text(
        'Set your Days & Destination points\nup next',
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
          onPressed: () {
            print('Next button tapped!');
            widget.onNext();
          },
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