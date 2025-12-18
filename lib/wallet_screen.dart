import 'package:flutter/material.dart';
import 'user_model.dart';
import 'database_helper.dart';

// ================= شاشة المحفظة =================
class WalletScreen extends StatefulWidget {
  final User currentUser; // نضيف المستخدم الحالي
  const WalletScreen({Key? key, required this.currentUser}) : super(key: key);

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _showTopUp = false;
  String? _selectedPaymentMethod;
  String _enteredAmount = '';
  final TextEditingController _customAmountController = TextEditingController();
  List<Map<String, dynamic>> _transactions = [];
  double _balance = 0.0;
  final DatabaseHelper _dbHelper = DatabaseHelper();

  final List<Map<String, dynamic>> _paymentMethods = [
    {'name': 'ماستركارد', 'icon': Icons.credit_card, 'color': Colors.orange},
    {'name': 'باي بال', 'icon': Icons.payment, 'color': Colors.blue},
    {'name': 'البطاقة المصرفية', 'icon': Icons.account_balance, 'color': Colors.green},
    {'name': 'محفظة سداد', 'icon': Icons.wallet, 'color': Colors.purple},
    {'name': 'ادفعلي', 'icon': Icons.shopping_cart, 'color': Colors.red},
    {'name': 'موبي كاش', 'icon': Icons.phone_android, 'color': Colors.teal},
    {'name': 'LY PAY', 'icon': Icons.money, 'color': Colors.green[800]},
    {'name': 'ONE PAY', 'icon': Icons.flash_on, 'color': Colors.amber},
  ];

  final List<String> _quickAmounts = ['50', '100', '250', '500', '1000'];

  @override
  void initState() {
    super.initState();
    _loadWalletData();
  }

  Future<void> _loadWalletData() async {
    // جلب الرصيد من بيانات المستخدم
    setState(() {
      _balance = widget.currentUser.walletBalance;
    });
    
    // جلب العمليات السابقة (يمكن تخزينها في قاعدة بيانات منفصلة)
    _transactions = [
      {
        'date': '2024-01-01',
        'amount': '+${widget.currentUser.walletBalance}',
        'type': 'رصيد ابتدائي',
        'method': 'نظام',
      },
    ];
  }

