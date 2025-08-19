import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../map/uni/search_location_screen_uni_bus.dart';
import '../privateCar/PrivateCar_subscription/location-provider.dart';
import '../privateCar/PrivateCar_subscription/subscribe_plan_Private_car.dart';
import '../resources/color_manager.dart';

// Create a new provider to manage the state of the selected days
final selectedDaysProvider = StateProvider<Set<String>>((ref) => {});

class DaysDestinationContent extends ConsumerStatefulWidget {
  final Function({
  required String pickUpAddress,
  required String dropOffAddress,
  required double pickUpLat,
  required double pickUpLng,
  required double dropOffLat,
  required double dropOffLng,
  required String pickUpTime,
  required String dropOffTime,
  required List<String> selectedDaysPerWeek,
  })? onNext;

  const DaysDestinationContent({super.key, this.onNext});

  @override
  ConsumerState<DaysDestinationContent> createState() => _DaysDestinationContentState();
}

class _DaysDestinationContentState extends ConsumerState<DaysDestinationContent> {
  final TextEditingController _homeAddressController = TextEditingController();
  final TextEditingController _dropOffLocationController = TextEditingController();

  // Remove the local state for _selectedDaysOfWeek
  // The state is now managed by the selectedDaysProvider
  TimeOfDay _pickUpTime = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay _dropOffTime = const TimeOfDay(hour: 0, minute: 0);

  bool _showPickUpTimePicker = false;
  bool _showDropOffTimePicker = false;

  double _pickUpLat = 0.0;
  double _pickUpLng = 0.0;
  double _dropOffLat = 0.0;
  double _dropOffLng = 0.0;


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
    if (locationState.selectedPickUpAddress != null &&
        _homeAddressController.text != locationState.selectedPickUpAddress) {
      _homeAddressController.text = locationState.selectedPickUpAddress!;
    }
    _pickUpLat = locationState.selectedPickUpLat;
    _pickUpLng = locationState.selectedPickUpLng;

    if (locationState.selectedDropOffAddress != null &&
        _dropOffLocationController.text != locationState.selectedDropOffAddress) {
      _dropOffLocationController.text = locationState.selectedDropOffAddress!;
    }
    _dropOffLat = locationState.selectedDropOffLat;
    _dropOffLng = locationState.selectedDropOffLng;

