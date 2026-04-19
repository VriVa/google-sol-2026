import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SdgTrackerScreen extends StatelessWidget {
  const SdgTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('SDG Impact Tracker'),
        backgroundColor: AppTheme.white,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your Alignment with UN Goals', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  const Text('Discover how your local actions contribute to global sustainable development.', style: TextStyle(color: AppTheme.textSecondary)),
                  const SizedBox(height: 24),
                  
                  _buildSdgCard(
                    title: 'SDG 2: Zero Hunger',
                    description: 'Food distribution and hunger relief efforts.',
                    color: const Color(0xFFDDA63A),
                    progress: 0.8,
                    count: 450,
                  ),
                  _buildSdgCard(
                    title: 'SDG 3: Good Health',
                    description: 'Medical camps and health kit distribution.',
                    color: const Color(0xFF4C9F38),
                    progress: 0.6,
                    count: 120,
                  ),
                  _buildSdgCard(
                    title: 'SDG 4: Quality Education',
                    description: 'Teaching sessions and school supplies.',
                    color: const Color(0xFFC5192D),
                    progress: 0.4,
                    count: 45,
                  ),
                  _buildSdgCard(
                    title: 'SDG 10: Reduced Inequalities',
                    description: 'Community support and inclusion programs.',
                    color: const Color(0xFFDD1367),
                    progress: 0.3,
                    count: 12,
                  ),
                  _buildSdgCard(
                    title: 'SDG 11: Sustainable Cities',
                    description: 'Clean-up drives and community infra.',
                    color: const Color(0xFFFD6925),
                    progress: 0.7,
                    count: 34,
                  ),
                  _buildSdgCard(
                    title: 'SDG 13: Climate Action',
                    description: 'Tree plantation and eco-awareness.',
                    color: const Color(0xFF3F7E44),
                    progress: 0.5,
                    count: 10,
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSdgCard({
    required String title,
    required String description,
    required Color color,
    required double progress,
    required int count,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.public, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16)),
                    Text(description, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              Text('$count', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 24)),
              const SizedBox(width: 4),
              const Text('impacts', style: TextStyle(color: AppTheme.greyMid, fontSize: 10)),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppTheme.greyLight,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
