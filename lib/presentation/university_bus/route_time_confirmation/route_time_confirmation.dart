// route_time_confirmation.dart
import 'package:flutter/material.dart';

import '../../live_tracking/map.dart';
import '../../resources/color_manager.dart';



class RouteTimeConfirmationContent extends StatefulWidget {
  final VoidCallback onNext;
  final String pickUpAddress;
  final String dropOffAddress;
  final VoidCallback onChangeDestination;
  // Modified: Change selectedDays type to List<String>
  final Function(int? selectedRoute, String pickUpAddress, List<String> selectedDays) onCustomize;
  final List<String> selectedDaysPerWeek;

  const RouteTimeConfirmationContent({
    super.key,
    required this.onNext,
    required this.pickUpAddress,
    required this.dropOffAddress,
    required this.onChangeDestination,
    required this.onCustomize,
    required this.selectedDaysPerWeek,
  });

  @override
  State<RouteTimeConfirmationContent> createState() => _RouteTimeConfirmationContentState();
}

class _RouteTimeConfirmationContentState extends State<RouteTimeConfirmationContent> {
  final double _smallScreenBreakpoint = 600.0;

  int? _selectedRoute;
  final Map<int, String?> _selectedDepartureTimes = {};
  final Map<int, String?> _selectedReturnTimes = {};

  bool _areAllFieldsValid() {
    // Check if a route is selected
    if (_selectedRoute == null) {
      return false;
    }

    // Check if a departure time is selected for the chosen route
    if (_selectedDepartureTimes[_selectedRoute!] == null) {
      return false;
    }

    // Check if a return time is selected for the chosen route
    if (_selectedReturnTimes[_selectedRoute!] == null) {
      return false;
    }

    // If all conditions are met, the fields are valid
    return true;
  }

  // Helper to format the selected days
  // Modified: Change days parameter type to List<String>
  String _formatDaysForDisplay(List<String> days) {
    if (days.isEmpty) {
      return 'No days selected';
    }
    // Formats the list of strings like ['Sunday', 'Monday'] to 'Sunday | Monday'
    return days.join(' | ');
  }

  Widget _buildNextButton(bool isSmallScreen) {
    return Center(
      child: Padding(

        // padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 10.0),
        padding: const EdgeInsets.only(left: 15.0,top: 10.0,right: 10.0),
        child: Row(
          children: [

            SizedBox(
              width: 160,
              height: 60,
              child: ElevatedButton(
                onPressed: () {
                  widget.onCustomize(_selectedRoute, widget.pickUpAddress, widget.selectedDaysPerWeek); // Pass data here
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.BlueNotification,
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

            SizedBox(width: 10),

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
                    fontWeight: FontWeight.w300,
                    color: ColorManager.black,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),
          _buildRouteCard(
            routeNumber: 1,
            days: _formatDaysForDisplay(widget.selectedDaysPerWeek),
            pickUpPoint: widget.pickUpAddress,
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
            days: _formatDaysForDisplay(widget.selectedDaysPerWeek),
            pickUpPoint: widget.pickUpAddress,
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
            days: _formatDaysForDisplay(widget.selectedDaysPerWeek),
            pickUpPoint: widget.pickUpAddress,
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
            days: _formatDaysForDisplay(widget.selectedDaysPerWeek),
            pickUpPoint: widget.pickUpAddress,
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
            days: _formatDaysForDisplay(widget.selectedDaysPerWeek),
            pickUpPoint: widget.pickUpAddress,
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
    String? selectedDepartureTime,
    String? selectedReturnTime,
    required ValueChanged<String> onDepartureTimeSelected,
    required ValueChanged<String> onReturnTimeSelected,
  }) {
    final bool isThisRouteSelected = _selectedRoute == routeNumber;

    return Center(
      child: SizedBox(
        height: 334,
        width: 572,
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                      Radio<int>(
                        value: routeNumber,
                        groupValue: _selectedRoute,
                        onChanged: (int? value) {
                          setState(() {
                            _selectedRoute = value;
                            _selectedDepartureTimes.clear();
                            _selectedReturnTimes.clear();
                          });
                          debugPrint('Route $value selected!');
                        },
                        activeColor: ColorManager.blue,
                      ),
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
                    'Days: $days',
                    style: TextStyle(fontSize: isSmallScreen ? 13 : 14, color: ColorManager.darkGray),
                  ),
                  Text(
                    'Pick-Up Point: ${widget.pickUpAddress}',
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
                    selectedTime: selectedDepartureTime,
                    onTimeSelected: isThisRouteSelected ? onDepartureTimeSelected : (time) {},
                    isEnabled: isThisRouteSelected,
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
                    selectedTime: selectedReturnTime,
                    onTimeSelected: isThisRouteSelected ? onReturnTimeSelected : (time) {},
                    isEnabled: isThisRouteSelected,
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
    String? selectedTime,
    required ValueChanged<String> onTimeSelected,
    bool isEnabled = true,
  }) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: times.map((time) {
        final isSelected = time == selectedTime;

        return GestureDetector(
          onTap: isEnabled ? () => onTimeSelected(time) : null,
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 10 : 12, vertical: isSmallScreen ? 6 : 8),
            decoration: BoxDecoration(
              border: Border.all(
                  color: isSelected
                      ? ColorManager.blue
                      : (isEnabled ? ColorManager.blue : ColorManager.darkGray)),
              borderRadius: BorderRadius.circular(8),
              color: isSelected
                  ? (isEnabled ? ColorManager.blue : ColorManager.darkGray)
                  : Colors.transparent,
            ),
            child: Text(
              time,
              style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  color: isSelected
                      ? Colors.white
                      : (isEnabled ? ColorManager.blue : ColorManager.darkGray)),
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

    final double horizontalPadding = 0;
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