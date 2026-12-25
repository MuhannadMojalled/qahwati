import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:yelp_recommendation_system/themes/colors.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:yelp_recommendation_system/utils/url.dart';

class ReviewSubmissionPage extends StatefulWidget {
  final String businessId;
  final String cafeName;

  const ReviewSubmissionPage(
      {super.key, required this.businessId, required this.cafeName});

  @override
  _ReviewSubmissionPageState createState() => _ReviewSubmissionPageState();
}

class _ReviewSubmissionPageState extends State<ReviewSubmissionPage> {
  final _formKey = GlobalKey<FormState>();
  int _stars = 1;
  String _reviewText = '';
  List<int> _ratingOptions = [1, 2, 3, 4, 5];
  final FlutterSecureStorage _storage = FlutterSecureStorage();
  final FocusNode _reviewFocusNode = FocusNode(); // Step 1: Create a FocusNode

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reviewFocusNode.requestFocus(); // Step 2: Request focus
    });
  }

  @override
  void dispose() {
    _reviewFocusNode.dispose(); // Dispose the FocusNode
    super.dispose();
  }

  Future<void> submitReview() async {
    String? token = await _storage.read(key: 'token');

    if (token == null) {
      _showCupertinoDialog('You must be logged in to submit a review');
      return;
    }

    final response = await http.post(
      Uri.parse(url + '/submit_review'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(<String, dynamic>{
        'business_id': widget.businessId,
        'stars': _stars,
        'text': _reviewText,
      }),
    );

    if (response.statusCode == 201) {
      _showCupertinoDialog('Review submitted successfully');
    } else {
      _showCupertinoDialog('Failed to submit review');
    }
  }

  void _showCupertinoDialog(String message) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text('Notification'),
          content: Text(message),
          actions: <Widget>[
            CupertinoDialogAction(
              child: Text('OK', style: TextStyle(color: secondarycolor)),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pop(context);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgcolor,
      child: CupertinoPageScaffold(
        backgroundColor: bgcolor,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: secondarycolor,
          middle: Text('Submit Review', style: TextStyle(color: bgcolor)),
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
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Material(
            color: bgcolor,
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      height: 500,
                      decoration: BoxDecoration(
                          color: bgcolor,
                          borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        children: [
                          Text(
                            'Reviewing ${widget.cafeName}',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Divider(
                            color: secondarycolor,
                            thickness: 1,
                            indent: 20,
                            endIndent: 20,
                          ),
                          SizedBox(
                            width: 300,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const SizedBox(height: 5),
                                Center(
                                  child: Text(
                                    "Rating",
                                    style: TextStyle(
                                        color: secondarycolor, fontSize: 16),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                RatingBar.builder(
                                  initialRating: _stars.toDouble(),
                                  minRating: 1,
                                  direction: Axis.horizontal,
                                  allowHalfRating: false,
                                  itemCount: 5,
                                  itemPadding: const EdgeInsets.symmetric(
                                      horizontal: 4.0),
                                  itemBuilder: (context, _) => const Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                  ),
                                  onRatingUpdate: (rating) {
                                    setState(() {
                                      _stars = rating.toInt();
                                    });
                                  },
                                ),
                                const SizedBox(height: 20),
                                TextFormField(
                                  focusNode:
                                      _reviewFocusNode, // Step 3: Assign FocusNode
                                  cursorColor: secondarycolor,
                                  decoration: InputDecoration(
                                    labelText: 'Review',
                                    labelStyle: TextStyle(
                                        color: secondarycolor, fontSize: 20.0),
                                    hintText:
                                        'Enter your review here...', // Placeholder text
                                    hintStyle: TextStyle(
                                        color: secondarycolor.withOpacity(
                                            0.5)), // Style for the placeholder text
                                    focusedBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: secondarycolor, width: 2.0),
                                      borderRadius: BorderRadius.circular(12.0),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: secondarycolor, width: 2.0),
                                      borderRadius: BorderRadius.circular(12.0),
                                    ),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(
                                          color: secondarycolor, width: 2.0),
                                      borderRadius: BorderRadius.circular(12.0),
                                    ),
                                    fillColor: secondarycolor.withOpacity(0.1),
                                    filled: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                        vertical: 40.0, horizontal: 20.0),
                                  ),
                                  style: const TextStyle(fontSize: 18.0),
                                  maxLines: 7,
                                  onChanged: (value) {
                                    setState(() => _reviewText = value);
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter your review';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 300,
                      child: CupertinoButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            submitReview();
                          }
                        },
                        color: secondarycolor,
                        child: const Text('Submit Review'),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
