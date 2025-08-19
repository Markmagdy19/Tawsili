// route_time_confirmation.dart
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../resources/color_manager.dart';
import '../API/route-api-service.dart';

class RouteTimeConfirmationContent extends StatefulWidget {
  final Function(Map<String, Object>) onNext;
  final String pickUpAddress;
  final String dropOffAddress;
  final VoidCallback onChangeDestination;
  final Function(int? selectedRoute, String pickUpAddress, List<String> selectedDays) onCustomize;
  final List<String> selectedDaysPerWeek;
  final double pickUpLat;
  final double pickUpLng;
  final double dropOffLat;
  final double dropOffLng;

  const RouteTimeConfirmationContent({
    super.key,
    required this.onNext,
    required this.pickUpAddress,
    required this.dropOffAddress,
    required this.onChangeDestination,
    required this.onCustomize,
    required this.selectedDaysPerWeek,
    required this.pickUpLat,
    required this.pickUpLng,
    required this.dropOffLat,
    required this.dropOffLng,
  });

  @override
  State<RouteTimeConfirmationContent> createState() => _RouteTimeConfirmationContentState();
}



class RouteSelections {
  Map<int, Map<String, String?>> selectedDepartureTimes;
  Map<int, Map<String, String?>> selectedReturnTimes;

  RouteSelections({
    required this.selectedDepartureTimes,
    required this.selectedReturnTimes,
  });
}

class _RouteTimeConfirmationContentState extends State<RouteTimeConfirmationContent> {
  final double _smallScreenBreakpoint = 600.0;
  bool _isAvaliableDepartureExpanded = false;
  bool _isAvaliableReturnExpanded = false;
  int? _selectedDepartureRoute;
  int? _selectedReturnRoute;

  final Map<int, Map<String, String?>> _selectedDepartureTimes = {};
  final Map<int, Map<String, String?>> _selectedReturnTimes = {};

  bool _isLoading = true;
  String? _errorMessage;
  List<Routes> _departureRoutes = [];
  List<Routes> _returnRoutes = [];

  // This list will now exclusively hold the points for the selected DEPARTURE route.
  List<Point> _selectedDeparturePoints = [];

  final RouteApiService _routeApiService = RouteApiService();

  @override
  void initState() {
    super.initState();
    _fetchRoutes();
  }

  Future<void> _fetchRoutes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final daysForApi = widget.selectedDaysPerWeek.map((day) {
        return _abbreviatedToFullDayName(day.toLowerCase());
      }).toList();

