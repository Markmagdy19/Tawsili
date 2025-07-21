import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod
import '../map/search_location_screen.dart';
import '../privateCar/PrivateCar_subscription/location-provider.dart';
import '../privateCar/PrivateCar_subscription/subscribe_plan_Private_car.dart';
import '../resources/color_manager.dart';

///////////////////////////////////////////////////////////////////////////////
// Change to ConsumerStatefulWidget
class DaysDestinationContent extends ConsumerStatefulWidget {
  final Function({
  required String pickUpAddress,
  required String dropOffAddress,
  required String pickUpTime,
  required String dropOffTime,
  required List<Map<String, String>> selectedDaysPerWeek,
  })? onNext;

  const DaysDestinationContent({super.key, this.onNext});

  @override
  ConsumerState<DaysDestinationContent> createState() =>
      _DaysDestinationContentState();
}

// Change to ConsumerState
class _DaysDestinationContentState extends ConsumerState<DaysDestinationContent> {
  final TextEditingController _homeAddressController = TextEditingController();
  final TextEditingController _dropOffLocationController = TextEditingController();

  // These will now be managed by Riverpod for addresses, but kept for other data
  // String _pickUpAddress = ''; // Managed by Riverpod
  // String _dropOffAddress = ''; // Managed by Riverpod
  final Set<String> _selectedDaysOfWeek = {};
  TimeOfDay _pickUpTime = TimeOfDay(hour: 0, minute: 0);
  TimeOfDay _dropOfDayTime = TimeOfDay(hour: 0, minute: 0);

  List<String> _recentPickUpAddresses = [];
  List<String> _recentDropOffAddresses = [];

  bool _showPickUpTimePicker = false;
  bool _showDropOffTimePicker = false;

  static const double _smallScreenBreakpoint = 600.0;

  @override
  void initState() {
    super.initState();
    _loadSavedData(); // Load non-address related data

    _homeAddressController.addListener(_validateInputs);
    _dropOffLocationController.addListener(_validateInputs);
  }

  @override
  void dispose() {
    _homeAddressController.removeListener(_validateInputs);
    _dropOffLocationController.removeListener(_validateAndSaveInputs);
    _homeAddressController.dispose();
    _dropOffLocationController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      // Addresses are now managed by Riverpod, so remove loading them here
      // _pickUpAddress = prefs.getString('pickUpAddress') ?? '';
      // _dropOffAddress = prefs.getString('dropOffAddress') ?? '';

      final List<String>? savedDays = prefs.getStringList('selectedDaysOfWeek');
      if (savedDays != null) {
        _selectedDaysOfWeek.addAll(savedDays);
      }

      final String? pickUpTimeJson = prefs.getString('pickUpTime');
      if (pickUpTimeJson != null) {
        final Map<String, dynamic> timeMap = jsonDecode(pickUpTimeJson);
        _pickUpTime = TimeOfDay(hour: timeMap['hour'], minute: timeMap['minute']);
      }

      final String? dropOffTimeJson = prefs.getString('dropOffTime');
      if (dropOffTimeJson != null) {
        final Map<String, dynamic> timeMap = jsonDecode(dropOffTimeJson);
        _dropOfDayTime = TimeOfDay(hour: timeMap['hour'], minute: timeMap['minute']);
      }

      _recentPickUpAddresses = prefs.getStringList('recentPickUpAddresses') ?? [];
      _recentDropOffAddresses = prefs.getStringList('recentDropOffAddresses') ?? [];

      // Set initial text controller values from SharedPreferences for addresses
      // This will be overridden by Riverpod if a selection is made
      // _homeAddressController.text = _pickUpAddress;
      // _dropOffLocationController.text = _dropOffAddress;
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();

    // Addresses are now managed by Riverpod, so remove saving them here
    // prefs.setString('pickUpAddress', _pickUpAddress);
    // prefs.setString('dropOffAddress', _dropOffAddress);
    prefs.setStringList('selectedDaysOfWeek', _selectedDaysOfWeek.toList());

    prefs.setString('pickUpTime', jsonEncode({'hour': _pickUpTime.hour, 'minute': _pickUpTime.minute}));
    prefs.setString('dropOffTime', jsonEncode({'hour': _dropOfDayTime.hour, 'minute': _dropOfDayTime.minute}));

    prefs.setStringList('recentPickUpAddresses', _recentPickUpAddresses);
    prefs.setStringList('recentDropOffAddresses', _recentDropOffAddresses);
  }

