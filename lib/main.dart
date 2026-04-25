import 'package:flutter/material.dart';
import 'services/firebase_service.dart';
import 'admin/admin_login.dart';
import 'admin/admin_dashboard.dart';
import 'farmer/farmer_login.dart';
import 'farmer/farmer_registration.dart';
import 'farmer/farmer_dashboard.dart';
import 'buyer/buyer_login.dart';
import 'buyer/buyer_registration.dart';
import 'buyer/buyer_dashboard.dart';
import 'buyer/checkout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService.initialize();
  // Note: Cloudinary initialization not needed - using direct HTTP uploads
  runApp(const FarmerMarketApp());
}

class FarmerMarketApp extends StatelessWidget {
  const FarmerMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Farmer Market',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
      onGenerateRoute: (settings) {
        if (settings.name == '/checkout') {
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (_) => CheckoutPage(
              cartItems: args['cartItems'] as List<Map<String, dynamic>>,
              total: args['total'] as double,
            ),
          );
        }
        return null;
      },
      routes: {
        '/admin-login': (_) => const AdminLoginPage(),
        '/admin-dashboard': (_) => const AdminDashboard(),
        '/farmer-login': (_) => const FarmerLoginPage(),
        '/farmer-register': (_) => const FarmerRegistrationPage(),
        '/farmer-dashboard': (_) => const FarmerDashboard(),
        '/buyer-login': (_) => const BuyerLoginPage(),
        '/buyer-register': (_) => const BuyerRegistrationPage(),
        '/buyer-dashboard': (_) => const BuyerDashboard(),
      },
    );
  }
}

// 
// Home Page
// 
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            backgroundColor: const Color(0xFF1B5E20),
            elevation: 0,
            title: Row(
              children: const [
                Icon(Icons.eco, color: Colors.white, size: 22),
                SizedBox(width: 8),
                Text(
                  'Farmer Market',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {},
              ),
              PopupMenuButton(
                icon: const Icon(
                  Icons.account_circle_outlined,
                  color: Colors.white,
                ),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    onTap: () {
                      Future.delayed(const Duration(milliseconds: 400), () {
                        Navigator.of(context).pushNamed('/buyer-login');
                      });
                    },
                    child: const Row(
                      children: [
                        Icon(Icons.shopping_bag, size: 20),
                        SizedBox(width: 8),
                        Text('Buyer'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    onTap: () {
                      Future.delayed(const Duration(milliseconds: 400), () {
                        Navigator.of(context).pushNamed('/farmer-login');
                      });
                    },
                    child: const Row(
                      children: [
                        Icon(Icons.agriculture, size: 20),
                        SizedBox(width: 8),
                        Text('Farmer'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    onTap: () {
                      Future.delayed(const Duration(milliseconds: 400), () {
                        Navigator.of(context).pushNamed('/admin-login');
                      });
                    },
                    child: const Row(
                      children: [
                        Icon(Icons.admin_panel_settings, size: 20),
                        SizedBox(width: 8),
                        Text('Admin Panel'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          //  Body 
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                _HeroSection(),
                _WhyChooseSection(),
                _TagsSection(),
                _FooterSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 
// Hero Section
// 
class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background image + dark gradient overlay
        SizedBox(
          height: 420,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                'https://www.netcostmarket.com/wp-content/uploads/2020/08/Blogs_Produce_To_Store.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF33691E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.72),
                      Colors.black.withOpacity(0.50),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Text & buttons
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Welcome to\nFarmer Market',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    height: 1.25,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Buy fresh, organic produce directly from\nlocal farmers. No middleman • Fair prices\n• Get it delivered to your door',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 32),

                // Primary CTA
                SizedBox(
                  width: 242,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed('/buyer-register');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Shop Fresh Products',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Secondary outlined button
                SizedBox(
                  width: 242,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pushNamed('/farmer-register');
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side:
                          const BorderSide(color: Colors.white70, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'Become a Farmer',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// 
// Why Choose Farmer Market Section
// 
class _WhyChooseSection extends StatelessWidget {
  const _WhyChooseSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
      child: Column(
        children: [
          // Section heading
          const Text(
            'Why Choose Farmer Market?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF2E7D32),
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 50,
            height: 3,
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 40),

          // Feature cards
          const _FeatureItem(
            icon: Icons.eco_outlined,
            title: 'Fresh Produce',
            subtitle: '100% FRESH & ORGANIC',
            description:
                'Get farm-fresh vegetables, fruits, dairy &\nmore – harvested just for you.',
          ),
          const SizedBox(height: 36),
          const _FeatureItem(
            icon: Icons.local_shipping_outlined,
            title: 'Direct Delivery',
            subtitle: 'DIRECT FROM FARMERS',
            description: 'No middlemen. Farmers earn more, you pay\nless.',
          ),
          const SizedBox(height: 36),
          const _FeatureItem(
            icon: Icons.verified_user_outlined,
            title: 'Secure Payment',
            subtitle: 'SAFE & SECURE PAYMENT',
            description:
                'Pay online with bKash, Nagad, or card.\nMoney held until delivery.',
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String description;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: const BoxDecoration(
            color: Color(0xFFE8F5E9),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF2E7D32), size: 32),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF4CAF50),
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF616161),
            height: 1.6,
          ),
        ),
      ],
    );
  }
}

// 
// Tags / Badges Row
// 
class _TagsSection extends StatelessWidget {
  const _TagsSection();

  static const _tags = [
    'FARM FRESH',
    'LOCAL FARMERS',
    'SECURE PAYMENT',
    'FAST DELIVERY',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF1F8F1),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        childAspectRatio: 4.2,
        children: _tags
            .map(
              (tag) => Center(
                child: Text(
                  tag,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF2E7D32),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// 
// Footer Section
// 
class _FooterSection extends StatelessWidget {
  const _FooterSection();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1A1A1A),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text(
                '# ',
                style: TextStyle(
                  color: Color(0xFF4CAF50),
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
              Text(
                'Farmer Market',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              Text(
                ' - Connecting Farmers & Buyers',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            '© 2026 Farmer Market. All rights reserved.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 11.5),
          ),
          const SizedBox(height: 6),
          const Text(
            'Fresh Produce | Fair Prices | Direct from Farm',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white38,
              fontSize: 11,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
