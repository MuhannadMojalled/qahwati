// lib/pages/nearby_coffee_shops_page.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:yelp_recommendation_system/themes/colors.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';

import 'package:yelp_recommendation_system/utils/url.dart';

class CoffeeShop {
  final String placeId;
  final String businessId;
  final String name;
  final double latitude;
  final double longitude;

  CoffeeShop({
    required this.placeId,
    required this.businessId,
    required this.name,
    required this.latitude,
    required this.longitude,
  });
}

Map<String, CoffeeShop> coffeeShops = {};

class NearbyShopsPage extends StatefulWidget {
  @override
  _NearbyShopsPageState createState() => _NearbyShopsPageState();
}

class _NearbyShopsPageState extends State<NearbyShopsPage> {
  late GoogleMapController _mapController;
  Set<Marker> _markers = {};
  LatLng? _currentLocation;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled, show a dialog to the user
      return _showErrorDialog(
          'Location services are disabled. Please enable the services');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied, show a dialog to the user
        return _showErrorDialog('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle appropriately.
      return _showErrorDialog(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    // When we reach here, permissions are granted and we can
    // continue accessing the position of the device.
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
      });
    } catch (e) {
      _showErrorDialog('Error getting location: $e');
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Location Error'),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

// --------------

  void _searchNearbyCoffeeShops() async {
    if (_currentLocation == null) {
      _showErrorDialog('Current location not available');
      return;
    }

    setState(() {
      _markers.clear();
    });

    final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
    if (apiKey == null) {
      _showErrorDialog('API key not found. Check your .env file.');
      return;
    }

    final lat = _currentLocation!.latitude;
    final lng = _currentLocation!.longitude;
    final url = 'https://maps.googleapis.com/maps/api/place/nearbysearch/json'
        '?location=$lat,$lng'
        '&radius=1500'
        '&type=cafe'
        '&keyword=coffee'
        '&key=$apiKey';

    try {
      final response = await http.get(Uri.parse(url));
      final data = json.decode(response.body);

      if (data['status'] == 'OK') {
        for (var result in data['results']) {
          final name = result['name'];
          final lat = result['geometry']['location']['lat'];
          final lng = result['geometry']['location']['lng'];
          final placeId = result['place_id'];

          final marker = Marker(
            markerId: MarkerId(placeId),
            position: LatLng(lat, lng),
            infoWindow: InfoWindow(title: name),
            onTap: () => _showCoffeeShopDetails(placeId),
          );

          setState(() {
            _markers.add(marker);
          });
        }

        _fitMarkersOnMap();
      } else {
        _showErrorDialog(
            'Failed to fetch nearby coffee shops: ${data['status']}');
      }
    } catch (e) {
      _showErrorDialog('Error fetching nearby coffee shops: $e');
    }
  }

  void _fitMarkersOnMap() {
    if (_markers.isEmpty) return;

    double minLat = _markers.first.position.latitude;
    double maxLat = _markers.first.position.latitude;
    double minLng = _markers.first.position.longitude;
    double maxLng = _markers.first.position.longitude;

    for (Marker marker in _markers) {
      if (marker.position.latitude < minLat) minLat = marker.position.latitude;
      if (marker.position.latitude > maxLat) maxLat = marker.position.latitude;
      if (marker.position.longitude < minLng)
        minLng = marker.position.longitude;
      if (marker.position.longitude > maxLng)
        maxLng = marker.position.longitude;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    _mapController.animateCamera(CameraUpdate.newLatLngBounds(bounds, 100));
  }

  // ------------------

  void _showCoffeeShopDetails(String placeId) async {
    final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
    if (apiKey == null) {
      _showErrorDialog('API key not found. Check your .env file.');
      return;
    }

    final url = 'https://maps.googleapis.com/maps/api/place/details/json'
        '?place_id=$placeId'
        '&fields=name,formatted_address,rating,photos,geometry'
        '&key=$apiKey';

    try {
      final response = await http.get(Uri.parse(url));
      final data = json.decode(response.body);

      if (data['status'] == 'OK') {
        final result = data['result'];
        final name = result['name'];
        final address = result['formatted_address'];
        final rating = result['rating'];
        final photoReference =
            result['photos'] != null && result['photos'].isNotEmpty
                ? result['photos'][0]['photo_reference']
                : null;

        double? latitude;
        double? longitude;
        if (result['geometry'] != null &&
            result['geometry']['location'] != null) {
          latitude = result['geometry']['location']['lat'];
          longitude = result['geometry']['location']['lng'];
        } else {
          // If geometry is not available in the details, use the marker's position
          final marker =
              _markers.firstWhere((m) => m.markerId.value == placeId);
          latitude = marker.position.latitude;
          longitude = marker.position.longitude;
        }

        if (latitude == null || longitude == null) {
          _showErrorDialog('Unable to get location for this coffee shop');
          return;
        }

        final businessId =
            await _ensureCafeExists(name, placeId, latitude, longitude);

        coffeeShops[placeId] = CoffeeShop(
          placeId: placeId,
          businessId: businessId,
          name: name,
          latitude: latitude,
          longitude: longitude,
        );

        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (BuildContext context) {
            return Container(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text(address),
                  SizedBox(height: 8),
                  if (rating != null)
                    Row(
                      children: [
                        Text('Rating: '),
                        Text(rating.toString(),
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  SizedBox(height: 16),
                  if (photoReference != null)
                    Image.network(
                      'https://maps.googleapis.com/maps/api/place/photo'
                      '?maxwidth=400'
                      '&photo_reference=$photoReference'
                      '&key=$apiKey',
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    child: Text('Visited'),
                    onPressed: () {
                      Navigator.pop(context); // Close the bottom sheet
                      _showReviewDialog(name, placeId);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: secondarycolor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      } else {
        _showErrorDialog(
            'Failed to fetch coffee shop details: ${data['status']}');
      }
    } catch (e) {
      _showErrorDialog('Error fetching coffee shop details: $e');
    }
  }

// ----------------------

  void _showReviewDialog(String cafeName, String placeId) {
    double rating = 0;
    String review = '';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Rate and Review $cafeName'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RatingBar.builder(
                  initialRating: rating,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) => Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                  onRatingUpdate: (newRating) {
                    rating = newRating;
                  },
                ),
                SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Write your review here...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  onChanged: (value) {
                    review = value;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: Text('Submit'),
              onPressed: () {
                Navigator.pop(context); // Close the bottom sheet
                _submitReview(cafeName, placeId, rating, review);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: secondarycolor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitReview(
      String cafeName, String placeId, double rating, String reviewText) async {
    final storage = FlutterSecureStorage();
    String? token = await storage.read(key: 'token');

    if (token == null) {
      _showErrorDialog('You must be logged in to submit a review');
      return;
    }

    final coffeeShop = coffeeShops[placeId];
    if (coffeeShop == null) {
      _showErrorDialog('Coffee shop details not found');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(url + '/submit_review'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(<String, dynamic>{
          'business_id': coffeeShop.businessId,
          'stars': rating.round(),
          'text': reviewText,
        }),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Review submitted successfully')),
        );
      } else {
        _showErrorDialog('Failed to submit review: ${response.body}');
      }
    } catch (e) {
      _showErrorDialog('Error submitting review: $e');
    }
  }

  Future<String> _ensureCafeExists(
      String name, String placeId, double latitude, double longitude) async {
    try {
      final response = await http.post(
        Uri.parse(url + '/ensure_cafe_exists'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'place_id': placeId,
          'name': name,
          'latitude': latitude,
          'longitude': longitude,
          'is_user_submitted': false,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['business_id'];
      } else {
        print('Failed to ensure cafe exists: ${response.body}');
        // Generate a fallback business_id
        return _generateBusinessId(name + placeId);
      }
    } catch (e) {
      print('Error ensuring cafe exists: $e');
      // Generate a fallback business_id
      return _generateBusinessId(name + placeId);
    }
  }

  String _generateBusinessId(String input) {
    var bytes = utf8.encode(input);
    var digest = sha256.convert(bytes);
    return base64Url.encode(digest.bytes).substring(0, 22);
  }

// --------------

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        backgroundColor: secondarycolor,
        middle: Text(
          'Nearby Cafes',
          style: TextStyle(color: bgcolor),
        ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          child: Icon(
            CupertinoIcons.back,
            color: bgcolor,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      child: Stack(
        children: [
          _currentLocation == null
              ? Center(child: CircularProgressIndicator())
              : GoogleMap(
                  onMapCreated: (controller) => _mapController = controller,
                  initialCameraPosition: CameraPosition(
                    target: _currentLocation!,
                    zoom: 14,
                  ),
                  markers: _markers,
                  zoomControlsEnabled: false,
                ),
          Positioned(
            bottom: 16,
            right: 16,
            child: CupertinoButton(
              color: secondarycolor,
              onPressed: _searchNearbyCoffeeShops,
              child: Icon(Icons.search, color: Colors.white),
              padding: EdgeInsets.all(12.0),
              borderRadius: BorderRadius.circular(30.0),
            ),
          ),
        ],
      ),
    );
  }
}
