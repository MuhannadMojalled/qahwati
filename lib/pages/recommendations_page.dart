// lib/pages/recommendations_page.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:yelp_recommendation_system/pages/cafe_map_page.dart';
import 'package:yelp_recommendation_system/themes/colors.dart';
// import 'cafe_map_page.dart'; // Import the new map page
import 'package:yelp_recommendation_system/utils/url.dart';

class RecommendationsPage extends StatefulWidget {
  const RecommendationsPage({super.key});

  @override
  _RecommendationsPageState createState() => _RecommendationsPageState();
}

class _RecommendationsPageState extends State<RecommendationsPage> {
  late Future<List<Map<String, dynamic>>> recommendations;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<List<Map<String, dynamic>>> fetchRecommendations() async {
    String? token = await _storage.read(key: 'token');
    final response = await http.get(
      Uri.parse(url + '/recommendations'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final decodedBody = json.decode(response.body);
      if (decodedBody is List) {
        return List<Map<String, dynamic>>.from(decodedBody);
      } else if (decodedBody is Map && decodedBody.containsKey('message')) {
        return Future.error(decodedBody['message']);
      } else {
        throw Exception('Unexpected response format');
      }
    } else {
      throw Exception(
          'Error: No recommendations found, Please rate some cafes first');
    }
  }

  @override
  void initState() {
    super.initState();
    recommendations = fetchRecommendations();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: bgcolor,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: secondarycolor,
        middle: Text(
          "Recommendations",
          style: TextStyle(color: bgcolor),
        ),
      ),
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: recommendations,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return SizedBox.shrink();
          } else {
            List<Map<String, dynamic>> recommendations = snapshot.data!;
            return ListView.builder(
              itemCount: recommendations.length,
              itemBuilder: (context, index) {
                final recommendation = recommendations[index];
                return ListTile(
                  title: Row(
                    children: [
                      Text(recommendation['name']),
                      if (recommendation['is_user_submitted'] == true)
                        Icon(CupertinoIcons.person_add,
                            color: Colors.blue, size: 16),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RatingBar.builder(
                        ignoreGestures: true,
                        updateOnDrag: false,
                        initialRating:
                            (recommendation['stars'] ?? 0).toDouble(),
                        minRating: 1,
                        direction: Axis.horizontal,
                        allowHalfRating: false,
                        itemCount: 5,
                        itemSize: 20,
                        itemPadding:
                            const EdgeInsets.symmetric(horizontal: 1.0),
                        itemBuilder: (context, _) => const Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        onRatingUpdate: (double rating) {},
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'City: ${recommendation['city']}',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CafeMapPage(
                          latitude: recommendation['latitude'],
                          longitude: recommendation['longitude'],
                          cafeName: recommendation['name'],
                          stars: recommendation['stars'],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          }
        },
      ),
    );
  }
}
