import 'package:flutter/material.dart';

import '../../live_tracking/map.dart';
import '../../resources/color_manager.dart';



class CustomizedRouteTimeConfirmationContent extends StatefulWidget {
  final String pickUpAddress; // Add this line
  final String dropOffAddress; // Add this line


  const CustomizedRouteTimeConfirmationContent({
    super.key,
    required this.pickUpAddress, // Add this line
    required this.dropOffAddress, // Add this line
  });

  @override
  State<CustomizedRouteTimeConfirmationContent> createState() => _CustomizedRouteTimeConfirmationContentState();
}

class _CustomizedRouteTimeConfirmationContentState extends State<CustomizedRouteTimeConfirmationContent> {
  final double _smallScreenBreakpoint = 600.0;

  int? _selectedRoute = 2; // Set Route 2 as initially selected
  // State variables for selected departure and return times for each route card
  Map<int, String?> _selectedDepartureTimes = {
    2: '9:00 AM', // Pre-select a departure time for Route 2
  };
  Map<int, String?> _selectedReturnTimes = {
    2: '3:00 PM', // Pre-select a return time for Route 2
  };

  bool _areAllFieldsValid() {
    // Implement your validation logic here. For now, always return true.
    return true;
  }

  Widget _buildNextButton(bool isSmallScreen) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 10.0),
      child: Row(
        children: [

          SizedBox(
            width: 160,
            height: 60,
            child: ElevatedButton(
              onPressed: () {}, // Add your onPressed function
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorManager.BlueNotification, // Different color for distinction
                padding: EdgeInsets.symmetric(horizontal: 0, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),

                ),
              ),
              child: Text(
                'Customize',
                style: TextStyle(
                    fontSize: isSmallScreen ? 16 : 18,
                    color: ColorManager.blue
                ),
              ),
            ),
          ),

          SizedBox(width: 10), // Add spacing between buttons

          // Second Button (Next)
          SizedBox(
            width: 160,
            height: 60,
            child: ElevatedButton(
              onPressed: (){},
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorManager.blue,
                padding: EdgeInsets.symmetric(horizontal: 0, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Next',
                style: TextStyle(
                    fontSize: isSmallScreen ? 16 : 18,
                    color: Colors.white
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Start of new/edited sections based on your image ---

  Widget _buildDestinationSection(bool isSmallScreen) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Destination',
                style: TextStyle(
                    fontSize: isSmallScreen ? 18 : 20,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.darkGray),
              ),
              TextButton(
                onPressed: () {

                  debugPrint('Change Destination Tapped!');
                },
                child: Text(
                  'Change',
                  style: TextStyle(color: ColorManager.blue, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),


          _buildPickUpDropOffAddresses(),


          const SizedBox(height: 20),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Chosen Route | ', // Changed from "Available Routes"
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ColorManager.black,
                  ),
                ),
                TextSpan(
                  text: 'Customized', // Changed from "Standard Times"
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w300, // Unbolded
                    color: ColorManager.black,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),
          // Route Cards will be built here, passing in selection state and callbacks
          _buildRouteCard(
            routeNumber: 2, // Only display Route 2
            pickUpPoint: 'Lorem ipsum dolor sit amet...',
            departureTimes: ['8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM', '12:00 PM', '1:00 PM'],
            returnTimes: ['1:00 PM', '2:00 PM', '3:00 PM', '4:00 PM'],
            isSmallScreen: isSmallScreen,
            selectedDepartureTime: _selectedDepartureTimes[2],
            selectedReturnTime: _selectedReturnTimes[2],
            onDepartureTimeSelected: (time) {
              setState(() {
                _selectedDepartureTimes[2] = time;
              });
            },
            onReturnTimeSelected: (time) {
              setState(() {
                _selectedReturnTimes[2] = time;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard({
    required int routeNumber,
    required String pickUpPoint,
    required List<String> departureTimes,
    required List<String> returnTimes,
    required bool isSmallScreen,
    String? selectedDepartureTime, // New: current selected departure time for this card
    String? selectedReturnTime,    // New: current selected return time for this card
    required ValueChanged<String> onDepartureTimeSelected, // New: callback for departure time selection
    required ValueChanged<String> onReturnTimeSelected,    // New: callback for return time selection
  }) {
    return Center( // Ensures the card takes available horizontal space by centering itself
      child: SizedBox(
        height: 700,     // Increased height to accommodate new sections
        width: 572,      // Explicit width
        child: Card( // Use Card directly for background and elevation
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          color: Colors.white, // Card background color
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView( // Allows content to scroll if it exceeds the fixed height
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Using Image.asset for the icon as per your latest code
                      Image.asset('assets/images/png/route.png',color: ColorManager.black, width: 24, height: 24,),
                      const SizedBox(width: 8),
                      Text(
                        'Route $routeNumber',
                        style: TextStyle(
                            fontSize: isSmallScreen ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: ColorManager.darkGray),
                      ),
                      const Spacer(), // Pushes the radio button to the right
                      Icon(Icons.check_circle, color: ColorManager.blue, size: 24), // Replaced Radio button with a checkmark
                    ],
                  ),
                  // Moved "View Route" below "Route 1"
                  Padding(
                    padding: const EdgeInsets.only(left: 25.0), // Align with "Route 1" text
                    child: GestureDetector(
                      onTap: () {
                        // Handle view route logic
                        debugPrint('View Route $routeNumber Tapped!');
                      },
                      child: Text(
                        'View Route',
                        style: TextStyle(
                            color: ColorManager.blue,
                            decoration: TextDecoration.underline,
                            fontSize: isSmallScreen ? 13 : 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10), // Adjusted spacing

                  Text(
                    'Pick-up: $pickUpPoint', // Changed to "Pick-up"
                    style: TextStyle(fontSize: isSmallScreen ? 13 : 14, color: ColorManager.darkGray),
                  ),
                  const SizedBox(height: 15),

                  Text(
                    'Customize Times per chosen Days',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: isSmallScreen ? 14 : 16,
                        color: ColorManager.darkGray),
                  ),
                  const SizedBox(height: 15),

                  _buildDaySection(
                    day: 'Sundays',
                    departureTimes: departureTimes,
                    returnTimes: returnTimes,
                    isSmallScreen: isSmallScreen,
                    selectedDepartureTime: _selectedDepartureTimes[routeNumber],
                    selectedReturnTime: _selectedReturnTimes[routeNumber],
                    onDepartureTimeSelected: onDepartureTimeSelected,
                    onReturnTimeSelected: onReturnTimeSelected,
                  ),
                  const SizedBox(height: 15),
                  _buildDaySection(
                    day: 'Mondays',
                    departureTimes: departureTimes,
                    returnTimes: returnTimes,
                    isSmallScreen: isSmallScreen,
                    selectedDepartureTime: _selectedDepartureTimes[routeNumber],
                    selectedReturnTime: _selectedReturnTimes[routeNumber],
                    onDepartureTimeSelected: onDepartureTimeSelected,
                    onReturnTimeSelected: onReturnTimeSelected,
                  ),
                  const SizedBox(height: 15),
                  _buildDaySection(
                    day: 'Tuesdays',
                    departureTimes: departureTimes,
                    returnTimes: returnTimes,
                    isSmallScreen: isSmallScreen,
                    selectedDepartureTime: _selectedDepartureTimes[routeNumber],
                    selectedReturnTime: _selectedReturnTimes[routeNumber],
                    onDepartureTimeSelected: onDepartureTimeSelected,
                    onReturnTimeSelected: onReturnTimeSelected,
                  ),
                  const SizedBox(height: 15),
                  _buildDaySection(
                    day: 'Wednesdays',
                    departureTimes: departureTimes,
                    returnTimes: returnTimes,
                    isSmallScreen: isSmallScreen,
                    selectedDepartureTime: _selectedDepartureTimes[routeNumber],
                    selectedReturnTime: _selectedReturnTimes[routeNumber],
                    onDepartureTimeSelected: onDepartureTimeSelected,
                    onReturnTimeSelected: onReturnTimeSelected,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDaySection({
    required String day,
    required List<String> departureTimes,
    required List<String> returnTimes,
    required bool isSmallScreen,
    String? selectedDepartureTime,
    String? selectedReturnTime,
    required ValueChanged<String> onDepartureTimeSelected,
    required ValueChanged<String> onReturnTimeSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          day,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isSmallScreen ? 14 : 16,
              color: ColorManager.darkGray),
        ),
        const SizedBox(height: 8),
        Text(
          'Departure',
          style: TextStyle(
              fontSize: isSmallScreen ? 13 : 14,
              color: ColorManager.darkGray),
        ),
        const SizedBox(height: 8),
        _buildTimeButtons(
          times: departureTimes,
          isSmallScreen: isSmallScreen,
          selectedTime: selectedDepartureTime,
          onTimeSelected: onDepartureTimeSelected,
        ),
        const SizedBox(height: 15),
        Text(
          'Return',
          style: TextStyle(
              fontSize: isSmallScreen ? 13 : 14,
              color: ColorManager.darkGray),
        ),
        const SizedBox(height: 8),
        _buildTimeButtons(
          times: returnTimes,
          isSmallScreen: isSmallScreen,
          selectedTime: selectedReturnTime,
          onTimeSelected: onReturnTimeSelected,
        ),
      ],
    );
  }

  Widget _buildTimeButtons({
    required List<String> times,
    required bool isSmallScreen,
    String? selectedTime, // The currently selected time for this category (departure/return)
    required ValueChanged<String> onTimeSelected, // Callback when a time is tapped
  }) {
    return Wrap(
      spacing: 8.0, // Horizontal spacing between buttons
      runSpacing: 8.0, // Vertical spacing between rows of buttons
      children: times.map((time) {
        final isSelected = time == selectedTime; // Check if this button is currently selected

        return GestureDetector(
          onTap: () => onTimeSelected(time), // Call the callback when tapped
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 10 : 12, vertical: isSmallScreen ? 6 : 8),
            decoration: BoxDecoration(
              border: Border.all(
                  color: ColorManager.blue), // Blue border for both selected and unselected
              borderRadius: BorderRadius.circular(8),
              color: isSelected ? ColorManager.blue : Colors.transparent, // Blue background if selected, transparent if not
            ),
            child: Text(
              time,
              style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  color: isSelected ? Colors.white : ColorManager.blue), // White text if selected, blue if not
            ),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < _smallScreenBreakpoint;

    final double horizontalPadding = 0; // You had this as 0, keeping it.
    final double verticalPadding = isSmallScreen ? 12.0 : 20.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding, vertical: verticalPadding),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          _buildDestinationSection(isSmallScreen),
          const Divider(
            height: 23,
            thickness: 1,
            indent: 20,
            endIndent: 20,
            color: ColorManager.divider,
          ),

          if (_areAllFieldsValid()) _buildNextButton(isSmallScreen),
          SizedBox(height: isSmallScreen ? 15 : 20),
        ],
      ),

    );
  }




  Widget _buildPickUpDropOffAddresses() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              const SizedBox(height: 5),
              Icon(Icons.circle_outlined, color: ColorManager.blue, size: 10),
              SizedBox(
                height: 50, // Adjust height as needed
                child: CustomPaint(painter: DashedLinePainter()),
              ),
              Icon(Icons.circle, color: ColorManager.blue, size: 10),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pick-Up Section
                Text(
                  'Pick-Up:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.pickUpAddress, // Use widget.pickUpAddress here
                  style: TextStyle(fontSize: 13, color: ColorManager.black),
                ),
                const SizedBox(height: 16), // Spacing between pick-up and drop-off

                // Drop-Off Section
                Text(
                  'Drop-off:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.dropOffAddress, // Use widget.dropOffAddress here
                  style: TextStyle(fontSize: 13, color: ColorManager.black),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }



}
