import 'package:flutter/material.dart';
import 'bus_trips_page.dart';

class BusCitiesPage extends StatelessWidget {
  final String country;
  final String countryCode;
  final bool isAdmin; // إضافة هذا
  
  const BusCitiesPage({
    super.key,
    required this.country,
    required this.countryCode,
    this.isAdmin = false, // قيمة افتراضية
  });
  Map<String, List<String>> get citiesByCountry {
    return {
      'مصر': ['القاهرة', 'الإسكندرية', 'شرم الشيخ'],
      'تونس': ['تونس', 'جربة', 'صفاقس'],
      'الجزائر': ['الجزائر', 'وهران', 'عنابة'],
    };
  }

   @override
  Widget build(BuildContext context) {
    final cities = citiesByCountry[country] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text('مدن $country'),
        backgroundColor: const Color(0xFF3C7DCC),
      ),
      body: ListView.builder(
        itemCount: cities.length,
        itemBuilder: (context, index) {
          final city = cities[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: const Icon(Icons.location_city, color: Color(0xFF3C7DCC), size: 30),
              title: Text(
                city,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              subtitle: Text('انطلاق الرحلات من $city'),
              trailing: const Icon(Icons.arrow_forward_ios, color: Color(0xFF3C7DCC)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BusTripsPage(
                      country: country,
                      city: city,
                      isAdmin: isAdmin, // تمرير isAdmin هنا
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