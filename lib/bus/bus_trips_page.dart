import 'package:flutter/material.dart';
import 'bus_trip_model.dart';
import 'bus_management_page.dart';

// بيانات الرحلات - يمكن تعديلها من قبل المسؤول
Map<String, List<BusTrip>> tripsByCity = {
  'القاهرة': [
    BusTrip(
      id: '1',
      fromCity: 'القاهرة',
      toCity: 'الإسكندرية',
      departure: DateTime(2024, 3, 15, 8, 0),
      arrival: DateTime(2024, 3, 15, 11, 30),
      price: 250,
      company: 'الشاهين',
      busType: 'VIP',
      totalSeats: 40,
      availableSeats: 15,
    ),
    BusTrip(
      id: '2',
      fromCity: 'القاهرة',
      toCity: 'شرم الشيخ',
      departure: DateTime(2024, 3, 15, 10, 0),
      arrival: DateTime(2024, 3, 15, 18, 0),
      price: 400,
      company: 'المدينة',
      busType: 'Business',
      totalSeats: 50,
      availableSeats: 25,
    ),
    BusTrip(
      id: '3',
      fromCity: 'القاهرة',
      toCity: 'الإسكندرية',
      departure: DateTime(2024, 3, 15, 14, 0),
      arrival: DateTime(2024, 3, 15, 17, 30),
      price: 200,
      company: 'المدينة',
      busType: 'Economy',
      totalSeats: 60,
      availableSeats: 40,
    ),
    BusTrip(
      id: '4',
      fromCity: 'القاهرة',
      toCity: 'شرم الشيخ',
      departure: DateTime(2024, 3, 16, 8, 0),
      arrival: DateTime(2024, 3, 16, 16, 0),
      price: 380,
      company: 'الشاهين',
      busType: 'VIP',
      totalSeats: 40,
      availableSeats: 10,
    ),
    BusTrip(
      id: '5',
      fromCity: 'القاهرة',
      toCity: 'الإسكندرية',
      departure: DateTime(2024, 3, 16, 20, 0),
      arrival: DateTime(2024, 3, 16, 23, 30),
      price: 220,
      company: 'المدينة',
      busType: 'Business',
      totalSeats: 50,
      availableSeats: 30,
    ),
  ],
  // يمكن إضافة باقي المدن بنفس الطريقة
};

class BusTripsPage extends StatelessWidget {
  final String country;
  final String city;
  final bool isAdmin;

  const BusTripsPage({
    super.key,
    required this.country,
    required this.city,
    this.isAdmin = false, // قيمة افتراضية false
  });

  List<BusTrip> _getTripsForCity() {
    return tripsByCity[city] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final trips = _getTripsForCity();

    return Scaffold(
      appBar: AppBar(
        title: Text('رحلات من $city'),
        backgroundColor: const Color(0xFF3C7DCC),
        actions: [
          if (isAdmin) // زر الإدارة يظهر فقط للمسؤول
            IconButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BusManagementPage(
                      country: country,
                      city: city,
                    ),
                  ),
                );
                // تحديث الصفحة إذا تمت التعديلات
                if (result != null) {
                  // إعادة تحميل الصفحة
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BusTripsPage(
                        country: country,
                        city: city,
                        isAdmin: true,
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.edit, color: Colors.white),
              tooltip: 'إدارة الرحلات',
            ),
        ],
      ),
      body: trips.isEmpty
          ? const Center(
              child: Text('لا توجد رحلات متاحة حالياً'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: trips.length,
              itemBuilder: (context, index) {
                final trip = trips[index];
                return _buildTripCard(context, trip);
              },
            ),
    );
  }

  Widget _buildTripCard(BuildContext context, BusTrip trip) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${trip.fromCity} → ${trip.toCity}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3C7DCC),
                  ),
                ),
                Chip(
                  label: Text(
                    trip.busType,
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: _getBusTypeColor(trip.busType),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.departure_board, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text('${trip.date} - ${trip.time}'),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text('المدة: ${trip.duration}'),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.business, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text('الشركة: ${trip.company}'),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(Icons.event_seat, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text('المقاعد المتاحة: ${trip.availableSeats}/${trip.totalSeats}'),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${trip.price} دل',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    _showBookingDialog(context, trip);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3C7DCC),
                  ),
                  child: const Text('احجز الآن'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getBusTypeColor(String type) {
    switch (type) {
      case 'VIP':
        return Colors.purple;
      case 'Business':
        return Colors.blue;
      case 'Economy':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _showBookingDialog(BuildContext context, BusTrip trip) {
    int seats = 1;
    double total = trip.price;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('حجز رحلة ${trip.fromCity} → ${trip.toCity}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.business),
                    title: Text('الشركة: ${trip.company}'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.departure_board),
                    title: Text('الموعد: ${trip.date} - ${trip.time}'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: Text('المدة: ${trip.duration}'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('عدد المقاعد:'),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: seats > 1
                            ? () {
                                setState(() {
                                  seats--;
                                  total = trip.price * seats;
                                });
                              }
                            : null,
                      ),
                      Text('$seats', style: const TextStyle(fontSize: 18)),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: seats < trip.availableSeats
                            ? () {
                                setState(() {
                                  seats++;
                                  total = trip.price * seats;
                                });
                              }
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'الإجمالي: ${total.toStringAsFixed(2)} دل',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    print('تم حجز $seats مقعد لرحلة ${trip.id}');
                    Navigator.pop(context);
                  },
                  child: const Text('تأكيد الحجز'),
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
}