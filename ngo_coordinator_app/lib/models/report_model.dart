// Model: ReportModel
// Firebase Integration: Store reports in Firestore 'reports' collection
// OCR Integration: Use Google Cloud Vision API to extract text from uploaded images
// AI Integration: Use Gemini/OpenAI to auto-categorize reports based on description

import 'sync_model.dart';

enum ReportCategory { food, medical, floodRelief, education, shelter }

enum UrgencyLevel { low, medium, high, critical }

enum ReportStatus { pending, verified, inProgress, resolved }

class ReportModel {
  final String id;
  final String title;
  final String description;
  final ReportCategory category;
  final UrgencyLevel urgency;
  final String location;
  final String? imageUrl;
  final String? voiceNoteUrl;
  final DateTime postedAt;
  final ReportStatus status;
  final int affectedPeople;
  final List<String> assignedVolunteerIds;
  final String reportedById;
  final double? latitude;
  final double? longitude;
  final SyncStatus syncStatus;

  const ReportModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.urgency,
    required this.location,
    this.imageUrl,
    this.voiceNoteUrl,
    required this.postedAt,
    required this.status,
    required this.affectedPeople,
    required this.assignedVolunteerIds,
    required this.reportedById,
    this.latitude,
    this.longitude,
    this.syncStatus = SyncStatus.synced,
  });

  ReportModel copyWith({
    String? id,
    String? title,
    String? description,
    ReportCategory? category,
    UrgencyLevel? urgency,
    String? location,
    String? imageUrl,
    String? voiceNoteUrl,
    DateTime? postedAt,
    ReportStatus? status,
    int? affectedPeople,
    List<String>? assignedVolunteerIds,
    String? reportedById,
    double? latitude,
    double? longitude,
    SyncStatus? syncStatus,
  }) {
    return ReportModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      urgency: urgency ?? this.urgency,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      voiceNoteUrl: voiceNoteUrl ?? this.voiceNoteUrl,
      postedAt: postedAt ?? this.postedAt,
      status: status ?? this.status,
      affectedPeople: affectedPeople ?? this.affectedPeople,
      assignedVolunteerIds: assignedVolunteerIds ?? this.assignedVolunteerIds,
      reportedById: reportedById ?? this.reportedById,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  String get categoryLabel {
    switch (category) {
      case ReportCategory.food:
        return 'Food';
      case ReportCategory.medical:
        return 'Medical';
      case ReportCategory.floodRelief:
        return 'Flood Relief';
      case ReportCategory.education:
        return 'Education';
      case ReportCategory.shelter:
        return 'Shelter';
    }
  }

  String get urgencyLabel {
    switch (urgency) {
      case UrgencyLevel.low:
        return 'Low';
      case UrgencyLevel.medium:
        return 'Medium';
      case UrgencyLevel.high:
        return 'High';
      case UrgencyLevel.critical:
        return 'Critical';
    }
  }
}
