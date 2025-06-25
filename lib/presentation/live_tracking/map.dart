import 'dart:async';
import 'package:fbroadcast/fbroadcast.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tawsilii/presentation/live_tracking/service_call.dart';
import 'package:url_launcher/url_launcher.dart';
import '../chat/chat_driver/chat_driver_screen.dart';
import '../resources/color_manager.dart';
import 'firebase_manager.dart';
import 'location_manager.dart';
import 'socket_manager.dart'; // Import the new SocketManager

class MapSscreen extends StatefulWidget {
  const MapSscreen({super.key});

  @override
  State<MapSscreen> createState() => _MapSscreenState();
}

class _MapSscreenState extends State<MapSscreen> {
  final Completer<GoogleMapController> _controller =
  Completer<GoogleMapController>();

  // Make _kGooglePlex non-static so it can be reassigned
  CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(37.42796133580664, -122.085749655962),
    zoom: 14.4746,
  );

  late LatLng currentPosition;
  Map<String, Marker> usersCarArr = {};
  BitmapDescriptor? icon;
  StreamSubscription? _allCarsLocationSubscription;
  final String _driverPhoneNumber = '01207169677';

  @override
  void initState() {
    super.initState();

    getIcon();

    // Get the current position from LocationManager and set initial camera position
    currentPosition = LatLng(
      LocationManager.shared.currentPos?.latitude ?? 0.0,
      LocationManager.shared.currentPos?.longitude ?? 0.0,
    );

    // Update _kGooglePlex with the actual current position if available
    if (LocationManager.shared.currentPos != null) {
      _kGooglePlex = CameraPosition(
        target: LatLng(LocationManager.shared.currentPos!.latitude, LocationManager.shared.currentPos!.longitude),
        zoom: 14.4746,
      );
    }


    // Listen to all cars locations from Firebase (for other cars)
    _allCarsLocationSubscription = FirebaseManager.shared
        .streamAllCarsLocations()
        .listen((carData) {
      if (carData != null) {
        carData.forEach((key, value) {
          if (value is Map<dynamic, dynamic>) {
            // Only update if it's not the current user's car (which will be updated by socket)
            if (key.toString() != ServiceCall.userUUID) {
              updateCarMarker(key.toString(), value);
            }
          }
        });
      }
    });

    // Listen for location updates from the LocationManager (for the current user's car)
    FBroadcast.instance().register("update_location", (newLocation, callback) {
      if (newLocation is Position) {
        currentPosition = LatLng(newLocation.latitude, newLocation.longitude);
        // Animate camera to current user's car location only if it's the tracked car
        if (ServiceCall.userUUID != null) { // Assuming current user's car is identified by ServiceCall.userUUID
          _animateCameraToCar(currentPosition);
        }
      }
    });

    // Register to receive car location updates from the WebSocket
    FBroadcast.instance().register("update_car_location_socket", (carData, callback) {
      if (carData is Map<dynamic, dynamic>) {
        final String carUuid = carData['carUuid'] as String;
        final double latitude = (carData['latitude'] as num?)?.toDouble() ?? 0.0;
        final double longitude = (carData['longitude'] as num?)?.toDouble() ?? 0.0;
        final double degree = (carData['degree'] as num?)?.toDouble() ?? 0.0;

        // Update the marker for the car that sent the WebSocket update
        updateCarMarker(carUuid, {'latitude': latitude, 'longitude': longitude, 'degree': degree});

        // If this is the car being tracked, animate the camera
        if (carUuid == ServiceCall.userUUID) { // Assuming ServiceCall.userUUID is the ID of the car being tracked
          _animateCameraToCar(LatLng(latitude, longitude));
        }
      }
    });
  }

  @override
  void dispose() {
    _allCarsLocationSubscription?.cancel();
    FBroadcast.instance().unregister("update_location");
    FBroadcast.instance().unregister("update_car_location_socket");
    SocketManager.shared.disconnect(); // Disconnect WebSocket when the map screen is disposed
    super.dispose();
  }

  Future<void> _animateCameraToCar(LatLng targetLatLng) async {
    final GoogleMapController controller = await _controller.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(
      CameraPosition(
        target: targetLatLng,
        zoom: 16.0, // You can adjust the zoom level
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: _kGooglePlex,
            onMapCreated: (GoogleMapController controller) async {
              _controller.complete(controller);
              updateUserPresenceOnMapLoad(); // Call this when map is created

              // Animate to current user's location on map load
              if (LocationManager.shared.currentPos != null) {
                _animateCameraToCar(LatLng(LocationManager.shared.currentPos!.latitude, LocationManager.shared.currentPos!.longitude));
              }
            },
            markers: usersCarArr.values.toSet(),
          ),
          SafeArea(
            child: Column(
              children: [
                // Top Bar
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
                // Pushes the next elements to the bottom

                // Combined Ride Information and Driver Details Card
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
                          ), // changes position of shadow
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Ride Information Section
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
                                    text: 'will arrive in', // This part remains bold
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
                              '4 mins',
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
                                  height: 40, // Height for the dashed line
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
                                      fontWeight: FontWeight.bold,
                                      color:ColorManager.black,
                                    ),
                                  ),

                                  const SizedBox(height: 25),
                                  Text(
                                    'Drop_off Location',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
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
                                  color: ColorManager.blue, // Blue border color
                                  width: 3.0, // Border thickness
                                ),
                              ),
                              child: const CircleAvatar(
                                radius: 30,
                                backgroundImage: AssetImage(
                                  'assets/images/png/driver_avatar.png',
                                ), // Replace with your driver's avatar image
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
                                        path: _driverPhoneNumber, // Use the driver's phone number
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
                              'assets/images/png/car_model.png',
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
                                    'ق ب ع  2847', // Car plate number
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: ColorManager.black,
                                    ),
                                    textDirection: TextDirection.rtl,
                                  ),
                                  Text(
                                    'Silver BYD SUV', // Car make and model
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

  getIcon() async {
    var icon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(devicePixelRatio: 3.2),
      "assets/images/png/car.png",
    );
    setState(() {
      this.icon = icon;
    });
  }

  void updateCarMarker(String carUuid, Map<dynamic, dynamic> carData) {
    final double lat = (carData['latitude'] as num?)?.toDouble() ?? 0.0;
    final double long = (carData['longitude'] as num?)?.toDouble() ?? 0.0;
    final double rotation = (carData['degree'] as num?)?.toDouble() ?? 0.0;

    usersCarArr[carUuid] = Marker(
      markerId: MarkerId(carUuid),
      position: LatLng(lat, long),
      icon: icon ?? BitmapDescriptor.defaultMarker,
      rotation: rotation,
      anchor: const Offset(0.5, 0.5),
    );

    if (mounted) {
      setState(() {});
    }
  }

  void updateUserPresenceOnMapLoad() {
    FirebaseManager.shared.updateUserPresence(ServiceCall.userUUID);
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