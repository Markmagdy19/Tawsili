import 'dart:async';
import 'dart:developer' as dev;
import 'dart:math';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:flutter/material.dart';
import '../../app/constants.dart';
import 'package:location/location.dart';
import 'package:fbroadcast/fbroadcast.dart';
import 'package:dio/dio.dart';
import '../resources/color_manager.dart';
import '../chat/chat_driver/chat_driver_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';


class LiveTrackingPageUniBus extends StatefulWidget {
  const LiveTrackingPageUniBus({super.key});

  @override
  State<LiveTrackingPageUniBus> createState() => _LiveTrackingPageUniBusState();
}

class _LiveTrackingPageUniBusState extends State<LiveTrackingPageUniBus> {
  final Completer<GoogleMapController> _googleMapController = Completer();

  LatLng sourceLocation = const LatLng(37.7755, -122.4150); // Modified to start closer to the user
  LatLng? userLocation;
  LatLng? finalDestination;

  BitmapDescriptor vehicleLocationIcon = BitmapDescriptor.defaultMarker;
  BitmapDescriptor destinationIcon = BitmapDescriptor.defaultMarker;
  BitmapDescriptor currentLocationIcon = BitmapDescriptor.defaultMarker;

  String? etaToUser;
  String? etaToDestination;
  final String _driverPhoneNumber = '01207169677';
  int _currentPolylineIndex = 0;

  void setCustomIcon() async {
    try {
      final iconsResult = await Future.wait([
        BitmapDescriptor.asset(const ImageConfiguration(size: Size(20, 33)),
            "assets/images/png/current_loc.png"),
        BitmapDescriptor.asset(const ImageConfiguration(size: Size(15, 18)),
            "assets/images/png/current_loc.png"),
        BitmapDescriptor.asset(const ImageConfiguration(size: Size(38, 44)),
            "assets/images/png/map_bus.png"),
      ]);
      setState(() {
        currentLocationIcon = iconsResult[0];
        destinationIcon = iconsResult[1];
        vehicleLocationIcon = iconsResult[2];
      });
    } catch (e) {
      debugPrint("Error setting custom icons: ${e.toString()}");
    }
  }

  final PolylinePoints polylinePoints = PolylinePoints();
  List<LatLng> polyPoints = [];

  Future<void> getPolyPoints() async {
    if (sourceLocation == null || (userLocation == null && finalDestination == null)) {
      return;
    }

    LatLng target = finalDestination ?? userLocation!;

    try {
      PolylineResult polylineResult = await polylinePoints.getRouteBetweenCoordinates(
        googleApiKey: Constants.GOOGLE_MAPS_API_KEY,
        request: PolylineRequest(
            origin: PointLatLng(sourceLocation.latitude, sourceLocation.longitude),
            destination: PointLatLng(target.latitude, target.longitude),
            mode: TravelMode.driving,
            optimizeWaypoints: true),
      );

      if (polylineResult.points.isNotEmpty) {
        setState(() {
          polyPoints = polylineResult.points.map((point) =>
              LatLng(point.latitude, point.longitude)).toList();
        });
      }
      _calculateEstimatedTime();
    } catch (e) {
      debugPrint("Error getting poly points: $e");
    }
  }

  final Location _location = Location();
  StreamSubscription<LocationData>? _locationSubscription;
  Timer? _vehicleMovementTimer;

  void getCurrentLocationAndListen() async {
    bool _serviceEnabled;
    PermissionStatus _permissionGranted;

    _serviceEnabled = await _location.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await _location.requestService();
      if (!_serviceEnabled) {
        debugPrint("Location services not enabled.");
        return;
      }
    }

    _permissionGranted = await _location.hasPermission();
    if (_permissionGranted == PermissionStatus.denied) {
      _permissionGranted = await _location.requestPermission();
      if (_permissionGranted != PermissionStatus.granted) {
        debugPrint("Location permission denied.");
        return;
      }
    }

