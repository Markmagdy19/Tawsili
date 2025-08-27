import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../map/private/search_location_screen_priv_car.dart';
import '../../resources/color_manager.dart';
import 'SubscriptionPlanState-model.dart';
import 'location-provider.dart';


final searchQueryProvider = StateProvider<String>((ref) => '');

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
  required List<String> selectedDaysOfWeek,
  required String pickUpID,
  required String dropOffID,
  })? onNext;

  const SubscriptionPlanPrivateCarContent({super.key, this.onNext});

  @override
  ConsumerState<SubscriptionPlanPrivateCarContent> createState() =>
      _SubscriptionPlanPrivateCarContentState();
}

class _SubscriptionPlanPrivateCarContentState
    extends ConsumerState<SubscriptionPlanPrivateCarContent> {
  final TextEditingController _homeAddressController = TextEditingController();
  final TextEditingController _dropOffLocationController =
  TextEditingController();

  double _pickUpLat = 0.0;
  double _pickUpLng = 0.0;
  double _dropOffLat = 0.0;
  double _dropOffLng = 0.0;

  String _pickUpID = '';
  String _dropOffID = '';

  bool _showPickUpTimePicker = true;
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
    if (locationState.selectedPickUpAddress != null &&
        _homeAddressController.text != locationState.selectedPickUpAddress) {
      _homeAddressController.text = locationState.selectedPickUpAddress!;
      _pickUpID = locationState.selectedPickUpID ?? '';
    }
    _pickUpLat = locationState.selectedPickUpLat;
    _pickUpLng = locationState.selectedPickUpLng;

    if (locationState.selectedDropOffAddress != null &&
        _dropOffLocationController.text !=
            locationState.selectedDropOffAddress) {
      _dropOffLocationController.text = locationState.selectedDropOffAddress!;
      _dropOffID = locationState.selectedDropOffID ?? '';
    }
    _dropOffLat = locationState.selectedDropOffLat;
    _dropOffLng = locationState.selectedDropOffLng;

    _validateInputs();
  }


  bool _areAllFieldsValid() {
    final subscriptionPlanState = ref.read(subscriptionPlanProvider);

    final isPickUpAddressValid = _homeAddressController.text.isNotEmpty;
    final isDropOffAddressValid = _dropOffLocationController.text.isNotEmpty;
    final areDaysSelected = subscriptionPlanState.selectedDaysOfWeek.isNotEmpty;
    final isPickUpTimeValid = !(subscriptionPlanState.pickUpTime.hour == 0 && subscriptionPlanState.pickUpTime.minute == 0);
    final isDropOffTimeValid = !(subscriptionPlanState.dropOffTime.hour == 0 && subscriptionPlanState.dropOffTime.minute == 0);
    final isPickUpLocationValid = _pickUpLat != 0.0 && _pickUpLng != 0.0;
    final isDropOffLocationValid = _dropOffLat != 0.0 && _dropOffLng != 0.0;
    final isPickUpIdValid = _pickUpID.isNotEmpty;
    final isDropOffIdValid = _dropOffID.isNotEmpty;

    return isPickUpAddressValid &&
        isDropOffAddressValid &&
        areDaysSelected &&
        isPickUpTimeValid &&
        isDropOffTimeValid &&
        isPickUpLocationValid &&
        isDropOffLocationValid &&
        isPickUpIdValid &&
        isDropOffIdValid;
  }

  void _validateInputs() {
    setState(() {});
  }

  List<String> _formatSelectedDaysForOutput() {
    final subscriptionPlanState = ref.read(subscriptionPlanProvider);

    if (subscriptionPlanState.selectedDaysOfWeek.isEmpty) {
      return [];
    }
    final Map<String, String> dayMapping = {
      'SUN': 'sunday',
      'MON': 'monday',
      'TUE': 'tuesday',
      'WED': 'wednesday',
      'THU': 'thursday',
      'FRI': 'friday',
      'SAT': 'saturday',
    };
    return subscriptionPlanState.selectedDaysOfWeek
        .map((day) => dayMapping[day] ?? day.toLowerCase())
        .toList();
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
    final subscriptionPlanState = ref.watch(subscriptionPlanProvider);
    final subscriptionPlanNotifier = ref.read(subscriptionPlanProvider.notifier);

    final addressesAsyncValue = ref.watch(addressListProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateAddressFromProvider(locationState);
      }
    });

    final double horizontalPadding = 16;
    final double verticalPadding = isSmallScreen ? 12.0 : 20.0;
    final screenHeight = MediaQuery.of(context).size.height;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding, vertical: verticalPadding),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: screenHeight - topPadding - bottomPadding - (verticalPadding * 2) - kToolbarHeight,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPlanDetails(isSmallScreen),
            const Divider(height: 23, thickness: 1, color: ColorManager.divider),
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
                child: Text('Error loading addresses: ${err.toString()}', textAlign: TextAlign.center),
              ),
            ),
            const Divider(height: 23, thickness: 1, color: ColorManager.divider),
            _buildPickYourDaysSelection(isSmallScreen, subscriptionPlanState, subscriptionPlanNotifier),
            const Divider(height: 30, thickness: 1, color: ColorManager.divider),
            _buildSetYourFixedTime(isSmallScreen, subscriptionPlanState, subscriptionPlanNotifier),
            const Divider(height: 23, thickness: 1, color: ColorManager.divider),
            _buildNoteSection(isSmallScreen),
            // const Divider(height: 23, thickness: 1, color: ColorManager.divider),
            if (_areAllFieldsValid()) _buildNextButton(isSmallScreen),
            SizedBox(height: isSmallScreen ? 15 : 20),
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
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87),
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
              title: Text(address.address, style: const TextStyle(fontSize: 15)),
              onTap: () {
                final currentLocationType = locationNotifier.state.currentLocationTypeBeingSet;
                if (currentLocationType == LocationType.pickUp) {
                  locationNotifier.setPickUpLocation(address.address, address.latitude, address.longitude, id: address.id.toString());
                } else if (currentLocationType == LocationType.dropOff) {
                  locationNotifier.setDropOffLocation(address.address, address.latitude, address.longitude, id: address.id.toString());
                }
                setState(() {
                  _homeAddressController.text = locationNotifier.state.selectedPickUpAddress ?? '';
                  _pickUpLat = locationNotifier.state.selectedPickUpLat;
                  _pickUpLng = locationNotifier.state.selectedPickUpLng;
                  _pickUpID = locationNotifier.state.selectedPickUpID ?? '';
                  _dropOffLocationController.text = locationNotifier.state.selectedDropOffAddress ?? '';
                  _dropOffLat = locationNotifier.state.selectedDropOffLat;
                  _dropOffLng = locationNotifier.state.selectedDropOffLng;
                  _dropOffID = locationNotifier.state.selectedDropOffID ?? '';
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

  Widget _buildPlanDetails(bool isSmallScreen) {
    final packagesAsyncValue = ref.watch(packageListProvider);
    return packagesAsyncValue.when(
      data: (packages) {
        if (packages.isNotEmpty) {
          return Row(
            children: [
              Expanded(
                child: Text(
                  '${packages.first.title.tr()} ${'Subscription'.tr()}',
                  style: TextStyle(
                    fontSize: isSmallScreen ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.blue,
                  ),
                ),
              ),
              const Icon(Icons.radio_button_checked, color: Colors.blue),
            ],
          );
        }
        return const Text('No packages available.');
      },
      loading: () => const CircularProgressIndicator(),
      error: (err, stack) => Text('Error: $err'),
    );
  }

  Widget _buildDestinationSection(bool isSmallScreen, LocationNotifier locationNotifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text( 'Destination', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87)),
        const SizedBox(height: 10),
        _buildDestinationInputField(
          controller: _homeAddressController,
          hintText: 'Enter_Pick_up_Location'.tr(),
          locationType: LocationType.pickUp,
          onLocationIconTap: (type) async {
            locationNotifier.setCurrentLocationTypeBeingSet(type);
            final result = await Navigator.push<Map<String, dynamic>>(context, MaterialPageRoute(builder: (context) => const SearchLocationScreen()));
            if (result != null && mounted) {
              setState(() {
                _homeAddressController.text = result['address'];
                _pickUpLat = result['latitude'];
                _pickUpLng = result['longitude'];
                _pickUpID = result['id'].toString();
              });
              _validateInputs();
              locationNotifier.clearLocationTypeBeingSet();
            }
          },
        ),
        const SizedBox(height: 12),
        _buildDestinationInputField(
          controller: _dropOffLocationController,
          hintText: 'Drop_off_Location'.tr(),
          locationType: LocationType.dropOff,
          onLocationIconTap: (type) async {
            locationNotifier.setCurrentLocationTypeBeingSet(type);
            final result = await Navigator.push<Map<String, dynamic>>(context, MaterialPageRoute(builder: (context) => const SearchLocationScreen()));
            if (result != null && mounted) {
              setState(() {
                _dropOffLocationController.text = result['address'];
                _dropOffLat = result['latitude'];
                _dropOffLng = result['longitude'];
                _dropOffID = result['id'].toString();
              });
              _validateInputs();
              locationNotifier.clearLocationTypeBeingSet();
            }
          },
        ),
      ],
    );
  }

  Widget _buildDestinationInputField({
    required TextEditingController controller,
    required String hintText,
    required Function(LocationType) onLocationIconTap,
    required LocationType locationType,
  }) {
    return SizedBox(
      height: 50,
      child: TextField(
        controller: controller,
        onTap: () {
          ref.read(locationProvider.notifier).setCurrentLocationTypeBeingSet(locationType);
          ref.read(searchQueryProvider.notifier).state = controller.text;
        },
        onChanged: (text) {
          ref.read(locationProvider.notifier).setCurrentLocationTypeBeingSet(locationType);
          ref.read(searchQueryProvider.notifier).state = text;
          _validateInputs();
        },
        decoration: InputDecoration(
          hintText: hintText,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide:  BorderSide(color: ColorManager.blue)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide:  BorderSide(color: ColorManager.blue)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide:  BorderSide(color: ColorManager.blue, width: 2)),
          suffixIcon: IconButton(
            icon: const Icon(Icons.location_on_outlined, color: Colors.black),
            onPressed: () => onLocationIconTap(locationType),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        ),
      ),
    );
  }

  Widget _buildPickYourDaysSelection(bool isSmallScreen, SubscriptionPlanState state, SubscriptionPlanNotifier notifier) {
    final List<String> days = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Pick_Your_Days'.tr(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 16),

        // The main container holding the day bubbles.
        Container(
          height: 60, // Increased height for better padding.
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8), // Padding inside the container.
          decoration: BoxDecoration(
            color: const Color(0x1A4285F4),            // A very rounded border to create the "pill" shape.
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            // Distribute the day bubbles evenly across the container.
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: days.map((day) {
              // Check if the current day is selected from the provider state.
              final isSelected = state.selectedDaysOfWeek.contains(day);

              // Use GestureDetector to make each day tappable.
              return GestureDetector(
                onTap: () {
                  // Use the existing notifier to toggle the day and validate inputs.
                  notifier.toggleDay(day);
                  _validateInputs();
                },
                child: Container(
                  // Using a fixed size for a perfect circle.
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    // The shape is a circle.
                    shape: BoxShape.circle,
                    // If selected, the color is white; otherwise, it's transparent.
                    color: isSelected ? Colors.white : Colors.transparent,
                    // Add a more defined shadow when selected to lift it off the background.
                    boxShadow: isSelected
                        ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      )
                    ]
                        : null,
                  ),
                  // Center the text inside the circle.
                  child: Center(
                    child: Text(
                      day,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        // Make unselected text gray for better contrast.
                        color: isSelected ? Colors.black : Colors.grey[600],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
  Widget _buildSetYourFixedTime(
      bool isSmallScreen, SubscriptionPlanState state, SubscriptionPlanNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Set Your Fixed Time'.tr(),
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 15),

        // 1. Add the Toggle Buttons
        _buildTimeToggleButtons(),
        const SizedBox(height: 15),

        // 2. Conditionally show the active time picker
        if (_showPickUpTimePicker)
          _buildInlineTimePicker(
            key: const ValueKey('pickup_picker'),
            initialTime: state.pickUpTime,
            onTimeChanged: (newTime) {
              notifier.setPickUpTime(newTime);
              _validateInputs();
            },
            isSmallScreen: isSmallScreen,
          ),
        if (_showDropOffTimePicker)
          _buildInlineTimePicker(
            key: const ValueKey('dropoff_picker'),
            initialTime: state.dropOffTime,
            onTimeChanged: (newTime) {
              notifier.setDropOffTime(newTime);
              _validateInputs();
            },
            isSmallScreen: isSmallScreen,
          ),
        const SizedBox(height: 15),

        // 3. Add the time summary widget
        _buildTimeSummary(state, context),
      ],
    );
  }


  Widget _buildTimeSummary(SubscriptionPlanState state, BuildContext context) {
    bool isTimeSet(TimeOfDay time) => !(time.hour == 0 && time.minute == 0);
    const activeStyle = TextStyle(fontSize: 15, color: Colors.black, fontWeight: FontWeight.w500);
    const activeBoldStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black);
    final inactiveStyle = TextStyle(fontSize: 15, color: Colors.grey.shade600, fontWeight: FontWeight.w500);

    return Column(
      children: [
        InkWell(
          onTap: () => setState(() {
            _showPickUpTimePicker = true;
            _showDropOffTimePicker = false;
          }),
          child: Row(
            children: [
              Icon(_showPickUpTimePicker ? Icons.circle : Icons.circle_outlined, size: 12, color: Colors.black),
              const SizedBox(width: 12),
              Text('Pick-Up Time', style: _showPickUpTimePicker ? activeStyle : inactiveStyle),
              const Spacer(),
              Text(
                isTimeSet(state.pickUpTime) ? state.pickUpTime.format(context) : '--',
                style: _showPickUpTimePicker ? activeBoldStyle : inactiveStyle,
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Divider(indent: 24, height: 1, thickness: 0.5),
        ),
        InkWell(
          onTap: () => setState(() {
            _showPickUpTimePicker = false;
            _showDropOffTimePicker = true;
          }),
          child: Row(
            children: [
              Icon(_showDropOffTimePicker ? Icons.circle : Icons.circle_outlined, size: 12, color: Colors.black),
              const SizedBox(width: 12),
              Text('Drop-Off Time', style: _showDropOffTimePicker ? activeStyle : inactiveStyle),
              const Spacer(),
              Text(
                isTimeSet(state.dropOffTime) ? state.dropOffTime.format(context) : '--',
                style: _showDropOffTimePicker ? activeBoldStyle : inactiveStyle,
              ),
            ],
          ),
        ),
      ],
    );
  }





  Widget _buildTimeToggleButtons() {
    return Row(
      children: [
        Expanded(
          child: _buildToggleButton(
            label: 'Pick-Up Time'.tr(),
            isSelected: _showPickUpTimePicker,
            onTap: () {
              setState(() {
                _showPickUpTimePicker = true;
                _showDropOffTimePicker = false;
              });
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildToggleButton(
            label: 'Drop-Off Time'.tr(),
            isSelected: _showDropOffTimePicker,
            onTap: () {
              setState(() {
                _showPickUpTimePicker = false;
                _showDropOffTimePicker = true;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildToggleButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: isSelected
            ? BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFFFFF), Color(0xAD4285F4)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 2],
          ),
          borderRadius: BorderRadius.circular(15.0),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.8),
              blurRadius: 0,
              offset: const Offset(0, 3),
            ),
          ],
        )
            : BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(15.0),
          border: Border.all(color: Colors.grey),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
















  Widget _buildInlineTimePicker({
    required Key key,
    required TimeOfDay initialTime,
    required Function(TimeOfDay) onTimeChanged,
    required bool isSmallScreen,
  }) {
    final double itemExtent = isSmallScreen ? 40 : 50;
    final double fontSize = 16;
    TimeOfDay tempTime = initialTime;

    return Container(
      key: key,
      height: itemExtent * 3, // Sets the total height for 3 visible items
      child: Stack(
        alignment: Alignment.center, // This centers the decoration vertically
        children: [
          // 1. Decoration Layer (Bottom of the Stack)
          // This container is the blue highlight box.
          Container(
            height: itemExtent, // It's exactly the height of one item
            decoration: BoxDecoration(
              color: const Color(0x1A4285F4),              borderRadius: BorderRadius.circular(15.0),
            ),
          ),

          // 2. Time Wheels Layer (Top of the Stack)
          // This Row contains the scrollable time wheels.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _TimeWheel(
                    values: List.generate(12, (i) => (i + 1).toString().padLeft(2, '0')),
                    initialValue: initialTime.hourOfPeriod - 1,
                    onSelected: (index) {
                      int selectedHour = index + 1;
                      tempTime = TimeOfDay(
                        hour: tempTime.period == DayPeriod.am ? (selectedHour == 12 ? 0 : selectedHour) : (selectedHour == 12 ? 12 : selectedHour + 12),
                        minute: tempTime.minute,
                      );
                      onTimeChanged(tempTime);
                    },
                    itemExtent: itemExtent,
                    fontSize: fontSize,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: _TimeWheel(
                    values: List.generate(60, (i) => i.toString().padLeft(2, '0')),
                    initialValue: initialTime.minute,
                    onSelected: (index) {
                      tempTime = TimeOfDay(hour: tempTime.hour, minute: index);
                      onTimeChanged(tempTime);
                    },
                    itemExtent: itemExtent,
                    fontSize: fontSize,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: _TimeWheel(
                    values: const ['AM', 'PM'],
                    initialValue: initialTime.period == DayPeriod.am ? 0 : 1,
                    onSelected: (index) {
                      int newHour = tempTime.hour;
                      if (index == 0 && tempTime.hour >= 12) newHour -= 12;
                      if (index == 1 && tempTime.hour < 12) newHour += 12;
                      tempTime = TimeOfDay(hour: newHour, minute: tempTime.minute);
                      onTimeChanged(tempTime);
                    },
                    itemExtent: itemExtent,
                    fontSize: fontSize,
                  ),
                ),
                const Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.center,
                    child: Icon(Icons.check, color: Colors.blue, size: 24),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteSection(bool isSmallScreen) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Note!', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black)),
          const SizedBox(height: 5),
          Text(
            'The driver will only wait for 15 minutes. After this grace period, the ride may be cancelled. Please be on time.',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton(bool isSmallScreen) {
    return Center(
      child: ElevatedButton(
        onPressed: () {
          if (widget.onNext != null && _areAllFieldsValid()) {
            final state = ref.read(subscriptionPlanProvider);
            widget.onNext!(
              pickUpAddress: _homeAddressController.text,
              pickUpLat: _pickUpLat,
              pickUpLng: _pickUpLng,
              dropOffAddress: _dropOffLocationController.text,
              dropOffLat: _dropOffLat,
              dropOffLng: _dropOffLng,
              pickUpTime: _formatTimeOfDay(state.pickUpTime),
              dropOffTime: _formatTimeOfDay(state.dropOffTime),
              selectedDaysOfWeek: _formatSelectedDaysForOutput(),
              pickUpID: _pickUpID,
              dropOffID: _dropOffID,
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
        ),
        child: const Text('Next', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }
}

class _TimeWheel extends StatefulWidget {
  const _TimeWheel({
    required this.values,
    required this.initialValue,
    required this.onSelected,
    required this.itemExtent,
    required this.fontSize,
  });

  final List<String> values;
  final int initialValue;
  final Function(int) onSelected;
  final double itemExtent;
  final double fontSize;

  @override
  State<_TimeWheel> createState() => _TimeWheelState();
}

class _TimeWheelState extends State<_TimeWheel> {
  late int _selectedIndex;
  late FixedExtentScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialValue;
    _scrollController = FixedExtentScrollController(initialItem: _selectedIndex);
  }

  @override
  void didUpdateWidget(covariant _TimeWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue && widget.initialValue != _selectedIndex) {
      if (_scrollController.hasClients) {
        _scrollController.animateToItem(
          widget.initialValue,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
      setState(() {
        _selectedIndex = widget.initialValue;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListWheelScrollView.useDelegate(
      controller: _scrollController,
      itemExtent: widget.itemExtent,
      perspective: 0.005,
      diameterRatio: 1.2,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: (index) {
        setState(() {
          _selectedIndex = index;
        });
        widget.onSelected(index);
      },
      childDelegate: ListWheelChildBuilderDelegate(
        builder: (context, index) {
          if (index < 0 || index >= widget.values.length) return null;
          final isSelected = index == _selectedIndex;
          final style = TextStyle(
            fontSize: widget.fontSize,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.black : Colors.grey.shade500,
          );
          return Center(child: Text(widget.values[index], style: style));
        },
        childCount: widget.values.length,
      ),
    );
  }
}