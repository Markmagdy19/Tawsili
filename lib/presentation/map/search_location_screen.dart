import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tawsilii/presentation/map/autocomplete_prediction.dart';
import 'package:tawsilii/presentation/map/network_utility.dart';
import 'package:tawsilii/presentation/map/place_auto_complete_response.dart';

import '../../app/constants.dart';

class SearchLocationScreen extends StatefulWidget {
  const SearchLocationScreen({super.key});

  @override
  State<SearchLocationScreen> createState() => _SearchLocationScreenState();
}

class _SearchLocationScreenState extends State<SearchLocationScreen> {
  final TextEditingController _searchController = TextEditingController();

List<AutocompletePrediction> placePrediction = [];



  void placeAutocomplete(String query) async {
    Uri uri = Uri.https(
      "maps.googleapis.com",
      'maps/api/place/autocomplete/json', //unencoder path
      {
        "input": query,

        ///query Paramter
        "key": Constants.GOOGLE_MAPS_API_KEY,
      },
    );

    String? response = await NetworkUtility.fetchUrl(uri);
    if (response != null) {
      PlaceAutocompleteResponse result =
          PlaceAutocompleteResponse.parseAutocompleteResult(response);
if(result.predictions !=null){
setState(() {
  placePrediction = result.predictions!;
});
}


    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            child: SvgPicture.asset(
              "assets/images/svg/location.svg",
              height: 20,
              width: 20,
              color: Colors.blueGrey,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Set Destination Location',
          style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.w600),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: Colors.grey[200],
              child: const Icon(Icons.person, color: Colors.blueGrey),
            ),
          ),
        ],
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          // Search Section
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Material(
              elevation: 2,
              borderRadius: BorderRadius.circular(12),
              child: TextFormField(
                controller: _searchController,
                onChanged: (value) {
                  // Handle search
                  placeAutocomplete(value);
                },
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: "Search your location",
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Padding(padding: const EdgeInsets.all(12)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  suffixIcon:
                      _searchController.text.isNotEmpty
                          ? IconButton(
                            icon: const Icon(
                              Icons.clear,
                              color: Colors.blueGrey,
                            ),
                            onPressed: () => _searchController.clear(),
                          )
                          : null,
                ),
              ),
            ),
          ),

          // Current Location Button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Material(
              borderRadius: BorderRadius.circular(10),
              elevation: 1,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  // Use current location
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ElevatedButton(
                    onPressed: () {},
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
          ),

          // Recent/Common Locations
          Expanded(
            child: ListView.builder(
              itemCount: placePrediction.length,
              itemBuilder: (context,index) => _buildLocationTile(placePrediction[index].description!,),
              padding: const EdgeInsets.only(top: 8),

            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationTile(String location) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      leading: const Icon(Icons.history, color: Colors.blueGrey),
      title: Text(
        location,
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
      onTap: () {
        // Handle location selection
      },
    );
  }
}
