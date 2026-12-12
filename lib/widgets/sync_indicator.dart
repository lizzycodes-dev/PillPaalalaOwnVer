import '../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/sync_status.dart';
import '../providers/sync_provider.dart';

class SyncIndicator extends StatelessWidget {
  const SyncIndicator({super.key});

  String _localizedLabel(AppLocalizations l10n, SyncStatus status) {
    switch (status) {
      case SyncStatus.checking:
        return l10n.syncChecking;
      case SyncStatus.synced:
        return l10n.syncSynced;
      case SyncStatus.syncing:
        return l10n.syncSyncing;
      case SyncStatus.cached:
        return l10n.syncCached;
      case SyncStatus.error:
        return l10n.syncError;
    }
  }

  String _localizedDescription(AppLocalizations l10n, SyncStatus status) {
    switch (status) {
      case SyncStatus.checking:
        return l10n.syncCheckingDescription;
      case SyncStatus.synced:
        return l10n.syncSyncedDescription;
      case SyncStatus.syncing:
        return l10n.syncSyncingDescription;
      case SyncStatus.cached:
        return l10n.syncCachedDescription;
      case SyncStatus.error:
        return l10n.syncErrorDescription;
    }
  }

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
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<SyncProvider>();
    final status = provider.status;
    final color = _getColor(status);

    return IconButton(
      tooltip: _localizedLabel(l10n, status),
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
              final l10n = AppLocalizations.of(context);
              final status = sync.status;
              final color = _getColor(status);

              return AlertDialog(
                icon: Icon(_getIcon(status), size: 48, color: color),
                title: Text(
                  _localizedLabel(l10n, status),
                  textAlign: TextAlign.center,
                ),
                content: Text(
                  _localizedDescription(l10n, status),
                  textAlign: TextAlign.center,
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      sync.retry();
                    },
                    child: Text(l10n.refreshStatus),
                  ),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    child: Text(l10n.close),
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
