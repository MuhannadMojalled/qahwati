// lib/pages/cafe_list_page.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:yelp_recommendation_system/themes/colors.dart';
import 'dart:convert';
import 'cafe_detail_page.dart';
import 'package:yelp_recommendation_system/utils/url.dart';

class CafeListPage extends StatefulWidget {
  final String city;

  const CafeListPage({super.key, required this.city});

  @override
  _CafeListPageState createState() => _CafeListPageState();
}

class _CafeListPageState extends State<CafeListPage> {
  late Future<List<Map<String, dynamic>>> cafes;

  Future<List<Map<String, dynamic>>> fetchCafes() async {
    final response =
        await http.get(Uri.parse(url + '/cafes?city=${widget.city}'));

    if (response.statusCode == 200) {
      List<Map<String, dynamic>> cafes =
          List<Map<String, dynamic>>.from(json.decode(response.body));
      return cafes;
    } else {
      throw Exception('Failed to load cafes');
    }
  }

  @override
  void initState() {
    super.initState();
    cafes = fetchCafes();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        backgroundColor: secondarycolor,
        middle: Text(
          'Cafes in ${widget.city}',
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
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: cafes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CupertinoActivityIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No cafes found'));
          } else {
            List<Map<String, dynamic>> cafes = snapshot.data!;
            return CupertinoScrollbar(
                child: ListView.builder(
              itemCount: cafes.length,
              itemBuilder: (context, index) {
                final cafe = cafes[index];
                return CupertinoListTile(
                  title: Row(
                    children: [
                      Text(cafe['name']),
                      if (cafe['is_user_submitted'] == true)
                        Icon(CupertinoIcons.person_add,
                            color: Colors.blue, size: 16),
                    ],
                  ),
                  subtitle: Text('Rating: ${cafe['stars']}'),
                  trailing: const Icon(CupertinoIcons.right_chevron),
                  onTap: () {
                    Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (context) => CafeDetailPage(
                          businessId: cafe['business_id'],
                          cafeName: cafe['name'],
                        ),
                      ),
                    );
                  },
                );
              },
            ));
          }
        },
      ),
    );
  }
}
