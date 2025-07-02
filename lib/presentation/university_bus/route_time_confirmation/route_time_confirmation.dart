import 'package:flutter/material.dart';

import '../../live_tracking/map.dart';
import '../../resources/color_manager.dart';
import '../../resources/routes_manager.dart';
import 'customized_route_time_confirmation.dart';



class RouteTimeConfirmationContent extends StatefulWidget {
  final VoidCallback onNext;
  final String pickUpAddress;
  final String dropOffAddress;
  final VoidCallback onChangeDestination;
  final VoidCallback onCustomize;


  const RouteTimeConfirmationContent({
    super.key,
    required this.onNext,
    required this.pickUpAddress,
    required this.dropOffAddress,
    required this.onChangeDestination,
    required this.onCustomize,

  });

  @override
  State<RouteTimeConfirmationContent> createState() => _RouteTimeConfirmationContentState();
}

class _RouteTimeConfirmationContentState extends State<RouteTimeConfirmationContent> {
  final double _smallScreenBreakpoint = 600.0;

  int? _selectedRoute;
  // State variables for selected departure and return times for each route card
  Map<int, String?> _selectedDepartureTimes = {};
  Map<int, String?> _selectedReturnTimes = {};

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
              onPressed: () {
                widget.onCustomize(); // Call the new callback here

              }, // Add your onPressed function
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
                  widget.onChangeDestination(); // Call the new callback here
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
                  text: 'Available Routes | ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ColorManager.black,
                  ),
                ),
                TextSpan(
                  text: 'Standard Times',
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
            routeNumber: 1,
            days: 'Sun | Mon | Tues | Wed |',
            pickUpPoint: 'Lorem ipsum dolor sit amet...',
            departureTimes: ['8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM', '12:00 PM', '1:00 PM'],
            returnTimes: ['1:00 PM', '2:00 PM', '3:00 PM', '4:00 PM'],
            isSmallScreen: isSmallScreen,
            selectedDepartureTime: _selectedDepartureTimes[1],
            selectedReturnTime: _selectedReturnTimes[1],
            onDepartureTimeSelected: (time) {
              setState(() {
                _selectedDepartureTimes[1] = time;
              });
            },
            onReturnTimeSelected: (time) {
              setState(() {
                _selectedReturnTimes[1] = time;
              });
            },
          ),
          const SizedBox(height: 15),
          _buildRouteCard(
            routeNumber: 2,
            days: 'Sun | Mon | Tues | Wed |',
            pickUpPoint: 'Lorem ipsum dolor sit amet...',
            departureTimes: ['8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM'],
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
          const SizedBox(height: 15),
          _buildRouteCard(
            routeNumber: 3,
            days: 'Sun | Mon | Tues | Wed |',
            pickUpPoint: 'Lorem ipsum dolor sit amet...',
            departureTimes: ['8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM'],
            returnTimes: ['1:00 PM', '2:00 PM', '3:00 PM', '4:00 PM'],
            isSmallScreen: isSmallScreen,
            selectedDepartureTime: _selectedDepartureTimes[3],
            selectedReturnTime: _selectedReturnTimes[3],
            onDepartureTimeSelected: (time) {
              setState(() {
                _selectedDepartureTimes[3] = time;
              });
            },
            onReturnTimeSelected: (time) {
              setState(() {
                _selectedReturnTimes[3] = time;
              });
            },
          ),
          const SizedBox(height: 15),
          _buildRouteCard(
            routeNumber: 4,
            days: 'Sun | Mon | Tues | Wed |',
            pickUpPoint: 'Lorem ipsum dolor sit amet...',
            departureTimes: ['8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM'],
            returnTimes: ['1:00 PM', '2:00 PM', '3:00 PM', '4:00 PM'],
            isSmallScreen: isSmallScreen,
            selectedDepartureTime: _selectedDepartureTimes[4],
            selectedReturnTime: _selectedReturnTimes[4],
            onDepartureTimeSelected: (time) {
              setState(() {
                _selectedDepartureTimes[4] = time;
              });
            },
            onReturnTimeSelected: (time) {
              setState(() {
                _selectedReturnTimes[4] = time;
              });
            },
          ),
          const SizedBox(height: 15),
          _buildRouteCard(
            routeNumber: 5,
            days: 'Sun | Mon | Tues | Wed |',
            pickUpPoint: 'Lorem ipsum dolor sit amet...',
            departureTimes: ['8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM'],
            returnTimes: ['1:00 PM', '2:00 PM', '3:00 PM', '4:00 PM'],
            isSmallScreen: isSmallScreen,
            selectedDepartureTime: _selectedDepartureTimes[5],
            selectedReturnTime: _selectedReturnTimes[5],
            onDepartureTimeSelected: (time) {
              setState(() {
                _selectedDepartureTimes[5] = time;
              });
            },
            onReturnTimeSelected: (time) {
              setState(() {
                _selectedReturnTimes[5] = time;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard({
    required int routeNumber,
    required String days,
    required String pickUpPoint,
    required List<String> departureTimes,
    required List<String> returnTimes,
    required bool isSmallScreen,
    String? selectedDepartureTime, // New: current selected departure time for this card
    String? selectedReturnTime,    // New: current selected return time for this card
    required ValueChanged<String> onDepartureTimeSelected, // New: callback for departure time selection
    required ValueChanged<String> onReturnTimeSelected,    // New: callback for return time selection
  }) {
    // Determine if this specific route card is the currently selected one
    final bool isThisRouteSelected = _selectedRoute == routeNumber;

    return Center( // Ensures the card takes available horizontal space by centering itself
      child: SizedBox(
        height: 334,     // Explicit height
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
                      Radio<int>(
                        value: routeNumber,
                        groupValue: _selectedRoute,
                        onChanged: (int? value) {
                          setState(() {
                            _selectedRoute = value;
                            // Optionally, clear times for previously selected routes when a new one is picked
                            _selectedDepartureTimes.clear();
                            _selectedReturnTimes.clear();
                          });
                          debugPrint('Route $value selected!');
                        },
                        activeColor: ColorManager.blue, // Color when selected
                      ),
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
                    'Days $days',
                    style: TextStyle(fontSize: isSmallScreen ? 13 : 14, color: ColorManager.darkGray),
                  ),
                  Text(
                    'Pick- Up Point $pickUpPoint',
                    style: TextStyle(fontSize: isSmallScreen ? 13 : 14, color: ColorManager.darkGray),
                  ),
                  const SizedBox(height: 15),

                  Text(
                    'Departure Times',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: isSmallScreen ? 14 : 16,
                        color: ColorManager.darkGray),
                  ),
                  const SizedBox(height: 8),
                  _buildTimeButtons(
                    times: departureTimes,
                    isSmallScreen: isSmallScreen,
                    selectedTime: selectedDepartureTime, // Pass the selected time
                    onTimeSelected: isThisRouteSelected ? onDepartureTimeSelected : (time) {}, // Only enable if this route is selected
                    isEnabled: isThisRouteSelected, // Pass enabled state
                  ),
                  const SizedBox(height: 15),

                  Text(
                    'Return Times',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: isSmallScreen ? 14 : 16,
                        color: ColorManager.darkGray),
                  ),
                  const SizedBox(height: 8),
                  _buildTimeButtons(
                    times: returnTimes,
                    isSmallScreen: isSmallScreen,
                    selectedTime: selectedReturnTime, // Pass the selected time
                    onTimeSelected: isThisRouteSelected ? onReturnTimeSelected : (time) {}, // Only enable if this route is selected
                    isEnabled: isThisRouteSelected, // Pass enabled state
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeButtons({
    required List<String> times,
    required bool isSmallScreen,
    String? selectedTime, // The currently selected time for this category (departure/return)
    required ValueChanged<String> onTimeSelected, // Callback when a time is tapped
    bool isEnabled = true, // New parameter to control if buttons are tappable
  }) {
    return Wrap(
      spacing: 8.0, // Horizontal spacing between buttons
      runSpacing: 8.0, // Vertical spacing between rows of buttons
      children: times.map((time) {
        final isSelected = time == selectedTime; // Check if this button is currently selected

        return GestureDetector(
          onTap: isEnabled ? () => onTimeSelected(time) : null, // Only call if enabled
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 10 : 12, vertical: isSmallScreen ? 6 : 8),
            decoration: BoxDecoration(
              border: Border.all(
                  color: isSelected
                      ? ColorManager.blue
                      : (isEnabled ? ColorManager.blue : ColorManager.darkGray)), // Grey border if disabled
              borderRadius: BorderRadius.circular(8),
              color: isSelected
                  ? (isEnabled ? ColorManager.blue : ColorManager.darkGray) // Grey background if selected but disabled
                  : Colors.transparent, // Transparent if not selected
            ),
            child: Text(
              time,
              style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  color: isSelected
                      ? Colors.white
                      : (isEnabled ? ColorManager.blue : ColorManager.darkGray)), // Grey text if disabled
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