// Signup Screen — no provider dependency
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import 'home_dashboard_screen.dart';
import 'ngo_admin_dashboard_screen.dart';
import 'ngo_worker_dashboard_screen.dart';

class SignupScreen extends StatefulWidget {
  final String initialRole;

  const SignupScreen({super.key, this.initialRole = 'Volunteer'});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _skillsCtrl = TextEditingController();
  final _langCtrl = TextEditingController();

  bool _obscure = true;
  bool _isLoading = false;
  String _role = 'Volunteer';
  String _availability = 'Weekends';

  final _availabilities = [
    'Full Time',
    'Part Time',
    'Weekends',
    'Evenings',
    'Mornings',
    'On Demand',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _skillsCtrl.dispose();
    _langCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _role = widget.initialRole;
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final svc = AuthService();
    final user = await svc.signup(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      role: _role == 'NGO Admin'
          ? UserRole.admin
          : _role == 'NGO Worker'
          ? UserRole.ngoWorker
          : UserRole.volunteer,
      password: _passCtrl.text,
      skills: _skillsCtrl.text
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
      languages: _langCtrl.text
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
      availability: _availability,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (user != null) {
      _snack(
        'Welcome, ${user.name.split(' ').first}! 🎉',
        AppTheme.primaryGreen,
      );
      Navigator.pushAndRemoveUntil(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) {
            switch (user.role) {
              case UserRole.admin:
                return const NgoAdminDashboardScreen();
              case UserRole.ngoWorker:
                return const NgoWorkerDashboardScreen();
              case UserRole.volunteer:
                return const HomeDashboardScreen();
            }
          },
          transitionsBuilder: (_, a, __, c) =>
              FadeTransition(opacity: a, child: c),
          transitionDuration: const Duration(milliseconds: 350),
        ),
        (_) => false,
      );
    } else {
      _snack('Signup failed. Please try again.', AppTheme.urgencyCritical);
    }
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: AppTheme.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: _isLoading ? null : () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                const Text(
                  'Join the movement',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const Text(
                  'Make a difference in your community',
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 20),

                // Role picker
                _label('I am a…'),
                _rolePicker(),
                const SizedBox(height: 14),

                // Name
                _label('Full Name *'),
                TextFormField(
                  controller: _nameCtrl,
                  enabled: !_isLoading,
                  decoration: const InputDecoration(
                    hintText: 'Enter your full name',
                    prefixIcon: Icon(Icons.person_outline, size: 20),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Name is required'
                      : null,
                ),
                const SizedBox(height: 12),

                // Email
                _label('Email *'),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  enabled: !_isLoading,
                  decoration: const InputDecoration(
                    hintText: 'Enter your email',
                    prefixIcon: Icon(Icons.email_outlined, size: 20),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'Email is required';
                    if (!v.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Password
                _label('Password *'),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  enabled: !_isLoading,
                  decoration: InputDecoration(
                    hintText: 'Min 6 characters',
                    prefixIcon: const Icon(Icons.lock_outline, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password is required';
                    if (v.length < 6) return 'Minimum 6 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Skills
                _label('Skills (comma-separated)'),
                TextField(
                  controller: _skillsCtrl,
                  enabled: !_isLoading,
                  decoration: const InputDecoration(
                    hintText: 'e.g. First Aid, Teaching, Driving',
                    prefixIcon: Icon(Icons.psychology_outlined, size: 20),
                  ),
                ),
                const SizedBox(height: 12),

                // Languages
                _label('Languages Spoken'),
                TextField(
                  controller: _langCtrl,
                  enabled: !_isLoading,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Hindi, English, Marathi',
                    prefixIcon: Icon(Icons.language, size: 20),
                  ),
                ),
                const SizedBox(height: 12),

                // Availability
                _label('Availability'),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.greyLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _availability,
                      isExpanded: true,
                      icon: const Icon(
                        Icons.expand_more,
                        color: AppTheme.greyMid,
                      ),
                      items: _availabilities
                          .map(
                            (a) => DropdownMenuItem(value: a, child: Text(a)),
                          )
                          .toList(),
                      onChanged: _isLoading
                          ? null
                          : (v) => setState(() => _availability = v!),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _signup,
                    icon: _isLoading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.person_add),
                    label: Text(_isLoading ? 'Creating…' : 'Create Account'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Center(
                  child: GestureDetector(
                    onTap: _isLoading ? null : () => Navigator.pop(context),
                    child: const Text(
                      'Already have an account? Sign In',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.primaryGreen,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rolePicker() {
    final roleColors = {
      'Volunteer': AppTheme.primaryGreen,
      'NGO Worker': AppTheme.info,
      'NGO Admin': const Color(0xFF6A1B9A),
    };
    final roleIcons = {
      'Volunteer': Icons.person,
      'NGO Worker': Icons.badge,
      'NGO Admin': Icons.admin_panel_settings,
    };
    return Row(
      children: ['Volunteer', 'NGO Worker', 'NGO Admin'].map((r) {
        final sel = _role == r;
        final color = roleColors[r]!;
        return Expanded(
          child: GestureDetector(
            onTap: _isLoading ? null : () => setState(() => _role = r),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: sel ? color : AppTheme.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: sel ? color : const Color(0xFFE5E7EB),
                  width: sel ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    roleIcons[r]!,
                    color: sel ? Colors.white : color,
                    size: 18,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    r,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: sel ? Colors.white : color,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Text(
      t,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppTheme.greyDark,
      ),
    ),
  );
}
