// subscribe_plan_Private_car.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod
import '../../map/search_location_screen.dart';
import '../../resources/color_manager.dart';
import 'location-provider.dart'; // Import your LocationProvider

// Remove the following duplicated LocationType enum definition
// enum LocationType { pickUp, dropOff }

// Remove the following Dummy LocationState and LocationNotifier classes entirely
// @immutable
// class LocationState {
//   final String? selectedPickUpAddress;
//   final double? selectedPickUpLat;
//   final double? selectedPickUpLng;
//   final String? selectedDropOffAddress;
//   final double? selectedDropOffLat;
//   final double? selectedDropOffLng;
//   final LocationType? currentLocationTypeBeingSet;

//   const LocationState({
//     this.selectedPickUpAddress,
//     this.selectedPickUpLat,
//     this.selectedPickUpLng,
//     this.selectedDropOffAddress,
//     this.selectedDropOffLat,
//     this.selectedDropOffLng,
//     this.currentLocationTypeBeingSet,
//   });

//   LocationState copyWith({
//     String? selectedPickUpAddress,
//     double? selectedPickUpLat,
//     double? selectedPickUpLng,
//     String? selectedDropOffAddress,
//     double? selectedDropOffLat,
//     double? selectedDropOffLng,
//     LocationType? currentLocationTypeBeingSet,
//   }) {
//     return LocationState(
//       selectedPickUpAddress: selectedPickUpAddress ?? this.selectedPickUpAddress,
//       selectedPickUpLat: selectedPickUpLat ?? this.selectedPickUpLat,
//       selectedPickUpLng: selectedPickUpLng ?? this.selectedPickUpLng,
//       selectedDropOffAddress: selectedDropOffAddress ?? this.selectedDropOffAddress,
//       selectedDropOffLat: selectedDropOffLat ?? this.selectedDropOffLat,
//       selectedDropOffLng: selectedDropOffLng ?? this.selectedDropOffLng,
//       currentLocationTypeBeingSet: currentLocationTypeBeingSet ?? this.currentLocationTypeBeingSet,
//     );
//   }
// }

// class LocationNotifier extends StateNotifier<LocationState> {
//   LocationNotifier() : super(const LocationState());

//   void setPickUpLocation(String address, double lat, double lng) {
//     state = state.copyWith(selectedPickUpAddress: address, selectedPickUpLat: lat, selectedPickUpLng: lng);
//   }

//   void setDropOffLocation(String address, double lat, double lng) {
//     state = state.copyWith(selectedDropOffAddress: address, selectedDropOffLat: lat, selectedDropOffLng: lng);
//   }

//   void setCurrentLocationTypeBeingSet(LocationType type) {
//     state = state.copyWith(currentLocationTypeBeingSet: type);
//   }

//   // Example of how SearchLocationScreen might update the location
//   // This would typically be in SearchLocationScreen after a location is selected.
//   void updateLocationBasedOnType(String address, double lat, double lng) {
//     if (state.currentLocationTypeBeingSet == LocationType.pickUp) {
//       setPickUpLocation(address, lat, lng);
//     } else if (state.currentLocationTypeBeingSet == LocationType.dropOff) {
//       setDropOffLocation(address, lat, lng);
//     }
//     state = state.copyWith(currentLocationTypeBeingSet: null); // Clear type after setting
//   }
// }

// Remove the following line as the locationProvider from location-provider.dart will be used
// final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>((ref) {
//   return LocationNotifier();
// });
// End of Dummy LocationState and LocationNotifier


// Change to ConsumerStatefulWidget
class SubscriptionPlanPrivateCarContent extends ConsumerStatefulWidget {
  final Function({
  required String pickUpAddress,
  required double pickUpLat,
  required double pickUpLng,
  required String dropOffAddress,
  required double dropOffLat,
  required double dropOffLng,
  required String pickUpTime,
  required String dropOffTime,
  required List<String> selectedDaysOfWeek, // Changed to List<String> directly
  })? onNext;

