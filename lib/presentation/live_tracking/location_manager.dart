import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';

class LocationManager {
  static final LocationManager sigleton = LocationManager._internal();

  LocationManager._internal();

  static LocationManager get shared => sigleton;
  // Change currentPos to ValueNotifier
  ValueNotifier<Position?> currentPos = ValueNotifier(null);

  void initLocation() {
    getLocationUpdates();
    LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 100,
    );
  }

  getLocationUpdates() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint(" Location Service are disabled.");
      return;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint(" Location Service are denied.");
        return;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      debugPrint(" Location Service are denied forever.");
      return;
    }

    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 15,
    );

    StreamSubscription<Position> positionStream = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      // Update the ValueNotifier
      currentPos.value = position;
      debugPrint(position.toString());
    });
  }
}