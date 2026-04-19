// Create Report Screen
// OCR Integration: Use Google Cloud Vision API to extract text from uploaded images
// AI Integration: Use Gemini to auto-suggest category and urgency from description
// Firestore: Save reports to 'reports' collection

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/report_model.dart';
import '../widgets/widgets.dart';
import '../utils/app_utils.dart';

class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  bool _isLoading = false;
  bool _hasImage = false;
  bool _hasVoiceNote = false;

  ReportCategory _selectedCategory = ReportCategory.food;
  UrgencyLevel _selectedUrgency = UrgencyLevel.medium;

  final Map<ReportCategory, String> _categories = {
    ReportCategory.food: 'Food',
    ReportCategory.medical: 'Medical',
    ReportCategory.floodRelief: 'Flood Relief',
    ReportCategory.education: 'Education',
    ReportCategory.shelter: 'Shelter',
  };

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _submitReport() async {
    if (_titleController.text.isEmpty || _descController.text.isEmpty) {
      AppUtils.showError(context, 'Please fill in title and description');
      return;
    }
    setState(() => _isLoading = true);
    // TODO: Upload image to Firebase Storage
    // TODO: Store report data in Firestore 'reports' collection
    // TODO: Trigger AI categorization and urgency assessment
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() => _isLoading = false);
      AppUtils.showSuccess(context, 'Report submitted successfully!');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Create Report'),
        backgroundColor: AppTheme.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _submitReport,
            child: const Text('Submit'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Upload Area
            _buildUploadArea(),
            const SizedBox(height: 20),

            // Title
            _label('Report Title *'),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'Brief title describing the issue',
                prefixIcon: Icon(Icons.title, size: 20),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            _label('Description *'),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Describe the situation, number of people affected, and immediate needs...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 4),
            // AI Integration placeholder
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.surfaceGreen.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome, size: 13, color: AppTheme.primaryGreen),
                  SizedBox(width: 6),
                  Text(
                    'AI will auto-suggest category and urgency',
                    style: TextStyle(fontSize: 11, color: AppTheme.primaryGreen),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Category
            _label('Category'),
            _buildCategorySelector(),
            const SizedBox(height: 16),

            // Urgency
            _label('Urgency Level'),
            _buildUrgencySelector(),
            const SizedBox(height: 16),

            // Location
            _label('Location'),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(
                hintText: 'Enter location or drag pin on map',
                prefixIcon: Icon(Icons.location_on_outlined, size: 20),
                suffixIcon: Icon(Icons.my_location, color: AppTheme.primaryGreen, size: 20),
              ),
            ),
            const SizedBox(height: 8),
            // Maps Integration placeholder
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: AppTheme.greyLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.map_outlined, color: AppTheme.greyMid, size: 32),
                    SizedBox(height: 6),
                    Text(
                      'Google Maps will load here',
                      style: TextStyle(fontSize: 12, color: AppTheme.greyMid),
                    ),
                    Text(
                      '// TODO: Integrate google_maps_flutter plugin',
                      style: TextStyle(fontSize: 10, color: AppTheme.greyMid),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            CustomButton(
              label: 'Submit Report',
              onPressed: _submitReport,
              isLoading: _isLoading,
              icon: Icons.send,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Evidence',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Image Upload
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    // TODO: Integrate image_picker to pick from gallery/camera
                    // TODO: Upload to Firebase Storage and get download URL
                    // TODO: Run OCR via Google Cloud Vision API for auto-fill
                    setState(() => _hasImage = !_hasImage);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 90,
                    decoration: BoxDecoration(
                      color: _hasImage ? AppTheme.surfaceGreen : AppTheme.greyLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _hasImage ? AppTheme.primaryGreen : const Color(0xFFE5E7EB),
                        width: _hasImage ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _hasImage ? Icons.check_circle : Icons.add_photo_alternate_outlined,
                          color: _hasImage ? AppTheme.primaryGreen : AppTheme.greyMid,
                          size: 28,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _hasImage ? 'Photo Added' : 'Upload Photo',
                          style: TextStyle(
                            fontSize: 12,
                            color: _hasImage ? AppTheme.primaryGreen : AppTheme.greyMid,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Voice Note Upload
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    // TODO: Integrate audio recording and upload to Firebase Storage
                    setState(() => _hasVoiceNote = !_hasVoiceNote);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 90,
                    decoration: BoxDecoration(
                      color: _hasVoiceNote ? AppTheme.surfaceGreen : AppTheme.greyLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _hasVoiceNote ? AppTheme.primaryGreen : const Color(0xFFE5E7EB),
                        width: _hasVoiceNote ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _hasVoiceNote ? Icons.check_circle : Icons.mic_outlined,
                          color: _hasVoiceNote ? AppTheme.primaryGreen : AppTheme.greyMid,
                          size: 28,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _hasVoiceNote ? 'Voice Added' : 'Voice Note',
                          style: TextStyle(
                            fontSize: 12,
                            color: _hasVoiceNote ? AppTheme.primaryGreen : AppTheme.greyMid,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _categories.entries.map((e) {
        final isSelected = _selectedCategory == e.key;
        return GestureDetector(
          onTap: () => setState(() => _selectedCategory = e.key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryGreen : AppTheme.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? AppTheme.primaryGreen : const Color(0xFFE5E7EB),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppUtils.getCategoryIcon(e.key),
                  size: 14,
                  color: isSelected ? AppTheme.white : AppTheme.greyDark,
                ),
                const SizedBox(width: 6),
                Text(
                  e.value,
                  style: TextStyle(
                    fontSize: 13,
                    color: isSelected ? AppTheme.white : AppTheme.greyDark,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildUrgencySelector() {
    final urgencies = [
      (UrgencyLevel.low, 'Low', AppTheme.urgencyLow),
      (UrgencyLevel.medium, 'Medium', AppTheme.urgencyMedium),
      (UrgencyLevel.high, 'High', AppTheme.urgencyHigh),
      (UrgencyLevel.critical, 'Critical', AppTheme.urgencyCritical),
    ];

    return Row(
      children: urgencies.map((u) {
        final isSelected = _selectedUrgency == u.$1;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedUrgency = u.$1),
            child: Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? u.$3.withOpacity(0.12) : AppTheme.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? u.$3 : const Color(0xFFE5E7EB),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    height: 10,
                    width: 10,
                    decoration: BoxDecoration(
                      color: u.$3,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    u.$2,
                    style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? u.$3 : AppTheme.greyDark,
                      fontWeight: FontWeight.w600,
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

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.greyDark,
        ),
      ),
    );
  }
}
