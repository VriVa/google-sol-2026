import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/sync_model.dart';
import '../services/sync_service.dart';
import '../theme/app_theme.dart';

class SyncHistoryScreen extends StatelessWidget {
  const SyncHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Sync Queue Status'),
        backgroundColor: AppTheme.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListenableBuilder(
        listenable: SyncService(),
        builder: (context, _) {
          final svc = SyncService();
          final queue = svc.queue;
          
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Last Sync:', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                                Text(svc.lastSyncTime != null ? DateFormat('MMM d, hh:mm a').format(svc.lastSyncTime!) : 'Never',
                                  style: const TextStyle(fontWeight: FontWeight.w700)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _statBadge('Pending', svc.pendingCount, AppTheme.warning),
                                _statBadge('Failed', svc.failedCount, AppTheme.urgencyCritical),
                                _statBadge('Synced', svc.syncedCount, AppTheme.primaryGreen),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: svc.isOfflineMode ? null : () => svc.retrySync(),
                              icon: const Icon(Icons.sync, color: Colors.white),
                              label: const Text('Retry Failed Syncs', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: svc.isOfflineMode ? AppTheme.greyMid : AppTheme.primaryGreen,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text('Action Queue', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppTheme.primaryGreen)),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
              if (queue.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: Center(
                      child: Text('No actions in queue.', style: TextStyle(color: AppTheme.greyMid)),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = queue[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: ListTile(
                          leading: _buildStatusIcon(item.status),
                          title: Text(item.actionType.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          subtitle: Text(DateFormat('hh:mm a').format(item.createdAt), style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                          trailing: item.status == SyncStatus.failedSync && !svc.isOfflineMode
                            ? TextButton(
                                onPressed: () => svc.retrySync(),
                                child: const Text('Retry', style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.w700)),
                              )
                            : null,
                        ),
                      );
                    },
                    childCount: queue.length,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _statBadge(String label, int value, Color color) {
    return Column(
      children: [
        Text(value.toString(), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _buildStatusIcon(SyncStatus status) {
    switch (status) {
      case SyncStatus.synced:
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppTheme.primaryGreen.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.check_circle, color: AppTheme.primaryGreen, size: 20),
        );
      case SyncStatus.pendingSync:
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppTheme.warning.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.schedule, color: AppTheme.warning, size: 20),
        );
      case SyncStatus.failedSync:
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppTheme.urgencyCritical.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.error_outline, color: AppTheme.urgencyCritical, size: 20),
        );
    }
  }
}
