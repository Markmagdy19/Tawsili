// route_pick_up_point_confirmation.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';
import 'package:flutter/gestures.dart';

import 'API/route-api-service.dart';

class RoutePickUpPointConfirmationContent extends StatefulWidget {
  final String pickUpAddress;
  final String dropOffAddress;
  final String pickUpTime;
  final String dropOffTime;
  final List<String> selectedDaysPerWeek;
  final VoidCallback onConfirm;
  final List<Point> points; // New required parameter

  const RoutePickUpPointConfirmationContent({
    super.key,
    required this.pickUpAddress,
    required this.dropOffAddress,
    required this.pickUpTime,
    required this.dropOffTime,
    required this.selectedDaysPerWeek,
    required this.onConfirm,
    required this.points, // Initialize the new parameter
  });

  @override
  _RoutePickUpPointConfirmationContentState createState() =>
      _RoutePickUpPointConfirmationContentState();
}

class _RoutePickUpPointConfirmationContentState
    extends State<RoutePickUpPointConfirmationContent> {
  LatLng? _selectedPickUpPoint;
  String _selectedPickUpPointName = '';
  GoogleMapController? _mapController;
  BitmapDescriptor? _userLocationIcon;
  BitmapDescriptor? _busStartIcon; // New variable for the bus icon
  final Map<String, BitmapDescriptor> _customStopIcons = {};

  List<LatLng> _busRoutePoints = [];
  List<Map<String, dynamic>> _busStops = [];

  @override
  void initState() {
    super.initState();
    _processRoutePoints();
    _loadCustomMarkerIcon();
    _loadBusMarkerIcon(); // Load the bus icon
    _loadAllStopIcons();
    if (_busStops.isNotEmpty) {
      _selectedPickUpPoint = _busStops[0]['location'];
      _selectedPickUpPointName = _busStops[0]['name'];
    }
  }

  void _processRoutePoints() {
    // Use the points from the widget instead of hardcoded data
    _busRoutePoints = widget.points.map((point) => LatLng(point.lat, point.lng)).toList();
    _busStops = widget.points.map((point) {
      return {
        'name': point.address,
        'location': LatLng(point.lat, point.lng),
        'iconAsset': 'assets/images/png/pick-up-point.png',
        'time': '${point.duration} mins',
      };
    }).toList();
  }


  Future<void> _loadBusMarkerIcon() async {
    try {
      final BitmapDescriptor busIcon = await BitmapDescriptor.fromAssetImage(
        const ImageConfiguration(size: Size(20, 25)),
        'assets/images/png/map_bus.png',
      );
      setState(() {
        _busStartIcon = busIcon; // Assign the bus icon to the new variable
      });
    } catch (e) {
      debugPrint("Failed to load user location marker icon: $e");
    }
  }

  Future<void> _loadCustomMarkerIcon() async {
    try {
      final BitmapDescriptor customIcon = await BitmapDescriptor.fromAssetImage(
        const ImageConfiguration(size: Size(20, 25)),
        'assets/images/png/map-pin.png',
      );
      setState(() {
        _userLocationIcon = customIcon;
      });
    } catch (e) {
      debugPrint("Failed to load user location marker icon: $e");
    }
  }

  Future<void> _loadAllStopIcons() async {
    for (var stop in _busStops) {
      final String stopName = stop['name'];
      final String? iconAsset = stop['iconAsset'];

      if (iconAsset != null) {
        try {
          ImageConfiguration imageConfiguration;
          if (iconAsset == 'assets/images/png/pick-up-point.png') {
            imageConfiguration = const ImageConfiguration(
              size: Size(5500, 5500),
            );
          } else {
            imageConfiguration = const ImageConfiguration(
              size: Size(30, 5),
            );
          }

          final BitmapDescriptor customIcon =
          await BitmapDescriptor.fromAssetImage(
            imageConfiguration,
            iconAsset,
          );
          setState(() {
            _customStopIcons[stopName] = customIcon;
          });
        } catch (e) {
          debugPrint(
            "Failed to load icon for $stopName from asset $iconAsset: $e",
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Set<Marker> markers = {};
    if (_busRoutePoints.isNotEmpty) {
      markers.add(
        Marker(
          markerId: const MarkerId('busRouteStart'),
          position: _busRoutePoints.first,
          icon: _busStartIcon ?? // Use the new bus icon variable here
              BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueBlue,
              ),
          infoWindow: const InfoWindow(title: 'BUS Route Start'),
        ),
      );

      markers.add(
        Marker(
          markerId: const MarkerId('dropOffPoint'),
          position: _busRoutePoints.last,
          icon: _userLocationIcon ??
              BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueRed,
              ),
          infoWindow: const InfoWindow(title: 'Drop-Off'),
        ),
      );
    }

    markers.add(
      Marker(
        markerId: const MarkerId('userLocation'),
        position: const LatLng(30.110357, 31.377417),
        icon: _userLocationIcon ??
            BitmapDescriptor
                .defaultMarker,
        infoWindow: const InfoWindow(title: 'Your Location'),
      ),
    );


    for (var stop in _busStops) {
      final LatLng stopLocation = stop['location'];
      final String stopName = stop['name'];
      final bool isSelected = (_selectedPickUpPoint == stopLocation);

      markers.add(
        Marker(
          markerId: MarkerId(stopName),
          position: stopLocation,

          icon: _customStopIcons[stopName] ??
              (isSelected
                  ? BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueCyan,
              )
                  : BitmapDescriptor.defaultMarker),
          infoWindow: InfoWindow(title: stopName),
          onTap: () {
            setState(() {
              _selectedPickUpPoint = stopLocation;
              _selectedPickUpPointName = stopName;
            });
          },
        ),
      );
    }

    Set<Polyline> polylines = {
      Polyline(
        polylineId: const PolylineId('busRoute'),
        points: _busRoutePoints,
        color: ColorManager.black,
        width: 4,
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select the nearest Pickup Point after 5 mins',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
          softWrap: true,
        ),
        const SizedBox(height: 15),
        Container(
          height: 300,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15.0),
            border: Border.all(color: Colors.grey.shade300, width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15.0),
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _busRoutePoints.isNotEmpty
                    ? _busRoutePoints[0]
                    : const LatLng(0, 0),
                zoom: 13.0,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
              },
              markers: markers,
              polylines: polylines,

              gestureRecognizers:
              <Factory<OneSequenceGestureRecognizer>>{
                Factory<OneSequenceGestureRecognizer>(
                      () => EagerGestureRecognizer(),
                ),
                Factory<VerticalDragGestureRecognizer>(
                      () => VerticalDragGestureRecognizer(),
                ),
                Factory<HorizontalDragGestureRecognizer>(
                      () => HorizontalDragGestureRecognizer(),
                ),
                Factory<ScaleGestureRecognizer>(
                      () => ScaleGestureRecognizer(),
                ),
              }.toSet(),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Nearest Pick-Up Point at :',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: ColorManager.blue,
                ),
              ),
              Text(
                _selectedPickUpPointName.isNotEmpty
                    ? _busStops.firstWhere(
                      (stop) => stop['location'] == _selectedPickUpPoint,
                  orElse: () => {
                    'time': 'Not Selected'
                  } as Map<String, Object>,
                )['time'] as String
                    : 'Not Selected',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: ColorManager.blue,
                ),
              )
            ],
          ),
        ),
        const SizedBox(height: 30),
        Center(
          child: ElevatedButton(
            onPressed:
            _selectedPickUpPoint != null
                ? () {
              widget.onConfirm();
            }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
            ),
            child: const Text(
              'Confirm',
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}