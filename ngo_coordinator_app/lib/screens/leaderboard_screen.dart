import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final backend = state.backend;

    // Get top volunteers from backend
    final topVolunteersFuture = backend.getTopVolunteers();

    final List<UserModel> sortedVolunteers =
        state.users.where((user) => user.role == UserRole.volunteer).toList()
          ..sort((a, b) => b.volunteerScore.compareTo(a.volunteerScore));

    final curUser = state.currentUser;
    final userRank = curUser == null
        ? 0
        : sortedVolunteers.indexWhere((user) => user.id == curUser.id) + 1;

    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Leaderboard'),
        backgroundColor: AppTheme.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
        },
        color: AppTheme.primaryGreen,
        child: CustomScrollView(
          slivers: [
            // Hero Highlight
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryGreenDark,
                      AppTheme.primaryGreenLight,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      color: Color(0xFFFFD700),
                      size: 48,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your Rank',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    Text(
                      '#$userRank',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _statBox(
                          'Score',
                          curUser?.volunteerScore.toString() ?? '0',
                        ),
                        const SizedBox(width: 12),
                        _statBox('Tasks', '24'),
                        const SizedBox(width: 12),
                        _statBox('Hours', '48h'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Top 3 volunteers viz (placeholder)
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Top Volunteers',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final v = sortedVolunteers[index];
                  return _buildLeaderboardCard(v, index + 1);
                }, childCount: sortedVolunteers.length),
              ),
            ),
            const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
          ],
        ),
      ),
    );
  }

  Widget _statBox(String label, String val) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            val,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardCard(UserModel v, int rank) {
    bool isTop3 = rank <= 3;
    Color rankColor = isTop3 ? const Color(0xFFFFD700) : AppTheme.greyMid;
    if (rank == 2) rankColor = const Color(0xFFC0C0C0);
    if (rank == 3) rankColor = const Color(0xFFCD7F32);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isTop3 ? rankColor.withOpacity(0.5) : const Color(0xFFE5E7EB),
        ),
        boxShadow: isTop3
            ? [BoxShadow(color: rankColor.withOpacity(0.1), blurRadius: 10)]
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '#$rank',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: rankColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: AppTheme.surfaceGreen,
            child: Text(
              v.name.substring(0, 1),
              style: const TextStyle(
                color: AppTheme.primaryGreen,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '${v.skills.length} skills • ${v.badges.length} badges',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.star, color: AppTheme.primaryGreen, size: 14),
                const SizedBox(width: 4),
                Text(
                  '${v.volunteerScore}',
                  style: const TextStyle(
                    color: AppTheme.primaryGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
