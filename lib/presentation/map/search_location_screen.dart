// search_location_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tawsilii/presentation/map/network_utility.dart';
import 'package:tawsilii/presentation/map/place_auto_complete_response.dart';
import '../../app/constants.dart';
import '../privateCar/PrivateCar_subscription/location-provider.dart';
import 'autocomplete_prediction.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Define PlaceDetailsResponse and its nested classes here or import from a separate file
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
// End of PlaceDetailsResponse definitions

// Change to ConsumerStatefulWidget
class SearchLocationScreen extends ConsumerStatefulWidget {
  const SearchLocationScreen({super.key});

  @override
  ConsumerState<SearchLocationScreen> createState() => _SearchLocationScreenState();
}

// Change to ConsumerState
class _SearchLocationScreenState extends ConsumerState<SearchLocationScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<AutocompletePrediction> placePrediction = [];

  LatLng? _currentPosition;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location services are disabled.')));
      }
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Location permissions are denied')));
        }
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Location permissions are permanently denied, we cannot request permissions.')));
      }
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    setState(() {
      _currentPosition = LatLng(position.latitude, position.longitude);
    });
  }

  void _placeAutocomplete(String query) async {
    if (query.isEmpty) {
      setState(() {
        placePrediction = [];
      });
      return;
    }

    Uri uri = Uri.https(
      "maps.googleapis.com",
      'maps/api/place/autocomplete/json',
      {
        "input": query,
        "key": Constants.GOOGLE_MAPS_API_KEY,
      },
    );

    String? response = await NetworkUtility.fetchUrl(uri);
    if (response != null) {
      PlaceAutocompleteResponse result =
      PlaceAutocompleteResponse.parseAutocompleteResult(response);
      if (result.predictions != null) {
        setState(() {
          placePrediction = result.predictions!;
        });
      }
    }
  }

  Future<LatLng?> _getPlaceDetails(String placeId) async {
    Uri uri = Uri.https(
      "maps.googleapis.com",
      'maps/api/place/details/json',
      {
        "place_id": placeId,
        "key": Constants.GOOGLE_MAPS_API_KEY,
        "fields": "geometry",
      },
    );

    String? response = await NetworkUtility.fetchUrl(uri);
    if (response != null) {
      final jsonResponse = json.decode(response);
      PlaceDetailsResponse placeDetails =
      PlaceDetailsResponse.fromJson(jsonResponse);
      if (placeDetails.status == "OK" &&
          placeDetails.result?.geometry?.location != null) {
        return placeDetails.result!.geometry!.location!.toLatLng();
      }
    }
    return null;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Access the notifier and state using ref
    final locationNotifier = ref.read(locationProvider.notifier);
    final currentLocationType = ref.watch(locationProvider).currentLocationTypeBeingSet;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back,
              color: Colors.blueGrey,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Set Destination Location',
          style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Material(
              elevation: 2,
              borderRadius: BorderRadius.circular(12),
              child: TextFormField(
                controller: _searchController,
                onChanged: (value) {
                  _placeAutocomplete(value);
                },
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: "Search your location",
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Padding(padding: EdgeInsets.all(12)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                    icon: const Icon(
                      Icons.clear,
                      color: Colors.blueGrey,
                    ),
                    onPressed: () {
                      _searchController.clear();
                      _placeAutocomplete('');
                    },
                  )
                      : null,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Material(
              borderRadius: BorderRadius.circular(10),
              elevation: 1,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  if (_currentPosition != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlacePicker(
                          apiKey: Constants.GOOGLE_MAPS_API_KEY,
                          initialPosition: _currentPosition!,
                          useCurrentLocation: true,
                          selectInitialPosition: true,
                          resizeToAvoidBottomInset: false,
                          onPlacePicked: (result) {
                            if (result.formattedAddress != null && result.geometry?.location != null) {
                              final lat = result.geometry!.location!.lat!;
                              final lng = result.geometry!.location!.lng!;
                              if (currentLocationType == LocationType.pickUp) {
                                locationNotifier.setPickUpLocation(result.formattedAddress!, lat, lng);
                              } else if (currentLocationType == LocationType.dropOff) {
                                locationNotifier.setDropOffLocation(result.formattedAddress!, lat, lng);
                              }
                              Navigator.pop(context);
                            }
                          },
                          hintText: "Pick your current location",
                          searchingText: "Searching...",
                          selectText: "Select this location",
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Fetching current location...')),
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        "assets/images/svg/location.svg",
                        height: 20,
                        width: 20,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        "Use my Current Location",
                        style: TextStyle(
                          color: Colors.blueGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: placePrediction.length,
              itemBuilder: (context, index) =>
                  _buildLocationTile(placePrediction[index]),
              padding: const EdgeInsets.only(top: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationTile(AutocompletePrediction prediction) {
    // Access the notifier and state using ref
    final locationNotifier = ref.read(locationProvider.notifier);
    final currentLocationType = ref.watch(locationProvider).currentLocationTypeBeingSet;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      leading: const Icon(Icons.history, color: Colors.blueGrey),
      title: Text(
        prediction.description!,
        style: const TextStyle(
          color: Colors.blueGrey,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey,
      ),
      onTap: () async {
        if (prediction.placeId != null) {
          LatLng? predictedLatLng = await _getPlaceDetails(prediction.placeId!);
          if (mounted && predictedLatLng != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PlacePicker(
                  apiKey: Constants.GOOGLE_MAPS_API_KEY,
                  initialPosition: predictedLatLng,
                  useCurrentLocation: false,
                  selectInitialPosition: true,
                  resizeToAvoidBottomInset: false,
                  usePlaceDetailSearch: true,
                  onPlacePicked: (result) {
                    if (result.formattedAddress != null && result.geometry?.location != null) {
                      final lat = result.geometry!.location!.lat!;
                      final lng = result.geometry!.location!.lng!;
                      if (currentLocationType == LocationType.pickUp) {
                        locationNotifier.setPickUpLocation(result.formattedAddress!, lat, lng);
                      } else if (currentLocationType == LocationType.dropOff) {
                        locationNotifier.setDropOffLocation(result.formattedAddress!, lat, lng);
                      }
                      Navigator.pop(context);
                    }
                  },
                  hintText: "Confirm location",
                  searchingText: "Loading location...",
                  selectText: "Select this place",
                ),
              ),
            );
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not load details for this location.')),
            );
          }
        }
      },
    );
  }
}