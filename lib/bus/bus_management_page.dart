import 'package:flutter/material.dart';
import 'bus_trip_model.dart';
import 'bus_trips_page.dart';

class BusManagementPage extends StatefulWidget {
  final String country;
  final String city;

  const BusManagementPage({
    super.key,
    required this.country,
    required this.city,
  });

  @override
  State<BusManagementPage> createState() => _BusManagementPageState();
}

class _BusManagementPageState extends State<BusManagementPage> {
  late List<BusTrip> trips;
  final List<String> companies = ['الشاهين', 'المدينة', 'المدني', 'النقل السريع'];
  final List<String> busTypes = ['VIP', 'Business', 'Economy'];

  @override
  void initState() {
    super.initState();
    // نأخذ نسخة من الرحلات الحالية لهذه المدينة
    trips = List.from(tripsByCity[widget.city] ?? []);
  }

  void _addTrip() {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));

    showDialog(
      context: context,
      builder: (context) {
        return TripEditDialog(
          title: 'إضافة رحلة جديدة',
          onSave: (trip) {
            setState(() {
              trips.add(trip);
            });
          },
          initialTrip: BusTrip(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            fromCity: widget.city,
            toCity: 'الوجهة',
            departure: tomorrow,
            arrival: tomorrow.add(const Duration(hours: 3)),
            price: 200,
            company: companies.first,
            busType: busTypes.first,
            totalSeats: 50,
            availableSeats: 50,
          ),
        );
      },
    );
  }

  void _editTrip(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return TripEditDialog(
          title: 'تعديل الرحلة',
          onSave: (trip) {
            setState(() {
              trips[index] = trip;
            });
          },
          initialTrip: trips[index],
        );
      },
    );
  }

  void _deleteTrip(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل أنت متأكد من حذف رحلة ${trips[index].fromCity} → ${trips[index].toCity}؟'),
          actions: [
            ElevatedButton(
              onPressed: () {
                setState(() {
                  trips.removeAt(index);
                });
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('حذف'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
          ],
        );
      },
    );
  }

  void _saveChanges() {
    // تحديث البيانات الأصلية
    tripsByCity[widget.city] = List.from(trips);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('تم حفظ التغييرات بنجاح'),
        backgroundColor: Colors.green,
      ),
    );
    
    // العودة مع نتيجة النجاح
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إدارة رحلات ${widget.city}'),
        backgroundColor: const Color(0xFF3C7DCC),
        actions: [
          IconButton(
            onPressed: _addTrip,
            icon: const Icon(Icons.add),
            tooltip: 'إضافة رحلة',
          ),
          IconButton(
            onPressed: _saveChanges,
            icon: const Icon(Icons.save),
            tooltip: 'حفظ التغييرات',
          ),
        ],
      ),
      body: trips.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.directions_bus, size: 80, color: Colors.grey),
                  SizedBox(height: 20),
                  Text('لا توجد رحلات', style: TextStyle(fontSize: 18)),
                  Text('اضغط + لإضافة رحلة جديدة'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: trips.length,
              itemBuilder: (context, index) {
                final trip = trips[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const Icon(Icons.directions_bus, color: Color(0xFF3C7DCC)),
                    title: Text('${trip.fromCity} → ${trip.toCity}'),
                    subtitle: Text(
                        '${trip.date} - ${trip.time} | ${trip.company} | ${trip.price} دل'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _editTrip(index),
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          tooltip: 'تعديل',
                        ),
                        IconButton(
                          onPressed: () => _deleteTrip(index),
                          icon: const Icon(Icons.delete, color: Colors.red),
                          tooltip: 'حذف',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// Dialog لتعديل/إضافة رحلة
class TripEditDialog extends StatefulWidget {
  final String title;
  final Function(BusTrip) onSave;
  final BusTrip initialTrip;

  const TripEditDialog({
    super.key,
    required this.title,
    required this.onSave,
    required this.initialTrip,
  });

  @override
  State<TripEditDialog> createState() => _TripEditDialogState();
}

class _TripEditDialogState extends State<TripEditDialog> {
  late TextEditingController toCityController;
  late TextEditingController priceController;
  late TextEditingController totalSeatsController;
  late TextEditingController availableSeatsController;
  late DateTime departureDate;
  late TimeOfDay departureTime;
  late Duration tripDuration;
  late String selectedCompany;
  late String selectedBusType;

  @override
  void initState() {
    super.initState();
    toCityController = TextEditingController(text: widget.initialTrip.toCity);
    priceController = TextEditingController(text: widget.initialTrip.price.toString());
    totalSeatsController = TextEditingController(text: widget.initialTrip.totalSeats.toString());
    availableSeatsController = TextEditingController(text: widget.initialTrip.availableSeats.toString());
    
    departureDate = widget.initialTrip.departure;
    departureTime = TimeOfDay.fromDateTime(widget.initialTrip.departure);
    tripDuration = widget.initialTrip.arrival.difference(widget.initialTrip.departure);
    selectedCompany = widget.initialTrip.company;
    selectedBusType = widget.initialTrip.busType;
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: departureDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2025, 12, 31),
    );
    if (picked != null) {
      setState(() {
        departureDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: departureTime,
    );
    if (picked != null) {
      setState(() {
        departureTime = picked;
      });
    }
  }

  void _saveTrip() {
    final departureDateTime = DateTime(
      departureDate.year,
      departureDate.month,
      departureDate.day,
      departureTime.hour,
      departureTime.minute,
    );
    final arrivalDateTime = departureDateTime.add(tripDuration);

    final trip = BusTrip(
      id: widget.initialTrip.id,
      fromCity: widget.initialTrip.fromCity,
      toCity: toCityController.text,
      departure: departureDateTime,
      arrival: arrivalDateTime,
      price: double.parse(priceController.text),
      company: selectedCompany,
      busType: selectedBusType,
      totalSeats: int.parse(totalSeatsController.text),
      availableSeats: int.parse(availableSeatsController.text),
    );

    widget.onSave(trip);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: toCityController,
              decoration: const InputDecoration(
                labelText: 'الوجهة',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _selectDate(context),
                    child: Text('${departureDate.day}/${departureDate.month}/${departureDate.year}'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _selectTime(context),
                    child: Text('${departureTime.hour}:${departureTime.minute.toString().padLeft(2, '0')}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedCompany,
              decoration: const InputDecoration(
                labelText: 'الشركة',
                border: OutlineInputBorder(),
              ),
              items: ['الشاهين', 'المدينة', 'المدني', 'النقل السريع']
                  .map((company) => DropdownMenuItem(
                        value: company,
                        child: Text(company),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedCompany = value!;
                });
              },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedBusType,
              decoration: const InputDecoration(
                labelText: 'نوع الحافلة',
                border: OutlineInputBorder(),
              ),
              items: ['VIP', 'Business', 'Economy']
                  .map((type) => DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedBusType = value!;
                });
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'السعر',
                      border: OutlineInputBorder(),
                      suffixText: 'دل',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: totalSeatsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'المقاعد',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: availableSeatsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'المقاعد المتاحة',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: _saveTrip,
          child: const Text('حفظ'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
      ],
    );
  }
}