// Login Screen — clean hackathon demo version
// Two big action buttons, nothing else needed

import 'package:flutter/material.dart';

import '../services/mock_auth_service.dart';
import '../theme/app_theme.dart';
import 'home_dashboard_screen.dart';
import 'ngo_admin_dashboard_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  bool _loadingVolunteer = false;
  bool _loadingAdmin     = false;

  late final AnimationController _ac;
  late final Animation<double>   _fade;
  late final Animation<Offset>   _slide;

  @override
  void initState() {
    super.initState();
    _ac    = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fade  = CurvedAnimation(parent: _ac, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ac, curve: Curves.easeOutCubic));
    _ac.forward();
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  void _go(Widget screen) {
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder:        (_, __, ___) => screen,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      ),
      (_) => false,
    );
  }

  Future<void> _loginVolunteer() async {
    setState(() => _loadingVolunteer = true);
    final user = await MockAuthService().quickLoginAsVolunteer();
    if (!mounted) return;
    setState(() => _loadingVolunteer = false);
    _go(const HomeDashboardScreen());
    _snack('Welcome, ${user.name.split(' ').first}! 👋', AppTheme.primaryGreen);
  }

  Future<void> _loginAdmin() async {
    setState(() => _loadingAdmin = true);
    final user = await MockAuthService().quickLoginAsAdmin();
    if (!mounted) return;
    setState(() => _loadingAdmin = false);
    _go(const NgoAdminDashboardScreen());
    _snack('Welcome, ${user.name.split(' ').first}! 👋', AppTheme.primaryGreenDark);
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF43A047)],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    SizedBox(height: size.height * 0.08),

                    // ── Logo ────────────────────────────────────────────────
                    Container(
                      height: 90,
                      width: 90,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.35), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(Icons.volunteer_activism,
                            size: 48, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Title ────────────────────────────────────────────────
                    const Text(
                      'NGO Coordinator',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Smart Resource Allocation Platform',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.75),
                      ),
                    ),

                    const Spacer(),

                    // ── Stats strip ──────────────────────────────────────────
                    _statsStrip(),
                    const SizedBox(height: 32),

                    // ── Demo buttons ─────────────────────────────────────────
                    _demoButton(
                      label: 'Continue as Volunteer',
                      subtitle: 'Access field tasks, reports & impact tracker',
                      icon: Icons.person_rounded,
                      isLoading: _loadingVolunteer,
                      disabled: _loadingAdmin,
                      filled: true,
                      onTap: _loginVolunteer,
                    ),
                    const SizedBox(height: 14),
                    _demoButton(
                      label: 'Continue as NGO Admin',
                      subtitle: 'Manage volunteers, assign tasks & view analytics',
                      icon: Icons.admin_panel_settings_rounded,
                      isLoading: _loadingAdmin,
                      disabled: _loadingVolunteer,
                      filled: false,
                      onTap: _loginAdmin,
                    ),
                    const SizedBox(height: 20),

                    // ── Divider + signup ─────────────────────────────────────
                    Row(children: [
                      Expanded(child: Divider(color: Colors.white.withOpacity(0.2))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('or',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 12)),
                      ),
                      Expanded(child: Divider(color: Colors.white.withOpacity(0.2))),
                    ]),
                    const SizedBox(height: 16),

                    GestureDetector(
                      onTap: (_loadingVolunteer || _loadingAdmin)
                          ? null
                          : () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const SignupScreen())),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white.withOpacity(0.35)),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.person_add_outlined,
                                size: 18, color: Colors.white.withOpacity(0.8)),
                            const SizedBox(width: 8),
                            Text('Create a New Account',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.8),
                              )),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Hackathon note ───────────────────────────────────────
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.info_outline,
                          size: 13, color: Colors.white.withOpacity(0.45)),
                      const SizedBox(width: 6),
                      Text(
                        'Hackathon Demo — No real backend required',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withOpacity(0.45),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Stats strip ────────────────────────────────────────────────────────────
  Widget _statsStrip() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _stat('2,400+', 'Volunteers'),
          _vertDiv(),
          _stat('180+',   'NGOs'),
          _vertDiv(),
          _stat('12,000', 'Families Helped'),
          _vertDiv(),
          _stat('98%',    'Satisfaction'),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Colors.white)),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(
                fontSize: 9,
                color: Colors.white.withOpacity(0.65),
                fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _vertDiv() => Container(
        height: 28,
        width: 1,
        color: Colors.white.withOpacity(0.2),
      );

  // ── Demo action button ────────────────────────────────────────────────────
  Widget _demoButton({
    required String label,
    required String subtitle,
    required IconData icon,
    required bool isLoading,
    required bool disabled,
    required bool filled,
    required VoidCallback onTap,
  }) {
    final textColor = filled ? AppTheme.primaryGreenDark : Colors.white;

    return GestureDetector(
      onTap: (isLoading || disabled) ? null : onTap,
      child: AnimatedOpacity(
        opacity: disabled ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: filled ? Colors.white : Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: filled ? Colors.transparent : Colors.white.withOpacity(0.5),
              width: 1.5,
            ),
            boxShadow: filled
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    )
                  ]
                : null,
          ),
          child: Row(
            children: [
              // Left icon circle
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: filled
                      ? AppTheme.primaryGreen.withOpacity(0.1)
                      : Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: isLoading
                      ? SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: filled
                                ? AppTheme.primaryGreenDark
                                : Colors.white,
                          ),
                        )
                      : Icon(icon,
                          color: filled
                              ? AppTheme.primaryGreenDark
                              : Colors.white,
                          size: 24),
                ),
              ),
              const SizedBox(width: 14),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: textColor.withOpacity(0.6),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Arrow
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: textColor.withOpacity(0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
