import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'view_reports.dart';
import 'volunteer_task_list.dart';

class VolunteerHomeScreen extends StatefulWidget {
  const VolunteerHomeScreen({super.key});

  @override
  State<VolunteerHomeScreen> createState() => _VolunteerHomeScreenState();
}

class _VolunteerHomeScreenState extends State<VolunteerHomeScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "COMMAND CENTER",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.2),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFF1F4F8)],
          ),
        ),
        child: FadeTransition(
          opacity: _fadeController,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Volunteer Hub",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF1A1C1E), letterSpacing: -0.5),
                ),
                Text(
                  "Real-time coordination & emergency response.",
                  style: TextStyle(color: Colors.blueGrey.shade400, fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 32),

                // STATISTICS SECTION with Interactivity
                Row(
                  children: [
                    _buildStatWidget("Reports", "24", Icons.analytics_outlined, Colors.blue),
                    const SizedBox(width: 12),
                    _buildUrgentStatWidget("Urgent", "05", Icons.bolt_rounded, Colors.redAccent),
                    const SizedBox(width: 12),
                    _buildStatWidget("Active", "02", Icons.radar_rounded, Colors.green),
                  ],
                ),
                const SizedBox(height: 32),

                // ACTION TILES with Interactivity
                Row(
                  children: [
                    Expanded(
                      child: _buildInteractiveTile(
                        context,
                        "Command\nCenter",
                        Icons.dashboard_customize_rounded,
                        const Color(0xFF6366F1),
                        const DashboardScreen(),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildInteractiveTile(
                        context,
                        "Request\nHistory",
                        Icons.history_toggle_off_rounded,
                        const Color(0xFF14B8A6),
                        const ViewReportsScreen(),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 48),

                Row(
                  children: [
                    const Text(
                      "Available Tasks",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1A1C1E)),
                    ),
                    const Spacer(),
                    ScaleTransition(
                      scale: Tween(begin: 1.0, end: 1.2).animate(_pulseController),
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text("LIVE", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 20),
                const VolunteerTaskList(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatWidget(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: _InternalInteractiveWrapper(
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 12),
              Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              Text(label, style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade300, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUrgentStatWidget(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: _InternalInteractiveWrapper(
        onTap: () {},
        child: AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: color.withOpacity(_pulseController.value * 0.3), width: 2),
              ),
              child: Column(
                children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(height: 12),
                  Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
                  Text(label, style: const TextStyle(fontSize: 12, color: Colors.blueGrey, fontWeight: FontWeight.w700)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInteractiveTile(BuildContext context, String title, IconData icon, Color color, Widget screen) {
    return _InternalInteractiveWrapper(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => screen)),
      hoverColor: color,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -15,
              bottom: -15,
              child: Icon(icon, size: 100, color: color.withOpacity(0.05)),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(15)),
                    child: Icon(icon, color: Colors.white, size: 24),
                  ),
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, height: 1.2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============ PRIVATE INTERACTIVE WRIPPER (No new file needed) ============
class _InternalInteractiveWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color? hoverColor;

  const _InternalInteractiveWrapper({required this.child, required this.onTap, this.hoverColor});

  @override
  State<_InternalInteractiveWrapper> createState() => _InternalInteractiveWrapperState();
}

class _InternalInteractiveWrapperState extends State<_InternalInteractiveWrapper> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    double scale = 1.0;
    if (_isPressed) scale = 0.96;
    else if (_isHovered) scale = 1.03;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 150),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(_isHovered ? 0.08 : 0.04),
                  blurRadius: _isHovered ? 20 : 10,
                  offset: Offset(0, _isHovered ? 10 : 5),
                ),
              ],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}