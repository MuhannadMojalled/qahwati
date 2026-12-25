import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:yelp_recommendation_system/themes/colors.dart';
import 'nearby_coffee_shops_page.dart';
import 'cafe_list_page.dart';

class StateCitySelectionPage extends StatefulWidget {
  const StateCitySelectionPage({super.key});

  @override
  _StateCitySelectionPageState createState() => _StateCitySelectionPageState();
}

class _StateCitySelectionPageState extends State<StateCitySelectionPage> {
  String? selectedState;
  String? selectedCity;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  final List<String> states = [
    'Arizona',
    'California',
    'Delaware',
    'Florida',
    'Idaho',
    'Illinois',
    'Indiana',
    'Louisiana',
    'Missouri',
    'Nevada',
    'New Jersey',
    'Pennsylvania',
    'Tennessee',
  ];

  final Map<String, List<String>> cities = {
    'Arizona': ['Marana', 'Mount Lemmon', 'Oro Valley', 'Tucson'],
    'California': [
      'Carpinteria',
      'Goleta',
      'Isla Vista',
      'Montecito',
      'Santa Barbara',
      'Summerland'
    ],
    'Delaware': [
      'Claymont',
      'Greenville',
      'Hockessin',
      'New Castle',
      'Newark',
      'Wilmington'
    ],
    'Florida': [
      'Apollo Beach',
      'Belleair Bluffs',
      'Brandon',
      'Clearwater',
      'Clearwater Beach',
      'Dunedin',
      'Gulfport',
      'Hernando Beach',
      'Holiday',
      'Hudson',
      'Indian Rocks Beach',
      'Largo',
      'Lutz',
      'Madeira Beach',
      'New Port Richey',
      'North Redington Beach',
      'Odessa',
      'Oldsmar',
      'Ozona',
      'Palm Harbor',
      'Pinellas Park',
      'Plant City',
      'Port Richey',
      'Redington Shores',
      'Riverview',
      'Ruskin',
      'Safety Harbor',
      'Saint Pete Beach',
      'Saint Petersburg',
      'Seffner',
      'Seminole',
      'South Pasadena',
      'Spring Hill',
      'Tampa',
      'Tampa Bay',
      'Tarpon Springs',
      'Temple Terrace',
      'Thonotosassa',
      'Tierra Verde',
      'Treasure Island',
      'Trinity',
      'Valrico',
      'Wesley Chapel',
      'Westchase',
      'Zephyrhills'
    ],
    'Idaho': ['Boise', 'Eagle', 'Garden City', 'Meridian'],
    'Illinois': [
      'Alton',
      'Belleville',
      'Caseyville',
      'Collinsville',
      'Columbia',
      'Edwardsville',
      'Fairview Heights',
      'Granite City',
      'Lebanon',
      'Millstadt',
      'O\'Fallon'
    ],
    'Indiana': [
      'Avon',
      'Beech Grove',
      'Brownsburg',
      'Camby',
      'Carmel',
      'Fishers',
      'Greenwood',
      'Indianapolis',
      'McCordsville',
      'Mooresville',
      'Plainfield',
      'Speedway',
      'Whitestown',
      'Zionsville',
      'lawrence'
    ],
    'Louisiana': ['Arabi', 'Harvey', 'Gretna', 'New Orleans', 'Westwego'],
    'Missouri': [
      'Arnold',
      'Ballwin',
      'Clayton',
      'Fenton',
      'Kimmswick',
      'Richmond Heights',
      'Saint Louis',
      'Webster Groves'
    ],
    'Nevada': ['Reno', 'Spanish Springs', 'Sparks', 'Sun Valley', 'Verdi'],
    'New Jersey': [
      'Alloway',
      'Blackwood',
      'Clayton',
      'Delran',
      'Glassboro',
      'Lambertville',
      'Marlton',
      'Salem'
    ],
    'Pennsylvania': [
      'Aldan',
      'Avondale',
      'Berwyn',
      'Boothwyn',
      'Chalfont',
      'Collingdale',
      'Eddystone',
      'Furlong',
      'Glenmoore',
      'King Of Prussia',
      'Lansdowne',
      'Manayunk',
      'Phoenixville',
      'Quakertown',
      'Richboro',
      'Royersford',
      'Trappe',
      'Warrington',
      'Woodlyn'
    ],
    'Tennessee': [
      'Antioch',
      'Fairview',
      'Goodlettsville',
      'Hendersonville',
      'Madison',
      'Mt. Juliet',
      'Smyrna',
      'Whites Creek'
    ],
  };