    try {
      LocationData initialLoc = await _location.getLocation();
      setState(() {
        userLocation = LatLng(initialLoc.latitude!, initialLoc.longitude!);
      });

      getPolyPoints();

      _locationSubscription = _location.onLocationChanged.listen((LocationData newLocation) async {
        if (mounted) {
          setState(() {
            userLocation = LatLng(newLocation.latitude!, newLocation.longitude!);
          });
          getPolyPoints();
        }
      });
    } catch (e) {
      debugPrint("Error getting initial location or setting up listener: $e");
    }
  }


  void startVehicleSimulation() {
    _vehicleMovementTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (userLocation == null || polyPoints.isEmpty) return;

      // Check for arrival at user's location
      double distance = _calculateDistance(
          sourceLocation.latitude, sourceLocation.longitude,
          userLocation!.latitude, userLocation!.longitude);

      if (distance < 0.05 && finalDestination == null) {
        setState(() {
          finalDestination = const LatLng(37.7850, -122.4050);
          sourceLocation = userLocation!;
          _currentPolylineIndex = 0; // Reset index for new route
        });
        getPolyPoints();
        debugPrint("Vehicle arrived at user's location! Setting final destination.");
        return;
      }

      // Check for arrival at final destination
      if (finalDestination != null) {
        double distanceToFinalDestination = _calculateDistance(
            sourceLocation.latitude, sourceLocation.longitude,
            finalDestination!.latitude, finalDestination!.longitude);

        if (distanceToFinalDestination < 0.05) {
          _vehicleMovementTimer?.cancel();
          debugPrint("Vehicle arrived at the final destination.");
          return;
        }
      }

      // Move the vehicle along the polyline if there is a path
      if (_currentPolylineIndex < polyPoints.length) {
        setState(() {
          sourceLocation = polyPoints[_currentPolylineIndex];
        });
        _currentPolylineIndex++;
        getPolyPoints();
      }
    });
  }


  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    var p = 0.017453292519943295;
    var c = cos;
    var a = 0.5 - c((lat2 - lat1) * p) / 2 + c(lat1 * p) * c(lat2 * p) * (1 - c((lon2 - lon1) * p)) / 2;
    return 12742 * asin(sqrt(a));
  }

  Future<void> _calculateEstimatedTime() async {
    if (userLocation == null) {
      setState(() {
        etaToUser = null;
        etaToDestination = null;
      });
      return;
    }

    final String apiKey = Constants.GOOGLE_MAPS_API_KEY;
    final Dio dio = Dio();

    // Calculate ETA to user's location
    if (finalDestination == null) {
      final String urlToUser = "https://maps.googleapis.com/maps/api/directions/json?"
          "origin=${sourceLocation.latitude},${sourceLocation.longitude}&"
          "destination=${userLocation!.latitude},${userLocation!.longitude}&"
          "mode=driving&units=metric&key=$apiKey";

      try {
        final response = await dio.get(urlToUser);
        if (response.statusCode == 200) {
          final data = response.data;
          dev.log(data.toString());
          if (data['routes'].isNotEmpty) {
            final leg = data['routes'][0]['legs'][0];
            setState(() {
              etaToUser = leg['duration']['text'];
              etaToDestination = null;
            });
          } else {
            setState(() {
              etaToUser = "N/A";
            });
          }
        }
      } catch (e) {
        debugPrint("Error calculating ETA to user: $e");
        setState(() {
          etaToUser = "Error";
        });
      }
    }

    // Calculate ETA to final destination (if set)
    if (finalDestination != null && userLocation != null) {
      final String urlToDestination = "https://maps.googleapis.com/maps/api/directions/json?"
          "origin=${sourceLocation.latitude},${sourceLocation.longitude}&"
          "destination=${finalDestination!.latitude},${finalDestination!.longitude}&"
          "mode=driving&key=$apiKey";

      try {
        final response = await dio.get(urlToDestination);
        if (response.statusCode == 200) {
          final data = response.data;
          if (data['routes'].isNotEmpty) {
            final leg = data['routes'][0]['legs'][0];
            setState(() {
              etaToDestination = leg['duration']['text'];
            });
          } else {
            setState(() {
              etaToDestination = "N/A";
            });
          }
        }
      } catch (e) {
        debugPrint("Error calculating ETA to destination: $e");
        setState(() {
          etaToDestination = "Error";
        });
      }
    }
  }


  @override
  void initState() {
    super.initState();
    setCustomIcon();
    getCurrentLocationAndListen();
    startVehicleSimulation();

    FBroadcast.instance().register("update_car_location_socket", (value, callback) {
      if (value is Map<String, dynamic>) {
        final double lat = value['latitude'];
        final double lng = value['longitude'];
        setState(() {
          sourceLocation = LatLng(lat, lng);
        });
        getPolyPoints();
      }
    });
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    _vehicleMovementTimer?.cancel();
    FBroadcast.instance().unregister("update_car_location_socket");
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
              initialCameraPosition: CameraPosition(
                  target: userLocation ?? sourceLocation,
                  zoom: 13.5
              ),
              onMapCreated: (GoogleMapController controller) {
                _googleMapController.complete(controller);
                if (userLocation != null) {
                  controller.animateCamera(CameraUpdate.newLatLngZoom(userLocation!, 16.0));
                }
              },
              zoomGesturesEnabled: true,
              scrollGesturesEnabled: true,
              tiltGesturesEnabled: true,
              rotateGesturesEnabled: true,
              markers: {
                Marker(
                    markerId: const MarkerId("VehicleLocation"),
                    position: sourceLocation,
                    icon: vehicleLocationIcon),

                if (userLocation != null)
                  Marker(
                      markerId: const MarkerId("CurrentUserLocation"),
                      position: userLocation!,
                      icon: currentLocationIcon),

                if (finalDestination != null)
                  Marker(
                      markerId: const MarkerId("FinalDestination"),
                      position: finalDestination!,
                      icon: destinationIcon),
              },
              polylines: {
                Polyline(
                    polylineId: const PolylineId("route"),
                    points: polyPoints,
                    color: Colors.black,
                    width: 5)
              }),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.3),
                              spreadRadius: 2,
                              blurRadius: 5,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tracking Vehicle',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            'Via Google Map',
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8.0,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          spreadRadius: 5,
                          blurRadius: 7,
                          offset: const Offset(
                            0,
                            3,
                          ),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text.rich(
                              TextSpan(
                                text: 'Your Ride ',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: ColorManager.blue,
                                  fontWeight: FontWeight.w300,

                                ),
                                children: <TextSpan>[
                                  TextSpan(
                                    text: 'will arrive in',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: ColorManager.blue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              etaToUser != null ? (finalDestination == null ? etaToUser! : etaToDestination ?? 'N/A') : 'Calculating...',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: ColorManager.blue,
                              ),
                            ),
                          ],
                        ),
                        const Divider(
                          height: 23,
                          thickness: 1,
                          indent: 10,
                          endIndent: 20,
                          color: ColorManager.divider,
                        ),                        const Text(
                          'Destination',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                SizedBox(height: 5,),
                                Icon(
                                  Icons.circle_outlined,
                                  color: ColorManager.blue,
                                  size: 10,
                                ),
                                SizedBox(
                                  height: 40,
                                  child: CustomPaint(
                                    painter: DashedLinePainter(),
                                  ),
                                ),
                                Icon(
                                  Icons.circle,
                                  color: ColorManager.blue,
                                  size: 10,
                                ),
                              ],
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pick-Up Location',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color:ColorManager.black,
                                    ),
                                  ),

                                  const SizedBox(height: 25),
                                  Text(
                                    'Drop_off Location',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color:ColorManager.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const Divider(
                          height: 23,
                          thickness: 1,
                          indent: 10,
                          endIndent: 20,
                          color: ColorManager.divider,
                        ),
                        Row(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: ColorManager.blue,
                                  width: 3.0,
                                ),
                              ),
                              child: const CircleAvatar(
                                radius: 30,
                                backgroundImage: AssetImage(
                                  'assets/images/png/driver_avatar.png',
                                ),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Text(
                                'Mohamed Rezk',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: ColorManager.black,
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: Image.asset(
                                      'assets/images/png/chat.png',
                                      width: 42,
                                      height: 42,
                                      color: ColorManager.blue,
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                          const ChatDriverScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  decoration: BoxDecoration(
                                    color: ColorManager.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: Image.asset(
                                      'assets/images/png/dial.png',
                                      width: 42,
                                      height: 42,
                                    ),
                                    onPressed: () async {
                                      final Uri launchUri = Uri(
                                        scheme: 'tel',
                                        path: _driverPhoneNumber,
                                      );
                                      if (await canLaunchUrl(launchUri)) {
                                        await launchUrl(launchUri);
                                      } else {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Could not launch phone dialer.'),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/png/BusKeber.png',
                              width: 80,
                              height: 50,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'ق ب ع  2847',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: ColorManager.black,
                                    ),
                                    textDirection: TextDirection.rtl,
                                  ),
                                  Text(
                                    'Silver BYD SUV',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: ColorManager.darkGray,
                                      fontWeight: FontWeight.w300,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5, dashSpace = 3, startY = 0;
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 1.5;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashWidth), paint);
      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}