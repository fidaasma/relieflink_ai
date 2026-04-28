import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'report_screen.dart';
import 'view_reports.dart';
import 'dashboard_screen.dart';
import 'role_selection.dart';
import 'seeker_status_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyAgrdephjYoKexbIuGhnaoGGKUckE9C310",
      authDomain: "relieflinkai-4dca8.firebaseapp.com",
  projectId: "relieflinkai-4dca8",
  storageBucket: "relieflinkai-4dca8.firebasestorage.app",
  messagingSenderId: "8808615592",
  appId: "1:8808615592:web:cb9241944eedc017c0bc9d"
    ),
  );

  runApp(const ReliefLinkApp());
}

class ReliefLinkApp extends StatelessWidget {
  const ReliefLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ReliefLink AI',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE53935),
          surface: const Color(0xFFF8F9FA),
        ),
      ),
home: const RoleSelectionScreen(),    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isHeroHovered = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 30),
                  _buildTopBar(context),
                  const SizedBox(height: 32),
                  // --- HERO SECTION ---
                  MouseRegion(
                    onEnter: (_) => setState(() => _isHeroHovered = true),
                    onExit: (_) => setState(() => _isHeroHovered = false),
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ReportScreen()),
                      ),
                      child: AnimatedScale(
                        scale: _isHeroHovered ? 1.02 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFE53935).withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                height: 60, width: 60,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Icon(Icons.emergency_share, color: Colors.white, size: 30),
                              ),
                              const SizedBox(width: 20),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("Report Emergency", style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                                    Text("Get help instantly with AI", style: TextStyle(color: Colors.white70, fontSize: 13)),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded, color: Colors.white70),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Text("Quick Actions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1A1C1E))),
                  const SizedBox(height: 20),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.3,
                    children: [
                      _buildActionCard(Icons.medical_services_outlined, "Medical", const Color(0xFF2196F3)),
                      _buildActionCard(Icons.local_fire_department_outlined, "Fire Alert", const Color(0xFFFF9800)),
                      _buildActionCard(Icons.shield_outlined, "Safety", const Color(0xFF4CAF50)),
                      _buildActionCard(Icons.info_outline_rounded, "Guidelines", const Color(0xFF9C27B0)),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

 Widget _buildTopBar(BuildContext context) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text("Good Evening,", 
            style: TextStyle(color: Colors.grey, fontSize: 14)),
          Text("ReliefLink AI", 
            style: TextStyle(color: Color(0xFF1A1C1E), fontSize: 26, fontWeight: FontWeight.w900)),
        ],
      ),
      Row(
        children: [
          // --- DASHBOARD BUTTON ---
          IconButton(
            icon: const Icon(Icons.dashboard_customize_rounded, color: Color(0xFF1A1C1E)),
            tooltip: 'Command Center',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DashboardScreen()),
              );
            },
          ),
          // --- VIEW REPORTS (HISTORY) BUTTON ---
          IconButton(
            icon: const Icon(Icons.history_rounded, color: Color(0xFF1A1C1E)),
            tooltip: 'View History',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ViewReportsScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
          const CircleAvatar(
            backgroundColor: Colors.white,
            radius: 18,
            child: Icon(Icons.person_outline, size: 20, color: Color(0xFF1A1C1E)),
          ),
        ],
      ),
    ],
  );
}

  Widget _buildActionCard(IconData icon, String title, Color color) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}