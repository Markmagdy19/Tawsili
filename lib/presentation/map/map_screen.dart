import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../../app/constants.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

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

    currentLocation = await location.getLocation();

    location.onLocationChanged.listen((LocationData newLoc) {
      setState(() {
        currentLocation = newLoc;
      });
    });

    _setInitialMarker();
  }

  void _setInitialMarker() {
    if (currentLocation != null) {
      LatLng pos = LatLng(currentLocation!.latitude!, currentLocation!.longitude!);
      markers.add(
        Marker(
          markerId: const MarkerId('current'),
          position: pos,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      );
    }
  }

  Future<void> _onMapTap(LatLng tappedPoint) async {
    setState(() {
      destinationLocation = tappedPoint;
      markers.removeWhere((m) => m.markerId == const MarkerId('destination'));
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
    return Scaffold(

      body: currentLocation == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(currentLocation!.latitude!, currentLocation!.longitude!),
          zoom: 15,
        ),
        onMapCreated: (GoogleMapController controller) {
          _mapController.complete(controller);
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
