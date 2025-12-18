import 'package:flutter/material.dart';

// ========================= بيانات وهمية للسيارات =========================
Map<String, List<Map<String, dynamic>>> carsByCountry = {
  'ليبيا': [
    {'name': 'تويوتا كورولا', 'price': 50.0},
    {'name': 'هوندا سيفيك', 'price': 60.0},
  ],
  'تونس': [
    {'name': 'فيات 500', 'price': 45.0},
  ],
};

// ========================= صفحة إدارة السيارات =========================
class CarManagementPage extends StatefulWidget {
  final String country;
  final bool isAdmin; // ✏️ صلاحيات الأدمن
  const CarManagementPage({super.key, required this.country, this.isAdmin = false});

  @override
  State<CarManagementPage> createState() => _CarManagementPageState();
}

class _CarManagementPageState extends State<CarManagementPage> {
  List<Map<String, dynamic>> get cars => carsByCountry[widget.country] ?? [];

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  void _addCar() {
    if (!widget.isAdmin) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إضافة سيارة جديدة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم السيارة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'السعر اليومي (دل)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                if (_nameController.text.isNotEmpty && _priceController.text.isNotEmpty) {
                  setState(() {
                    carsByCountry[widget.country] ??= [];
                    carsByCountry[widget.country]!.add({
                      'name': _nameController.text,
                      'price': double.parse(_priceController.text),
                    });
                  });
                  _nameController.clear();
                  _priceController.clear();
                  Navigator.pop(context);
                }
              },
              child: const Text('إضافة'),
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

  void _editCar(int index) {
    if (!widget.isAdmin) return;

    _nameController.text = cars[index]['name'];
    _priceController.text = cars[index]['price'].toString();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تعديل السيارة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'اسم السيارة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'السعر اليومي (دل)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                if (_nameController.text.isNotEmpty && _priceController.text.isNotEmpty) {
                  setState(() {
                    carsByCountry[widget.country]![index] = {
                      'name': _nameController.text,
                      'price': double.parse(_priceController.text),
                    };
                  });
                  _nameController.clear();
                  _priceController.clear();
                  Navigator.pop(context);
                }
              },
              child: const Text('حفظ'),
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

  void _deleteCar(int index) {
    if (!widget.isAdmin) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل أنت متأكد من حذف ${cars[index]['name']}؟'),
          actions: [
            ElevatedButton(
              onPressed: () {
                setState(() {
                  carsByCountry[widget.country]!.removeAt(index);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إدارة سيارات ${widget.country}'),
        actions: [
          if (widget.isAdmin)
            IconButton(
              onPressed: _addCar,
              icon: const Icon(Icons.add),
              tooltip: 'إضافة سيارة',
            ),
        ],
      ),
      body: cars.isEmpty
          ? const Center(
              child: Text('لا توجد سيارات. اضغط + لإضافة سيارة جديدة'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: cars.length,
              itemBuilder: (context, index) {
                final car = cars[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  child: ListTile(
                    leading: const Icon(Icons.directions_car, size: 40),
                    title: Text(car['name']),
                    subtitle: Text('${car['price']}دل / يوم'),
                    trailing: widget.isAdmin
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => _editCar(index),
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                tooltip: 'تعديل',
                              ),
                              IconButton(
                                onPressed: () => _deleteCar(index),
                                icon: const Icon(Icons.delete, color: Colors.red),
                                tooltip: 'حذف',
                              ),
                            ],
                          )
                        : null,
                  ),
                );
              },
            ),
    );
  }
}

// ========================= مثال تشغيل الصفحة =========================
void main2() {
  runApp(MaterialApp(
    home: CarManagementPage(
      country: 'ليبيا',
      isAdmin: true, // ✏️ جرب true للأدمن و false للمستخدم العادي
    ),
  ));
}