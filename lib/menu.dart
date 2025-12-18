import 'package:flutter/material.dart';
import 'user_model.dart'; // أضف هذا الاستيراد
import 'profile.dart';
import 'car_rental/car_rental_page.dart';
import 'bus/bus_countries_page.dart';
import 'wallet_screen.dart' as wallet;
import 'bookings_page.dart' as bookings;
import 'users_page.dart'; // استيراد صفحة المستخدمين الجديدة

// ================= الصفحة الرئيسية =================
class HomePage extends StatelessWidget {
  final User currentUser;
  const HomePage({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeHeader(context),
            const SizedBox(height: 20),
            if (currentUser.isAdmin) _buildAdminSection(context),
            if (currentUser.isAdmin) const SizedBox(height: 20),
            _buildOffersCarousel(context),
            const SizedBox(height: 25),
            _buildSmartServiceCards(context),
            const SizedBox(height: 25),
            _buildPopularDestinations(context),
            const SizedBox(height: 25),
            _buildPersonalizedSuggestions(),
            const SizedBox(height: 30),
            _buildUpcomingTrip(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF3C7DCC),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(Icons.person, color: Colors.white, size: 40),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'مرحباً بك!',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                Text(
                  currentUser.name, // ✏️ غير من fullName إلى name
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'الرصيد: ${currentUser.walletBalance} د.ل',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '🛠️ لوحة التحكم',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.5,
          ),
          itemCount: 4,
          itemBuilder: (context, index) {
            final adminOptions = [
              {
                'title': 'المستخدمين',
                'icon': Icons.people,
                'color': Colors.green,
                'onTap': () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UsersPage(currentUser: currentUser),
                    ),
                  );
                },
              },
              {
                'title': 'التقارير',
                'icon': Icons.analytics,
                'color': Colors.orange,
                'onTap': () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('التقارير قريباً'),
                      backgroundColor: Color(0xFF3C7DCC),
                    ),
                  );
                },
              },
              {
                'title': 'الإعدادات',
                'icon': Icons.settings,
                'color': Colors.purple,
                'onTap': () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('الإعدادات قريباً'),
                      backgroundColor: Color(0xFF3C7DCC),
                    ),
                  );
                },
              },
              {
                'title': 'المركبات',
                'icon': Icons.directions_car,
                'color': Colors.blue,
                'onTap': () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CarRentalPage()),
                  );
                },
              },
            ];
            
            final option = adminOptions[index];
            return GestureDetector(
              onTap: option['onTap'] as VoidCallback,
              child: Container(
                decoration: BoxDecoration(
                  color: (option['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: (option['color'] as Color).withOpacity(0.3)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      option['icon'] as IconData,
                      color: option['color'] as Color,
                      size: 30,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      option['title'].toString(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: option['color'] as Color,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildOffersCarousel(BuildContext context) {
    final offers = [
      {
        'title': 'سيارات للايجار',
        'price': '30 \$ يومياً',
        'color': Colors.orange,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CarRentalPage()),
          );
        }
      },
      {
        'title': 'رحلات بالحافلات',
        'price': 'أسعار تنافسية',
        'color': Colors.purple,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BusCountriesPage(),
            ),
          );
        }
      },
      {
        'title': 'خدمات مميزة',
        'price': 'خصومات حصرية',
        'color': Colors.blue,
        'onTap': () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('خدمات جديدة قريباً'),
              backgroundColor: Color(0xFF3C7DCC),
            ),
          );
        },
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '🔥 عروض لحظية',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 170,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: offers.length,
            itemBuilder: (context, index) {
              final offer = offers[index];
              return GestureDetector(
                onTap: offer['onTap'] as VoidCallback,
                child: Container(
                  width: 260,
                  margin: const EdgeInsets.only(right: 15),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      colors: [
                        (offer['color'] as Color).withOpacity(0.3),
                        (offer['color'] as Color).withOpacity(0.1)
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer['title'].toString(),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        offer['price'].toString(),
                        style: TextStyle(
                          fontSize: 26,
                          color: offer['color'] as Color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSmartServiceCards(BuildContext context) {
    final services = [
      {
        'title': 'فنادق',
        'icon': Icons.hotel,
        'color': Colors.green,
        'onTap': () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('خدمة الفنادق قريباً'),
              backgroundColor: Color(0xFF3C7DCC),
            ),
          );
        }
      },
      {
        'title': 'سيارات',
        'icon': Icons.directions_car,
        'color': Colors.orange,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CarRentalPage()),
          );
        }
      },
      {
        'title': 'حافلات',
        'icon': Icons.directions_bus,
        'color': Colors.purple,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BusCountriesPage(),
            ),
          );
        }
      },
      {
        'title': 'رحلات سياحية',
        'icon': Icons.travel_explore,
        'color': Colors.red,
        'onTap': () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('الرحلات السياحية قريباً'),
              backgroundColor: Color(0xFF3C7DCC),
            ),
          );
        }
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '🚀 خدمات سريعة',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: services.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 0.95,
          ),
          itemBuilder: (context, index) {
            final service = services[index];
            return Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: (service['color'] as Color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      service['icon'] as IconData,
                      size: 28,
                      color: service['color'] as Color,
                    ),
                  ),
                  Text(
                    service['title'].toString(),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 36,
                    child: OutlinedButton(
                      onPressed: service['onTap'] as VoidCallback,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: service['color'] as Color),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        "احجز الآن",
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: service['color'] as Color,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPopularDestinations(BuildContext context) {
    final destinations = [
      {'city': 'طرابلس', 'country': 'المدينة', 'price': 'زيارة'},
      {'city': 'بنغازي', 'country': 'المدينة', 'price': 'زيارة'},
      {'city': 'مصراتة', 'country': 'المدينة', 'price': 'زيارة'},
      {'city': 'الزاوية', 'country': 'المدينة', 'price': 'زيارة'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '📍 المدن الرئيسية',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 150,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: destinations.length,
            itemBuilder: (context, index) {
              final dest = destinations[index];
              return GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('زيارة مدينة ${dest['city']}'),
                      backgroundColor: const Color(0xFF3C7DCC),
                    ),
                  );
                },
                child: Container(
                  width: 180,
                  margin: const EdgeInsets.only(right: 15),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_city, size: 40, color: Color(0xFF3C7DCC)),
                      const SizedBox(height: 10),
                      Text(
                        dest['city']!,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        dest['country']!,
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            dest['price']!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3C7DCC),
                            ),
                          ),
                          const Icon(Icons.arrow_forward, size: 16, color: Color(0xFF3C7DCC)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalizedSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          '🌟 مقترحات لك',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        ListTile(
          leading: Icon(Icons.local_offer, color: Color(0xFF3C7DCC)),
          title: Text("عروض السيارات"),
          subtitle: Text("تخفيضات تصل إلى 20% على إيجار السيارات"),
          trailing: Icon(Icons.arrow_forward_ios, size: 16),
        ),
        ListTile(
          leading: Icon(Icons.directions_bus, color: Color(0xFF3C7DCC)),
          title: Text("رحلات الحافلات"),
          subtitle: Text("رحلات مريحة إلى جميع المدن"),
          trailing: Icon(Icons.arrow_forward_ios, size: 16),
        ),
      ],
    );
  }

  Widget _buildUpcomingTrip() {
    return Builder(
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF3C7DCC), Color(0xFF2A5EA0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 4))
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "خدماتنا 🚗",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                "نوفر لك أفضل خدمات النقل والإقامة",
                style: TextStyle(color: Colors.white70),
              ),
              const Text(
                "سيارات - حافلات - خدمات سياحية",
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF3C7DCC),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CarRentalPage()),
                    );
                  },
                  child: const Text("استعرض الخدمات"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ================= MAIN LAYOUT =================
class MainLayout extends StatefulWidget {
  final User currentUser;
  const MainLayout({super.key, required this.currentUser});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(currentUser: widget.currentUser),
      bookings.BookingsPage(
        booking: {
          'title': 'حجز سيارة افتراضي',
          'description': 'وصف الحجز',
          'price': 1.0,
        },
      ),
      wallet.WalletScreen(currentUser: widget.currentUser),

      if (widget.currentUser.isAdmin) 
        UsersPage(currentUser: widget.currentUser), // صفحة المستخدمين للمسؤول
      ProfilePage(currentUser: widget.currentUser),
    ];

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 116, 172, 240),
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black12.withOpacity(0.05), blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          currentIndex: index,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF3C7DCC),
          unselectedItemColor: Colors.grey[500],
          showUnselectedLabels: true,
          onTap: (i) => setState(() => index = i),
          items: [
            const BottomNavigationBarItem(icon: Icon(Icons.home), label: "الرئيسية"),
            const BottomNavigationBarItem(icon: Icon(Icons.event), label: "حجوزاتي"),
            const BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet), label: "المحفظة"),
            if (widget.currentUser.isAdmin) const BottomNavigationBarItem(icon: Icon(Icons.people), label: "المستخدمين"),
            const BottomNavigationBarItem(icon: Icon(Icons.person), label: "profile"),
          ],
        ),
      ),
    );
  }
}