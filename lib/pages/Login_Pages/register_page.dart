import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:yelp_recommendation_system/themes/colors.dart';
import 'package:yelp_recommendation_system/utils/url.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  RegisterPageState createState() => RegisterPageState();
}

class RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  String _username = '';
  String _email = '';
  String _password = '';
  String _passwordStrengthMessage = '';

  void evaluatePasswordStrength(String password) {
    if (password.length < 8) {
      setState(() {
        _passwordStrengthMessage = 'Password is too short';
      });
    } else if (!RegExp(r'[A-Z]').hasMatch(password)) {
      setState(() {
        _passwordStrengthMessage = 'Add at least one uppercase letter';
      });
    } else if (!RegExp(r'[a-z]').hasMatch(password)) {
      setState(() {
        _passwordStrengthMessage = 'Add at least one lowercase letter';
      });
    } else if (!RegExp(r'\d').hasMatch(password)) {
      setState(() {
        _passwordStrengthMessage = 'Add at least one number';
      });
    } else if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
      setState(() {
        _passwordStrengthMessage = 'Add at least one special character';
      });
    } else {
      setState(() {
        _passwordStrengthMessage = 'Password is strong';
      });
    }
  }

  Future<void> register() async {
    final response = await http.post(
      Uri.parse(url + '/register'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'username': _username,
        'email': _email,
        'password': _password,
      }),
    );

    if (response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Registration successful'),
      ));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Registration failed'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgcolor,
      appBar: AppBar(
        iconTheme: IconThemeData(color: bgcolor),
        backgroundColor: secondarycolor,
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Container(
                height: 250,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: secondarycolor,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(60),
                    bottomRight: Radius.circular(60),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Image.asset(
                      "assets/images/Logo.jpg",
                      scale: 3,
                    ),
                    Text(
                      "Register",
                      style: TextStyle(
                        color: bgcolor,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                height: 450,
                width: 350,
                decoration: BoxDecoration(
                    color: bgcolor, borderRadius: BorderRadius.circular(25)),
                child: Column(
                  children: [
                    TextFormField(
                      obscureText: false,
                      decoration: InputDecoration(
                        labelText: 'Name',
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: secondarycolor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: secondarycolor),
                        ),
                        prefixIcon:
                            Icon(Icons.person_outline, color: secondarycolor),
                      ),
                      onChanged: (value) {
                        setState(() => _username = value);
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your username';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      obscureText: false,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: secondarycolor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: secondarycolor),
                        ),
                        prefixIcon:
                            Icon(Icons.email_outlined, color: secondarycolor),
                      ),
                      onChanged: (value) {
                        setState(() => _email = value);
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: secondarycolor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: secondarycolor),
                        ),
                        prefixIcon:
                            Icon(Icons.lock_outline, color: secondarycolor),
                      ),
                      onChanged: (value) {
                        setState(() => _password = value);
                        evaluatePasswordStrength(value);
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _passwordStrengthMessage,
                      style: TextStyle(
                        color: _passwordStrengthMessage == 'Password is strong'
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 200,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: secondarycolor),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            register();
                          }
                        },
                        child: Container(
                          height: 65,
                          decoration: BoxDecoration(
                              color: secondarycolor,
                              borderRadius: BorderRadius.circular(35)),
                          child: const Center(
                            child: Text(
                              "Register",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
