import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sync_status.dart';
import '../providers/sync_provider.dart';

class SyncIndicator extends StatelessWidget {
  const SyncIndicator({super.key});

  IconData _getIcon(SyncStatus status) {
    switch (status) {
      case SyncStatus.checking:
        return Icons.cloud_queue;

      case SyncStatus.synced:
        return Icons.cloud_done_outlined;

      case SyncStatus.syncing:
        return Icons.sync;

      case SyncStatus.cached:
        return Icons.cloud_off_outlined;

      case SyncStatus.error:
        return Icons.error_outline;
    }
  }

  Color _getColor(SyncStatus status) {
    switch (status) {
      case SyncStatus.checking:
        return Colors.grey;

      case SyncStatus.synced:
        return const Color(0xFF16A34A);

      case SyncStatus.syncing:
        return const Color(0xFF2563EB);

      case SyncStatus.cached:
        return const Color(0xFFD97706);

      case SyncStatus.error:
        return const Color(0xFFDC2626);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SyncProvider>();
    final status = provider.status;
    final color = _getColor(status);

    return IconButton(
      tooltip: provider.statusLabel,
      onPressed: () => _showStatus(context, provider),
      icon: status == SyncStatus.checking || status == SyncStatus.syncing
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: color),
            )
          : Icon(_getIcon(status), color: color, size: 26),
    );
  }

  void _showStatus(BuildContext context, SyncProvider provider) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return ChangeNotifierProvider.value(
          value: provider,
          child: Consumer<SyncProvider>(
            builder: (context, sync, child) {
              final status = sync.status;
              final color = _getColor(status);

              return AlertDialog(
                icon: Icon(_getIcon(status), size: 48, color: color),
                title: Text(sync.statusLabel, textAlign: TextAlign.center),
                content: Text(
                  sync.statusDescription,
                  textAlign: TextAlign.center,
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      sync.retry();
                    },
                    child: const Text('Refresh Status'),
                  ),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: const Text('Close'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
