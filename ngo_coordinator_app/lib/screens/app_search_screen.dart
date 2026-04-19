import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../models/report_model.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/app_utils.dart';
import 'task_detail_screen.dart';
import 'report_detail_screen.dart';

class AppSearchScreen extends StatefulWidget {
  const AppSearchScreen({super.key});

  @override
  State<AppSearchScreen> createState() => _AppSearchScreenState();
}

class _AppSearchScreenState extends State<AppSearchScreen> {
  String _query = '';
  final _ctrl = TextEditingController();

  List<TaskModel> get _taskMatches => _query.isEmpty ? [] : AppState().tasks.where((t) => t.title.toLowerCase().contains(_query.toLowerCase()) || t.description.toLowerCase().contains(_query.toLowerCase())).toList();
  List<ReportModel> get _reportMatches => _query.isEmpty ? [] : AppState().reports.where((r) => r.title.toLowerCase().contains(_query.toLowerCase()) || r.description.toLowerCase().contains(_query.toLowerCase())).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          onChanged: (val) => setState(() => _query = val),
          decoration: const InputDecoration(
            hintText: 'Search tasks, reports, info...',
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_query.isNotEmpty) IconButton(icon: const Icon(Icons.clear), onPressed: () { _ctrl.clear(); setState(() => _query=''); })
        ],
      ),
      body: _query.isEmpty
          ? const Center(child: Text('Type to search across the app', style: TextStyle(color: AppTheme.greyMid)))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_taskMatches.isNotEmpty) ...[
                  const Text('Tasks', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 8),
                  ..._taskMatches.map((t) => ListTile(
                    tileColor: AppTheme.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    leading: const Icon(Icons.assignment, color: AppTheme.primaryGreen),
                    title: Text(t.title),
                    onTap: () => Navigator.push(context, AppUtils.slideRoute(TaskDetailScreen(task: t))),
                  )),
                  const SizedBox(height: 16),
                ],
                if (_reportMatches.isNotEmpty) ...[
                  const Text('Reports', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 8),
                  ..._reportMatches.map((r) => ListTile(
                    tileColor: AppTheme.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    leading: const Icon(Icons.report, color: AppTheme.info),
                    title: Text(r.title),
                    onTap: () => Navigator.push(context, AppUtils.slideRoute(ReportDetailScreen(report: r))),
                  )),
                ],
                if (_taskMatches.isEmpty && _reportMatches.isEmpty)
                  const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No results found.', style: TextStyle(color: AppTheme.greyMid)))),
              ],
            ),
    );
  }
}
