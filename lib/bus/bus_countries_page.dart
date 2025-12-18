import 'package:flutter/material.dart';
import 'bus_cities_page.dart';

class BusCountriesPage extends StatelessWidget {
  final bool isAdmin; // إضافة متغير مباشر
  const BusCountriesPage({super.key, this.isAdmin = false});

  final List<Map<String, String>> countries = const [
    {'name': 'مصر', 'flag': '🇪🇬', 'code': 'EG'},
    {'name': 'تونس', 'flag': '🇹🇳', 'code': 'TN'},
    {'name': 'الجزائر', 'flag': '🇩🇿', 'code': 'DZ'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('اختر الدولة'),
        backgroundColor: const Color(0xFF3C7DCC),
      ),
      body: ListView.builder(
        itemCount: countries.length,
        itemBuilder: (context, index) {
          final country = countries[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: Text(country['flag']!, style: const TextStyle(fontSize: 30)),
              title: Text(
                country['name']!,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF3C7DCC)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BusCitiesPage(
                      country: country['name']!,
                      countryCode: country['code']!,
                      isAdmin: isAdmin, // استخدم المتغير مباشرة
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}