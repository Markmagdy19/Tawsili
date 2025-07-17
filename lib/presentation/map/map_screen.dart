import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../../app/constants.dart';


class MapScreen extends StatefulWidget {
  final LatLng? pickedLocation;
  // Make initialLocation nullable
  final LatLng? initialLocation; // Changed to nullable

  const MapScreen({super.key, this.pickedLocation, this.initialLocation}); // Updated constructor

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _mapController = Completer();
  LocationData? currentLocation;
  LatLng? destinationLocation;
  Set<Marker> markers = {};
  Map<PolylineId, Polyline> polylines = {};

  final Location location = Location();

  @override
  void initState() {
    super.initState();
    _initLocation();
    if (widget.pickedLocation != null) {
      destinationLocation = widget.pickedLocation;
    }
    // If an initialLocation is provided via the constructor, set it as the current location initially
    // This allows passing a specific starting point if needed, otherwise it defaults to device location
    if (widget.initialLocation != null) {
      currentLocation = LocationData.fromMap({
        "latitude": widget.initialLocation!.latitude,
        "longitude": widget.initialLocation!.longitude,
      });
    }
  }

  Future<void> _initLocation() async {
    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) return;
    }

    PermissionStatus permissionGranted = await location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) return;
    }

    // Only fetch current location if it hasn't been set by initialLocation from constructor
    if (currentLocation == null) {
      currentLocation = await location.getLocation();
    }


    location.onLocationChanged.listen((LocationData newLoc) {
      setState(() {
        currentLocation = newLoc;
      });
    });

    _setInitialMarkers();
  }

  void _setInitialMarkers() {
    markers.clear();

    if (currentLocation != null) {
      LatLng pos = LatLng(currentLocation!.latitude!, currentLocation!.longitude!);
      markers.add(
        Marker(
          markerId: const MarkerId('current'),
          position: pos,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'My Current Location'),
        ),
      );
    }

    if (widget.pickedLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('picked_destination'),
          position: widget.pickedLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(title: 'Picked Destination'),
        ),
      );
      if (destinationLocation == null || destinationLocation != widget.pickedLocation) {
        destinationLocation = widget.pickedLocation;
        _getRoute();
      }
    }
  }


  Future<void> _onMapTap(LatLng tappedPoint) async {
    setState(() {
      destinationLocation = tappedPoint;
      markers.removeWhere((m) => m.markerId == const MarkerId('picked_destination') || m.markerId == const MarkerId('destination'));
      markers.add(
        Marker(
          markerId: const MarkerId('destination'),
          position: tappedPoint,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(title: "Destination"),
        ),
      );
    });

    await _getRoute();
  }

  Future<void> _getRoute() async {
    if (currentLocation == null || destinationLocation == null) return;

    PolylinePoints polylinePoints = PolylinePoints();
    List<LatLng> polylineCoordinates = [];

    PolylineResult result = await polylinePoints.getRouteBetweenCoordinates(
      googleApiKey: Constants.GOOGLE_MAPS_API_KEY,
      request: PolylineRequest(
        origin: PointLatLng(currentLocation!.latitude!, currentLocation!.longitude!),
        destination: PointLatLng(destinationLocation!.latitude, destinationLocation!.longitude),
        mode: TravelMode.driving,
      ),
    );

    if (result.points.isNotEmpty) {
      polylineCoordinates = result.points
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();

      setState(() {
        polylines.clear();
        polylines[const PolylineId("route")] = Polyline(
          polylineId: const PolylineId("route"),
          color: Colors.blue,
          width: 5,
          points: polylineCoordinates,
        );
      });
    } else {
      print("Route error: ${result.errorMessage}");
    }
  }

  @override
  Widget build(BuildContext context) {
    LatLng initialTarget;
    if (currentLocation != null) {
      initialTarget = LatLng(currentLocation!.latitude!, currentLocation!.longitude!);
    } else if (widget.pickedLocation != null) {
      initialTarget = widget.pickedLocation!;
    } else {
      initialTarget = const LatLng(30.033333, 31.233334); // Default to Cairo
    }

    return Scaffold(
      body: currentLocation == null && widget.pickedLocation == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
        initialCameraPosition: CameraPosition(
          target: initialTarget,
          zoom: 15,
        ),
        onMapCreated: (GoogleMapController controller) {
          _mapController.complete(controller);
          if (currentLocation != null) {
            controller.animateCamera(
              CameraUpdate.newLatLngZoom(LatLng(currentLocation!.latitude!, currentLocation!.longitude!), 15),
            );
          } else if (widget.pickedLocation != null) {
            controller.animateCamera(
              CameraUpdate.newLatLngZoom(widget.pickedLocation!, 15),
            );
          }
        },
        markers: markers,
        polylines: Set<Polyline>.of(polylines.values),
        onTap: _onMapTap,
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90.0,left: 110.0),
        child: FloatingActionButton(
          onPressed: () async {
            if (currentLocation != null) {
              final controller = await _mapController.future;
              controller.animateCamera(
                CameraUpdate.newLatLngZoom(
                  LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
                  15,
                ),
              );
            }
          },
          child: const Icon(Icons.my_location,),
        ),
      ),
    );
  }
}