import 'package:flutter/material.dart';
import 'user_model.dart';
import 'database_helper.dart'; // أضف استيراد قاعدة البيانات

class ProfilePage extends StatelessWidget {
  final User currentUser;
  const ProfilePage({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الملف الشخصي'),
        backgroundColor: const Color(0xFF3C7DCC),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 60,
              backgroundColor: Color(0xFF3C7DCC),
              child: Icon(
                Icons.person,
                size: 60,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              currentUser.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              currentUser.isAdmin ? 'ADMIN' : 'user ',
              style: TextStyle(
                fontSize: 16,
                color: currentUser.isAdmin ? Colors.green : Colors.blue,
              ),
            ),
            const SizedBox(height: 30),
            
            _buildInfoCard(),
            const SizedBox(height: 20),
            
            _buildSettingsSection(context),
            const SizedBox(height: 20),
            
            ElevatedButton(
              onPressed: () => _showLogoutConfirmation(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('تسجيل الخروج', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'معلومات الحساب',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            _buildInfoRow('الاسم الكامل', currentUser.name),
            _buildInfoRow('رقم الهاتف', currentUser.phone),
            _buildInfoRow('الرصيد الحالي', '${currentUser.walletBalance} د.ل'),
            _buildInfoRow('نوع الحساب', currentUser.isAdmin ? 'مسؤول' : 'مستخدم عادي'),
            _buildInfoRow(
              'تاريخ التسجيل', 
              '${currentUser.createdAt.day}/${currentUser.createdAt.month}/${currentUser.createdAt.year}'
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(color: Colors.grey[700])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الإعدادات',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            _buildSettingItem('تغيير كلمة المرور', Icons.lock, () {
              _showChangePasswordDialog(context);
            }),
            _buildSettingItem('تعديل المعلومات الشخصية', Icons.edit, () {
              _showEditProfileDialog(context);
            }),
            _buildSettingItem('اللغة', Icons.language, () {
              _showLanguageDialog(context);
            }),
            _buildSettingItem('الإشعارات', Icons.notifications, () {
              _showNotificationsDialog(context);
            }),
            _buildSettingItem('المساعدة والدعم', Icons.help, () {
              _showHelpDialog(context);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF3C7DCC)),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamedAndRemoveUntil(
                context, 
                '/', 
                (route) => false
              );
            },
            child: const Text('تسجيل الخروج', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final dbHelper = DatabaseHelper();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تغيير كلمة المرور'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور الحالية',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور الجديدة',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'تأكيد كلمة المرور الجديدة',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (newPasswordController.text != confirmPasswordController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('كلمة المرور الجديدة غير متطابقة'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              if (oldPasswordController.text != currentUser.password) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('كلمة المرور الحالية غير صحيحة'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              try {
                final updatedUser = User(
                  id: currentUser.id,
                  name: currentUser.name,
                  phone: currentUser.phone,
                  password: newPasswordController.text,
                  walletBalance: currentUser.walletBalance,
                  isAdmin: currentUser.isAdmin,
                  createdAt: currentUser.createdAt,
                );

                await dbHelper.updateUser(updatedUser);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم تغيير كلمة المرور بنجاح'),
                    backgroundColor: Colors.green,
                  ),
                );
                Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('حدث خطأ: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final nameController = TextEditingController(text: currentUser.name);
    final phoneController = TextEditingController(text: currentUser.phone);
    final dbHelper = DatabaseHelper();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تعديل المعلومات الشخصية'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'الاسم الكامل',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'رقم الهاتف',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('الرجاء إدخال الاسم'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              if (phoneController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('الرجاء إدخال رقم الهاتف'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              try {
                final updatedUser = User(
                  id: currentUser.id,
                  name: nameController.text.trim(),
                  phone: phoneController.text.trim(),
                  password: currentUser.password,
                  walletBalance: currentUser.walletBalance,
                  isAdmin: currentUser.isAdmin,
                  createdAt: currentUser.createdAt,
                );

                await dbHelper.updateUser(updatedUser);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم تحديث المعلومات الشخصية بنجاح'),
                    backgroundColor: Colors.green,
                  ),
                );
                
                // إعادة تحميل الصفحة لتحديث البيانات
                Navigator.pop(context);
                // Note: لحتى تتحدث البيانات على الصفحة، تحتاج تمرر البيانات المحدثة
                // أو تعيد تحميل الصفحة من جديد
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('حدث خطأ: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اللغة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('العربية'),
              leading: const Icon(Icons.language),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم اختيار اللغة العربية'),
                    backgroundColor: Color(0xFF3C7DCC),
                  ),
                );
              },
            ),
            ListTile(
              title: const Text('English'),
              leading: const Icon(Icons.language),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('English language selected'),
                    backgroundColor: Color(0xFF3C7DCC),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationsDialog(BuildContext context) {
    bool notificationsEnabled = true;
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('الإشعارات'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: const Text('تفعيل الإشعارات'),
                    value: notificationsEnabled,
                    onChanged: (value) {
                      setState(() {
                        notificationsEnabled = value;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'يمكنك التحكم في الإشعارات التي تتلقاها من التطبيق',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          notificationsEnabled 
                            ? 'تم تفعيل الإشعارات' 
                            : 'تم إيقاف الإشعارات'
                        ),
                        backgroundColor: const Color(0xFF3C7DCC),
                      ),
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('حفظ'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('المساعدة والدعم'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'للحصول على المساعدة:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text('• البريد الإلكتروني: support@travelapp.com'),
              Text('• الهاتف: 0912345678'),
              Text('• ساعات العمل: 9 صباحاً - 5 مساءً'),
              SizedBox(height: 20),
              Text(
                'الأسئلة الشائعة:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text('س: كيف أستعيد كلمة المرور؟'),
              Text('ج: اضغط على "نسيت كلمة المرور" في صفحة تسجيل الدخول.'),
              SizedBox(height: 10),
              Text('س: كيف أحجز سيارة؟'),
              Text('ج: انتقل لخدمة السيارات من الصفحة الرئيسية.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }
}