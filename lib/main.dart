import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:yelp_recommendation_system/pages/user_profile_page.dart';
import 'package:yelp_recommendation_system/themes/colors.dart';
import 'pages/state_city_selection.dart';
import 'pages/Login_Pages/login_page.dart';
import 'pages/Login_Pages/register_page.dart';
import 'pages/recommendations_page.dart';
import 'pages/user_reviews_page.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main({FlutterSecureStorage? storage}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: "lib/utils/.env");
  storage ??= FlutterSecureStorage();
  final token = await storage.read(key: 'token');

  runApp(MyApp(initialRoute: token == null ? '/login' : '/home'));
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cafe Recommendations',
      theme: ThemeData(
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: secondarycolor, // Change cursor color
          selectionColor: secondarycolor, // Change selection color
          selectionHandleColor: secondarycolor, // Change selection handle color
        ),
      ),
      initialRoute: initialRoute,
      debugShowCheckedModeBanner: false,
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  static List<Widget> _widgetOptions = <Widget>[
    StateCitySelectionPage(),
    RecommendationsPage(),
    UserReviewsPage(),
    UserProfilePage(), // Add the new page
  ];

  void _onItemTapped(int index) {
    if (index < _widgetOptions.length) {
      setState(() {
        _selectedIndex = index;
      });
    } else {
      print("Tapped index out of range: $index");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: bgcolor,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.star),
            label: 'Recommendations',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.reviews),
            label: 'My Reviews',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'User Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        unselectedItemColor: lightsecondarycolor,
        selectedItemColor: secondarycolor,
        onTap: _onItemTapped,
      ),
    );
  }
}
