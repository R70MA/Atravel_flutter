import 'package:flutter/material.dart';

// ================= المحفظة المركزية =================
class Wallet {
  static double balance = 0.00;
  static List<Map<String, dynamic>> transactions = [];

  static void topUp(double amount, String method) {
    balance += amount;
    transactions.add({
      'date': DateTime.now().toString().split(' ')[0],
      'amount': '+$amount',
      'type': 'شحن',
      'method': method,
    });
  }

  static bool deduct(double amount, String title) {
    if (balance >= amount) {
      balance -= amount;
      transactions.add({
        'date': DateTime.now().toString().split(' ')[0],
        'amount': '-$amount',
        'type': 'حجز: $title',
        'method': 'رصيد',
      });
      return true;
    }
    return false;
  }
}

// ================= صفحة الحجوزات مع تحديث المحفظة مباشر =================
class BookingsPage extends StatefulWidget {
  final Map<String, dynamic> booking;
  const BookingsPage({super.key, required this.booking});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  void _confirmBooking() {
    final price = (widget.booking['price'] as num).toDouble();
    final title = widget.booking['title'] as String;

    if (Wallet.deduct(price, title)) {
      setState(() {}); // تحديث الرصيد وعمليات المحفظة مباشرة

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text('✅ تم تأكيد الحجز\n📧 سوف يصلك إيصال الحجز على الإيميل الخاص بك'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('❌ رصيد المحفظة لا يكفي، يرجى تعبئته'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;

    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل الحجز'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // بطاقة الحجز
            Card(
              child: ListTile(
                leading: const Icon(Icons.directions_car, size: 30),
                title: Text(booking['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(booking['description']),
                trailing: Text('${booking['price']} د.ل', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              ),
            ),
            const SizedBox(height: 20),
            // الإجمالي
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('إجمالي السعر', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('${booking['price']} د.ل', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            // رصيد المحفظة مباشر
            Text('رصيد المحفظة: ${Wallet.balance.toStringAsFixed(0)} د.ل',
                style: const TextStyle(color: Colors.grey, fontSize: 16)),
            const SizedBox(height: 16),
            // زر التأكيد
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirmBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('تأكيد الحجز', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 24),
            const Text('آخر العمليات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: Wallet.transactions.isEmpty
                  ? const Center(child: Text('لا توجد عمليات سابقة'))
                  : ListView(
                      children: Wallet.transactions.reversed.map((transaction) {
                        bool isCredit = transaction['amount'].toString().startsWith('+');
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isCredit ? Colors.green[100] : Colors.red[100],
                              child: Icon(isCredit ? Icons.add : Icons.remove,
                                  color: isCredit ? Colors.green : Colors.red),
                            ),
                            title: Text(transaction['type'] as String),
                            subtitle: Text('${transaction['date']} - ${transaction['method']}'),
                            trailing: Text(transaction['amount'] as String,
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isCredit ? Colors.green : Colors.red)),
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
