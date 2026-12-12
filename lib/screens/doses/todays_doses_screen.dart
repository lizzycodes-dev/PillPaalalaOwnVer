import 'package:flutter/foundation.dart';

import '../../services/dose_notification_sync_service.dart';
import '../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../../models/dose.dart';
import '../../services/firestore_service.dart';

class TodaysDosesScreen extends StatefulWidget {
  final String seniorId;
  final String seniorName;
  final bool readOnly;
  final bool seniorMode;
  final String? alarmDoseId;

  const TodaysDosesScreen({
    super.key,
    required this.seniorId,
    required this.seniorName,
    this.readOnly = false,
    this.seniorMode = false,
    this.alarmDoseId,
  });

  @override
  State<TodaysDosesScreen> createState() => _TodaysDosesScreenState();
}

class _TodaysDosesScreenState extends State<TodaysDosesScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context);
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

    final weekdays = [
      _l10n.doseUi043,
      _l10n.doseUi044,
      _l10n.doseUi045,
      _l10n.doseUi046,
      _l10n.doseUi047,
      _l10n.doseUi048,
      _l10n.doseUi049,
    ];

    final months = [
      _l10n.doseUi050,
      _l10n.doseUi051,
      _l10n.doseUi052,
      _l10n.doseUi053,
      _l10n.doseUi054,
      _l10n.doseUi055,
      _l10n.doseUi056,
      _l10n.doseUi057,
      _l10n.doseUi058,
      _l10n.doseUi059,
      _l10n.doseUi060,
      _l10n.doseUi061,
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
        return _l10n.doseUi000;
      case 'skipped':
        return _l10n.doseUi001;
      case 'missed':
        return _l10n.doseUi002;
      default:
        return _l10n.doseUi003;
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
          title: Text(_l10n.doseUi005),
          content: Text(_l10n.doseMsg00(dose.medicineName)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(_l10n.doseUi006),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: Text(_l10n.doseUi007),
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
        SnackBar(content: Text(_l10n.doseMsg01(dose.medicineName))),
      );
      if (widget.alarmDoseId != null && mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.doseMsg15(e.toString()))));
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
        SnackBar(content: Text(_l10n.doseMsg02(dose.medicineName))),
      );
      if (widget.alarmDoseId != null && mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.doseMsg16(e.toString()))));
    } finally {
      if (mounted) {
        setState(() {
          _updatingDoseIds.remove(dose.id);
        });
      }
    }
  }

  Future<void> _snooze(Dose dose) async {
    if (widget.readOnly ||
        !widget.seniorMode ||
        !dose.isPending ||
        _updatingDoseIds.contains(dose.id)) {
      return;
    }
    setState(() => _updatingDoseIds.add(dose.id));
    final lang = Localizations.localeOf(context).languageCode;
    try {
      final settings = await _firestoreService
          .watchReminderSettings(widget.seniorId)
          .first;
      if (!settings.enabled) throw StateError('Reminders disabled');
      final doses = await _firestoreService.watchDoses(widget.seniorId).first;
      final current = doses.where(
        (d) =>
            d.id == dose.id && d.isPending && d.scheduledAt == dose.scheduledAt,
      );
      if (current.isEmpty) throw StateError('Dose unavailable');
      await DoseNotificationSyncService.instance.snooze(
        widget.seniorId,
        current.first,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(switch (lang) {
            'fil' => 'Ipapaalala muli pagkalipas ng 10 minuto.',
            'ceb' => 'Pahinumdoman ka pag-usab human sa 10 minutos.',
            _ => 'Reminder scheduled again in 10 minutes.',
          }),
        ),
      );
      if (widget.alarmDoseId != null && mounted) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(switch (lang) {
            'fil' => 'Hindi maipagpaliban ang paalala.',
            'ceb' => 'Dili ma-postpone ang pahinumdom.',
            _ => 'Unable to snooze reminder.',
          }),
        ),
      );
    } finally {
      if (mounted) setState(() => _updatingDoseIds.remove(dose.id));
    }
  }

  Widget _alarmView(List<Dose> doses) {
    final lang = Localizations.localeOf(context).languageCode;
    final matches = doses.where((d) => d.id == widget.alarmDoseId);
    final dose = matches.isEmpty ? null : matches.first;
    final heading = switch (lang) {
      'fil' => 'Oras na para sa iyong gamot!',
      'ceb' => 'Oras na sa imong tambal!',
      _ => 'Time to take your medicine!',
    };
    final unavailable = switch (lang) {
      'fil' => 'Wala nang nakabinbing dosis na ito.',
      'ceb' => 'Wala nay pending nga dosis niini.',
      _ => 'This dose is no longer pending.',
    };
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Icon(Icons.alarm, size: 84, color: Color(0xFF0F766E)),
        const SizedBox(height: 20),
        Text(
          heading,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        if (dose != null && dose.isPending)
          _doseCard(dose)
        else
          Text(
            unavailable,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20),
          ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
          child: Text(_l10n.close),
        ),
      ],
    );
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
                    overdue ? _l10n.doseUi004 : _statusLabel(displayStatus),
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
                      widget.seniorMode ? _l10n.doseUi008 : _l10n.doseUi000,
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
                      widget.seniorMode ? _l10n.doseUi009 : _l10n.doseUi010,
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
                        if (widget.seniorMode &&
                            !kIsWeb &&
                            defaultTargetPlatform == TargetPlatform.android &&
                            (widget.alarmDoseId != null || dose.isOverdue)) ...[
                          OutlinedButton.icon(
                            onPressed: isUpdating ? null : () => _snooze(dose),
                            icon: const Icon(Icons.snooze),
                            label: Text(switch (Localizations.localeOf(context)
                                .languageCode) {
                              'fil' => 'Ipagpaliban ng 10 minuto',
                              'ceb' => 'I-postpone og 10 minutos',
                              _ => 'Snooze 10 Minutes',
                            }),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 56),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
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
                _l10n.doseMsg03(_formatTime(dose.takenAt!)),
                style: const TextStyle(color: Colors.green, fontSize: 12),
              ),
            ],

            // Skipped reason
            if (dose.status == 'skipped' &&
                dose.skipReason != null &&
                dose.skipReason!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                _l10n.doseMsg04(dose.skipReason!),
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
        title: Text(
          widget.alarmDoseId == null ? _l10n.doseUi011 : 'PillPaalala',
        ),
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
                  _l10n.doseMsg12(snapshot.error.toString()),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (widget.alarmDoseId != null) {
            return _alarmView(snapshot.data!);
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
                _l10n.doseMsg05(widget.seniorName),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              if (widget.readOnly) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: Color(0xFF0F766E),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _l10n.doseUi012,
                        style: const TextStyle(color: Color(0xFF0F766E)),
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
                    label: _l10n.doseUi013,
                    count: todayDoses.length,
                    icon: Icons.calendar_today_outlined,
                    color: const Color(0xFF0F766E),
                  ),
                  const SizedBox(width: 10),
                  _summaryCard(
                    label: _l10n.doseUi000,
                    count: takenCount,
                    icon: Icons.check_circle_outline,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 10),
                  _summaryCard(
                    label: _l10n.doseUi003,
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
                          _l10n.doseMsg06(overdueCount.toString()),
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

              Text(
                _l10n.doseUi014,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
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
                      Text(_l10n.doseUi015, textAlign: TextAlign.center),
                      const SizedBox(height: 6),
                      Text(
                        widget.readOnly || widget.seniorMode
                            ? _l10n.doseUi016
                            : _l10n.doseUi017,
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
  AppLocalizations get _l10n => AppLocalizations.of(context);
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_l10n.doseUi018),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_l10n.doseMsg07(widget.medicineName)),
            const SizedBox(height: 16),
            TextField(
              controller: _reasonController,
              maxLength: 200,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: _l10n.doseUi019,
                hintText: _l10n.doseUi020,
                border: const OutlineInputBorder(),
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
          child: Text(_l10n.doseUi006),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(context, _reasonController.text.trim());
          },
          child: Text(_l10n.doseUi021),
        ),
      ],
    );
  }
}
