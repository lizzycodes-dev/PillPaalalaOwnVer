import 'package:flutter/material.dart';

import '../../models/dose.dart';
import '../../services/firestore_service.dart';

class TodaysDosesScreen extends StatefulWidget {
  final String seniorId;
  final String seniorName;
  final bool readOnly;
  final bool seniorMode;

  const TodaysDosesScreen({
    super.key,
    required this.seniorId,
    required this.seniorName,
    this.readOnly = false,
    this.seniorMode = false,
  });

  @override
  State<TodaysDosesScreen> createState() => _TodaysDosesScreenState();
}

class _TodaysDosesScreenState extends State<TodaysDosesScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  final Set<String> _updatingDoseIds = <String>{};

  late final Stream<List<Dose>> _doseStream;

  static const Duration _manilaOffset = Duration(hours: 8);

  @override
  void initState() {
    super.initState();

    _doseStream = _firestoreService.watchDoses(widget.seniorId);
  }

  DateTime _manilaTime(DateTime date) {
    return date.toUtc().add(_manilaOffset);
  }

  bool _isToday(DateTime date) {
    final now = _manilaTime(DateTime.now());
    final scheduled = _manilaTime(date);

    return now.year == scheduled.year &&
        now.month == scheduled.month &&
        now.day == scheduled.day;
  }

  String _formatTime(DateTime date) {
    final manila = _manilaTime(date);

    final hour = manila.hour % 12 == 0 ? 12 : manila.hour % 12;

    final minute = manila.minute.toString().padLeft(2, '0');

    final period = manila.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  String _todayLabel() {
    final today = _manilaTime(DateTime.now());

    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${weekdays[today.weekday - 1]}, '
        '${months[today.month - 1]} '
        '${today.day}, ${today.year}';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'taken':
        return Colors.green;
      case 'skipped':
        return Colors.orange;
      case 'missed':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'taken':
        return Icons.check_circle_outline;
      case 'skipped':
        return Icons.remove_circle_outline;
      case 'missed':
        return Icons.error_outline;
      default:
        return Icons.schedule;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'taken':
        return 'Taken';
      case 'skipped':
        return 'Skipped';
      case 'missed':
        return 'Missed';
      default:
        return 'Pending';
    }
  }

  Widget _summaryCard({
    required String label,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _markTaken(Dose dose) async {
    if (widget.readOnly ||
        _updatingDoseIds.contains(dose.id) ||
        !dose.isPending) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Medicine Taken'),
          content: Text(
            'Are you confirming that '
            '${dose.medicineName} was taken?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Confirm Taken'),
            ),
          ],
        );
      },
    );

    if (confirmed != true ||
        !mounted ||
        widget.readOnly ||
        _updatingDoseIds.contains(dose.id)) {
      return;
    }

    setState(() {
      _updatingDoseIds.add(dose.id);
    });

    try {
      await _firestoreService.markDoseTaken(
        seniorId: widget.seniorId,
        doseId: dose.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${dose.medicineName} marked as Taken.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to mark dose as Taken: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _updatingDoseIds.remove(dose.id);
        });
      }
    }
  }

  Future<void> _markSkipped(Dose dose) async {
    if (widget.readOnly ||
        _updatingDoseIds.contains(dose.id) ||
        !dose.isPending) {
      return;
    }

    // The dialog owns this controller and disposes it
    // when its widget is removed.
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return _SkipDoseDialog(medicineName: dose.medicineName);
      },
    );

    if (reason == null ||
        !mounted ||
        widget.readOnly ||
        _updatingDoseIds.contains(dose.id)) {
      return;
    }

    setState(() {
      _updatingDoseIds.add(dose.id);
    });

    try {
      await _firestoreService.markDoseSkipped(
        seniorId: widget.seniorId,
        doseId: dose.id,
        reason: reason.isEmpty ? null : reason,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${dose.medicineName} marked as Skipped.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to mark dose as Skipped: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _updatingDoseIds.remove(dose.id);
        });
      }
    }
  }

  Widget _doseCard(Dose dose) {
    final overdue = dose.isOverdue;

    final displayStatus = overdue ? 'overdue' : dose.status;

    final color = overdue ? Colors.deepOrange : _statusColor(dose.status);

    final isUpdating = _updatingDoseIds.contains(dose.id);

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Medicine information
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F766E).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.medication_outlined,
                    color: Color(0xFF0F766E),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dose.medicineName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatTime(dose.scheduledAt),
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                Chip(
                  avatar: Icon(
                    overdue
                        ? Icons.warning_amber_outlined
                        : _statusIcon(dose.status),
                    size: 16,
                    color: color,
                  ),
                  label: Text(
                    overdue ? 'Overdue' : _statusLabel(displayStatus),
                  ),
                  backgroundColor: color.withValues(alpha: 0.10),
                  side: BorderSide.none,
                ),
              ],
            ),

            // Medicine instructions
            if (dose.doseNote != null && dose.doseNote!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                dose.doseNote!,
                style: const TextStyle(color: Colors.black87),
              ),
            ],

            // Action buttons appear only for writable pending doses
            if (!widget.readOnly && dose.isPending) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),

              LayoutBuilder(
                builder: (context, constraints) {
                  final narrow =
                      constraints.maxWidth < 300 || widget.seniorMode;

                  final takenButton = FilledButton.icon(
                    onPressed: isUpdating ? null : () => _markTaken(dose),
                    icon: Icon(
                      Icons.check_circle_outline,
                      size: widget.seniorMode ? 28 : 24,
                    ),
                    label: Text(
                      widget.seniorMode ? 'I Took It' : 'Taken',
                      style: TextStyle(
                        fontSize: widget.seniorMode ? 24 : 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0F766E),
                      minimumSize: Size(0, widget.seniorMode ? 72 : 48),
                    ),
                  );

                  final skipButton = OutlinedButton.icon(
                    onPressed: isUpdating ? null : () => _markSkipped(dose),
                    icon: const Icon(Icons.remove_circle_outline),
                    label: Text(
                      widget.seniorMode ? 'Skip This Dose' : 'Skip',
                      style: TextStyle(fontSize: widget.seniorMode ? 18 : 14),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(0, widget.seniorMode ? 56 : 48),
                    ),
                  );

                  // Vertical layout for seniors and narrow screens.
                  if (narrow) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        takenButton,
                        const SizedBox(height: 8),
                        skipButton,
                      ],
                    );
                  }

                  // Horizontal layout for wider caregiver screens.
                  return Row(
                    children: [
                      Expanded(child: takenButton),
                      const SizedBox(width: 12),
                      Expanded(child: skipButton),
                    ],
                  );
                },
              ),

              if (isUpdating) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
            ],

            // Taken timestamp
            if (dose.status == 'taken' && dose.takenAt != null) ...[
              const SizedBox(height: 12),
              Text(
                'Recorded taken at '
                '${_formatTime(dose.takenAt!)}',
                style: const TextStyle(color: Colors.green, fontSize: 12),
              ),
            ],

            // Skipped reason
            if (dose.status == 'skipped' &&
                dose.skipReason != null &&
                dose.skipReason!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Reason: ${dose.skipReason}',
                style: const TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),
      appBar: AppBar(
        title: const Text("Today's Doses"),
        backgroundColor: const Color(0xFFF6F8F5),
      ),
      body: StreamBuilder<List<Dose>>(
        stream: _doseStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load doses: '
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final todayDoses =
              snapshot.data!
                  .where((dose) => _isToday(dose.scheduledAt))
                  .toList()
                ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

          final takenCount = todayDoses.where((dose) => dose.isTaken).length;

          final pendingCount = todayDoses
              .where((dose) => dose.isPending)
              .length;

          final overdueCount = todayDoses
              .where((dose) => dose.isOverdue)
              .length;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                "${widget.seniorName}'s Schedule",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              if (widget.readOnly) ...[
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: Color(0xFF0F766E),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Read-only access',
                        style: TextStyle(color: Color(0xFF0F766E)),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 6),

              Text(
                _todayLabel(),
                style: const TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  _summaryCard(
                    label: 'Scheduled',
                    count: todayDoses.length,
                    icon: Icons.calendar_today_outlined,
                    color: const Color(0xFF0F766E),
                  ),
                  const SizedBox(width: 10),
                  _summaryCard(
                    label: 'Taken',
                    count: takenCount,
                    icon: Icons.check_circle_outline,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 10),
                  _summaryCard(
                    label: 'Pending',
                    count: pendingCount,
                    icon: Icons.schedule,
                    color: Colors.orange,
                  ),
                ],
              ),

              if (overdueCount > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.deepOrange.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_outlined,
                        color: Colors.deepOrange,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '$overdueCount pending dose(s) are overdue.',
                          style: const TextStyle(
                            color: Colors.deepOrange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              const Text(
                'Scheduled Medicines',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              if (todayDoses.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.event_available_outlined,
                        size: 44,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No doses scheduled for today.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.readOnly || widget.seniorMode
                            ? 'Doses will appear here when scheduled by the caregiver.'
                            : 'Generate doses from the medicine schedule first.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...todayDoses.map(_doseCard),
            ],
          );
        },
      ),
    );
  }
}

class _SkipDoseDialog extends StatefulWidget {
  final String medicineName;

  const _SkipDoseDialog({required this.medicineName});

  @override
  State<_SkipDoseDialog> createState() => _SkipDoseDialogState();
}

class _SkipDoseDialogState extends State<_SkipDoseDialog> {
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Skip Medicine Dose'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Record ${widget.medicineName} '
              'as skipped?',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _reasonController,
              maxLength: 200,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                hintText: 'Enter a reason',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context, _reasonController.text.trim());
          },
          child: const Text('Confirm Skip'),
        ),
      ],
    );
  }
}
