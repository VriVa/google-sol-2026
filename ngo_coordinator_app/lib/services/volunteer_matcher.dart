// Volunteer Matcher — local scoring algorithm, no ML needed
// Scores volunteers against a report based on skills, languages, availability, and distance

import 'dart:math';

import '../models/user_model.dart';
import '../models/report_model.dart';

class VolunteerMatch {
  final UserModel volunteer;
  final int matchPercent; // 0–100
  final bool isBestMatch;
  final double distanceKm;
  final List<String> matchedSkills;
  final List<String> matchedLanguages;

  const VolunteerMatch({
    required this.volunteer,
    required this.matchPercent,
    required this.isBestMatch,
    required this.distanceKm,
    required this.matchedSkills,
    required this.matchedLanguages,
  });
}

class VolunteerMatcher {
  // Category → relevant skills map
  static const Map<String, List<String>> _categorySkills = {
    'food': ['Cooking', 'Logistics', 'Driving'],
    'medical': ['First Aid', 'Medical', 'Nursing', 'Counseling'],
    'floodRelief': ['Logistics', 'Driving', 'Construction', 'First Aid'],
    'education': ['Teaching', 'Counseling', 'Sign Language'],
    'shelter': ['Construction', 'Logistics', 'Driving'],
  };

  // Score one volunteer against a report
  static int _score(UserModel v, ReportModel r) {
    int score = 0;

    // 1. Skill match (0–40 pts)
    final needed = _categorySkills[r.category.name] ?? [];
    final matched = v.skills
        .where(
          (s) => needed.any((n) => s.toLowerCase().contains(n.toLowerCase())),
        )
        .toList();
    score += (matched.length / (needed.isEmpty ? 1 : needed.length) * 40)
        .round();

    // 2. Volunteer score bonus (0–20 pts)
    score += (v.volunteerScore / 1200 * 20).round().clamp(0, 20);

    // 3. Availability (0–20 pts)
    if (v.availability == 'Full Time')
      score += 20;
    else if (v.availability == 'Weekends')
      score += 12;
    else
      score += 8;

    // 4. Language diversity (0–10 pts)
    score += (v.languages.length * 3).clamp(0, 10);

    // 5. Tasks completed boost (0–10 pts)
    score += (v.tasksCompleted / 30 * 10).round().clamp(0, 10);

    return score.clamp(0, 100);
  }

  static List<String> _matchedSkills(UserModel v, ReportModel r) {
    final needed = _categorySkills[r.category.name] ?? [];
    return v.skills
        .where(
          (s) => needed.any((n) => s.toLowerCase().contains(n.toLowerCase())),
        )
        .toList();
  }

  static double _distanceKm({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRadians(double degree) => degree * (pi / 180);

  static double _resolveDistance(UserModel volunteer, ReportModel report) {
    final reportLat = report.latitude;
    final reportLng = report.longitude;
    final volunteerLat = volunteer.latitude;
    final volunteerLng = volunteer.longitude;

    if (reportLat == null ||
        reportLng == null ||
        volunteerLat == null ||
        volunteerLng == null) {
      return 999;
    }

    return _distanceKm(
      lat1: reportLat,
      lon1: reportLng,
      lat2: volunteerLat,
      lon2: volunteerLng,
    );
  }

  /// Returns top N volunteers sorted by match score
  static List<VolunteerMatch> match({
    required ReportModel report,
    required List<UserModel> volunteers,
    int topN = 3,
  }) {
    final scored = volunteers.map((v) {
      final pct = _score(v, report);
      final dist = _resolveDistance(v, report);
      return (v: v, pct: pct, dist: dist);
    }).toList()..sort((a, b) => b.pct.compareTo(a.pct));

    final top = scored.take(topN).toList();
    final best = top.isNotEmpty ? top.first.pct : 0;

    return top
        .map(
          (e) => VolunteerMatch(
            volunteer: e.v,
            matchPercent: e.pct,
            isBestMatch: e.pct == best,
            distanceKm: e.dist,
            matchedSkills: _matchedSkills(e.v, report),
            matchedLanguages: e.v.languages.take(2).toList(),
          ),
        )
        .toList();
  }
}
