import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:tawsilii/presentation/privateCar/PrivateCar_subscription/location-provider.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../../../app/constants.dart';
import '../../resources/color_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../resources/routes_manager.dart';

class SaveLocationScreen extends ConsumerStatefulWidget {
  final PickResult pickedResult;

  const SaveLocationScreen({super.key, required this.pickedResult});

  @override
  ConsumerState<SaveLocationScreen> createState() => _SaveLocationScreenState();
}

class _SaveLocationScreenState extends ConsumerState<SaveLocationScreen> {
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

  void _saveLocation() async {
    if (_formKey.currentState!.validate()) {
      // Read the notifier and the current state from the provider
      final locationNotifier = ref.read(locationProvider.notifier);
      final currentLocationType = ref.read(locationProvider).currentLocationTypeBeingSet;

      final address = _addressController.text;
      final title = _titleController.text;
      final lat = widget.pickedResult.geometry!.location.lat;
      final lng = widget.pickedResult.geometry!.location.lng;

      const apiUrl = '${Constants.baseUrl1}/client/addresses';

      final data = {
        'label': title.isNotEmpty ? title : null,
        'address': address,
        'longitude': lng,
        'latitude': lat,
      };

      final dio = Dio();
      dio.interceptors.add(PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
        maxWidth: 90,
      ));

      try {
        final prefs = await SharedPreferences.getInstance();
        final clientToken = prefs.getString('client_token');

        if (clientToken == null || clientToken.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Client token not found. Please log in again.')),
          );
          return;
        }

        final response = await dio.post(
          apiUrl,
          data: data,
          options: Options(
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $clientToken',
            },
          ),
        );

        if (response.statusCode == 201 || response.statusCode == 200) {
          print('Location saved successfully via API. Response: ${response.data}');

          final responseData = response.data['data'];
          final newAddress = Address.fromJson(responseData);

          // 1. Update the central state provider based on the location type
          if (currentLocationType == LocationType.pickUp) {
            locationNotifier.setPickUpLocation(
              newAddress.address,
              newAddress.latitude,
              newAddress.longitude,
              id: newAddress.id.toString(),
              title: title.isNotEmpty ? title : null,
            );
          } else if (currentLocationType == LocationType.dropOff) {
            locationNotifier.setDropOffLocation(
              newAddress.address,
              newAddress.latitude,
              newAddress.longitude,
              id: newAddress.id.toString(),
              title: title.isNotEmpty ? title : null,
            );
          }

          // 2. Now, navigate to the next screen as requested
          Navigator.pushNamed(context, Routes.AddPrivCarRoute, arguments: {
            'address': newAddress.address,
            'latitude': newAddress.latitude,
            'longitude': newAddress.longitude,
            'id': newAddress.id.toString(),
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location saved successfully!')),
          );
        } else {
          print('Failed to save location. Status code: ${response.statusCode}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to save location. Status code: ${response.statusCode}')),
          );
        }
      } on DioException catch (e) {
        if (e.response != null) {
          print('Dio error: ${e.response!.statusCode} - ${e.response!.statusMessage}');
          print('Data: ${e.response!.data}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Dio error: ${e.response!.statusCode} - ${e.response!.statusMessage}')),
          );
        } else {
          print('Dio error: ${e.message}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Network error: ${e.message}')),
          );
        }
      } catch (e) {
        print('An unexpected error occurred: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('An unexpected error occurred: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Save Address'),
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
                  onPressed: _saveLocation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1976D2),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Save Location',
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