import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';
import 'package:flutter/gestures.dart';

class RoutePickUpPointConfirmationContent extends StatefulWidget {
  final String pickUpAddress;
  final String dropOffAddress;
  final String pickUpTime;
  final String dropOffTime;
  final List<Map<String, String>> selectedDaysPerWeek;
  final VoidCallback onConfirm;

  const RoutePickUpPointConfirmationContent({
    Key? key,
    required this.pickUpAddress,
    required this.dropOffAddress,
    required this.pickUpTime,
    required this.dropOffTime,
    required this.selectedDaysPerWeek,
    required this.onConfirm,
  }) : super(key: key);

  @override
  _RoutePickUpPointConfirmationContentState createState() =>
      _RoutePickUpPointConfirmationContentState();
}

class _RoutePickUpPointConfirmationContentState
    extends State<RoutePickUpPointConfirmationContent> {
  LatLng? _selectedPickUpPoint;
  String _selectedPickUpPointName = '';
  GoogleMapController? _mapController;
  BitmapDescriptor?
  _userLocationIcon;
  Map<String, BitmapDescriptor> _customStopIcons =
      {}; // To store custom icons for each bus stop

  final List<LatLng> _busRoutePoints = [
    const LatLng(30.110357, 31.377417),
    const LatLng(30.111500, 31.378000),
    const LatLng(30.109000, 31.376000),
    const LatLng(30.112000, 31.379500),
    const LatLng(30.108000, 31.375000),
  ];

  final List<Map<String, dynamic>> _busStops = [
    {
      'name': 'Current Location',
      'location': const LatLng(30.111500, 31.378000),
      'iconAsset':
          'assets/images/png/pick-up-point.png',
      'time': '5 mins',

    },
    {
      'name': 'Pick-up Point',
      'location': const LatLng(30.109000, 31.376000),
      'iconAsset':
      'assets/images/png/pick-up-point.png',      'time': '8 mins',

    },
    {
      'name': 'First Stop',
      'location': const LatLng(30.112000, 31.379500),
      'iconAsset':
      'assets/images/png/pick-up-point.png',
      'time': '12 mins',

    },
    {
      'name': 'Second Stop',
      'location': const LatLng(30.108000, 31.375000),
      'iconAsset':
      'assets/images/png/pick-up-point.png',
      'time': '15 mins',

    },
  ];

  @override
  void initState() {
    super.initState();
    _loadCustomMarkerIcon(); // Load the user's specific location icon
    _loadAllStopIcons(); // Load unique icons for each bus stop
    if (_busStops.isNotEmpty) {
      _selectedPickUpPoint = _busStops[0]['location'];
      _selectedPickUpPointName = _busStops[0]['name'];
    }
  }

  // Loads the specific user location marker icon (e.g., map-pin.png)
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
            ); // Larger size
          } else {
            imageConfiguration = const ImageConfiguration(
              size: Size(30, 5),
            ); // Original size for others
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
    markers.add(
      Marker(
        markerId: const MarkerId('busRouteStart'),
        position: _busRoutePoints.first,
        icon:
            _userLocationIcon ??
            BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue,
            ), // Reusing user location icon or default blue
        infoWindow: const InfoWindow(title: 'BUS Route Start'),
      ),
    );


    markers.add(
      Marker(
        markerId: const MarkerId('dropOffPoint'),
        position: _busRoutePoints.last,
        icon:
            _userLocationIcon ??
            BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ), // Reusing user location icon or default red
        infoWindow: const InfoWindow(title: 'Drop-Off'),
      ),
    );

    markers.add(
      Marker(
        markerId: const MarkerId('userLocation'),
        position: const LatLng(30.110357, 31.377417), // User's current location
        icon:
            _userLocationIcon ??
            BitmapDescriptor
                .defaultMarker, // Use loaded custom icon for user, or a generic default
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

          icon:
              _customStopIcons[stopName] ??
              (isSelected
                  ? BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueCyan,
                  ) // Selected color
                  : BitmapDescriptor.defaultMarker), // Default color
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
                target:
                    _busRoutePoints.isNotEmpty
                        ? _busRoutePoints[0]
                        : const LatLng(0, 0), // Default center if no points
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
                    ? _busStops.firstWhere((stop) => stop['location'] == _selectedPickUpPoint, orElse: () => {'time': ''})['time']
                    : 'Not Selected', // Dynamic based on selected point
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: ColorManager.blue,
                ),
              ),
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
                    : null, // Disable button if no point is selected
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
