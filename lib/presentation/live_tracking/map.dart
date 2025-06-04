import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart'; // Ensure this is used in your LocationManager
import 'location_manager.dart';

class MapSScreen extends StatefulWidget {
  const MapSScreen({super.key});

  @override
  State<MapSScreen> createState() => _MapSScreenState();
}

class _MapSScreenState extends State<MapSScreen> {
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    LocationManager.shared.initLocation(); // Start location updates
    LocationManager.shared.currentPos.addListener(_updateMapWithCurrentLocation);
  }

  @override
  void dispose() {
    LocationManager.shared.currentPos.removeListener(_updateMapWithCurrentLocation);
    super.dispose();
  }

  void _updateMapWithCurrentLocation() async {
    if (!_controller.isCompleted) return;

    final position = LocationManager.shared.currentPos.value;
    if (position != null) {
      final controller = await _controller.future;
      final newLatLng = LatLng(position.latitude, position.longitude);

      await controller.animateCamera(CameraUpdate.newLatLngZoom(newLatLng, 17.0));

      setState(() {
        _markers = {
          Marker(
            markerId: const MarkerId('currentLocation'),
            position: newLatLng,
            infoWindow: const InfoWindow(title: 'My Current Location'),
          ),
        };
      });
    }
  }

  Widget _buildMap() {
    final position = LocationManager.shared.currentPos.value;

    if (position == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final initialCameraPosition = CameraPosition(
      target: LatLng(position.latitude, position.longitude),
      zoom: 17,
    );

    return GoogleMap(
      mapType: MapType.normal,
      initialCameraPosition: initialCameraPosition,
      onMapCreated: (GoogleMapController controller) {
        if (!_controller.isCompleted) {
          _controller.complete(controller);
        }
      },
      markers: _markers,
      myLocationEnabled: true,
      myLocationButtonEnabled: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildMap(),
      floatingActionButton: ValueListenableBuilder<Position?>(
        valueListenable: LocationManager.shared.currentPos,
        builder: (context, pos, _) {
          return FloatingActionButton.extended(
            onPressed: pos == null ? null : _updateMapWithCurrentLocation,
            label: const Text('Current Location'),
            icon: const Icon(Icons.location_on),
          );
        },
      ),
    );
  }
}