    _validateInputs();
  }

  // This function now updates the provider's state
  void _toggleSelectedDay(String day) {
    ref.read(selectedDaysProvider.notifier).update((state) {
      if (state.contains(day)) {
        state.remove(day);
      } else {
        state.add(day);
      }
      return Set.from(state); // Return a new set to trigger a rebuild
    });
    _validateInputs();
  }

  void _setPickUpTime(TimeOfDay time) {
    setState(() {
      _pickUpTime = time;
    });
  }

  void _setDropOffTime(TimeOfDay time) {
    setState(() {
      _dropOffTime = time;
    });
  }

  bool _areAllFieldsValid() {
    return _homeAddressController.text.isNotEmpty &&
        _dropOffLocationController.text.isNotEmpty &&
        ref.read(selectedDaysProvider).isNotEmpty && // Check the provider state
        _pickUpLat != 0.0 &&
        _pickUpLng != 0.0 &&
        _dropOffLat != 0.0 &&
        _dropOffLng != 0.0;
  }

  void _validateInputs() {
    setState(() {});
  }

  String _formatTimeOfDay(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    final format = DateFormat('HH:mm:ss');
    return format.format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < _smallScreenBreakpoint;

    final locationState = ref.watch(locationProvider);
    final locationNotifier = ref.read(locationProvider.notifier);

    ref.watch(searchQueryProvider);

    final addressesAsyncValue = ref.watch(addressListProvider);

    // Watch the selectedDaysProvider to get the latest state
    final selectedDays = ref.watch(selectedDaysProvider);


    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateAddressFromProvider(locationState);
    });

    final double horizontalPadding = 0;
    final double verticalPadding = isSmallScreen ? 12.0 : 20.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height - (verticalPadding * 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPickYourDaysSelection(isSmallScreen, selectedDays),
            const Divider(
              height: 40,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            _buildDestinationSection(isSmallScreen, locationNotifier),
            addressesAsyncValue.when(
              data: (addresses) {
                final currentQuery =
                locationState.currentLocationTypeBeingSet == LocationType.pickUp
                    ? _homeAddressController.text
                    : locationState.currentLocationTypeBeingSet == LocationType.dropOff
                    ? _dropOffLocationController.text
                    : '';

                List<Address> filteredAddresses = addresses.where((address) {
                  final bool matchesQuery = currentQuery.isEmpty ||
                      address.address.toLowerCase().contains(currentQuery.toLowerCase());
                  bool isPickUpAddress = address.address == locationState.selectedPickUpAddress;
                  bool isDropOffAddress = address.address == locationState.selectedDropOffAddress;

                  if (locationState.currentLocationTypeBeingSet == LocationType.pickUp) {
                    return matchesQuery && !isDropOffAddress;
                  } else if (locationState.currentLocationTypeBeingSet == LocationType.dropOff) {
                    return matchesQuery && !isPickUpAddress;
                  }
                  return matchesQuery;
                }).toList();

                bool showSuggestions = locationState.currentLocationTypeBeingSet != null &&
                    (currentQuery.isNotEmpty || filteredAddresses.isNotEmpty);

                return showSuggestions
                    ? _buildAddressList(filteredAddresses, locationNotifier)
                    : const SizedBox.shrink();
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Error loading addresses: ${err.toString()}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: () {
                        ref.invalidate(addressListProvider);
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            SizedBox(height: 10),
            if (_areAllFieldsValid()) _buildNextButton(isSmallScreen),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressList(List<Address> addresses, LocationNotifier locationNotifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        const Text(
          'Saved Addresses',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 5),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: addresses.length,
          itemBuilder: (context, index) {
            final address = addresses[index];
            return ListTile(
              leading: const Icon(Icons.circle, color: Color(0xFF4285F4), size: 10),
              title: Text(address.address,style: const TextStyle(fontSize: 15),),
              onTap: () {
                final currentLocationType =
                    locationNotifier.state.currentLocationTypeBeingSet;

                if (currentLocationType == LocationType.pickUp) {
                  locationNotifier.setPickUpLocation(
                    address.address,
                    address.latitude,
                    address.longitude,
                    id: address.id.toString(),
                  );
                } else if (currentLocationType == LocationType.dropOff) {
                  locationNotifier.setDropOffLocation(
                    address.address,
                    address.latitude,
                    address.longitude,
                    id: address.id.toString(),
                  );
                }

                setState(() {
                  _homeAddressController.text = locationNotifier.state.selectedPickUpAddress ?? '';
                  _pickUpLat = locationNotifier.state.selectedPickUpLat;
                  _pickUpLng = locationNotifier.state.selectedPickUpLng;

                  _dropOffLocationController.text = locationNotifier.state.selectedDropOffAddress ?? '';
                  _dropOffLat = locationNotifier.state.selectedDropOffLat;
                  _dropOffLng = locationNotifier.state.selectedDropOffLng;
                });

                locationNotifier.clearLocationTypeBeingSet();
                ref.read(searchQueryProvider.notifier).state = '';
                FocusScope.of(context).unfocus();
                _validateInputs();
              },
            );
          },
        ),
      ],
    );
  }

  void _clearPickUpLocation() {
    _homeAddressController.clear();
    ref.read(locationProvider.notifier).setPickUpLocation('', 0.0, 0.0);
    ref.read(searchQueryProvider.notifier).state = '';
    _validateInputs();
  }

  void _clearDropOffLocation() {
    _dropOffLocationController.clear();
    ref.read(locationProvider.notifier).setDropOffLocation('', 0.0, 0.0);
    ref.read(searchQueryProvider.notifier).state = '';
    _validateInputs();
  }

  Widget _buildDestinationSection(bool isSmallScreen, LocationNotifier locationNotifier) {
    final double fieldSpacing = isSmallScreen ? 12 : 15;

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
        SizedBox(height: isSmallScreen ? 8 : 10),
        _buildDestinationInputField(
          controller: _homeAddressController,
          hintText: 'Enter Pick-up Location',
          readOnly: true,
          isSmallScreen: isSmallScreen,
          locationType: LocationType.pickUp,
          onLocationIconTap: (type) async {
            locationNotifier.setCurrentLocationTypeBeingSet(type);
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchLocationUniScreen(),
              ),
            );
          },
          onClear: _clearPickUpLocation,
        ),
        SizedBox(height: fieldSpacing),
        _buildDestinationInputField(
          controller: _dropOffLocationController,
          hintText: 'Enter Drop-off Location',
          readOnly: true,
          isSmallScreen: isSmallScreen,
          locationType: LocationType.dropOff,
          onLocationIconTap: (type) async {
            locationNotifier.setCurrentLocationTypeBeingSet(type);
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchLocationUniScreen(),
              ),
            );
          },
          onClear: _clearDropOffLocation,
        ),
        SizedBox(height: isSmallScreen ? 8 : 10),
      ],
    );
  }

  Widget _buildDestinationInputField({
    required TextEditingController controller,
    required String hintText,
    bool readOnly = false,
    required Function(LocationType) onLocationIconTap,
    required LocationType locationType,
    required bool isSmallScreen,
    required VoidCallback onClear,
  }) {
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
          onTap: () {
            ref.read(locationProvider.notifier).setCurrentLocationTypeBeingSet(locationType);
            ref.read(searchQueryProvider.notifier).state = controller.text;
            setState(() {});
          },
          onChanged: (text) {
            ref.read(locationProvider.notifier).setCurrentLocationTypeBeingSet(locationType);
            ref.read(searchQueryProvider.notifier).state = text;
            _validateInputs();
          },
          decoration: InputDecoration(
            hintText: hintText,
            border: InputBorder.none,
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
              icon: Icon(Icons.clear, color: Colors.grey, size: 25),
              onPressed: onClear,
            )
                : IconButton(
              icon: Icon(Icons.location_on_outlined, color: Colors.black, size: 25),
              onPressed: () async {
                onLocationIconTap(locationType);
              },
            ),
            contentPadding: EdgeInsets.symmetric(vertical: contentVerticalPadding),
          ),
          style: TextStyle(fontSize: fontSize),
          cursorColor: Colors.blue,
        ),
      ),
    );
  }

  // Add the selectedDays parameter to this function
  Widget _buildPickYourDaysSelection(bool isSmallScreen, Set<String> selectedDays) {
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
                  final bool isSelected = selectedDays.contains(day);
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 0),
                    child: GestureDetector(
                      onTap: () {
                        _toggleSelectedDay(day);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: dayButtonHorizontalPadding,
                          vertical: dayButtonVerticalPadding,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white.withOpacity(0.8) : Colors.transparent,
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
              _setPickUpTime(newTime);
              _validateInputs();
            },
            isSmallScreen: isSmallScreen,
          ),
        if (_showDropOffTimePicker)
          _buildInlineTimePicker(
            initialTime: _dropOffTime,
            onTimeChanged: (newTime) {
              _setDropOffTime(newTime);
              _validateInputs();
            },
            isSmallScreen: isSmallScreen,
          ),
        _buildBulletText('Picked Pick-Up Time: ${_pickUpTime.format(context)}', isSmallScreen),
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
      {required TimeOfDay initialTime, required Function(TimeOfDay) onTimeChanged, required bool isSmallScreen}) {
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
                  Text(':', style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold)),
                  _buildTimeWheel(
                    values: List.generate(
                        60, (index) => index.toString().padLeft(2, '0')),
                    initialValue: tempTime.minute,
                    onSelected: (index) {
                      setInternalState(() {
                        tempTime = TimeOfDay(hour: tempTime.hour, minute: index);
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
                                  : (index == 1 && tempTime.hour < 12
                                  ? 12
                                  : 0)),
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

  Widget _buildTimeWheel({
    required List<String> values,
    required int initialValue,
    required Function(int) onSelected,
    required double itemExtent,
    required double fontSize,
    required bool isSmallScreen,
  }) {
    return SizedBox(
      height: itemExtent * 3,
      width: isSmallScreen ? 60 : 70,
      child: ListWheelScrollView.useDelegate(
        itemExtent: itemExtent,
        perspective: 0.003,
        magnification: 1.1,
        diameterRatio: 1.5,
        onSelectedItemChanged: onSelected,
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (context, index) {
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Note',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 10),
        _buildBulletText('You can only set fixed Pick-up and Drop-off locations.', isSmallScreen),
        _buildBulletText('You will be charged monthly.', isSmallScreen),
        _buildBulletText('You cannot change the locations once they are set.', isSmallScreen),
        _buildBulletText('If you want to use a different car, you need to resubscribe.', isSmallScreen),
      ],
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

  Widget _buildNextButton(bool isSmallScreen) {
    final locationState = ref.watch(locationProvider);
    final selectedDays = ref.watch(selectedDaysProvider);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SizedBox(
          width:168,
          height: 60,
          child: ElevatedButton(
            onPressed: () {
              if (_areAllFieldsValid()) {
                final formattedDays = selectedDays.toList();
                final formattedPickUpTime = _formatTimeOfDay(_pickUpTime);
                final formattedDropOffTime = _formatTimeOfDay(_dropOffTime);

                widget.onNext!(
                  pickUpAddress: locationState.selectedPickUpAddress!,
                  dropOffAddress: locationState.selectedDropOffAddress!,
                  pickUpLat: locationState.selectedPickUpLat,
                  pickUpLng: locationState.selectedPickUpLng,
                  dropOffLat: locationState.selectedDropOffLat,
                  dropOffLng: locationState.selectedDropOffLng,
                  pickUpTime: formattedPickUpTime,
                  dropOffTime: formattedDropOffTime,
                  selectedDaysPerWeek: formattedDays,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.blue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(
              'Next',
              style: TextStyle(fontSize: isSmallScreen ? 16 : 18),
            ),
          ),
        ),
      ),
    );
  }
}