  // This method will now update the Riverpod provider
  void _setPickUpAddress(String address) {
    ref.read(locationProvider.notifier).setSelectedAddress(address);
    _addRecentAddress(address, isPickUp: true);
    _saveData(); // Save recent addresses
  }

  // This method will now update the Riverpod provider
  void _setDropOffAddress(String address) {
    ref.read(locationProvider.notifier).setSelectedAddress(address);
    _addRecentAddress(address, isPickUp: false);
    _saveData(); // Save recent addresses
  }

  void _toggleSelectedDay(String day) {
    setState(() {
      if (_selectedDaysOfWeek.contains(day)) {
        _selectedDaysOfWeek.remove(day);
      } else {
        _selectedDaysOfWeek.add(day);
      }
      _saveData();
    });
  }

  void _setPickUpTime(TimeOfDay time) {
    setState(() {
      _pickUpTime = time;
      _saveData();
    });
  }

  void _setDropOffTime(TimeOfDay time) {
    setState(() {
      _dropOfDayTime = time;
      _saveData();
    });
  }

  void _addRecentAddress(String address, {required bool isPickUp}) {
    if (address.isEmpty) return;

    List<String> currentList = isPickUp ? _recentPickUpAddresses : _recentDropOffAddresses;

    currentList.remove(address);

    currentList.insert(0, address);

    if (currentList.length > 3) {
      currentList = currentList.sublist(0, 3);
    }

    setState(() {
      if (isPickUp) {
        _recentPickUpAddresses = currentList;
      } else {
        _recentDropOffAddresses = currentList;
      }
    });
  }

  bool _areAllFieldsValid() {
    // Now check against the Riverpod state for addresses
    final locationState = ref.watch(locationProvider);
    return locationState.selectedPickUpAddress != null &&
        locationState.selectedPickUpAddress!.isNotEmpty && // Corrected typo here
        locationState.selectedDropOffAddress != null &&
        locationState.selectedDropOffAddress!.isNotEmpty &&
        _selectedDaysOfWeek.isNotEmpty;
  }

  void _validateInputs() {
    setState(() {
      // No need to call _saveData here, it's called in specific setters
    });
  }

  void _validateAndSaveInputs() {
    setState(() {
      // This listener is for text field changes, which will call _setPickUpAddress/_setDropOffAddress
      // which in turn update Riverpod and save recent addresses.
      // So, we just need to trigger a rebuild for validation here.
    });
  }

