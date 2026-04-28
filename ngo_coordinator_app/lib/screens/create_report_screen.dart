import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/ai_service.dart';
import '../services/app_state.dart';
import '../services/auth_service.dart';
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
  final _picker = ImagePicker();
  final _ai = AIService();

  bool _isLoading = false;
  bool _hasImage = false;
  bool _hasVoiceNote = false;
  XFile? _pickedImage;
  String? _ocrPreview;
  double? _selectedLatitude;
  double? _selectedLongitude;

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
    final currentUser = AuthService().currentUser;
    if (currentUser == null) {
      setState(() => _isLoading = false);
      AppUtils.showError(context, 'Please sign in before submitting a report.');
      return;
    }

    final suggestedUrgency = await _ai.suggestUrgencyFromText(
      _descController.text.trim(),
    );
    final selectedUrgency = _mapUrgency(suggestedUrgency) ?? _selectedUrgency;

    final report = ReportModel(
      id: 'r_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: _selectedCategory,
      urgency: selectedUrgency,
      location: _locationController.text.trim().isEmpty
          ? 'Unknown location'
          : _locationController.text.trim(),
      imageUrl: _pickedImage?.path,
      voiceNoteUrl: null,
      postedAt: DateTime.now(),
      status: ReportStatus.pending,
      affectedPeople: _extractAffectedPeople(_descController.text),
      assignedVolunteerIds: const [],
      reportedById: currentUser.id,
      latitude: _selectedLatitude ?? 19.07 + (Random().nextDouble() - 0.5) * 0.08,
      longitude: _selectedLongitude ?? 72.88 + (Random().nextDouble() - 0.5) * 0.08,
    );

    await AppState().addReport(report);

    if (mounted) {
      setState(() => _isLoading = false);
      AppUtils.showSuccess(context, 'Report submitted successfully!');
      Navigator.pop(context);
    }
  }

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    final extracted = await _ai.extractTextFromImage(bytes);
    final categoryName = await _ai.classifyReportFromImage(bytes);

    if (!mounted) return;
    setState(() {
      _pickedImage = file;
      _hasImage = true;
      _ocrPreview = extracted;
      final suggestedCategory = _mapCategory(categoryName);
      if (suggestedCategory != null) {
        _selectedCategory = suggestedCategory;
      }
      if ((_descController.text.trim().isEmpty) && extracted != null) {
        _descController.text = extracted;
      }
    });
  }

  ReportCategory? _mapCategory(String? category) {
    if (category == null) return null;
    return ReportCategory.values.firstWhere(
      (c) => c.name.toLowerCase() == category.toLowerCase(),
      orElse: () => _selectedCategory,
    );
  }

  UrgencyLevel? _mapUrgency(String? urgency) {
    if (urgency == null) return null;
    return UrgencyLevel.values.firstWhere(
      (u) => u.name.toLowerCase() == urgency.toLowerCase(),
      orElse: () => _selectedUrgency,
    );
  }

  int _extractAffectedPeople(String description) {
    final match = RegExp(r'\b(\d{1,4})\b').firstMatch(description);
    if (match == null) return 10;
    return int.tryParse(match.group(1) ?? '') ?? 10;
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
          TextButton(onPressed: _submitReport, child: const Text('Submit')),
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
                hintText:
                    'Describe the situation, number of people affected, and immediate needs...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 4),
            // AI auto-suggestion indicator
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.surfaceGreen.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 13,
                    color: AppTheme.primaryGreen,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'AI auto-suggests category and urgency on submit',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
            if (_ocrPreview != null) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.greyLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'OCR Preview: $_ocrPreview',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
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
            GestureDetector(
              onTap: _pickDemoLocation,
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: AppTheme.greyLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.map_outlined, color: AppTheme.greyMid, size: 32),
                      const SizedBox(height: 6),
                      Text(
                        _locationController.text.isEmpty
                            ? 'Tap to pick a demo location'
                            : _locationController.text,
                        style: const TextStyle(fontSize: 12, color: AppTheme.greyMid),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Uses preset locations for the demo',
                        style: TextStyle(fontSize: 10, color: AppTheme.greyMid),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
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
                  onTap: _pickImage,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 90,
                    decoration: BoxDecoration(
                      color: _hasImage
                          ? AppTheme.surfaceGreen
                          : AppTheme.greyLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _hasImage
                            ? AppTheme.primaryGreen
                            : const Color(0xFFE5E7EB),
                        width: _hasImage ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _hasImage
                              ? Icons.check_circle
                              : Icons.add_photo_alternate_outlined,
                          color: _hasImage
                              ? AppTheme.primaryGreen
                              : AppTheme.greyMid,
                          size: 28,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _hasImage ? 'Photo Added' : 'Upload Photo',
                          style: TextStyle(
                            fontSize: 12,
                            color: _hasImage
                                ? AppTheme.primaryGreen
                                : AppTheme.greyMid,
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
                    setState(() => _hasVoiceNote = !_hasVoiceNote);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 90,
                    decoration: BoxDecoration(
                      color: _hasVoiceNote
                          ? AppTheme.surfaceGreen
                          : AppTheme.greyLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _hasVoiceNote
                            ? AppTheme.primaryGreen
                            : const Color(0xFFE5E7EB),
                        width: _hasVoiceNote ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _hasVoiceNote
                              ? Icons.check_circle
                              : Icons.mic_outlined,
                          color: _hasVoiceNote
                              ? AppTheme.primaryGreen
                              : AppTheme.greyMid,
                          size: 28,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _hasVoiceNote ? 'Voice Added' : 'Voice Note',
                          style: TextStyle(
                            fontSize: 12,
                            color: _hasVoiceNote
                                ? AppTheme.primaryGreen
                                : AppTheme.greyMid,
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
                color: isSelected
                    ? AppTheme.primaryGreen
                    : const Color(0xFFE5E7EB),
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

  void _pickDemoLocation() {
    final options = [
      ('Ward 5, Downtown', 19.0732, 72.8841),
      ('West Side, Block C', 19.0618, 72.8647),
      ('North District', 19.0986, 72.9012),
      ('East Market School Zone', 19.0793, 72.9178),
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        itemCount: options.length + 1,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, index) {
          if (index == 0) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Pick a demo location',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            );
          }
          final option = options[index - 1];
          return ListTile(
            leading: const Icon(Icons.place_outlined, color: AppTheme.primaryGreen),
            title: Text(option.$1),
            subtitle: Text('${option.$2.toStringAsFixed(4)}, ${option.$3.toStringAsFixed(4)}'),
            onTap: () {
              setState(() {
                _locationController.text = option.$1;
                _selectedLatitude = option.$2;
                _selectedLongitude = option.$3;
              });
              Navigator.pop(ctx);
              AppUtils.showSuccess(context, 'Location selected: ${option.$1}');
            },
          );
        },
      ),
    );
  }
}
