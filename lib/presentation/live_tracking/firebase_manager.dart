import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';


class FirebaseManager {
  static final FirebaseManager _singleton = FirebaseManager._internal();
  FirebaseManager._internal();

  static FirebaseManager get shared => _singleton;

  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref();

  // Reference to the 'cars' node in your database
  DatabaseReference get carsRef => _databaseRef.child('cars');

  // Reference to the 'drivers' node (if you store driver info)
  DatabaseReference get driversRef => _databaseRef.child('drivers');

  // No explicit 'initSocket' equivalent needed, Firebase is initialized globally

  /// Updates the car's location in the Firebase Realtime Database.
  /// This replaces the 'updateSocketIdApi' and 'UpdateSocket' event.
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
        'timestamp': ServerValue.timestamp, // Firebase's way to get server timestamp
        // You might also include a 'driverId' if applicable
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

  /// Listens for real-time updates to a specific car's location.
  /// This replaces the 'socket?.on("UpdateSocket", ...)' listener.
  Stream<Map<dynamic, dynamic>?> streamCarLocation(String carUuid) {
    return carsRef.child(carUuid).onValue.map((event) {
      if (event.snapshot.value != null) {
        return (event.snapshot.value as Map<dynamic, dynamic>);
      }
      return null;
    });
  }

  /// Listens for real-time updates to all cars.
  Stream<Map<dynamic, dynamic>?> streamAllCarsLocations() {
    return carsRef.onValue.map((event) {
      if (event.snapshot.value != null) {
        return (event.snapshot.value as Map<dynamic, dynamic>);
      }
      return null;
    });
  }

  // Example: How to update the user's "socket ID" equivalent
  // In Firebase, you'd typically just link the user to their car or
  // directly update the car's data. If you truly need a user's presence,
  // you might have a 'users' node and update a 'lastOnline' timestamp.
  Future<void> updateUserPresence(String userUuid) async {
    if (userUuid.isEmpty) {
      return;
    }
    try {
      await _databaseRef.child('users').child(userUuid).update({
        'lastOnline': ServerValue.timestamp,
        // You might also link their current active car here
        // 'activeCarId': ServiceCall.currentCarId,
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

// Disconnect is not explicitly managed like Socket.IO, Firebase handles connections automatically.
// You might want to detach listeners when a widget is disposed, though.
}