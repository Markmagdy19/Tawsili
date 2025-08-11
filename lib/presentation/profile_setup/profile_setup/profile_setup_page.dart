import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';
import 'package:tawsilii/presentation/resources/font_manager.dart';

import '../../map/edit-address/search_location_screen_edit_profile.dart';
import '../../privateCar/PrivateCar_subscription/location-provider.dart';
import '../../privateCar/PrivateCar_subscription/subscribe_plan_Private_car.dart';
import '../../resources/routes_manager.dart';
import '../../resources/strings_manager.dart';
import '../edit_address/edit_address.dart';
import '../edit_address/search_location_to_edit_address.dart';
import 'profile_Notifier.dart'; // Corrected import for profile_provider.dart

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  int? _selectedPaymentMethod;
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _showAddressField = true;

  String _selectedAddress = '';
  double _addressLat = 0.0;
  double _addressLng = 0.0;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Add a listener to the address controller to trigger a rebuild on text changes
    _addressController.addListener(_onAddressChanged);
  }

  void _onAddressChanged() {
    // This method is called whenever the text in _addressController changes.
    // Calling setState will rebuild the widget tree, which in turn
    // re-runs the filtering logic in the addressesAsyncValue.when block.
    setState(() {});
  }

  void _updateAddressFromProvider(LocationState locationState) {
    if (locationState.selectedPickUpAddress != null &&
        _addressController.text != locationState.selectedPickUpAddress) {
      _addressController.text = locationState.selectedPickUpAddress!;
      _selectedAddress = locationState.selectedPickUpAddress!;
    }
    _addressLat = locationState.selectedPickUpLat;
    _addressLng = locationState.selectedPickUpLng;
  }

  Widget _buildAddressList(List<Address> addresses, LocationNotifier locationNotifier) {
    final profileUpdateNotifier = ref.read(profileUpdateNotifierProvider.notifier);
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
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: addresses.length,
          itemBuilder: (context, index) {
            final address = addresses[index];
            return ListTile(
              title: Text(address.address, style: const TextStyle(fontSize: 15)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min, // Use minimum space
                children: [
                  IconButton(
                    onPressed: () {
                      // MODIFICATION HERE: Navigate to SearchLocationEditScreen and pass the address ID.
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SearchLocationToEditScreen(addressId: address.id.toString()),
                        ),
                      );
                    },
                    icon: const Icon(Icons.edit),
                  ),
                  IconButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: const Text('Delete Address'),
                            content: const Text('Are you sure you want to delete this address?'),
                            actions: <Widget>[
                              TextButton(
                                child: const Text('Cancel'),
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                              TextButton(
                                child: const Text('Delete'),
                                onPressed: () {
                                  profileUpdateNotifier.deleteAddress(addressId: address.id.toString());
                                  Navigator.of(context).pop();
                                },
                              ),
                            ],
                          );
                        },
                      );
                    },
                    icon: const Icon(Icons.delete_forever_outlined),
                  ),
                ],
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.0),
              ),
              tileColor: const Color(0xFFECF2FC),
              onTap: () {
                _addressController.text = address.address;
                _selectedAddress = address.address;
                _addressLat = address.latitude;
                _addressLng = address.longitude;
                FocusScope.of(context).unfocus();
                locationNotifier.clearLocationTypeBeingSet();
                ref.read(searchQueryProvider.notifier).state = '';
                setState(() {});
              },
            );
          },
          separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 10.0),
        ),
      ],
    );
  }





  Widget _buildAddressField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: ColorManager.lightBlueBackground,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _addressController,
              readOnly: false,
              decoration: const InputDecoration(
                hintText: 'Enter your address',
                border: InputBorder.none,
              ),
              style: const TextStyle(fontFamily: 'Poppins'),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.location_on_outlined, color: Colors.black,size: 20),
            onPressed: () async {
              ref.read(locationProvider.notifier).setCurrentLocationTypeBeingSet(LocationType.pickUp);
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SearchLocationEditScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileUpdateState = ref.watch(profileUpdateNotifierProvider);
    final profileUpdateNotifier = ref.read(profileUpdateNotifierProvider.notifier);
    final locationState = ref.watch(locationProvider);
    final locationNotifier = ref.read(locationProvider.notifier);
    final addressesAsyncValue = ref.watch(addressListProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateAddressFromProvider(locationState);
    });

    ref.listen<ProfileUpdateState>(profileUpdateNotifierProvider, (previous, current) {
      if (current.isLoading) {
        // Handled by button state
      } else if (current.isSuccess && current.successMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(current.successMessage!)),
        );
        // Invalidate address list on any successful address operation
        if (current.successMessage!.toLowerCase().contains('address')) {
          ref.invalidate(addressListProvider);
        }
        print('Operation Success: ${current.successMessage}');
        profileUpdateNotifier.resetState();
      } else if (current.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${current.errorMessage}')),
        );
        print('Operation Error: ${current.errorMessage}');
        profileUpdateNotifier.resetState();
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushNamed(context, Routes.WelcomeRoute);
          },
        ),
        title: const Padding(
          padding: EdgeInsets.only(top: 8.0),
          child: Text(
            'Edit Profile',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeightManager.semiBold,
              fontFamily: 'Poppins',
            ),
          ),
        ),
        centerTitle: false,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(left: 42.0, right: 43.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Personal Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _firstNameController,
                  keyboardType: TextInputType.name,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: ColorManager.lightBlueBackground,
                    hintText: 'first Name',
                    hintStyle: const TextStyle(fontFamily: 'Poppins'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 16.0, horizontal: 16.0),
                  ),
                  style: const TextStyle(fontFamily: 'Poppins'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _lastNameController,
                  keyboardType: TextInputType.name,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: ColorManager.lightBlueBackground,
                    hintText: 'last Name',
                    hintStyle: const TextStyle(fontFamily: 'Poppins'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 16.0, horizontal: 16.0),
                  ),
                  style: const TextStyle(fontFamily: 'Poppins'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: ColorManager.lightBlueBackground,
                    hintText: AppStrings.email,
                    hintStyle: const TextStyle(fontFamily: 'Poppins'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 16.0, horizontal: 16.0),
                  ),
                  style: const TextStyle(fontFamily: 'Poppins'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: ColorManager.lightBlueBackground,
                    hintText: AppStrings.phoneNumber,
                    hintStyle: const TextStyle(fontFamily: 'Poppins'),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: ColorManager.blue, width: 1.0),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 16.0, horizontal: 16.0),
                  ),
                  style: const TextStyle(fontFamily: 'Poppins'),
                ),
                const SizedBox(height: 29),
                const Divider(height: 30, thickness: 1, indent: 20, endIndent: 20),
                const SizedBox(height: 29),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Address',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () {
                        setState(() {
                          _showAddressField = !_showAddressField;
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_showAddressField) ...[
                  _buildAddressField(),
                  const SizedBox(height: 16),
                  addressesAsyncValue.when(
                    data: (addresses) {
                      final currentQuery = _addressController.text;

                      // Filter addresses based on the current text field's input
                      List<Address> filteredAddresses = addresses.where((address) {
                        final bool matchesQuery = currentQuery.isEmpty ||
                            address.address.toLowerCase().contains(currentQuery.toLowerCase());
                        return matchesQuery;
                      }).toList();

                      bool showSuggestions = locationState.currentLocationTypeBeingSet != null &&
                          (currentQuery.isNotEmpty || filteredAddresses.isNotEmpty);

                      return showSuggestions
                          ? _buildAddressList(filteredAddresses, locationNotifier)
                          : const SizedBox.shrink();
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Text('Error loading addresses: ${err.toString()}'),
                  ),
                ] else
                  const Text(
                    'Add an address',
                    style: TextStyle(
                      color: Colors.grey,
                      fontFamily: 'Poppins',
                    ),
                  ),
                const Divider(height: 30, thickness: 1, indent: 20, endIndent: 20),
                const SizedBox(height: 32),
                const Text(
                  'Default Payment Method',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 16),
                _buildPaymentMethodOption('Method # 1', 1),
                _buildPaymentMethodOption('Method # 2', 2),
                _buildPaymentMethodOption('Method # 3', 3),
                const SizedBox(height: 40),
                Center(
                  child: SizedBox(
                    width: 168,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: profileUpdateState.isLoading
                          ? null
                          : () {
                        profileUpdateNotifier.updateProfile(
                          firstName: _firstNameController.text,
                          lastName: _lastNameController.text,
                          email: _emailController.text,
                          phone: _phoneController.text,
                          address: _showAddressField && _selectedAddress.isNotEmpty ? _selectedAddress : null,
                          addressLat: _addressLat,
                          addressLng: _addressLng,
                          defaultPaymentMethod: _selectedPaymentMethod,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: profileUpdateState.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                        'Save My Info',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodOption(String title, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: _selectedPaymentMethod == value
                  ? FontWeight.bold
                  : FontWeight.w300,
              fontSize: 14,
              color: _selectedPaymentMethod == value
                  ? ColorManager.blue
                  : Colors.black,
              fontFamily: 'Poppins',
            ),
          ),
          Radio<int>(
            value: value,
            groupValue: _selectedPaymentMethod,
            onChanged: (int? newValue) {
              setState(() {
                _selectedPaymentMethod = newValue;
              });
            },
            activeColor: ColorManager.blue,
          ),
        ],
      ),
    );
  }
}