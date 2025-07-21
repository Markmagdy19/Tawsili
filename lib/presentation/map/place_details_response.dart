import 'package:google_maps_flutter/google_maps_flutter.dart'; // For LatLngMaps_flutter/Maps_flutter.dart'; // For LatLng

class PlaceDetailsResponse {
  final PlaceResult? result;
  final String? status;

  PlaceDetailsResponse({this.result, this.status});

  factory PlaceDetailsResponse.fromJson(Map<String, dynamic> json) {
    return PlaceDetailsResponse(
      result: json['result'] != null
          ? PlaceResult.fromJson(json['result'])
          : null,
      status: json['status'],
    );
  }
}

class PlaceResult {
  final Geometry? geometry;

  PlaceResult({this.geometry});

  factory PlaceResult.fromJson(Map<String, dynamic> json) {
    return PlaceResult(
      geometry: json['geometry'] != null
          ? Geometry.fromJson(json['geometry'])
          : null,
    );
  }
}

class Geometry {
  final Location? location;

  Geometry({this.location});

  factory Geometry.fromJson(Map<String, dynamic> json) {
    return Geometry(
      location: json['location'] != null
          ? Location.fromJson(json['location'])
          : null,
    );
  }
}

class Location {
  final double? lat;
  final double? lng;

  Location({this.lat, this.lng});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      lat: json['lat'],
      lng: json['lng'],
    );
  }

  LatLng toLatLng() {
    return LatLng(lat!, lng!);
  }
}