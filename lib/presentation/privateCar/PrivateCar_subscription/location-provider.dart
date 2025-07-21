import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/privateCar/PrivateCar_subscription/subscribe_plan_Private_car.dart';

// Define the state class for our location data
class LocationState {
  final String? selectedPickUpAddress;
  final String? selectedDropOffAddress;
  final LocationType? currentLocationTypeBeingSet;

  LocationState({
    this.selectedPickUpAddress,
    this.selectedDropOffAddress,
    this.currentLocationTypeBeingSet,
  });

  // Helper method to create a copy of the state with updated values
  LocationState copyWith({
    String? selectedPickUpAddress,
    String? selectedDropOffAddress,
    LocationType? currentLocationTypeBeingSet,
  }) {
    return LocationState(
      selectedPickUpAddress: selectedPickUpAddress ?? this.selectedPickUpAddress,
      selectedDropOffAddress: selectedDropOffAddress ?? this.selectedDropOffAddress,
      currentLocationTypeBeingSet: currentLocationTypeBeingSet ?? this.currentLocationTypeBeingSet,
    );
  }
}

// Define the Notifier class
class LocationNotifier extends Notifier<LocationState> {
  @override
  LocationState build() {
    // Initial state
    return LocationState();
  }

  void setSelectedAddress(String address) {
    if (state.currentLocationTypeBeingSet == LocationType.pickUp) {
      state = state.copyWith(
        selectedPickUpAddress: address,
        currentLocationTypeBeingSet: null, // Reset after setting
      );
    } else if (state.currentLocationTypeBeingSet == LocationType.dropOff) {
      state = state.copyWith(
        selectedDropOffAddress: address,
        currentLocationTypeBeingSet: null, // Reset after setting
      );
    }
  }

  void setCurrentLocationTypeBeingSet(LocationType type) {
    state = state.copyWith(currentLocationTypeBeingSet: type);
  }

  // Clear addresses if needed, e.g., when a new subscription plan is started
  void clearAddresses() {
    state = LocationState(
      selectedPickUpAddress: null,
      selectedDropOffAddress: null,
      currentLocationTypeBeingSet: null,
    );
  }
}

// Create a provider for the LocationNotifier
final locationProvider = NotifierProvider<LocationNotifier, LocationState>(
  LocationNotifier.new,
);