  List<Map<String, String>> _formatSelectedDaysForOutput(
      Set<String> selectedDaysOfWeek) {
    if (selectedDaysOfWeek.isEmpty) {
      return [];
    }
    final List<String> orderedDaysFullNames = [
      'Sunday',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday'
    ];
    final List<String> sortedSelectedDays = orderedDaysFullNames
        .where((dayFullName) =>
        selectedDaysOfWeek.contains(dayFullName.substring(0, 3).toUpperCase()))
        .toList();

    return sortedSelectedDays.map((day) => {'day': day}).toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < _smallScreenBreakpoint;

    // Watch the location state from the provider
    final locationState = ref.watch(locationProvider);
    // Access the notifier to call methods
    final locationNotifier = ref.read(locationProvider.notifier);

    // Update text controllers when the provider's state changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (locationState.selectedPickUpAddress != null &&
          _homeAddressController.text != locationState.selectedPickUpAddress) {
        _homeAddressController.text = locationState.selectedPickUpAddress!;
      }
      if (locationState.selectedDropOffAddress != null &&
          _dropOffLocationController.text != locationState.selectedDropOffAddress) {
        _dropOffLocationController.text = locationState.selectedDropOffAddress!;
      }
      _validateInputs(); // Re-validate inputs after updating address
    });

    final double horizontalPadding = 0;
    final double verticalPadding = 0;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(horizontalPadding, verticalPadding, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPickYourDaysSelection(isSmallScreen),
          const Divider(
            height: 40,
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
          // _buildRecentAddressesSection(isSmallScreen),
          SizedBox(height: 30),
          _buildSetYourFixedTime(isSmallScreen),
          SizedBox(height: 20),
          _buildNoteSection(isSmallScreen),
          SizedBox(height: 30),
          if (_areAllFieldsValid()) _buildNextButton(isSmallScreen),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  // Widget _buildRecentAddressesSection(bool isSmallScreen) {
  //   final double bulletSize = isSmallScreen ? 8 : 8;
  //   final double fontSize = isSmallScreen ? 13 : 13;
  //   final double spacing = isSmallScreen ? 8 : 8;
  //
  //   // Watch the location state for addresses
  //   final locationState = ref.watch(locationProvider);
  //
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       if (_recentPickUpAddresses.isNotEmpty || _recentDropOffAddresses.isNotEmpty)
  //         Padding(
  //           padding: const EdgeInsets.only(bottom: 10),
  //           child: Text(
  //             'Recent Addresses',
  //             style: TextStyle(
  //               fontSize: 14,
  //               fontWeight: FontWeight.w600,
  //               color: Colors.black87,
  //             ),
  //           ),
  //         ),
  //       // Display only the most recent pick-up address if available
  //       if (_recentPickUpAddresses.isNotEmpty)
  //         GestureDetector(
  //           onTap: () {
  //             final String address = _recentPickUpAddresses.first;
  //             _setPickUpAddress(address); // Update Riverpod and text controller
  //           },
  //           child: Padding(
  //             padding: EdgeInsets.symmetric(vertical: 5),
  //             child: Row(
  //               children: [
  //                 Container(
  //                   width: bulletSize,
  //                   height: bulletSize,
  //                   decoration: BoxDecoration(
  //                     shape: BoxShape.circle,
  //                     border: Border.all(
  //                       color: ColorManager.darkGray,
  //                       width: 1.0,
  //                     ),
  //                   ),
  //                 ),
  //                 SizedBox(width: spacing),
  //                 Expanded(
  //                   child: Text(
  //                     'Pick-Up: ${_recentPickUpAddresses.first}',
  //                     style: TextStyle(
  //                       color: ColorManager.darkGray,
  //                       fontSize: fontSize,
  //                       fontWeight: FontWeight.w300,
  //                     ),
  //                     overflow: TextOverflow.ellipsis,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       // Add a small spacing if both are present
  //       if (_recentPickUpAddresses.isNotEmpty && _recentDropOffAddresses.isNotEmpty)
  //         SizedBox(height: 5),
  //
  //       // Display only the most recent drop-off address if available
  //       if (_recentDropOffAddresses.isNotEmpty)
  //         GestureDetector(
  //           onTap: () {
  //             final String address = _recentDropOffAddresses.first;
  //             _setDropOffAddress(address); // Update Riverpod and text controller
  //           },
  //           child: Padding(
  //             padding: EdgeInsets.symmetric(vertical: 5),
  //             child: Row(
  //               children: [
  //                 Container(
  //                   width: bulletSize,
  //                   height: bulletSize,
  //                   decoration: BoxDecoration(
  //                     shape: BoxShape.circle,
  //                     border: Border.all(
  //                       color: ColorManager.darkGray,
  //                       width: 1.0,
  //                     ),
  //                   ),
  //                 ),
  //                 SizedBox(width: spacing),
  //                 Expanded(
  //                   child: Text(
  //                     'Drop-Off: ${_recentDropOffAddresses.first}',
  //                     style: TextStyle(
  //                       color: ColorManager.darkGray,
  //                       fontSize: fontSize,
  //                       fontWeight: FontWeight.w300,
  //                     ),
  //                     overflow: TextOverflow.ellipsis,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //     ],
  //   );
  // }

  Widget _buildDestinationSection(bool isSmallScreen, LocationNotifier locationNotifier) { // Accept notifier
    final double fieldSpacing = 20;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Destination',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 10),
        _buildDestinationInputField(
          controller: _homeAddressController,
          hintText: 'Enter Pick-up Location',
          readOnly: false,
          isSmallScreen: isSmallScreen,
          onLocationIconTap: () async {
            // Set the location type in the notifier before navigating
            locationNotifier.setCurrentLocationTypeBeingSet(LocationType.pickUp);
            await Navigator.push<String>(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchLocationScreen(),
              ),
            );
            // The address will be updated via the Riverpod listener
          },
          onChanged: (value) {
            // Update Riverpod state directly from text field changes
            locationNotifier.setCurrentLocationTypeBeingSet(LocationType.pickUp); // Indicate type
            locationNotifier.setSelectedAddress(value);
          },
        ),
        SizedBox(height: fieldSpacing),
        _buildDestinationInputField(
          controller: _dropOffLocationController,
          hintText: 'Enter Drop-off Location',
          readOnly: false,
          isSmallScreen: isSmallScreen,
          onLocationIconTap: () async {
            // Set the location type in the notifier before navigating
            locationNotifier.setCurrentLocationTypeBeingSet(LocationType.dropOff);
            await Navigator.push<String>(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchLocationScreen(),
              ),
            );
            // The address will be updated via the Riverpod listener
          },
          onChanged: (value) {
            // Update Riverpod state directly from text field changes
            locationNotifier.setCurrentLocationTypeBeingSet(LocationType.dropOff); // Indicate type
            locationNotifier.setSelectedAddress(value);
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
    VoidCallback? onLocationIconTap,
    required bool isSmallScreen,
    required Function(String) onChanged,
  }) {
    // Initial value for controller will be handled by the post-frame callback
    // based on Riverpod state after _loadSavedData finishes or a selection is made.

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
              onPressed: onLocationIconTap,
            ),
            contentPadding:
            EdgeInsets.symmetric(vertical: contentVerticalPadding),
          ),
          style: TextStyle(fontSize: fontSize),
          cursorColor: Colors.blue,
          onChanged: onChanged,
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
          'Pick Your Days',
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
                          _toggleSelectedDay(day);
                          _validateAndSaveInputs();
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
                      ));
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
          'Set Your Fixed Time',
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
                title: 'Pick-Up Time',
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
                time: _dropOfDayTime,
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
              _setPickUpTime(newTime);
              _validateAndSaveInputs();
            },
            isSmallScreen: isSmallScreen,
          ),
        if (_showDropOffTimePicker)
          _buildInlineTimePicker(
            initialTime: _dropOfDayTime,
            onTimeChanged: (newTime) {
              _setDropOffTime(newTime);
              _validateAndSaveInputs();
            },
            isSmallScreen: isSmallScreen,
          ),
        _buildBulletText('Picked Pick-Up Time: ${_pickUpTime.format(context)}',
            isSmallScreen),
        _buildBulletText(
          'Picked Drop-Off Time: ${_dropOfDayTime.format(context)}',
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

    // Watch the location state for addresses to pass to onNext
    final locationState = ref.watch(locationProvider);

    return Center(
      child: ElevatedButton(
        onPressed: () {
          print('Next button tapped!');
          print('Selected Pick-Up Time: ${_pickUpTime.format(context)}');
          print('Selected Drop-Off Time: ${_dropOfDayTime.format(context)}');
          print('Selected Days of Week: ${_selectedDaysOfWeek}');

          _saveData(); // Save non-address data

          if (widget.onNext != null) {
            widget.onNext!(
              pickUpAddress: locationState.selectedPickUpAddress ?? '', // Use Riverpod state
              dropOffAddress: locationState.selectedDropOffAddress ?? '', // Use Riverpod state
              pickUpTime: _pickUpTime.format(context),
              dropOffTime: _dropOfDayTime.format(context),
              selectedDaysPerWeek:
              _formatSelectedDaysForOutput(_selectedDaysOfWeek),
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
