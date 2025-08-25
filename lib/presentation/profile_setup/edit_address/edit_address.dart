// edit_address.dart (Refactored)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:tawsilii/presentation/privateCar/PrivateCar_subscription/location-provider.dart';
import '../../resources/routes_manager.dart';
import '../../resources/color_manager.dart';
import '../profile_setup/profile_Notifier.dart'; // Import the notifier

class editAddressScreen extends ConsumerStatefulWidget {
  final PickResult pickedResult;
  final String id;

  const editAddressScreen({super.key, required this.pickedResult, required this.id});

  @override
  ConsumerState<editAddressScreen> createState() => _EditAddressScreenState();
}

class _EditAddressScreenState extends ConsumerState<editAddressScreen> {
  final _titleController = TextEditingController();
  final _addressController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _addressController.text = widget.pickedResult.formattedAddress ?? "";
  }

  @override
  void dispose() {
    _titleController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editAddressState = ref.watch(editAddressNotifierProvider);

    // Listen for state changes
    ref.listen<AsyncValue<void>>(editAddressNotifierProvider, (previous, next) {
      next.whenOrNull(
        data: (_) {
          Navigator.pushNamed(context, Routes.ProfileSetup);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Address updated successfully!')),
          );
        },
        error: (e, stack) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}')),
          );
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Address'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                readOnly: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Address cannot be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title (e.g., Home, Work) (Optional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                child: ElevatedButton(
                  onPressed: editAddressState.isLoading ? null : () {
                    if (_formKey.currentState!.validate()) {
                      ref.read(editAddressNotifierProvider.notifier).updateAddress(
                        addressId: widget.id,
                        newAddress: _addressController.text,
                        newLat: widget.pickedResult.geometry!.location.lat,
                        newLng: widget.pickedResult.geometry!.location.lng,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1976D2),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: editAddressState.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                    'Edit Address',
                    style: TextStyle(fontSize: 18, color: ColorManager.black),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}