  Future<void> logout() async {
    await _storage.delete(key: 'token');
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _showCupertinoPicker(BuildContext context, List<String> items,
      String? selectedItem, ValueChanged<String> onSelectedItemChanged) {
    final TextEditingController _searchController = TextEditingController();

    // Initial filtered items are the same as the original items
    List<String> _filteredItems = List.from(items);

    // Function to filter items based on the search query
    void _filterItems(String query) {
      setState(() {
        _filteredItems = items
            .where((item) => item.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    }

    showCupertinoModalPopup(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          final double keyboardHeight =
              MediaQuery.of(context).viewInsets.bottom;
          final double modalHeight =
              MediaQuery.of(context).size.height - keyboardHeight;

          return GestureDetector(
            onTap: () => FocusScope.of(context)
                .unfocus(), // Dismiss keyboard when tapping outside
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Determine a fixed height for the modal
                double pickerHeight = 450; // Adjust height if needed

                return Container(
                  height: pickerHeight < constraints.maxHeight
                      ? pickerHeight
                      : constraints.maxHeight,
                  color: Color.fromARGB(255, 255, 255, 255),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        height: 50,
                        padding: EdgeInsets.symmetric(horizontal: 16.0),
                        child: CupertinoTextField(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(
                              color: secondarycolor,
                            ),
                          ),
                          controller: _searchController,
                          placeholder: 'Search...',
                          onChanged: (query) {
                            // Update filtered items and rebuild the widget
                            _filterItems(query);
                            setState(
                                () {}); // Trigger rebuild to update the picker
                          },
                        ),
                      ),
                      Expanded(
                        child: CupertinoPicker(
                          scrollController: FixedExtentScrollController(
                            initialItem: selectedItem != null
                                ? _filteredItems.indexOf(selectedItem)
                                : 0,
                          ),
                          itemExtent: 32.0,
                          onSelectedItemChanged: (int index) {
                            onSelectedItemChanged(_filteredItems[index]);
                          },
                          children:
                              _filteredItems.map((item) => Text(item)).toList(),
                        ),
                      ),
                      CupertinoButton(
                        child: Text(
                          'Done',
                          style: TextStyle(color: secondarycolor),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: bgcolor,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: secondarycolor,
        middle: Text('Select State and City', style: TextStyle(color: bgcolor)),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: logout,
          child: Icon(CupertinoIcons.power, color: bgcolor),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              CupertinoListTile(
                title: const Text('Select State'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selectedState ?? 'Select State',
                      style: const TextStyle(color: CupertinoColors.systemGrey),
                    ),
                    const SizedBox(width: 8),
                    const Icon(CupertinoIcons.right_chevron),
                  ],
                ),
                onTap: () {
                  _showCupertinoPicker(
                    context,
                    states,
                    selectedState,
                    (String newValue) {
                      setState(() {
                        selectedState = newValue;
                        selectedCity = null; // Reset city when state changes
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
              CupertinoListTile(
                title: const Text('Select City'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selectedCity ?? 'Select City',
                      style: const TextStyle(color: CupertinoColors.systemGrey),
                    ),
                    const SizedBox(width: 8),
                    const Icon(CupertinoIcons.right_chevron),
                  ],
                ),
                onTap: selectedState != null
                    ? () {
                        _showCupertinoPicker(
                          context,
                          cities[selectedState!]!,
                          selectedCity,
                          (String newValue) {
                            setState(() {
                              selectedCity = newValue;
                            });
                          },
                        );
                      }
                    : null,
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0), // Add horizontal padding
                child: Container(
                  width: 350.0,
                  child: CupertinoButton(
                    color: secondarycolor,
                    onPressed: selectedCity != null
                        ? () {
                            Navigator.push(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => CafeListPage(
                                  city: selectedCity!,
                                ),
                              ),
                            );
                          }
                        : null,
                    child: const Text('Next'),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              CupertinoButton(
                color: secondarycolor,
                onPressed: () {
                  Navigator.push(
                    context,
                    CupertinoPageRoute(
                      builder: (context) => NearbyShopsPage(),
                    ),
                  );
                },
                child: const Text('Find Nearby Coffee Shops'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
