// location-provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum LocationType { pickUp, dropOff }

class LocationState {
  final String? selectedPickUpAddress;
  final double selectedPickUpLat;
  final double selectedPickUpLng;
  final String? selectedDropOffAddress;
  final double selectedDropOffLat;
  final double selectedDropOffLng;
  final LocationType? currentLocationTypeBeingSet;

  LocationState({
    this.selectedPickUpAddress,
    this.selectedPickUpLat = 0.0,
    this.selectedPickUpLng = 0.0,
    this.selectedDropOffAddress,
    this.selectedDropOffLat = 0.0,
    this.selectedDropOffLng = 0.0,
    this.currentLocationTypeBeingSet,
  });

  LocationState copyWith({
    String? selectedPickUpAddress,
    double? selectedPickUpLat,
    double? selectedPickUpLng,
    String? selectedDropOffAddress,
    double? selectedDropOffLat,
    double? selectedDropOffLng,
    LocationType? currentLocationTypeBeingSet,
  }) {
    return LocationState(
      selectedPickUpAddress: selectedPickUpAddress ?? this.selectedPickUpAddress,
      selectedPickUpLat: selectedPickUpLat ?? this.selectedPickUpLat,
      selectedPickUpLng: selectedPickUpLng ?? this.selectedPickUpLng,
      selectedDropOffAddress: selectedDropOffAddress ?? this.selectedDropOffAddress,
      selectedDropOffLat: selectedDropOffLat ?? this.selectedDropOffLat,
      selectedDropOffLng: selectedDropOffLng ?? this.selectedDropOffLng,
      currentLocationTypeBeingSet: currentLocationTypeBeingSet ?? this.currentLocationTypeBeingSet,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  LocationNotifier() : super(LocationState());

  // Method to set pick-up location details
  void setPickUpLocation(String address, double lat, double lng) {
    state = state.copyWith(
      selectedPickUpAddress: address,
      selectedPickUpLat: lat,
      selectedPickUpLng: lng,
    );
  }

  // Method to set drop-off location details
  void setDropOffLocation(String address, double lat, double lng) {
    state = state.copyWith(
      selectedDropOffAddress: address,
      selectedDropOffLat: lat,
      selectedDropOffLng: lng,
    );
  }

  void setCurrentLocationTypeBeingSet(LocationType type) {
    state = state.copyWith(currentLocationTypeBeingSet: type);
  }

  void clearLocationTypeBeingSet() {
    state = state.copyWith(currentLocationTypeBeingSet: null);
  }
}

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>(
      (ref) => LocationNotifier(),
);