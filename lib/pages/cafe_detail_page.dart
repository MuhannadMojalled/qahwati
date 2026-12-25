import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:yelp_recommendation_system/themes/colors.dart';
import 'dart:convert';
import 'review_submission_page.dart';
import 'package:expandable_text/expandable_text.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:yelp_recommendation_system/utils/url.dart';

class CafeDetailPage extends StatefulWidget {
  final String businessId;
  final String cafeName;

  const CafeDetailPage(
      {super.key, required this.businessId, required this.cafeName});

  @override
  _CafeDetailPageState createState() => _CafeDetailPageState();
}

class _CafeDetailPageState extends State<CafeDetailPage> {
  late Future<List<Map<String, dynamic>>> reviews;
  int reviewCount = 3; // Number of reviews to display initially

  Future<List<Map<String, dynamic>>> fetchReviews() async {
    final response = await http
        .get(Uri.parse(url + '/reviews?business_id=${widget.businessId}'));

    if (response.statusCode == 200) {
      List<Map<String, dynamic>> reviews =
          List<Map<String, dynamic>>.from(json.decode(response.body));
      return reviews;
    } else {
      throw Exception('Failed to load reviews');
    }
  }

  @override
  void initState() {
    super.initState();
    reviews = fetchReviews();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        backgroundColor: secondarycolor,
        middle: Text(widget.cafeName, style: TextStyle(color: bgcolor)),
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
            return Material(
              color: bgcolor,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10),
                      ...reviews.take(reviewCount).map((review) => Container(
                            margin: const EdgeInsets.only(bottom: 10.0),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                        color: bgcolor,
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const Text(
                                              'Rating: ',
                                              style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors
                                                      .black), // Adjusted color and size
                                            ),
                                            RatingBar.builder(
                                              ignoreGestures: true,
                                              updateOnDrag: false,
                                              initialRating:
                                                  review['stars'].toDouble(),
                                              minRating: 1,
                                              direction: Axis.horizontal,
                                              allowHalfRating: false,
                                              itemCount: 5,
                                              itemSize: 29,
                                              itemPadding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 1.0),
                                              itemBuilder: (context, _) =>
                                                  const Icon(
                                                Icons.star,
                                                color: Colors.amber,
                                                // Adjust the size of the stars here
                                              ),
                                              onRatingUpdate: (double
                                                  rating) {}, // Set an empty function to make it non-interactive
                                            ),
                                          ],
                                        ),
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              const TextSpan(
                                                text: 'Review is: ',
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontSize:
                                                        14), // Adjusted font size
                                              ),
                                              TextSpan(
                                                text:
                                                    '${review['sentiment']} \n',
                                                style: TextStyle(
                                                    color: getSentimentColor(
                                                        review['sentiment']),
                                                    fontSize:
                                                        14), // Adjusted font size
                                              ),
                                              TextSpan(
                                                text: 'Date: ${review['date']}',
                                                style: const TextStyle(
                                                    color: const Color.fromARGB(
                                                        196, 0, 0, 0),
                                                    fontSize:
                                                        13), // Adjusted font size
                                              ),
                                            ],
                                          ),
                                        ),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                              maxHeight: 1000),
                                          child: ExpandableText(
                                            review['text'],
                                            maxLines: 3,
                                            expandText: 'read more',
                                            collapseText: 'show less',
                                            linkColor: secondarycolor,
                                            style: const TextStyle(
                                                fontSize: 14,
                                                color: Colors
                                                    .black), // Adjusted font size and color
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Divider(
                                  color: secondarycolor,
                                ), // Added divider
                              ],
                            ),
                          )),
                      if (reviews.length > reviewCount)
                        CupertinoButton(
                          onPressed: () {
                            setState(() {
                              reviewCount += 3; // Load 3 more reviews
                            });
                          },
                          child: const Text('Load more reviews'),
                          color: secondarycolor,
                        ),
                      const SizedBox(height: 10),
                      CupertinoButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (context) => ReviewSubmissionPage(
                                businessId: widget.businessId,
                                cafeName: widget.cafeName,
                              ),
                            ),
                          );
                        },
                        child: const Text('Visited'),
                        color: secondarycolor,
                      ),
                    ],
                  ),
                ),
              ),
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
