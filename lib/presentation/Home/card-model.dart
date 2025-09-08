
class UpcomingRidesResponse {
  final String message;
  final bool status;
  final RidesData data;

  UpcomingRidesResponse({
    required this.message,
    required this.status,
    required this.data,
  });

  factory UpcomingRidesResponse.fromJson(Map<String, dynamic> json) {
    return UpcomingRidesResponse(
      message: json['message'],
      status: json['status'],
      data: RidesData.fromJson(json['data']),
    );
  }
}

class RidesData {
  final List<Ride> rides;

  RidesData({required this.rides});

  factory RidesData.fromJson(Map<String, dynamic> json) {
    var list = json['rides'] as List;
    List<Ride> ridesList = list.map((i) => Ride.fromJson(i)).toList();
    return RidesData(rides: ridesList);
  }
}

class Ride {
  final int id;
  final String serviceType;
  final String status;
  final String pickUpTime;
  final Driver? driver;
  final Car? car;

  Ride({
    required this.id,
    required this.serviceType,
    required this.status,
    required this.pickUpTime,
    this.driver,
    this.car,
  });

  factory Ride.fromJson(Map<String, dynamic> json) {
    return Ride(
      id: json['id'],
      serviceType: json['service_type'] ?? 'unknown',
      status: json['status'] ?? 'pending',
      pickUpTime: json['pick_up_time'] ?? '',
      driver: json['driver'] != null ? Driver.fromJson(json['driver']) : null,
      car: json['car'] != null ? Car.fromJson(json['car']) : null,
    );
  }
}

class Driver {
  final String name;
  final String profilePicture;

  Driver({required this.name, required this.profilePicture});

  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      name: json['name'] ?? 'N/A',
      profilePicture: json['profile_picture'] ?? '',
    );
  }
}

class Car {
  final String carPlateNumber;
  final String carPlateLetter;
  final String carMake;
  final String carModel;
  final String carColor;

  Car({
    required this.carPlateNumber,
    required this.carPlateLetter,
    required this.carMake,
    required this.carModel,
    required this.carColor,
  });

  // Helper to get a formatted full name
  String get fullName => '$carColor $carMake $carModel';
  // Helper to get a formatted plate
  String get plate => '$carPlateLetter $carPlateNumber';

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      carPlateNumber: json['car_plate_number'] ?? '',
      carPlateLetter: json['car_plate_letter'] ?? '',
      carMake: json['car_make'] ?? '',
      carModel: json['car_model'] ?? '',
      carColor: json['car_color'] ?? '',
    );
  }
}