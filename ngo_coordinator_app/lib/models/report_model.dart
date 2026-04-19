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

// Dummy Reports for prototyping
final List<ReportModel> dummyReports = [
  ReportModel(
    id: 'r1',
    title: 'Flood victims need food supplies',
    description:
        'Around 50 families in Sector 7 have been displaced due to flooding and urgently need food and clean water.',
    category: ReportCategory.floodRelief,
    urgency: UrgencyLevel.critical,
    location: 'Sector 7, Mumbai',
    imageUrl: 'https://picsum.photos/seed/flood1/400/300',
    postedAt: DateTime.now().subtract(const Duration(hours: 2)),
    status: ReportStatus.verified,
    affectedPeople: 200,
    assignedVolunteerIds: ['v1', 'v2'],
    reportedById: 'v3',
    latitude: 19.0760,
    longitude: 72.8777,
  ),
  ReportModel(
    id: 'r2',
    title: 'Medical emergency at shelter camp',
    description:
        'Several elderly people at the Dharavi shelter camp showing symptoms of dehydration and require immediate medical attention.',
    category: ReportCategory.medical,
    urgency: UrgencyLevel.high,
    location: 'Dharavi, Mumbai',
    imageUrl: 'https://picsum.photos/seed/medical2/400/300',
    postedAt: DateTime.now().subtract(const Duration(hours: 5)),
    status: ReportStatus.inProgress,
    affectedPeople: 35,
    assignedVolunteerIds: ['v2'],
    reportedById: 'v1',
    latitude: 19.0412,
    longitude: 72.8543,
  ),
  ReportModel(
    id: 'r3',
    title: 'Children out of school for 3 weeks',
    description:
        'Over 80 children in the Govandi area have been unable to attend school due to lack of transportation and resources after recent floods.',
    category: ReportCategory.education,
    urgency: UrgencyLevel.medium,
    location: 'Govandi, Mumbai',
    imageUrl: 'https://picsum.photos/seed/edu3/400/300',
    postedAt: DateTime.now().subtract(const Duration(days: 1)),
    status: ReportStatus.pending,
    affectedPeople: 80,
    assignedVolunteerIds: [],
    reportedById: 'v1',
    latitude: 19.0725,
    longitude: 72.9294,
  ),
  ReportModel(
    id: 'r4',
    title: 'Temporary shelter needed urgently',
    description:
        'About 20 families near the river bank need temporary shelter as their homes are submerged.',
    category: ReportCategory.shelter,
    urgency: UrgencyLevel.critical,
    location: 'Bandra East, Mumbai',
    imageUrl: 'https://picsum.photos/seed/shelter4/400/300',
    postedAt: DateTime.now().subtract(const Duration(hours: 1)),
    status: ReportStatus.pending,
    affectedPeople: 120,
    assignedVolunteerIds: [],
    reportedById: 'v2',
    latitude: 19.0544,
    longitude: 72.8405,
  ),
  ReportModel(
    id: 'r5',
    title: 'Food distribution required at camp',
    description:
        'The NGO camp at Kurla needs volunteers to help distribute food packets to over 300 people.',
    category: ReportCategory.food,
    urgency: UrgencyLevel.low,
    location: 'Kurla, Mumbai',
    imageUrl: 'https://picsum.photos/seed/food5/400/300',
    postedAt: DateTime.now().subtract(const Duration(days: 2)),
    status: ReportStatus.resolved,
    affectedPeople: 300,
    assignedVolunteerIds: ['v1', 'v2', 'v3'],
    reportedById: 'v3',
    latitude: 19.0726,
    longitude: 72.8826,
  ),
];
