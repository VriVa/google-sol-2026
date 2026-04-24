import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/app_state.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import '../widgets/widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;

  List<String> _selectedSkills = [];
  List<String> _selectedLanguages = [];

  final List<String> _allSkills = [
    'First Aid',
    'Cooking',
    'Teaching',
    'Driving',
    'Logistics',
    'Counseling',
    'IT Support',
    'Photography',
  ];
  final List<String> _allLanguages = [
    'English',
    'Hindi',
    'Marathi',
    'Gujarati',
    'Tamil',
  ];

  @override
  void initState() {
    super.initState();
    final currentUser = AuthService().currentUser;
    _nameCtrl = TextEditingController(text: currentUser?.name ?? '');
    _emailCtrl = TextEditingController(text: currentUser?.email ?? '');
    _selectedSkills = List.from(currentUser?.skills ?? const []);
    _selectedLanguages = List.from(currentUser?.languages ?? const []);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final currentUser = AuthService().currentUser;
    if (currentUser == null) {
      AppUtils.showError(context, 'No signed-in profile found.');
      return;
    }

    final updated = currentUser.copyWith(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      skills: List.from(_selectedSkills),
      languages: List.from(_selectedLanguages),
    );
    await AuthService().updateCurrentUser(updated);
    await AppState().refreshUsers();
    if (!mounted) return;
    AppUtils.showSuccess(context, 'Profile updated successfully!');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: AppTheme.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Avatar Placeholder
            Center(
              child: Stack(
                children: [
                  Container(
                    height: 100,
                    width: 100,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceGreen,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.primaryGreen.withOpacity(0.3),
                        width: 3,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _nameCtrl.text.isNotEmpty
                            ? _nameCtrl.text.substring(0, 1)
                            : 'U',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Basic Info
            _buildSection('Personal Details'),
            _buildTextField('Full Name', _nameCtrl, Icons.person_outline),
            const SizedBox(height: 16),
            _buildTextField('Email Address', _emailCtrl, Icons.email_outlined),
            const SizedBox(height: 30),

            // Skills
            _buildSection('Skills'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _allSkills.map((s) {
                final selected = _selectedSkills.contains(s);
                return FilterChip(
                  label: Text(
                    s,
                    style: TextStyle(
                      color: selected ? Colors.white : AppTheme.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                  selected: selected,
                  selectedColor: AppTheme.primaryGreen,
                  backgroundColor: AppTheme.white,
                  onSelected: (val) {
                    setState(() {
                      if (val)
                        _selectedSkills.add(s);
                      else
                        _selectedSkills.remove(s);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 30),

            // Languages
            _buildSection('Languages'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _allLanguages.map((l) {
                final selected = _selectedLanguages.contains(l);
                return FilterChip(
                  label: Text(
                    l,
                    style: TextStyle(
                      color: selected ? Colors.white : AppTheme.textPrimary,
                      fontSize: 13,
                    ),
                  ),
                  selected: selected,
                  selectedColor: AppTheme.primaryGreen,
                  backgroundColor: AppTheme.white,
                  onSelected: (val) {
                    setState(() {
                      if (val)
                        _selectedLanguages.add(l);
                      else
                        _selectedLanguages.remove(l);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 40),

            CustomButton(
              label: 'Save Changes',
              icon: Icons.save_outlined,
              onPressed: _saveProfile,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.greyMid, size: 20),
        filled: true,
        fillColor: AppTheme.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.greyLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.primaryGreen),
        ),
      ),
    );
  }
}
