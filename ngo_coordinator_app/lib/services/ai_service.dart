import 'dart:math';

import '../models/user_model.dart';
import 'app_state.dart';

class AIService {
  static final AIService _instance = AIService._internal();
  factory AIService() => _instance;
  AIService._internal();

  Future<String?> classifyReportFromImage(List<int> imageBytes) async {
    await Future.delayed(const Duration(milliseconds: 250));

    if (imageBytes.isEmpty) return 'food';

    final signal = imageBytes.take(30).fold<int>(0, (acc, b) => acc + b) % 5;
    const categories = [
      'food',
      'medical',
      'floodRelief',
      'education',
      'shelter',
    ];
    return categories[signal];
  }

  Future<String?> suggestUrgencyFromText(String description) async {
    await Future.delayed(const Duration(milliseconds: 180));
    final text = description.toLowerCase();

    final criticalWords = [
      'urgent',
      'critical',
      'immediate',
      'injury',
      'flood',
      'disaster',
    ];
    final highWords = [
      'shortage',
      'emergency',
      'medical',
      'shelter',
      'children',
    ];
    final mediumWords = ['need', 'support', 'help', 'distribution'];

    final criticalHits = criticalWords.where(text.contains).length;
    final highHits = highWords.where(text.contains).length;
    final mediumHits = mediumWords.where(text.contains).length;

    if (criticalHits >= 2) return 'critical';
    if (criticalHits == 1 || highHits >= 2) return 'high';
    if (highHits == 1 || mediumHits >= 2) return 'medium';
    return 'low';
  }

  Future<List<String>> matchVolunteersToTask({
    required String taskId,
    required List<String> requiredSkills,
    required double taskLat,
    required double taskLng,
  }) async {
    await Future.delayed(const Duration(milliseconds: 220));

    final ranked =
        [...AppState().users.where((user) => user.role == UserRole.volunteer)]
          ..sort((a, b) {
            final aScore = _volunteerScore(
              volunteer: a,
              requiredSkills: requiredSkills,
              taskLat: taskLat,
              taskLng: taskLng,
            );
            final bScore = _volunteerScore(
              volunteer: b,
              requiredSkills: requiredSkills,
              taskLat: taskLat,
              taskLng: taskLng,
            );
            return bScore.compareTo(aScore);
          });

    return ranked.map((v) => v.id).toList();
  }

  Future<String?> extractTextFromImage(List<int> imageBytes) async {
    await Future.delayed(const Duration(milliseconds: 240));

    if (imageBytes.isEmpty) return null;

    final pseudoConfidence = (imageBytes.length % 97) / 100;
    if (pseudoConfidence < 0.2) {
      return 'Auto-extracted: Need support for families in local area. Please verify details.';
    }
    return 'Auto-extracted: Urgent community issue detected. Affected families require food, water, and medical support.';
  }

  int _volunteerScore({
    required UserModel volunteer,
    required List<String> requiredSkills,
    required double taskLat,
    required double taskLng,
  }) {
    final normalizedSkills = volunteer.skills
        .map((s) => s.toLowerCase())
        .toSet();
    final normalizedReq = requiredSkills.map((s) => s.toLowerCase()).toList();

    final skillHits = normalizedReq
        .where((s) => normalizedSkills.contains(s))
        .length;
    final availabilityBoost = switch (volunteer.availability.toLowerCase()) {
      'full time' => 25,
      'weekends' => 15,
      _ => 8,
    };

    final distancePenalty = _distancePenalty(
      volunteerLat: volunteer.latitude,
      volunteerLng: volunteer.longitude,
      taskLat: taskLat,
      taskLng: taskLng,
    );

    return volunteer.volunteerScore +
        (skillHits * 80) +
        availabilityBoost -
        distancePenalty;
  }

  int _distancePenalty({
    required double? volunteerLat,
    required double? volunteerLng,
    required double taskLat,
    required double taskLng,
  }) {
    if (volunteerLat == null || volunteerLng == null) {
      return 120;
    }

    final km = _distanceKm(volunteerLat, volunteerLng, taskLat, taskLng);
    if (km <= 3) return 0;
    if (km <= 8) return 20;
    if (km <= 15) return 55;
    return 120;
  }

  double _distanceKm(double lat1, double lng1, double lat2, double lng2) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLng = _degToRad(lng2 - lng1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusKm * c;
  }

  double _degToRad(double degrees) => degrees * (pi / 180);
}