      final response = await _routeApiService.fetchUniversityRoutes(
        pickUpLat: widget.pickUpLat,
        pickUpLng: widget.pickUpLng,
        dropOffLat: widget.dropOffLat,
        dropOffLng: widget.dropOffLng,
        days: daysForApi,
      );
      setState(() {
        _departureRoutes = response.departureRoutes;
        _returnRoutes = response.returnRoutes;
        _isLoading = false;
        if (_departureRoutes.isNotEmpty) {
          // Initialize with points from the first departure route
          _selectedDeparturePoints = _departureRoutes.first.points;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  bool areAllFieldsValid() {
    if (_selectedDepartureRoute == null || _selectedReturnRoute == null) {
      return false;
    }

    // Validate against the new variable
    if (_selectedDeparturePoints.isEmpty) {
      return false;
    }

    final departureSchedule = _selectedDepartureTimes[_selectedDepartureRoute!];
    if (departureSchedule == null) return false;
    for (final day in widget.selectedDaysPerWeek) {
      if (departureSchedule[_abbreviatedToFullDayName(day)] == null) {
        return false;
      }
    }

    final returnSchedule = _selectedReturnTimes[_selectedReturnRoute!];
    if (returnSchedule == null) return false;
    for (final day in widget.selectedDaysPerWeek) {
      if (returnSchedule[_abbreviatedToFullDayName(day)] == null) {
        return false;
      }
    }

    return true;
  }

  String _formatDaysForDisplay(List<String> days) {
    if (days.isEmpty) {
      return 'No days selected';
    }
    return days.join(' | ');
  }

  Map<String, List<String>> _getTimesForSelectedDays(Schedule schedule) {
    Map<String, List<String>> dailyTimes = {};
    final Map<String, List<String>> scheduleMap = {
      'sunday': schedule.sunday,
      'monday': schedule.monday,
      'tuesday': schedule.tuesday,
      'wednesday': schedule.wednesday,
      'thursday': schedule.thursday,
      'friday': schedule.friday,
      'saturday': schedule.saturday,
    };

    for (var day in widget.selectedDaysPerWeek) {
      final fullDayName = _abbreviatedToFullDayName(day.toLowerCase());
      if (scheduleMap.containsKey(fullDayName) && scheduleMap[fullDayName]!.isNotEmpty) {
        dailyTimes[fullDayName] = scheduleMap[fullDayName]!
            .map((timeString) {
          try {
            final dateTime = DateTime.parse(timeString);
            return DateFormat.jm().format(dateTime);
          } catch (e) {
            return timeString;
          }
        }).toList();
      }
    }
    return dailyTimes;
  }

  String _abbreviatedToFullDayName(String abbreviatedDay) {
    switch (abbreviatedDay.toLowerCase()) {
      case 'mon': return 'monday';
      case 'tue': return 'tuesday';
      case 'wed': return 'wednesday';
      case 'thu': return 'thursday';
      case 'fri': return 'friday';
      case 'sat': return 'saturday';
      case 'sun': return 'sunday';
      default: return abbreviatedDay;
    }
  }

  Widget _buildNextButton(bool isSmallScreen) {
    return Center(

      child: Center(
        child: SizedBox(
          width: 160,
          height: 60,
          child: ElevatedButton(
            onPressed: () {
              if (!areAllFieldsValid()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please select a time for each chosen day for both departure and return.')),
                );
                return;
              }

              final selectedDepartureRouteData = _departureRoutes.firstWhere((r) => r.id == _selectedDepartureRoute!);
              final selectedReturnRouteData = _returnRoutes.firstWhere((r) => r.id == _selectedReturnRoute!);

              final int departureRouteId = selectedDepartureRouteData.id;
              final int returnRouteId = selectedReturnRouteData.id;
              final int departurePickUpId = selectedDepartureRouteData.points.first.id;

              final int departureDropOffId = selectedDepartureRouteData.points.last.id;
              final int returnPickUpId = selectedReturnRouteData.points.first.id;
              final int returnDropOffId = selectedReturnRouteData.points.last.id;

              final departureSchedule = _selectedDepartureTimes[_selectedDepartureRoute!]!;
              final returnSchedule = _selectedReturnTimes[_selectedReturnRoute!]!;

              final Map<String, Object> selectionData = {
                'departureRouteId': departureRouteId,
                'departurePickUpId': departurePickUpId,
                'departureDropOffId': departureDropOffId,
                'departureSchedule': Map<String, String>.from(departureSchedule),
                'returnRouteId': returnRouteId,
                'returnPickUpId': returnPickUpId,
                'returnDropOffId': returnDropOffId,
                'returnSchedule': Map<String, String>.from(returnSchedule),
                // Pass the correct departure points list
                'points': _selectedDeparturePoints,
              };

              widget.onNext(selectionData);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.blue,
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Next',
              style: TextStyle(
                  fontSize: isSmallScreen ? 16 : 18,
                  color: Colors.white),
            ),
          ),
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
                    onPressed: widget.onChangeDestination,
                    child: Text(
                      'Change',
                      style: TextStyle(color: ColorManager.blue, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildPickUpDropOffAddresses(),
              const SizedBox(height: 30),
              buildAvaliableDepartureSection(isSmallScreen),
              const SizedBox(height: 15),
              buildAvaliableReturnSection(isSmallScreen),
              const SizedBox(height: 15),
            ]
        )
    );
  }

  Widget _buildRouteCard({
    required int routeNumber,
    required String days,
    required String pickUpPoint,
    required Map<String, List<String>> timesByDay,
    required bool isSmallScreen,
    required Map<String, String?>? selectedTimesForThisRoute,
    required Function(String day, String time) onTimeSelected,
    required VoidCallback onCustomize,
    required bool isDepartureCard,
    required List<Point> points,
  }) {
    final bool isThisRouteSelected = isDepartureCard
        ? _selectedDepartureRoute == routeNumber
        : _selectedReturnRoute == routeNumber;

    return Center(
      child: SizedBox(
        width: 572,
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          color: ColorManager.lightBlue1,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset('assets/images/png/route.png', color: ColorManager.black, width: 24, height: 24,),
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
                      groupValue: isDepartureCard ? _selectedDepartureRoute : _selectedReturnRoute,
                      onChanged: (int? value) {
                        setState(() {
                          if (isDepartureCard) {
                            _selectedDepartureRoute = value;
                            final selectedRoute = _departureRoutes.firstWhere((r) => r.id == value);
                            // Only update points for DEPARTURE routes
                            _selectedDeparturePoints = selectedRoute.points;
                          } else {
                            _selectedReturnRoute = value;
                            // DO NOT update points for the return route.
                          }
                        });
                      },
                      activeColor: ColorManager.blue,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 25.0),
                  child: GestureDetector(
                    onTap: () { debugPrint('View Route $routeNumber Tapped!'); },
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
                Text('Days: $days', style: TextStyle(fontSize: isSmallScreen ? 13 : 14, color: ColorManager.darkGray)),
                Text('Pick-Up Point: ${widget.pickUpAddress}', style: TextStyle(fontSize: isSmallScreen ? 13 : 14, color: ColorManager.darkGray)),
                const SizedBox(height: 15),
                _buildDailyTimeSections(
                  dailyTimes: timesByDay,
                  isSmallScreen: isSmallScreen,
                  selectedTimesForRoute: selectedTimesForThisRoute,
                  onTimeSelected: onTimeSelected,
                  isEnabled: isThisRouteSelected,
                ),
                if (isThisRouteSelected) ...[
                  const SizedBox(height: 20),
                  Center(
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: onCustomize,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorManager.lightBlue1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Customize',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 16 : 18,
                            color: ColorManager.blue,
                          ),
                        ),
                      ),
                    ),
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeButtons({
    required List<String> times,
    required bool isSmallScreen,
    required String? selectedTime,
    required ValueChanged<String> onTimeSelected,
    required bool isEnabled,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: times.map((time) {
          final isSelected = time == selectedTime;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: SizedBox(
              height: 38,
              child: OutlinedButton(
                onPressed: isEnabled ? () => onTimeSelected(time) : null,
                style: OutlinedButton.styleFrom(
                  backgroundColor: isSelected ? ColorManager.blue : Colors.transparent,
                  side: BorderSide(
                    color: isSelected ? ColorManager.blue : ColorManager.darkGray.withOpacity(0.5),
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  time,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    color: isSelected ? Colors.white : ColorManager.darkGray.withOpacity(0.7),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDailyTimeSections({
    required Map<String, List<String>> dailyTimes,
    required bool isSmallScreen,
    required Map<String, String?>? selectedTimesForRoute,
    required Function(String day, String time) onTimeSelected,
    required bool isEnabled,
  }) {
    if (dailyTimes.isEmpty) {
      return Text(
        "No available times for the selected days.",
        style: TextStyle(color: ColorManager.darkGray, fontStyle: FontStyle.italic),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: dailyTimes.entries.map((entry) {
        final day = entry.key;
        final times = entry.value;

        if (times.isEmpty) {
          return const SizedBox.shrink();
        }

        final dayDisplay = '${day[0].toUpperCase()}${day.substring(1)}';

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$dayDisplay Times',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: isSmallScreen ? 14 : 16,
                  color: ColorManager.darkGray,
                ),
              ),
              const SizedBox(height: 8),
              _buildTimeButtons(
                times: times,
                isSmallScreen: isSmallScreen,
                selectedTime: selectedTimesForRoute != null ? selectedTimesForRoute[day] : null,
                onTimeSelected: (time) => onTimeSelected(day, time),
                isEnabled: isEnabled,
              ),
            ],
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
            height: 28,
            thickness: 1,
            indent: 20,
            endIndent: 20,
            color: ColorManager.divider,
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_errorMessage != null)
            Center(child: Text(_errorMessage!))
          else if (areAllFieldsValid())
              _buildNextButton(isSmallScreen),
          const SizedBox(height: 20),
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
              SizedBox(height: 50, child: CustomPaint(painter: DashedLinePainter())),
              Icon(Icons.circle, color: ColorManager.blue, size: 10),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(widget.pickUpAddress, style: TextStyle(fontSize: 14, color: ColorManager.black, fontWeight: FontWeight.w700)),
                const SizedBox(height: 26),
                Text(widget.dropOffAddress, style: TextStyle(fontSize: 14, color: ColorManager.black, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAvaliableDepartureSection(bool isSmallScreen) {
    return GestureDetector(
      onTap: () => setState(() => _isAvaliableDepartureExpanded = !_isAvaliableDepartureExpanded),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 15.0),
        decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(15.0)),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(text: 'Available Departure Routes | ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ColorManager.black)),
                      TextSpan(text: 'Standard Times', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w300, color: ColorManager.black)),
                    ],
                  ),
                ),
                Icon(_isAvaliableDepartureExpanded ? Icons.expand_less : Icons.expand_more, color: ColorManager.blue),
              ],
            ),
            if (_isAvaliableDepartureExpanded && !_isLoading && _errorMessage == null)
              Padding(
                padding: const EdgeInsets.only(top: 15.0),
                child: Column(
                  children: _departureRoutes.map((route) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15.0),
                      child: _buildRouteCard(
                        routeNumber: route.id,
                        days: _formatDaysForDisplay(widget.selectedDaysPerWeek),
                        pickUpPoint: widget.pickUpAddress,
                        timesByDay: _getTimesForSelectedDays(route.schedule),
                        isSmallScreen: isSmallScreen,
                        selectedTimesForThisRoute: _selectedDepartureTimes[route.id],
                        onTimeSelected: (day, time) {
                          setState(() {
                            _selectedDepartureRoute = route.id;
                            _selectedDepartureTimes[route.id] ??= {};
                            _selectedDepartureTimes[route.id]![day] = time;
                          });
                        },
                        onCustomize: () => widget.onCustomize(route.id, widget.pickUpAddress, widget.selectedDaysPerWeek),
                        isDepartureCard: true,
                        points: route.points,
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildAvaliableReturnSection(bool isSmallScreen) {
    return GestureDetector(
      onTap: () => setState(() => _isAvaliableReturnExpanded = !_isAvaliableReturnExpanded),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 15.0),
        decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(15.0)),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(text: 'Available Return Routes | ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ColorManager.black)),
                      TextSpan(text: 'Standard Times', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w300, color: ColorManager.black)),
                    ],
                  ),
                ),
                Icon(_isAvaliableReturnExpanded ? Icons.expand_less : Icons.expand_more, color: ColorManager.blue),
              ],
            ),
            if (_isAvaliableReturnExpanded && !_isLoading && _errorMessage == null)
              Padding(
                padding: const EdgeInsets.only(top: 15.0),
                child: Column(
                  children: _returnRoutes.map((route) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15.0),
                      child: _buildRouteCard(
                        routeNumber: route.id,
                        days: _formatDaysForDisplay(widget.selectedDaysPerWeek),
                        pickUpPoint: widget.pickUpAddress,
                        timesByDay: _getTimesForSelectedDays(route.schedule),
                        isSmallScreen: isSmallScreen,
                        selectedTimesForThisRoute: _selectedReturnTimes[route.id],
                        onTimeSelected: (day, time) {
                          setState(() {
                            _selectedReturnRoute = route.id;
                            _selectedReturnTimes[route.id] ??= {};
                            _selectedReturnTimes[route.id]![day] = time;
                          });
                        },
                        onCustomize: () => widget.onCustomize(route.id, widget.pickUpAddress, widget.selectedDaysPerWeek),
                        isDepartureCard: false,
                        points: route.points,
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5, dashSpace = 3, startY = 0;
    final paint = Paint()
      ..color = ColorManager.blue
      ..strokeWidth = 1;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashWidth), paint);
      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}