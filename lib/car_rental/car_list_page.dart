import 'package:flutter/material.dart';
import 'car_management_page.dart';
import 'package:travel/bookings_page.dart';

// بيانات السيارات
// في ملف جديد اسمه car_data.dart (أو في أعلى car_list_page.dart)
Map<String, List<Map<String, dynamic>>> carsByCountry = {
  'تركيا': [
    {'name': 'Toyota Corolla', 'price': 250},
    {'name': 'Honda Civic', 'price': 340},
    {'name': 'BMW 3 Series', 'price': 660},
    {'name': 'Mercedes C-Class', 'price': 840},
    {'name': 'Ford Focus', 'price': 210},
  ],
  'تونس': [
    {'name': 'Peugeot 208', 'price': 250},
    {'name': 'Renault Clio', 'price': 340},
    {'name': 'Fiat 500', 'price': 450},
    {'name': 'Toyota Yaris', 'price': 480},
    {'name': 'Volkswagen Polo', 'price': 510},
  ],
  'مصر': [
    {'name': 'Hyundai Elantra', 'price': 550},
    {'name': 'Kia Cerato', 'price': 580},
    {'name': 'Nissan Sentra', 'price': 630},
    {'name': 'Chevrolet Malibu', 'price': 750},
    {'name': 'Honda Accord', 'price': 790},
  ],
  'السعودية': [
    {'name': 'Toyota Camry', 'price': 80},
    {'name': 'Ford Mustang', 'price': 120},
    {'name': 'Nissan Altima', 'price': 75},
    {'name': 'BMW X5', 'price': 125},
    {'name': 'Hyundai Sonata', 'price': 85},
  ],
  'الإمارات': [
    {'name': 'Tesla Model 3', 'price': 110},
    {'name': 'Mercedes GLE', 'price': 125},
    {'name': 'BMW 5 Series', 'price': 115},
    {'name': 'Audi Q7', 'price': 120},
    {'name': 'Ford Explorer', 'price': 95},
  ],
};
class CarListPage extends StatelessWidget {
  final String country;
  final bool isAdmin;

  const CarListPage({
    super.key,
    required this.country,
    this.isAdmin = false,
  });

  @override
  Widget build(BuildContext context) {
    final cars = carsByCountry[country]!;

    return Scaffold(
      appBar: AppBar(
        title: Text('سيارات للإيجار في $country'),
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'إدارة السيارات',
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CarManagementPage(country: country),
                  ),
                );

                if (result != null && result is List) {
                  carsByCountry[country] = List.from(result);

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CarListPage(
                        country: country,
                        isAdmin: isAdmin,
                      ),
                    ),
                  );
                }
              },
            ),
        ],
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(10),
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.75,
        children: cars
            .map(
              (car) => CarCard(
                car: car,
                country: country, // ✅ تمرير الدولة
              ),
            )
            .toList(),
      ),
    );
  }
}

// ================= CAR CARD =================
class CarCard extends StatefulWidget {
  final Map<String, dynamic> car;
  final String country;

  const CarCard({
    super.key,
    required this.car,
    required this.country,
  });

  @override
  State<CarCard> createState() => _CarCardState();
}

class _CarCardState extends State<CarCard> {
  void _showBookingDialog() {
    int days = 1;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('حجز ${widget.car['name']}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('السعر اليومي: ${widget.car['price']} دل'),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          if (days > 1) setState(() => days--);
                        },
                      ),
                      Text('$days يوم'),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          setState(() => days++);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('الإجمالي: ${widget.car['price'] * days} دل'),
                ],
              ),
              actions: [
                ElevatedButton(
                  child: const Text('تأكيد الحجز'),
                  onPressed: () {
                    Map<String, dynamic> newBooking = {
                      'id': 'car_${DateTime.now().millisecondsSinceEpoch}',
                      'type': 'car',
                      'title': widget.car['name'],
                      'description':
                          'إيجار لمدة $days يوم في ${widget.country}',
                      'price': widget.car['price'] * days,
                      'date': DateTime.now(),
                      'status': 'pending',
                    };

                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                           BookingsPage(booking: newBooking)
                      ),
                    );
                  },
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              color: Colors.grey[300],
              alignment: Alignment.center,
              child: const Icon(
                Icons.directions_car,
                size: 50,
                color: Colors.grey,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: Text(
              widget.car['name'],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text('${widget.car['price']} دل / يوم'),
          ),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: ElevatedButton(
              onPressed: _showBookingDialog,
              child: const Text('احجز الآن'),
            ),
          ),
          const SizedBox(height: 5),
        ],
      ),
    );
  }
}