  Future<void> _updateWalletBalance(double amount) async {
    try {
      await _dbHelper.updateUserWallet(widget.currentUser.id, amount);
      
      // تحديث الرصيد محلياً
      setState(() {
        _balance += amount;
      });
      
      // تحديث بيانات المستخدم الحالي
      widget.currentUser.walletBalance = _balance;
    } catch (e) {
      print('Error updating wallet: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('محفظتي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        centerTitle: true,
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBalanceSection(),
            const SizedBox(height: 24),
            if (!_showTopUp) _buildTopUpButton(),
            if (_showTopUp) _buildTopUpSection(),
            _buildTransactionHistory(),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('رصيدك الحالي', style: TextStyle(fontSize: 18, color: Colors.grey)),
            const SizedBox(height: 8),
            Text('${_balance.toStringAsFixed(2)} د.ل',
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.blue[900])),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700], size: 18),
                const SizedBox(width: 4),
                Text('متاح للاستخدام في جميع الرحلات',
                    style: TextStyle(color: Colors.blue[700], fontSize: 14)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopUpButton() {
    return Center(
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => setState(() => _showTopUp = true),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Icon(Icons.add_circle_outline, size: 24), SizedBox(width: 8), Text('شحن المحفظة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))],
          ),
        ),
      ),
    );
  }

  Widget _buildTopUpSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('شحن الرصيد', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _showTopUp = false;
                      _selectedPaymentMethod = null;
                      _customAmountController.clear();
                    });
                  },
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 16),
            const Text('اختر المبلغ:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickAmounts.map((amount) {
                bool isSelected = _enteredAmount == amount;
                return ChoiceChip(
                  label: Text('$amount د.ل'),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _enteredAmount = selected ? amount : '';
                      _customAmountController.text = '';
                    });
                  },
                  selectedColor: Colors.blue[100],
                  backgroundColor: Colors.grey[200],
                  labelStyle: TextStyle(color: isSelected ? Colors.blue[800] : Colors.black),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _customAmountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'أو أدخل مبلغ آخر',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.attach_money),
                suffixText: 'د.ل',
              ),
              onChanged: (value) => setState(() => _enteredAmount = ''),
            ),
            const SizedBox(height: 24),
            const Text('اختر طريقة الدفع:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Column(
              children: _paymentMethods.map((method) {
                bool isSelected = _selectedPaymentMethod == method['name'];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: isSelected ? Colors.blue[50] : null,
                  elevation: isSelected ? 2 : 1,
                  child: ListTile(
                    leading: Icon(method['icon'] as IconData, color: method['color'] as Color),
                    title: Text(method['name'] as String, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    trailing: isSelected ? const Icon(Icons.check_circle, color: Colors.green) : null,
                    onTap: () => setState(() => _selectedPaymentMethod = method['name'] as String),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _selectedPaymentMethod != null && (_enteredAmount.isNotEmpty || _customAmountController.text.isNotEmpty)
                    ? () async {
                        final amount = _enteredAmount.isNotEmpty
                            ? double.parse(_enteredAmount)
                            : double.parse(_customAmountController.text);
                        
                        // تحديث الرصيد في قاعدة البيانات
                        await _updateWalletBalance(amount);
                        
                        // إضافة العملية للسجل
                        _transactions.insert(0, {
                          'date': DateTime.now().toString().split(' ')[0],
                          'amount': '+$amount',
                          'type': 'شحن',
                          'method': _selectedPaymentMethod!,
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('✅ تم شحن المحفظة بمبلغ $amount د.ل عبر $_selectedPaymentMethod'),
                            backgroundColor: Colors.green,
                          ),
                        );

                        setState(() {
                          _showTopUp = false;
                          _selectedPaymentMethod = null;
                          _enteredAmount = '';
                          _customAmountController.clear();
                        });
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('إتمام الدفع', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
        const Text('آخر العمليات', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        if (_transactions.isEmpty)
          const Center(child: Text('لا توجد عمليات سابقة'))
        else
          ..._transactions.map((transaction) {
            bool isCredit = transaction['amount'].toString().startsWith('+');
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: isCredit ? Colors.green[100] : Colors.red[100],
                  child: Icon(isCredit ? Icons.add : Icons.remove, color: isCredit ? Colors.green : Colors.red),
                ),
                title: Text(transaction['type'] as String),
                subtitle: Text('${transaction['date']} - ${transaction['method']}'),
                trailing: Text(transaction['amount'] as String,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isCredit ? Colors.green : Colors.red)),
              ),
            );
          }).toList(),
      ],
    );
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    super.dispose();
  }
}

// ================= صفحة الحجوزات =================
class BookingsPage extends StatefulWidget {
  final User currentUser; // نضيف المستخدم الحالي
  final Map<String, dynamic> booking;
  const BookingsPage({super.key, required this.currentUser, required this.booking});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<void> _confirmBooking() async {
    final price = (widget.booking['price'] as num).toDouble();
    final title = widget.booking['title'] as String;

    if (widget.currentUser.walletBalance >= price) {
      try {
        // خصم المبلغ من المحفظة
        await _dbHelper.updateUserWallet(widget.currentUser.id, -price);
        
        // تحديث الرصيد محلياً
        widget.currentUser.walletBalance -= price;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            content: Text('✅ تم تأكيد الحجز\n📧 سوف يصلك إيصال الحجز على الإيميل الخاص بك'),
          ),
        );

        // بعد تأكيد الحجز، ننتقل مباشرة لصفحة المحفظة
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => WalletScreen(currentUser: widget.currentUser)),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('❌ حدث خطأ: $e'),
          ),
        );
      }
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
            Card(
              child: ListTile(
                leading: const Icon(Icons.directions_car, size: 30),
                title: Text(booking['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(booking['description']),
                trailing: Text('${booking['price']} د.ل', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              ),
            ),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('إجمالي السعر', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('${booking['price']} د.ل', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 10),
            Text('رصيد المحفظة: ${widget.currentUser.walletBalance.toStringAsFixed(2)} د.ل', style: const TextStyle(color: Colors.grey, fontSize: 16)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirmBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, 
                  padding: const EdgeInsets.symmetric(vertical: 16), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                child: const Text('تأكيد الحجز', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}