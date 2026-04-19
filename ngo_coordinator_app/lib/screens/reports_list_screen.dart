// Reports List Screen — with real search + filters from AppState
import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import '../widgets/widgets.dart';
import 'report_detail_screen.dart';

class ReportsListScreen extends StatefulWidget {
  const ReportsListScreen({super.key});
  @override
  State<ReportsListScreen> createState() => _ReportsListScreenState();
}

class _ReportsListScreenState extends State<ReportsListScreen>
    with AppStateConsumer<ReportsListScreen> {
  final _searchCtrl = TextEditingController();
  String _urgency  = 'All';
  String _category = 'All';
  bool   _showSearch = false;

  final _urgencies   = ['All', 'Critical', 'High', 'Medium', 'Low'];
  final _categories  = ['All', 'Food', 'Medical', 'Flood Relief', 'Education', 'Shelter'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ReportModel> get _filtered {
    final q = _searchCtrl.text.toLowerCase();
    return AppState().reports.where((r) {
      final matchQ   = q.isEmpty || r.title.toLowerCase().contains(q) || r.location.toLowerCase().contains(q);
      final matchU   = _urgency  == 'All' || r.urgencyLabel == _urgency;
      final matchC   = _category == 'All' || r.categoryLabel == _category;
      return matchQ && matchU && matchC;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Reports'),
        backgroundColor: AppTheme.white,
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.search_off : Icons.search),
            onPressed: () => setState(() {
              _showSearch = !_showSearch;
              if (!_showSearch) _searchCtrl.clear();
            }),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppTheme.white,
            child: Column(children: [
              // Search bar
              if (_showSearch)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search by title or location…',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () => setState(() => _searchCtrl.clear()))
                          : null,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),

              // Urgency filter
              const SizedBox(height: 8),
              _filterRow(_urgencies, _urgency, (v) => setState(() => _urgency = v)),
              const SizedBox(height: 6),
              _filterRow(_categories, _category, (v) => setState(() => _category = v)),
              const SizedBox(height: 8),
            ]),
          ),

          // Count + clear
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(children: [
              Text('${filtered.length} report${filtered.length == 1 ? '' : 's'}',
                  style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
              const Spacer(),
              if (_urgency != 'All' || _category != 'All' || _searchCtrl.text.isNotEmpty)
                GestureDetector(
                  onTap: () => setState(() {
                    _urgency  = 'All';
                    _category = 'All';
                    _searchCtrl.clear();
                  }),
                  child: const Text('Clear filters',
                      style: TextStyle(fontSize: 12, color: AppTheme.primaryGreen, fontWeight: FontWeight.w600)),
                ),
            ]),
          ),

          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(
                    icon: Icons.article_outlined,
                    title: 'No reports found',
                    subtitle: 'Try adjusting your filters',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) => ReportCard(
                      report: filtered[i],
                      onTap: () => Navigator.push(context,
                          AppUtils.slideRoute(ReportDetailScreen(report: filtered[i]))),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterRow(List<String> items, String selected, ValueChanged<String> onSelect) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) => CustomChip(
          label: items[i],
          isSelected: selected == items[i],
          onTap: () => onSelect(items[i]),
        ),
      ),
    );
  }
}
