import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:yelp_recommendation_system/themes/colors.dart';

class CafeMapPage extends StatelessWidget {
  final double latitude;
  final double longitude;
  final String cafeName;
  final double stars;

  CafeMapPage(
      {required this.latitude,
      required this.longitude,
      required this.cafeName,
      required this.stars});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        backgroundColor: secondarycolor,
        middle: Text(
          "Cafe Location",
          style: TextStyle(color: bgcolor),
        ),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          child: Icon(
            CupertinoIcons.back,
            color: bgcolor, // Change the color here
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: 30),
          Text(cafeName,
              style: TextStyle(
                decoration: TextDecoration.none,
                fontSize: 14,
                color: secondarycolor,
              )),
          SizedBox(height: 10),
          RatingBar.builder(
            ignoreGestures: true,
            updateOnDrag: false,
            initialRating: stars.toDouble(),
            minRating: 1,
            direction: Axis.horizontal,
            allowHalfRating: false,
            itemCount: 5,
            itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
            itemBuilder: (context, _) => Icon(
              Icons.star,
              color: Colors.amber,
            ),
            onRatingUpdate: (double
                rating) {}, // Set an empty function to make it non-interactive
          ),
          Container(
            padding: EdgeInsets.all(10),
            height: 300,
            width: 400,
            child: Stack(
              children: [
                Center(
                  child: Container(
                    padding: EdgeInsets.all(5),
                    height: 400,
                    width: 500,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color:
                            secondarycolor, // Change to your desired border color
                        width: 1.0, // Change to your desired border width
                      ),
                      borderRadius: BorderRadius.circular(
                          8.0), // Optional: add border radius
                    ),
                    child: Center(
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(latitude, longitude),
                          zoom: 15,
                        ),
                        markers: {
                          Marker(
                            markerId: MarkerId(cafeName),
                            position: LatLng(latitude, longitude),
                            infoWindow: InfoWindow(title: cafeName),
                          ),
                        },
                        zoomControlsEnabled:
                            false, // Disable built-in zoom controls
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 50,
                  left: 10,
                  right: 10,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      FloatingActionButton(
                        backgroundColor: secondarycolor,
                        onPressed: () => _copyLocationUrl(context),
                        tooltip: 'Copy Location URL',
                        child: const Icon(
                          Icons.link,
                          color: Colors.white,
                        ),
                      ),
                      FloatingActionButton(
                        backgroundColor: secondarycolor,
                        onPressed: _startNavigation,
                        tooltip: 'Start Navigation',
                        child:
                            const Icon(Icons.navigation, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _copyLocationUrl(BuildContext context) async {
    final String googleMapsUrl =
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    await Clipboard.setData(ClipboardData(text: googleMapsUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: const Text('Location URL copied to clipboard')),
    );
  }

  Future<void> _startNavigation() async {
    final String googleMapsUrl = 'google.navigation:q=$latitude,$longitude';
    if (await canLaunchUrlString(googleMapsUrl)) {
      await launchUrlString(googleMapsUrl);
    } else {
      final String fallbackUrl =
          'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude';
      if (await canLaunchUrlString(fallbackUrl)) {
        await launchUrlString(fallbackUrl);
      } else {
        throw 'Could not launch $fallbackUrl';
      }
    }
  }
}
