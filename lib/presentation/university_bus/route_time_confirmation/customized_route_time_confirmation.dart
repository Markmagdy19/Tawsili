import 'package:flutter/material.dart';

import '../../live_tracking/map.dart'; // Assuming this import is necessary for DashedLinePainter or other elements
import '../../resources/color_manager.dart'; // Assuming this import is necessary for ColorManager

class CustomizedRouteTimeConfirmationContent extends StatefulWidget {
  final String pickUpAddress;
  final String dropOffAddress;
  final VoidCallback onChangeDestination;
  final VoidCallback onNext;

  const CustomizedRouteTimeConfirmationContent({
    super.key,
    required this.pickUpAddress,
    required this.dropOffAddress,
    required this.onChangeDestination,
    required this.onNext,
  });

  @override
  State<CustomizedRouteTimeConfirmationContent> createState() => _CustomizedRouteTimeConfirmationContentState();
}

class _CustomizedRouteTimeConfirmationContentState extends State<CustomizedRouteTimeConfirmationContent> {
  final double _smallScreenBreakpoint = 600.0;

  final int? _selectedRoute = 2; // Set Route 2 as initially selected
  // State variables for selected departure and return times for each route and each day
  // Structure: Map<RouteNumber, Map<Day, Time>>
  final Map<int, Map<String, String?>> _selectedDepartureTimes = {
    2: {
      'Sundays': '9:00 AM', // Pre-select a departure time for Route 2, Sundays
      'Mondays': null,
      'Tuesdays': null,
      'Wednesdays': null,
    },
  };
  final Map<int, Map<String, String?>> _selectedReturnTimes = {
    2: {
      'Sundays': '3:00 PM', // Pre-select a return time for Route 2, Sundays
      'Mondays': null,
      'Tuesdays': null,
      'Wednesdays': null,
    },
  };

  bool _areAllFieldsValid() {
    // Implement your validation logic here. For now, always return true.
    return true;
  }

  Widget _buildNextButton(bool isSmallScreen) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center, // Centered the button
        children: [
          SizedBox( // Wrapped the ElevatedButton in a SizedBox for explicit size
            width: 160,
            height: 60,
            child: ElevatedButton(
              onPressed: widget.onNext,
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
                  widget.onChangeDestination();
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
                  text: 'Chosen Route | ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ColorManager.black,
                  ),
                ),
                TextSpan(
                  text: 'Customized',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w300,
                    color: ColorManager.black,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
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
  }) {
    return Center( // Ensures the card takes available horizontal space by centering itself
      child: Card( // Use Card directly for background and elevation
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Colors.white, // Card background color
        // Removed explicit height from SizedBox, let the content define its height
        child: SizedBox(
          width: isSmallScreen ? MediaQuery.of(context).size.width * 0.9 : 572,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, // Use min to wrap content height
              children: [
                Row(
                  children: [
                    Image.asset('assets/images/png/route.png',color: ColorManager.black, width: 24, height: 24,),
                    const SizedBox(width: 8),
                    Text(
                      'Route $routeNumber',
                      style: TextStyle(
                          fontSize: isSmallScreen ? 16 : 18,
                          fontWeight: FontWeight.bold,
                          color: ColorManager.darkGray),
                    ),
                    const Spacer(),
                    Icon(Icons.check_circle, color: ColorManager.blue, size: 24),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 25.0),
                  child: GestureDetector(
                    onTap: () {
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
                const SizedBox(height: 10),

                Text(
                  'Pick-up: $pickUpPoint',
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
                // Removed Expanded from here as parent is SingleChildScrollView
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDaySection(
                      routeNumber: routeNumber,
                      day: 'Sundays',
                      departureTimes: departureTimes,
                      returnTimes: returnTimes,
                      isSmallScreen: isSmallScreen,
                    ),
                    const SizedBox(height: 15),
                    _buildDaySection(
                      routeNumber: routeNumber,
                      day: 'Mondays',
                      departureTimes: departureTimes,
                      returnTimes: returnTimes,
                      isSmallScreen: isSmallScreen,
                    ),
                    const SizedBox(height: 15),
                    _buildDaySection(
                      routeNumber: routeNumber,
                      day: 'Tuesdays',
                      departureTimes: departureTimes,
                      returnTimes: returnTimes,
                      isSmallScreen: isSmallScreen,
                    ),
                    const SizedBox(height: 15),
                    _buildDaySection(
                      routeNumber: routeNumber,
                      day: 'Wednesdays',
                      departureTimes: departureTimes,
                      returnTimes: returnTimes,
                      isSmallScreen: isSmallScreen,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDaySection({
    required int routeNumber,
    required String day,
    required List<String> departureTimes,
    required List<String> returnTimes,
    required bool isSmallScreen,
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
          selectedTime: _selectedDepartureTimes[routeNumber]?[day],
          onTimeSelected: (time) {
            setState(() {
              _selectedDepartureTimes[routeNumber]![day] = time;
            });
          },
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
          selectedTime: _selectedReturnTimes[routeNumber]?[day],
          onTimeSelected: (time) {
            setState(() {
              _selectedReturnTimes[routeNumber]![day] = time;
            });
          },
        ),
      ],
    );
  }

  Widget _buildTimeButtons({
    required List<String> times,
    required bool isSmallScreen,
    String? selectedTime,
    required ValueChanged<String> onTimeSelected,
  }) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: times.map((time) {
        final isSelected = time == selectedTime;

        return GestureDetector(
          onTap: () => onTimeSelected(time),
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 10 : 12, vertical: isSmallScreen ? 6 : 8),
            decoration: BoxDecoration(
              border: Border.all(
                  color: ColorManager.blue),
              borderRadius: BorderRadius.circular(8),
              color: isSelected ? ColorManager.blue : Colors.transparent,
            ),
            child: Text(
              time,
              style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  color: isSelected ? Colors.white : ColorManager.blue),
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

    return SingleChildScrollView( // Primary fix: Wrap the whole Column in SingleChildScrollView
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
          // Removed Expanded here, as SingleChildScrollView will provide unbounded height
          _buildRouteCard(
            routeNumber: 2,
            pickUpPoint: 'Lorem ipsum dolor sit amet...',
            departureTimes: ['8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM', '12:00 PM', '1:00 PM'],
            returnTimes: ['1:00 PM', '2:00 PM', '3:00 PM', '4:00 PM'],
            isSmallScreen: isSmallScreen,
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
                  widget.pickUpAddress,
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
                  widget.dropOffAddress,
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

