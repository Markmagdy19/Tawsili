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
    // This function is useful if the provider is updated by other means,
    // but our primary update mechanism is now the result from Navigator.pop.
    // It's safe to keep, but can be simplified if not needed elsewhere.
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
    // A helper function to print the status of each check
    bool log(String field, bool isValid) {
      // print('[VALIDATION] $field: $isValid');
      return isValid;
    }

    final subscriptionPlanState = ref.read(subscriptionPlanProvider);

    // We check each condition and store its result.
    // The log() function will print the result of each check.
    final isPickUpAddressValid = log('Pick-up address is not empty', _homeAddressController.text.isNotEmpty);
    final isDropOffAddressValid = log('Drop-off address is not empty', _dropOffLocationController.text.isNotEmpty);
    final areDaysSelected = log('At least one day is selected', subscriptionPlanState.selectedDaysOfWeek.isNotEmpty);
    final isPickUpTimeValid = log('Pick-up time has been set', !(subscriptionPlanState.pickUpTime.hour == 0 && subscriptionPlanState.pickUpTime.minute == 0));
    final isDropOffTimeValid = log('Drop-off time has been set', !(subscriptionPlanState.dropOffTime.hour == 0 && subscriptionPlanState.dropOffTime.minute == 0));
    final isPickUpLocationValid = log('Pick-up coordinates are valid', _pickUpLat != 0.0 && _pickUpLng != 0.0);
    final isDropOffLocationValid = log('Drop-off coordinates are valid', _dropOffLat != 0.0 && _dropOffLng != 0.0);
    final isPickUpIdValid = log('Pick-up ID is not empty', _pickUpID.isNotEmpty);
    final isDropOffIdValid = log('Drop-off ID is not empty', _dropOffID.isNotEmpty);

    // The final result is true only if ALL conditions are true
    final overallResult = isPickUpAddressValid &&
        isDropOffAddressValid &&
        areDaysSelected &&
        isPickUpTimeValid &&
        isDropOffTimeValid &&
        isPickUpLocationValid &&
        isDropOffLocationValid &&
        isPickUpIdValid &&
        isDropOffIdValid;

    // print('--- OVERALL RESULT: $overallResult ---');

    return overallResult;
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

    // Using addPostFrameCallback can cause multiple rebuilds.
    // It's better to update state directly when an action happens.
    // We'll leave it for now but the fix makes it less critical.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateAddressFromProvider(locationState);
      }
    });

    final double horizontalPadding = 0;
    final double verticalPadding = isSmallScreen ? 12.0 : 20.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding, vertical: verticalPadding),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height - (verticalPadding * 2),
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
            _buildPickYourDaysSelection(isSmallScreen, subscriptionPlanState, subscriptionPlanNotifier),
            const Divider(
              height: 30,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            _buildSetYourFixedTime(isSmallScreen, subscriptionPlanState, subscriptionPlanNotifier),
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
                print('--- DEBUG: Tapped on Saved Address ---');
                print('Address Name: ${address.address}');
                print('Latitude Value: ${address.latitude}');
                print('Longitude Value: ${address.longitude}');
                print('--------------------------------------');

                final currentLocationType =
                    locationNotifier.state.currentLocationTypeBeingSet;

                // Check if the current location being set is pick-up or drop-off
                if (currentLocationType == LocationType.pickUp) {
                  // Update the provider's state with the selected pick-up location
                  locationNotifier.setPickUpLocation(
                    address.address,
                    address.latitude,
                    address.longitude,
                    id: address.id.toString(),
                  );
                } else if (currentLocationType == LocationType.dropOff) {
                  // Update the provider's state with the selected drop-off location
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
                  _pickUpID = locationNotifier.state.selectedPickUpID ?? '';

                  _dropOffLocationController.text = locationNotifier.state.selectedDropOffAddress ?? '';
                  _dropOffLat = locationNotifier.state.selectedDropOffLat;
                  _dropOffLng = locationNotifier.state.selectedDropOffLng;
                  _dropOffID = locationNotifier.state.selectedDropOffID ?? '';
                });

                // Clear the location type being set and unfocus
                locationNotifier.clearLocationTypeBeingSet();
                ref.read(searchQueryProvider.notifier).state = '';
                FocusScope.of(context).unfocus();
                _validateInputs(); // Re-validate the form
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildPlanDetails(bool isSmallScreen) {
    final double titleFontSize = isSmallScreen ? 15 : 18;
    final double subtitleFontSize = isSmallScreen ? 13 : 15;
    final double iconSize = isSmallScreen ? 20 : 24;

    final packagesAsyncValue = ref.watch(packageListProvider);

    return packagesAsyncValue.when(
      data: (packages) {
        if (packages.isNotEmpty) {
          final firstPackage = packages.first;
          return Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      firstPackage.title.tr(),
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
        } else {
          return const Text('No packages available.');
        }
      },
      loading: () => const CircularProgressIndicator(),
      error: (err, stack) => Text('Error: $err'),
    );
  }


  // =======================================================================
  // ===== SECTION WITH KEY CHANGES ========================================
  // =======================================================================

  Widget _buildDestinationSection(
      bool isSmallScreen, LocationNotifier locationNotifier) {
    final double fieldSpacing = isSmallScreen ? 12 : 15;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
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
          hintText: 'Enter_Pick_up_Location'.tr(),
          readOnly: false,
          isSmallScreen: isSmallScreen,
          locationType: LocationType.pickUp,
          onLocationIconTap: (type) async { // <-- Made async
            locationNotifier.setCurrentLocationTypeBeingSet(type);

            // --- MODIFICATION START ---
            // Await the result from the search screen
            final result = await Navigator.push<Map<String, dynamic>>(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchLocationScreen(),
              ),
            );

            // If we get a result back and the widget is still mounted, update state
            if (result != null && mounted) {
              setState(() {
                final String address = result['address'];
                final double lat = result['latitude'];
                final double lng = result['longitude'];
                final String id = result['id'].toString();

                if (type == LocationType.pickUp) {
                  _homeAddressController.text = address;
                  _pickUpLat = lat;
                  _pickUpLng = lng;
                  _pickUpID = id;
                }
              });
              _validateInputs(); // Re-check if the form is valid
              locationNotifier.clearLocationTypeBeingSet();
            }
            // --- MODIFICATION END ---
          },
        ),
        SizedBox(height: fieldSpacing),
        _buildDestinationInputField(
          controller: _dropOffLocationController,
          hintText: 'Drop_off_Location'.tr(),
          readOnly: false,
          isSmallScreen: isSmallScreen,
          locationType: LocationType.dropOff,
          onLocationIconTap: (type) async { // <-- Made async
            locationNotifier.setCurrentLocationTypeBeingSet(type);

            // --- MODIFICATION START ---
            // Await the result from the search screen
            final result = await Navigator.push<Map<String, dynamic>>(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchLocationScreen(),
              ),
            );

            // If we get a result back and the widget is still mounted, update state
            if (result != null && mounted) {
              setState(() {
                final String address = result['address'];
                final double lat = result['latitude'];
                final double lng = result['longitude'];
                final String id = result['id'].toString();

                if (type == LocationType.dropOff) {
                  _dropOffLocationController.text = address;
                  _dropOffLat = lat;
                  _dropOffLng = lng;
                  _dropOffID = id;
                }
              });
              _validateInputs(); // Re-check if the form is valid
              locationNotifier.clearLocationTypeBeingSet();
            }
            // --- MODIFICATION END ---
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
            suffixIcon: IconButton(
              icon: Icon(Icons.location_on_outlined,
                  color: Colors.black, size: 20),
              onPressed: () {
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

  // =======================================================================
  // ===== END OF SECTION WITH KEY CHANGES =================================
  // =======================================================================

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
              style:
              TextStyle(fontSize: fontSize, color: ColorManager.darkGray),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPickYourDaysSelection(bool isSmallScreen, SubscriptionPlanState state, SubscriptionPlanNotifier notifier) {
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
        const SizedBox(height: 13),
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
                  final bool isSelected = state.selectedDaysOfWeek.contains(day);
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    child: GestureDetector(
                      onTap: () {
                        notifier.toggleDay(day);
                        _validateInputs();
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
                              offset: const Offset(0, 2),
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

  Widget _buildSetYourFixedTime(bool isSmallScreen, SubscriptionPlanState state, SubscriptionPlanNotifier notifier) {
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
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildTimePickerCardSelection(
                title: 'Pick_Up_Time'.tr(),
                time: state.pickUpTime,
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
                time: state.dropOffTime,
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
            initialTime: state.pickUpTime,
            onTimeChanged: (newTime) {
              notifier.setPickUpTime(newTime);
              _validateInputs();
            },
            isSmallScreen: isSmallScreen,
          ),
        if (_showDropOffTimePicker)
          _buildInlineTimePicker(
            initialTime: state.dropOffTime,
            onTimeChanged: (newTime) {
              notifier.setDropOffTime(newTime);
              _validateInputs();
            },
            isSmallScreen: isSmallScreen,
          ),
        _buildBulletText('Picked Pick-Up Time: ${state.pickUpTime.format(context)}',
            isSmallScreen),
        _buildBulletText(
          'Picked Drop-Off Time: ${state.dropOffTime.format(context)}',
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
                ? const LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Color(0xFF4285F4),
                Color(0xFFEEF6FF),
              ],
              stops: [0.0, 0.9],
            )
                : null,
            color: isSelected ? null : Colors.blue.shade50,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.grey),
          ),
          child: Column(
            children: [
              const SizedBox(height: 5),
              Text(
                title,
                style:  TextStyle(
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
      padding: const EdgeInsets.symmetric(vertical: 20),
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
                    values: const ['AM', 'PM'],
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
            color: Colors.blue.shade100
                .withOpacity(isSmallScreen ? 0.4 : 0.5),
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
          const Text(
            'Note!',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: isSmallScreen ? 4 : 5),
          Text(
            'The Driver will only waits 15 minutes',
            style: TextStyle(
                fontSize: contentFontSize, color: Colors.grey.shade700),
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

    final subscriptionPlanState = ref.read(subscriptionPlanProvider);

    return Center(
      child: ElevatedButton(
        onPressed: () {
          if (widget.onNext != null && _areAllFieldsValid()) {
            widget.onNext!(
              pickUpAddress: _homeAddressController.text,
              pickUpLat: _pickUpLat,
              pickUpLng: _pickUpLng,
              dropOffAddress: _dropOffLocationController.text,
              dropOffLat: _dropOffLat,
              dropOffLng: _dropOffLng,
              pickUpTime: _formatTimeOfDay(subscriptionPlanState.pickUpTime),
              dropOffTime: _formatTimeOfDay(subscriptionPlanState.dropOffTime),
              selectedDaysOfWeek: _formatSelectedDaysForOutput(),
              pickUpID: _pickUpID,
              dropOffID: _dropOffID,
            );
          } else {
            // This snackbar is unlikely to be shown now, but is good fallback.
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text(
                      'Please ensure all required fields are set.')),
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