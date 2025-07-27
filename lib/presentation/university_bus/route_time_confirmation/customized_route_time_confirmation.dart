// customized_route_time_confirmation.dart
import 'package:flutter/material.dart';

import '../../live_tracking/map.dart';
import '../../resources/color_manager.dart';

class CustomizedRouteTimeConfirmationContent extends StatefulWidget {
  final String pickUpAddress;
  final String dropOffAddress;
  final VoidCallback onChangeDestination;
  final VoidCallback onNext;
  final int? selectedRoute; // New: Selected route from previous screen
  final List<String> selectedDaysPerWeek; // New: Selected days from previous screen

  const CustomizedRouteTimeConfirmationContent({
    super.key,
    required this.pickUpAddress,
    required this.dropOffAddress,
    required this.onChangeDestination,
    required this.onNext,
    this.selectedRoute, // Make it nullable if a route might not always be pre-selected
    required this.selectedDaysPerWeek, // This should always be provided
  });

  @override
  State<CustomizedRouteTimeConfirmationContent> createState() => _CustomizedRouteTimeConfirmationContentState();
}

class _CustomizedRouteTimeConfirmationContentState extends State<CustomizedRouteTimeConfirmationContent> {
  final double _smallScreenBreakpoint = 600.0;

  int? _selectedRoute; // Initially set from widget.selectedRoute
  // State variables for selected departure and return times for each route and each day
  // Structure: Map<RouteNumber, Map<Day, Time>>
  final Map<int, Map<String, String?>> _selectedDepartureTimes = {};
  final Map<int, Map<String, String?>> _selectedReturnTimes = {};
  String _formattedDays = '';


  @override
  void initState() {
    super.initState();
    _selectedRoute = widget.selectedRoute;
    _formattedDays = _formatDaysForDisplay(widget.selectedDaysPerWeek);


    if (_selectedRoute != null) {
      _selectedDepartureTimes[_selectedRoute!] = {};
      _selectedReturnTimes[_selectedRoute!] = {};

      // Iterate directly over the List<String>
      for (var day in widget.selectedDaysPerWeek) {
        // Pre-select a default time for the selected route and day, if available
        // For example, if Route 2 and Sundays are selected, pre-fill with '9:00 AM' and '3:00 PM'
        if (_selectedRoute == 2 && day == 'Sundays') { // 'day' is now directly the string
          _selectedDepartureTimes[_selectedRoute!]![day] = '9:00 AM';
          _selectedReturnTimes[_selectedRoute!]![day] = '3:00 PM';
        } else {
          _selectedDepartureTimes[_selectedRoute!]![day] = null;
          _selectedReturnTimes[_selectedRoute!]![day] = null;
        }
      }
    }
  }

  bool _areAllFieldsValid() {
    // Implement your validation logic here. For now, always return true.
    // This will need to be updated to check if all selected times for all selected days are non-null.
    if (_selectedRoute == null) return false;

    for (var day in widget.selectedDaysPerWeek) {
      if (_selectedDepartureTimes[_selectedRoute!]?[day] == null ||
          _selectedReturnTimes[_selectedRoute!]?[day] == null) {
        return false;
      }
    }
    return true;
  }

  // Modified: Change days parameter type to List<String>
  String _formatDaysForDisplay(List<String> days) {
    if (days.isEmpty) {
      return 'No days selected';
    }
    // Formats the list of strings like ['Sunday', 'Monday'] to 'Sunday | Monday'
    return days.join(' | ');
  }

  Widget _buildNextButton(bool isSmallScreen) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 160,
            height: 60,
            child: ElevatedButton(
              onPressed: _areAllFieldsValid() ? widget.onNext : null, // Disable if not valid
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
    required String formattedDays, // New: to display selected days
  }) {
    return Center(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: Colors.white,
        child: SizedBox(
          width: isSmallScreen ? MediaQuery.of(context).size.width * 0.9 : 572,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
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
                  'Days: $formattedDays', // Display selected days here
                  style: TextStyle(fontSize: isSmallScreen ? 13 : 14, color: ColorManager.darkGray),
                ),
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Only build day sections for the selected days
                    for (var day in widget.selectedDaysPerWeek) // Iterate directly over the List<String>
                      _buildDaySection(
                        routeNumber: routeNumber,
                        day: day, // 'day' is now directly the string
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
    // Ensure the inner map for the route exists for this day
    if (!_selectedDepartureTimes.containsKey(routeNumber)) {
      _selectedDepartureTimes[routeNumber] = {};
    }
    if (!_selectedReturnTimes.containsKey(routeNumber)) {
      _selectedReturnTimes[routeNumber] = {};
    }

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
              _areAllFieldsValid(); // Re-evaluate validity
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
              _areAllFieldsValid(); // Re-evaluate validity
            });
          },
        ),
        const SizedBox(height: 15), // Add spacing between day sections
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

    return SingleChildScrollView(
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
          // Conditionally build the route card only if a route is selected
          if (_selectedRoute != null)
            _buildRouteCard(
              routeNumber: _selectedRoute!,
              pickUpPoint: widget.pickUpAddress, // Use the passed pickUpAddress
              departureTimes: ['8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM', '12:00 PM', '1:00 PM'],
              returnTimes: ['1:00 PM', '2:00 PM', '3:00 PM', '4:00 PM'],
              isSmallScreen: isSmallScreen,
              formattedDays: _formattedDays, // Pass formatted days
            ),
          _buildNextButton(isSmallScreen), // Always show the button, but it will be disabled if not valid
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
                height: 50,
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
                const SizedBox(height: 16),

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