import 'package:expandable_text/expandable_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:yelp_recommendation_system/themes/colors.dart';
import 'package:yelp_recommendation_system/utils/url.dart';

class UserReviewsPage extends StatefulWidget {
  const UserReviewsPage({super.key});
  @override
  _UserReviewsPageState createState() => _UserReviewsPageState();
}

class _UserReviewsPageState extends State<UserReviewsPage> {
  late Future<List<Map<String, dynamic>>> reviews;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<List<Map<String, dynamic>>> fetchUserReviews() async {
    String? token = await _storage.read(key: 'token');
    final response = await http.get(
      Uri.parse(url + '/user_reviews'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<Map<String, dynamic>> reviews =
          List<Map<String, dynamic>>.from(json.decode(response.body));
      return reviews;
    } else {
      throw Exception('Failed to load user reviews');
    }
  }

  @override
  void initState() {
    super.initState();
    reviews = fetchUserReviews();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        backgroundColor: secondarycolor,
        middle: Text("My Reviews", style: TextStyle(color: bgcolor)),
      ),
      backgroundColor: bgcolor,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: reviews,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No reviews found'));
          } else {
            List<Map<String, dynamic>> reviews = snapshot.data!;
            return ListView.builder(
              itemCount: reviews.length,
              itemBuilder: (context, index) {
                final review = reviews[index];
                return Material(
                  color: bgcolor,
                  child: Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: bgcolor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  review['cafe_name'],
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Text(
                                      'Rating: ',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    RatingBar.builder(
                                      ignoreGestures: true,
                                      updateOnDrag: false,
                                      initialRating:
                                          (review['stars'] ?? 0).toDouble(),
                                      minRating: 1,
                                      direction: Axis.horizontal,
                                      allowHalfRating: false,
                                      itemCount: 5,
                                      itemSize: 29,
                                      itemPadding: const EdgeInsets.symmetric(
                                          horizontal: 1.0),
                                      itemBuilder: (context, _) => const Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                      ),
                                      onRatingUpdate: (double rating) {},
                                    ),
                                  ],
                                ),
                                Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text:
                                            'Date: ${review['date'] ?? 'Unknown'}',
                                        style: const TextStyle(
                                          color: Color.fromARGB(196, 0, 0, 0),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ExpandableText(
                                  review['text'] ?? 'No review text available',
                                  maxLines: 3,
                                  expandText: 'read more',
                                  collapseText: 'show less',
                                  linkColor: secondarycolor,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Divider(color: secondarycolor),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}

Color getSentimentColor(String sentiment) {
  switch (sentiment.toLowerCase()) {
    case 'positive':
      return const Color.fromARGB(255, 2, 109, 6);
    case 'negative':
      return const Color.fromARGB(255, 102, 11, 5);
    case 'neutral':
    default:
      return const Color.fromARGB(255, 0, 0, 0);
  }
}