  const SubscriptionPlanPrivateCarContent({super.key, this.onNext});

  @override
  ConsumerState<SubscriptionPlanPrivateCarContent> createState() =>
      _SubscriptionPlanPrivateCarContentState();
}

// Change to ConsumerState
class _SubscriptionPlanPrivateCarContentState extends ConsumerState<SubscriptionPlanPrivateCarContent> {
  final Set<String> _selectedDaysOfWeek = {};
  final TextEditingController _homeAddressController = TextEditingController();
  final TextEditingController _dropOffLocationController = TextEditingController();

  // State for lat/lng, will be updated from provider
  // Change these to non-nullable double and initialize to 0.0 to match LocationState defaults
  double _pickUpLat = 0.0;
  double _pickUpLng = 0.0;
  double _dropOffLat = 0.0;
  double _dropOffLng = 0.0;


  TimeOfDay _pickUpTime = TimeOfDay(hour: 0, minute: 0);
  TimeOfDay _dropOffTime = TimeOfDay(hour: 0, minute: 0);

  bool _showPickUpTimePicker = false;
  bool _showDropOffTimePicker = false;

  static const double _smallScreenBreakpoint = 600.0;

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

  void _updateAddressFromProvider(LocationState locationState) {
    // Update controllers based on the current state from the provider
    if (locationState.selectedPickUpAddress != null &&
        _homeAddressController.text != locationState.selectedPickUpAddress) {
      _homeAddressController.text = locationState.selectedPickUpAddress!;
    }
    // Directly update lat/lng. Since LocationState has non-nullable doubles, they will be 0.0 if not set.
    _pickUpLat = locationState.selectedPickUpLat;
    _pickUpLng = locationState.selectedPickUpLng;

    if (locationState.selectedDropOffAddress != null &&
        _dropOffLocationController.text != locationState.selectedDropOffAddress) {
      _dropOffLocationController.text = locationState.selectedDropOffAddress!;
    }
    // Directly update lat/lng. Since LocationState has non-nullable doubles, they will be 0.0 if not set.
    _dropOffLat = locationState.selectedDropOffLat;
    _dropOffLng = locationState.selectedDropOffLng;

    _validateInputs(); // Re-validate inputs after updating address
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  void _adjustTime(
      TimeOfDay currentTime,
      String segment,
      int change,
      Function(TimeOfDay) updateState,
      ) {
    int newHour = currentTime.hour;
    int newMinute = currentTime.minute;

    if (segment == 'hour') {
      newHour = (currentTime.hour + change) % 24;
      if (newHour < 0) newHour += 24;
    } else if (segment == 'minute') {
      newMinute = (currentTime.minute + change) % 60;
      if (newMinute < 0) newMinute += 60;
    } else if (segment == 'period') {
      newHour = (currentTime.hour >= 12)
          ? currentTime.hour - 12
          : currentTime.hour + 12;
    }
    updateState(TimeOfDay(hour: newHour, minute: newMinute));
  }

  bool _areAllFieldsValid() {
    final bool isPickUpTimeSet = !(_pickUpTime.hour == 0 && _pickUpTime.minute == 0 && !_showPickUpTimePicker);
    final bool isDropOffTimeSet = !(_dropOffTime.hour == 0 && _dropOffTime.minute == 0 && !_showDropOffTimePicker);

    // Check that lat/lng are not their default 0.0 values, indicating a location has been selected.
    return _homeAddressController.text.isNotEmpty &&
        _dropOffLocationController.text.isNotEmpty &&
        _selectedDaysOfWeek.isNotEmpty &&
        isPickUpTimeSet &&
        isDropOffTimeSet &&
        _pickUpLat != 0.0 && _pickUpLng != 0.0 &&
        _dropOffLat != 0.0 && _dropOffLng != 0.0;
  }

  void _validateInputs() {
    setState(() {});
  }

  List<String> _formatSelectedDaysForOutput() {
    if (_selectedDaysOfWeek.isEmpty) {
      return [];
    }
    // Example: Convert 'SUN' to 'sunday' if your backend expects lowercase full names
    final Map<String, String> dayMapping = {
      'SUN': 'sunday',
      'MON': 'monday',
      'TUE': 'tuesday',
      'WED': 'wednesday',
      'THU': 'thursday',
      'FRI': 'friday',
      'SAT': 'saturday',
    };
    return _selectedDaysOfWeek.map((day) => dayMapping[day] ?? day.toLowerCase()).toList();
  }

  // Helper to format TimeOfDay to "HH:mm:ss" string
  String _formatTimeOfDay(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    final format = DateFormat('HH:mm:ss'); // Use HH for 24-hour format
    return format.format(dt);
  }


  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < _smallScreenBreakpoint;

    // Watch the location state from the provider
    final locationState = ref.watch(locationProvider);
    // Access the notifier to call methods
    final locationNotifier = ref.read(locationProvider.notifier);

    // Update text controllers and lat/lng when the provider's state changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateAddressFromProvider(locationState);
    });

    final double horizontalPadding = 0;
    final double verticalPadding = isSmallScreen ? 12.0 : 20.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding, vertical: verticalPadding),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight:
          MediaQuery.of(context).size.height - (verticalPadding * 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPlanDetails(isSmallScreen),
            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            _buildDestinationSection(isSmallScreen, locationNotifier), // Pass notifier
            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            _buildPickYourDaysSelection(isSmallScreen),
            const Divider(
              height: 30,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            _buildSetYourFixedTime(isSmallScreen),
            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            _buildNoteSection(isSmallScreen),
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
      ),
    );
  }

  Widget _buildPlanDetails(bool isSmallScreen) {
    final double titleFontSize = isSmallScreen ? 15 : 18;
    final double subtitleFontSize = isSmallScreen ? 13 : 15;
    final double iconSize = isSmallScreen ? 20 : 24;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Monthly'.tr(),
                style: TextStyle(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                  color: ColorManager.blue,
                ),
              ),
              SizedBox(width: isSmallScreen ? 4 : 5),
              Text(
                'Subscription'.tr(),
                style: TextStyle(
                  fontSize: subtitleFontSize,
                  color: ColorManager.blue,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.radio_button_checked,
            color: Colors.blue,
            size: iconSize,
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildDestinationSection(bool isSmallScreen, LocationNotifier locationNotifier) { // Accept notifier
    final double fieldSpacing = isSmallScreen ? 12 : 15;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Destination'.tr(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: isSmallScreen ? 8 : 10),
        _buildDestinationInputField(
          controller: _homeAddressController,
          hintText: 'Enter_Pick_up_Location'.tr(),
          readOnly: false,
          isSmallScreen: isSmallScreen,
          locationType: LocationType.pickUp,
          onLocationIconTap: (type) async {
            // Set the location type in the notifier before navigating
            locationNotifier.setCurrentLocationTypeBeingSet(type);
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchLocationScreen(),
              ),
            );
          },
        ),
        SizedBox(height: fieldSpacing),
        _buildDestinationInputField(
          controller: _dropOffLocationController,
          hintText: 'Drop_off_Location'.tr(),
          readOnly: false,
          isSmallScreen: isSmallScreen,
          locationType: LocationType.dropOff,
          onLocationIconTap: (type) async {
            // Set the location type in the notifier before navigating
            locationNotifier.setCurrentLocationTypeBeingSet(type);
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchLocationScreen(),
              ),
            );
          },
        ),
        SizedBox(height: isSmallScreen ? 8 : 10),
      ],
    );
  }

  Widget _buildDestinationInputField({
    required TextEditingController controller,
    required String hintText,
    bool readOnly = false,
    String? initialValue,
    required Function(LocationType) onLocationIconTap,
    required LocationType locationType,
    required bool isSmallScreen,
  }) {
    if (initialValue != null && controller.text.isEmpty) {
      controller.text = initialValue;
    }

    final double horizontalPadding = isSmallScreen ? 12 : 15;
    final double fontSize = isSmallScreen ? 13 : 14;
    final double iconSize = isSmallScreen ? 20 : 24;
    final double contentVerticalPadding = isSmallScreen ? 10 : 12;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ColorManager.blue),
      ),
      child: SizedBox(
        height: 66,

        child: TextField(
          controller: controller,
          readOnly: readOnly,
          decoration: InputDecoration(
            hintText: hintText,
            border: InputBorder.none,
            suffixIcon: IconButton(
              icon: Icon(Icons.location_on_outlined,
                  color: Colors.black, size: iconSize),
              onPressed: () async {
                // Call the onTap function to set the location type in the notifier
                onLocationIconTap(locationType);
              },
            ),
            contentPadding:
            EdgeInsets.symmetric(vertical: contentVerticalPadding),
          ),
          style: TextStyle(fontSize: fontSize),
          cursorColor: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildBulletText(String text, bool isSmallScreen) {
    final double bulletSize = isSmallScreen ? 6 : 8;
    final double fontSize = isSmallScreen ? 12 : 13;
    final double spacing = isSmallScreen ? 6 : 8;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 3.0 : 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: bulletSize, color: ColorManager.darkGray),
          SizedBox(width: spacing),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: fontSize, color: ColorManager.darkGray),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPickYourDaysSelection(bool isSmallScreen) {
    final double titleFontSize = isSmallScreen ? 15 : 18;
    final double containerPadding = isSmallScreen ? 8 : 10;
    final double dayButtonFontSize = isSmallScreen ? 12 : 14;
    final double dayButtonHorizontalPadding = isSmallScreen ? 18 : 22;
    final double dayButtonVerticalPadding = isSmallScreen ? 8 : 10;

    final List<String> days = [
      'SUN',
      'MON',
      'TUE',
      'WED',
      'THU',
      'FRI',
      'SAT',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pick_Your_Days'.tr(),
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 13),
        SizedBox(
          height: 66,
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: 0, vertical: containerPadding / 2),
            decoration: BoxDecoration(
                color: ColorManager.BlueNotification,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: const Color(0xFFBBDEFB))),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: days.map((day) {
                  final bool isSelected = _selectedDaysOfWeek.contains(day);
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedDaysOfWeek.remove(day);
                          } else {
                            _selectedDaysOfWeek.add(day);
                          }
                          _validateInputs();
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: dayButtonHorizontalPadding,
                          vertical: dayButtonVerticalPadding,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withOpacity(0.8)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(70),
                          boxShadow: isSelected
                              ? [
                            BoxShadow(
                              color: Colors.blue.shade200.withOpacity(0.5),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ]
                              : null,
                        ),
                        child: Text(
                          day,
                          style: TextStyle(
                              fontSize: dayButtonFontSize,
                              fontWeight: FontWeight.bold,
                              color: Colors.black),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSetYourFixedTime(bool isSmallScreen) {
    final double cardSpacing = isSmallScreen ? 8 : 10;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Set_Your_Fixed_Time'.tr(),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildTimePickerCardSelection(
                title: 'Pick_Up_Time'.tr(),
                time: _pickUpTime,
                onTap: () {
                  setState(() {
                    _showPickUpTimePicker = true;
                    _showDropOffTimePicker = false;
                  });
                },
                isSelected: _showPickUpTimePicker,
                isSmallScreen: isSmallScreen,
              ),
            ),
            SizedBox(width: cardSpacing),
            Expanded(
              child: _buildTimePickerCardSelection(
                title: 'Drop-Off Time',
                time: _dropOffTime,
                onTap: () {
                  setState(() {
                    _showDropOffTimePicker = true;
                    _showPickUpTimePicker = false;
                  });
                },
                isSelected: _showDropOffTimePicker,
                isSmallScreen: isSmallScreen,
              ),
            ),
          ],
        ),
        SizedBox(height: isSmallScreen ? 8 : 10),
        if (_showPickUpTimePicker)
          _buildInlineTimePicker(
            initialTime: _pickUpTime,
            onTimeChanged: (newTime) {
              setState(() => _pickUpTime = newTime);
              _validateInputs();
            },
            isSmallScreen: isSmallScreen,
          ),
        if (_showDropOffTimePicker)
          _buildInlineTimePicker(
            initialTime: _dropOffTime,
            onTimeChanged: (newTime) {
              setState(() => _dropOffTime = newTime);
              _validateInputs();
            },
            isSmallScreen: isSmallScreen,
          ),
        _buildBulletText('Picked Pick-Up Time: ${_pickUpTime.format(context)}',
            isSmallScreen),
        _buildBulletText(
          'Picked Drop-Off Time: ${_dropOffTime.format(context)}',
          isSmallScreen,
        ),
      ],
    );
  }

  Widget _buildTimePickerCardSelection({
    required String title,
    required TimeOfDay time,
    required VoidCallback onTap,
    required bool isSelected,
    required bool isSmallScreen,
  }) {
    final double verticalPadding = isSmallScreen ? 10 : 12;
    final double horizontalPadding = isSmallScreen ? 10 : 12;
    final double borderRadius = isSmallScreen ? 15 : 18;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: 55,
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: verticalPadding,
            horizontal: horizontalPadding,
          ),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Color(0xFF4285F4),
                Color(0xFFEEF6FF),
              ],
              stops: const [0.0, 0.9],
            )
                : null,
            color: isSelected ? null : Colors.blue.shade50,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.grey),
          ),
          child: Column(
            children: [
              SizedBox(height: 5),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ColorManager.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInlineTimePicker(
      {required TimeOfDay initialTime,
        required Function(TimeOfDay) onTimeChanged,
        required bool isSmallScreen}) {
    TimeOfDay tempTime = initialTime;

    final double itemExtent = isSmallScreen ? 40 : 50;
    final double fontSize = 20;
    final double ampmFontSize = 20;

    return Container(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          StatefulBuilder(
            builder: (context, setInternalState) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildTimeWheel(
                    values: List.generate(
                        12, (index) => (index + 1).toString().padLeft(2, '0')),
                    initialValue: tempTime.hourOfPeriod - 1,
                    onSelected: (index) {
                      int selectedHour = index + 1;
                      setInternalState(() {
                        tempTime = TimeOfDay(
                          hour: tempTime.period == DayPeriod.am
                              ? (selectedHour == 12 ? 0 : selectedHour)
                              : (selectedHour == 12 ? 12 : selectedHour + 12),
                          minute: tempTime.minute,
                        );
                        onTimeChanged(tempTime);
                      });
                    },
                    itemExtent: itemExtent,
                    fontSize: fontSize,
                    isSmallScreen: isSmallScreen,
                  ),
                  Text(':',
                      style:
                      TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold)),
                  _buildTimeWheel(
                    values: List.generate(
                        60, (index) => index.toString().padLeft(2, '0')),
                    initialValue: tempTime.minute,
                    onSelected: (index) {
                      setInternalState(() {
                        tempTime =
                            TimeOfDay(hour: tempTime.hour, minute: index);
                        onTimeChanged(tempTime);
                      });
                    },
                    itemExtent: itemExtent,
                    fontSize: fontSize,
                    isSmallScreen: isSmallScreen,
                  ),
                  SizedBox(width: isSmallScreen ? 8 : 10),
                  _buildTimeWheel(
                    values: ['AM', 'PM'],
                    initialValue: tempTime.period == DayPeriod.am ? 0 : 1,
                    onSelected: (index) {
                      setInternalState(() {
                        tempTime = TimeOfDay(
                          hour: tempTime.hour +
                              (index == 0 && tempTime.hour >= 12
                                  ? -12
                                  : (index == 1 && tempTime.hour < 12 ? 12 : 0)),
                          minute: tempTime.minute,
                        );
                        onTimeChanged(tempTime);
                      });
                    },
                    itemExtent: itemExtent,
                    fontSize: ampmFontSize,
                    isSmallScreen: isSmallScreen,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimePickerDialog(
      TimeOfDay initialTime, Function(TimeOfDay) onTimeChanged, bool isSmallScreen) {
    TimeOfDay tempTime = initialTime;

    final double dialogWidth = isSmallScreen ? MediaQuery.of(context).size.width * 0.8 : 400;
    final double dialogHeight = isSmallScreen ? 280 : 350;
    final double borderRadius = isSmallScreen ? 15 : 20;
    final double itemExtent = isSmallScreen ? 40 : 50;
    final double fontSize = isSmallScreen ? 22 : 28;
    final double ampmFontSize = isSmallScreen ? 16 : 20;
    final double buttonPadding = isSmallScreen ? 10 : 15;
    final double buttonFontSize = isSmallScreen ? 14 : 16;

    return Center(
      child: StatefulBuilder(
        builder: (context, setDialogState) {
          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(borderRadius),
            child: Container(
              width: dialogWidth,
              height: dialogHeight,
              padding: EdgeInsets.all(isSmallScreen ? 15 : 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Select Time',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 18 : 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 15 : 20),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildTimeWheel(
                          values: List.generate(
                              12, (index) => (index + 1).toString().padLeft(2, '0')),
                          initialValue: tempTime.hourOfPeriod - 1,
                          onSelected: (index) {
                            int selectedHour = index + 1;
                            setDialogState(() {
                              tempTime = TimeOfDay(
                                hour: tempTime.period == DayPeriod.am
                                    ? (selectedHour == 12 ? 0 : selectedHour)
                                    : (selectedHour == 12
                                    ? 12
                                    : selectedHour + 12),
                                minute: tempTime.minute,
                              );
                            });
                          },
                          itemExtent: itemExtent,
                          fontSize: fontSize,
                          isSmallScreen: isSmallScreen,
                        ),
                        Text(':',
                            style: TextStyle(
                                fontSize: fontSize, fontWeight: FontWeight.bold)),
                        _buildTimeWheel(
                          values: List.generate(
                              60, (index) => index.toString().padLeft(2, '0')),
                          initialValue: tempTime.minute,
                          onSelected: (index) {
                            setDialogState(() {
                              tempTime =
                                  TimeOfDay(hour: tempTime.hour, minute: index);
                            });
                          },
                          itemExtent: itemExtent,
                          fontSize: fontSize,
                          isSmallScreen: isSmallScreen,
                        ),
                        SizedBox(width: isSmallScreen ? 8 : 10),
                        _buildTimeWheel(
                          values: ['AM', 'PM'],
                          initialValue: tempTime.period == DayPeriod.am ? 0 : 1,
                          onSelected: (index) {
                            setDialogState(() {
                              tempTime = TimeOfDay(
                                hour: tempTime.hour +
                                    (index == 0 && tempTime.hour >= 12
                                        ? -12
                                        : (index == 1 && tempTime.hour < 12
                                        ? 12
                                        : 0)),
                                minute: tempTime.minute,
                              );
                            });
                          },
                          itemExtent: itemExtent,
                          fontSize: ampmFontSize,
                          isSmallScreen: isSmallScreen,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 15 : 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          padding:
                          EdgeInsets.symmetric(horizontal: buttonPadding),
                        ),
                        child: Text('Cancel',
                            style: TextStyle(fontSize: buttonFontSize, color: Colors.grey)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          onTimeChanged(tempTime);
                          Navigator.pop(context, tempTime);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(isSmallScreen ? 8 : 10),
                          ),
                          padding:
                          EdgeInsets.symmetric(horizontal: buttonPadding),
                        ),
                        child: Text('Select',
                            style: TextStyle(fontSize: buttonFontSize, color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeWheel({
    required List<String> values,
    required int initialValue,
    required Function(int) onSelected,
    required double itemExtent,
    required double fontSize,
    required bool isSmallScreen,
  }) {
    return SizedBox(
      width: itemExtent * 1.5,
      height: itemExtent * 3,
      child: ListWheelScrollView.useDelegate(
        controller: FixedExtentScrollController(initialItem: initialValue),
        itemExtent: itemExtent,
        perspective: 0.005,
        diameterRatio: 1.2,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: onSelected,
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (context, index) {
            if (index < 0 || index >= values.length) {
              return null;
            }
            return Center(
              child: Text(
                values[index],
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            );
          },
          childCount: values.length,
        ),
      ),
    );
  }

  Widget _buildNoteSection(bool isSmallScreen) {
    final double containerPadding = isSmallScreen ? 12 : 15;
    final double borderRadius = isSmallScreen ? 12 : 15;
    final double titleFontSize = isSmallScreen ? 11 : 12;
    final double contentFontSize = isSmallScreen ? 13 : 14;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(containerPadding),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: Colors.blue.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade100.withOpacity(isSmallScreen ? 0.4 : 0.5),
            offset: Offset(isSmallScreen ? 3 : 4, isSmallScreen ? 3 : 4),
            blurRadius: isSmallScreen ? 8 : 10,
            spreadRadius: isSmallScreen ? 0.5 : 1,
          ),
          BoxShadow(
            color: Colors.white.withOpacity(isSmallScreen ? 0.4 : 0.5),
            offset: Offset(isSmallScreen ? -3 : -4, isSmallScreen ? -3 : -4),
            blurRadius: isSmallScreen ? 8 : 10,
            spreadRadius: isSmallScreen ? 0.5 : 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Note!',
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: isSmallScreen ? 4 : 5),
          Text(
            'The Driver will only waits 15 minutes',
            style: TextStyle(fontSize: contentFontSize, color: Colors.grey.shade700),
            softWrap: true,
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton(bool isSmallScreen) {
    final double horizontalPadding = isSmallScreen ? 40 : 50;
    final double verticalPadding = isSmallScreen ? 12 : 15;
    final double fontSize = isSmallScreen ? 16 : 18;
    final double borderRadius = isSmallScreen ? 12 : 15;

    return Center(
      child: ElevatedButton(
        onPressed: () {
          print('Next button tapped!');
          print('Selected Pick-Up Time: ${_pickUpTime.format(context)}');
          print('Selected Drop-Off Time: ${_dropOffTime.format(context)}');
          print('Selected Days of Week: $_selectedDaysOfWeek');

          // Check if coordinates are not their default 0.0 value
          if (widget.onNext != null && _pickUpLat != 0.0 && _pickUpLng != 0.0 && _dropOffLat != 0.0 && _dropOffLng != 0.0) {
            widget.onNext!(
              pickUpAddress: _homeAddressController.text,
              pickUpLat: _pickUpLat,
              pickUpLng: _pickUpLng,
              dropOffAddress: _dropOffLocationController.text,
              dropOffLat: _dropOffLat,
              dropOffLng: _dropOffLng,
              pickUpTime: _formatTimeOfDay(_pickUpTime), // Format time here
              dropOffTime: _formatTimeOfDay(_dropOffTime), // Format time here
              selectedDaysOfWeek: _formatSelectedDaysForOutput(),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please ensure all required fields, including location coordinates, are set.')),
            );
          }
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
    );
  }
}