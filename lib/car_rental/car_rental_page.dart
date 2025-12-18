import 'package:flutter/material.dart';
import 'car_list_page.dart';

class CarRentalPage extends StatelessWidget {
  final bool isAdmin; // إضافة متغير
  const CarRentalPage({super.key, this.isAdmin = false});

  final List<Map<String, String>> countries = const [
    {'name': 'تركيا', 'flag': '🇹🇷'},
    {'name': 'تونس', 'flag': '🇹🇳'},
    {'name': 'مصر', 'flag': '🇪🇬'},
    {'name': 'السعودية', 'flag': '🇸🇦'},
    {'name': 'الإمارات', 'flag': '🇦🇪'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اختر الدولة للإيجار')),
      body: ListView.builder(
        itemCount: countries.length,
        itemBuilder: (context, index) {
          final country = countries[index];
          return Card(
            child: ListTile(
              leading: Text(country['flag']!, style: const TextStyle(fontSize: 30)),
              title: Text(country['name']!),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CarListPage(
                      country: country['name']!,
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