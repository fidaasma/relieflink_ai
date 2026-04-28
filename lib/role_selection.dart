import 'package:flutter/material.dart';
import 'seeker_home.dart';
import 'volunteer_home.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _pulseController;

  String? _hoveredCard; // Track which card is hovered

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..forward();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFBFC),
      body: Stack(
        children: [
          // ============ CLEAN GRADIENT BACKGROUND ============
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFAFBFC),
                  Color(0xFFF5F7FA),
                  Color(0xFFEFF2F7),
                ],
              ),
            ),
          ),

          // ============ SUBTLE COLORED ACCENTS (NO BLUR) ============
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              width: 400,
              height: 300,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Colors.redAccent.withOpacity(0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            child: Container(
              width: 350,
              height: 280,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Colors.green.withOpacity(0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ============ MAIN CONTENT ============
          SafeArea(
            child: FadeTransition(
              opacity: _fadeController,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 60.0 : 24.0,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: isDesktop ? 40 : 30),

                    // ============ HERO ICON WITH PULSING GLOW ============
                    SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: _slideController,
                          curve: Curves.easeOut,
                        ),
                      ),
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.7, end: 1.0).animate(
                          CurvedAnimation(
                            parent: _slideController,
                            curve: Curves.elasticOut,
                          ),
                        ),
                        child: AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Container(
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  // Pulsing glow
                                  BoxShadow(
                                    color: Colors.redAccent.withOpacity(
                                      0.15 + (sin(_pulseController.value * 3.14159) * 0.08),
                                    ),
                                    blurRadius: 40 +
                                        (sin(_pulseController.value * 3.14159) * 15),
                                    spreadRadius: 10 +
                                        (sin(_pulseController.value * 3.14159) * 8),
                                  ),
                                  // Static depth shadow
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.bolt_rounded,
                                size: 80,
                                color: Colors.redAccent,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: isDesktop ? 50 : 40),

                    // ============ TITLE SECTION ============
                    SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.2),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: _slideController,
                          curve: Curves.easeOut,
                        ),
                      ),
                      child: Column(
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: [
                                Colors.black,
                                Colors.redAccent.withOpacity(0.8),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(bounds),
                            child: Text(
                              "ReliefLink AI",
                              style: TextStyle(
                                fontSize: isDesktop ? 64 : 52,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: -2,
                                height: 1.1,
                              ),
                            ),
                          ),
                          SizedBox(height: isDesktop ? 20 : 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.redAccent.withOpacity(0.2),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.redAccent.withOpacity(0.08),
                                  blurRadius: 15,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Text(
                              "🚀 Connecting help instantly",
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF475569),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: isDesktop ? 100 : 80),

                    // ============ ROLE CARDS ============
                    SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.4),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: _slideController,
                          curve: Curves.easeOut,
                        ),
                      ),
                      child: Column(
                        children: [
                          _buildInteractiveRoleCard(
                            context,
                            title: "I Need Help",
                            subtitle: "Report an emergency & get AI support",
                            description: "Get instant assistance from our AI network",
                            icon: Icons.emergency_share_rounded,
                            role: "seeker",
                            gradient: const [Color(0xFFEF5350), Color(0xFFC62828)],
                            isHovered: _hoveredCard == "seeker",
                            onHover: (hovered) {
                              setState(() {
                                _hoveredCard = hovered ? "seeker" : null;
                              });
                            },
                            isDesktop: isDesktop,
                          ),
                          SizedBox(height: isDesktop ? 32 : 24),
                          _buildInteractiveRoleCard(
                            context,
                            title: "I Want to Help",
                            subtitle: "Join the network & save lives",
                            description: "Become a volunteer responder today",
                            icon: Icons.volunteer_activism_rounded,
                            role: "volunteer",
                            gradient: const [Color(0xFF66BB6A), Color(0xFF2E7D32)],
                            isHovered: _hoveredCard == "volunteer",
                            onHover: (hovered) {
                              setState(() {
                                _hoveredCard = hovered ? "volunteer" : null;
                              });
                            },
                            isDesktop: isDesktop,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: isDesktop ? 80 : 60),

                    // ============ TRUST BADGE ============
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.grey.withOpacity(0.15),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.verified_user_rounded,
                              size: 18,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            "✓ Trusted by emergency responders",
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF475569),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: isDesktop ? 60 : 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractiveRoleCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required String role,
    required List<Color> gradient,
    required bool isHovered,
    required Function(bool) onHover,
    required bool isDesktop,
  }) {
    return MouseRegion(
      onEnter: isDesktop ? (_) => onHover(true) : null,
      onExit: isDesktop ? (_) => onHover(false) : null,
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: isHovered && isDesktop ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 300),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: gradient[1].withOpacity(isHovered && isDesktop ? 0.35 : 0.2),
                blurRadius: isHovered && isDesktop ? 35 : 25,
                offset: Offset(0, isHovered && isDesktop ? 16 : 12),
              ),
              if (isHovered && isDesktop)
                BoxShadow(
                  color: gradient[1].withOpacity(0.15),
                  blurRadius: 50,
                  spreadRadius: 10,
                ),
            ],
          ),
          child: InkWell(
            onTap: () {
              if (role == "seeker") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SeekerHomeScreen(),
                  ),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VolunteerHomeScreen(),
                  ),
                );
              }
            },
            borderRadius: BorderRadius.circular(32),
            splashColor: Colors.white.withOpacity(0.2),
            highlightColor: Colors.white.withOpacity(0.1),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradient,
                ),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Stack(
                children: [
                  // ============ SHINE OVERLAY ============
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(32),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(isHovered && isDesktop ? 0.15 : 0.08),
                          Colors.white.withOpacity(0),
                        ],
                      ),
                    ),
                  ),

                  // ============ CONTENT ============
                  Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: isDesktop ? 32 : 28,
                      horizontal: isDesktop ? 40 : 28,
                    ),
                    child: Row(
                      children: [
                        // ============ ICON CONTAINER ============
                        AnimatedScale(
                          scale: isHovered && isDesktop ? 1.1 : 1.0,
                          duration: const Duration(milliseconds: 300),
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(
                                isHovered && isDesktop ? 0.35 : 0.25,
                              ),
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(
                                    isHovered && isDesktop ? 0.2 : 0.1,
                                  ),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Icon(
                              icon,
                              color: Colors.white,
                              size: isDesktop ? 48 : 40,
                            ),
                          ),
                        ),
                        SizedBox(width: isDesktop ? 32 : 24),

                        // ============ TEXT CONTENT ============
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  fontSize: isDesktop ? 28 : 24,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                subtitle,
                                style: TextStyle(
                                  fontSize: isDesktop ? 16 : 14,
                                  color: Colors.white.withOpacity(0.95),
                                  fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                description,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withOpacity(0.8),
                                  fontWeight: FontWeight.w500,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: isDesktop ? 24 : 16),

                        // ============ ARROW BUTTON ============
                        AnimatedRotation(
                          turns: isHovered && isDesktop ? 0.15 : 0,
                          duration: const Duration(milliseconds: 300),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(
                                isHovered && isDesktop ? 0.3 : 0.2,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                if (isHovered && isDesktop)
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.2),
                                    blurRadius: 15,
                                    spreadRadius: 2,
                                  ),
                              ],
                            ),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: isDesktop ? 28 : 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============ HELPER FUNCTION FOR SINE CALCULATION ============
double sin(double value) {
  return (value / 3.14159).toStringAsFixed(0) == '0'
      ? value
      : value < 1.57079
          ? value - value * value * value / 6
          : 1 - (3.14159 - value) * (3.14159 - value) / 2;
}