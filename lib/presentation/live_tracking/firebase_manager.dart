import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';


class FirebaseManager {
  static final FirebaseManager _singleton = FirebaseManager._internal();
  FirebaseManager._internal();

  static FirebaseManager get shared => _singleton;

  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref();

  DatabaseReference get carsRef => _databaseRef.child('cars');

  DatabaseReference get driversRef => _databaseRef.child('drivers');

  Future<void> updateCarLocation(String carUuid, double latitude, double longitude) async {
    if (carUuid.isEmpty) {
      if (kDebugMode) {
        print("Car UUID is empty, cannot update location.");
      }
      return;
    }

    try {
      final carData = {
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': ServerValue.timestamp,

      };
      await carsRef.child(carUuid).update(carData);
      if (kDebugMode) {
        print("Car $carUuid location updated to: $latitude, $longitude");
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error updating car location for $carUuid: $e");
      }
    }
  }

  Stream<Map<dynamic, dynamic>?> streamCarLocation(String carUuid) {
    return carsRef.child(carUuid).onValue.map((event) {
      if (event.snapshot.value != null) {
        return (event.snapshot.value as Map<dynamic, dynamic>);
      }
      return null;
    });
  }

  Stream<Map<dynamic, dynamic>?> streamAllCarsLocations() {
    return carsRef.onValue.map((event) {
      if (event.snapshot.value != null) {
        return (event.snapshot.value as Map<dynamic, dynamic>);
      }
      return null;
    });
  }

  Future<void> updateUserPresence(String userUuid) async {
    if (userUuid.isEmpty) {
      return;
    }
    try {
      await _databaseRef.child('users').child(userUuid).update({
        'lastOnline': ServerValue.timestamp,

      });
      if (kDebugMode) {
        print("User $userUuid presence updated.");
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error updating user presence for $userUuid: $e");
      }
    }
  }

}