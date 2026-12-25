import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:yelp_recommendation_system/themes/colors.dart';
import 'package:yelp_recommendation_system/utils/url.dart';

class UserProfilePage extends StatefulWidget {
  UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  Future<Map<String, dynamic>> fetchUserInfo() async {
    String? token = await _storage.read(key: 'token');
    final response = await http.get(
      Uri.parse(url + '/user_info'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load user info');
    }
  }

  Map<String, dynamic>? _userInfo;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      final userInfo = await fetchUserInfo();
      setState(() {
        _userInfo = userInfo;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _userInfo = null;
      });
    }
  }

  final FlutterSecureStorage _storage = FlutterSecureStorage();

  @override
  Widget build(BuildContext context) {
    Future<void> logout() async {
      await _storage.delete(key: 'token');
      Navigator.pushReplacementNamed(context, '/login');
    }

    return CupertinoPageScaffold(
      backgroundColor: bgcolor,
      navigationBar: CupertinoNavigationBar(
        automaticallyImplyLeading: false,
        backgroundColor: secondarycolor,
        middle: Text(
          'User Profile',
          style: TextStyle(color: bgcolor),
        ),
      ),
      child: Column(
        children: [
          Container(
            color: bgcolor,
            padding: const EdgeInsets.all(25.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                          child: _errorMessage != null
                              ? Center(
                                  child: Text(
                                  _errorMessage!,
                                ))
                              : _userInfo == null
                                  ? Center(child: CircularProgressIndicator())
                                  : Column(
                                      children: [
                                        const SizedBox(height: 20),
                                        const CircleAvatar(
                                          radius: 70,
                                          backgroundImage: AssetImage(
                                              'assets/images/user.png'),
                                        ),
                                        SizedBox(
                                          height: 20,
                                        ),
                                        Text(
                                          '${_userInfo!['username']}',
                                          style: TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: secondarycolor,
                                            fontFamily: 'SpaceMonoBold',
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 30),
                                          child: CupertinoButton(
                                            color: bgcolor,
                                            padding: EdgeInsets.zero,
                                            onPressed: () {},
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.all(12.0),
                                              child: Row(
                                                children: [
                                                  Icon(CupertinoIcons.mail,
                                                      color: secondarycolor),
                                                  const SizedBox(width: 10),
                                                  Text(
                                                    '${_userInfo!['email']}',
                                                    style: TextStyle(
                                                        fontFamily:
                                                            'SpaceMonoBold',
                                                        color: secondarycolor),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 30),
                                          child: CupertinoButton(
                                            color: bgcolor,
                                            padding: EdgeInsets.zero,
                                            onPressed: () {},
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.all(12.0),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )),
                      const SizedBox(height: 20),
                      CupertinoButton(
                        color: secondarycolor,
                        onPressed: logout,
                        child: const Text('Logout'),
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
}
