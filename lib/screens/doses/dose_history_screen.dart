import '../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../../models/dose.dart';
import '../../services/firestore_service.dart';

class DoseHistoryScreen extends StatefulWidget {
  final String seniorId;
  final String seniorName;

  const DoseHistoryScreen({
    super.key,
    required this.seniorId,
    required this.seniorName,
  });

  @override
  State<DoseHistoryScreen> createState() => _DoseHistoryScreenState();
}

class _DoseHistoryScreenState extends State<DoseHistoryScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context);
  final FirestoreService _firestoreService = FirestoreService();

  static const Duration _manilaOffset = Duration(hours: 8);

  late final Stream<List<Dose>> _doseStream;

  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();

    final today = _manilaTime(DateTime.now());

    _selectedDate = DateTime(today.year, today.month, today.day);

    _doseStream = _firestoreService.watchDoses(widget.seniorId);
  }

  DateTime _manilaTime(DateTime date) {
    return date.toUtc().add(_manilaOffset);
  }

  bool _isSelectedDate(DateTime scheduledAt) {
    final date = _manilaTime(scheduledAt);

    return date.year == _selectedDate.year &&
        date.month == _selectedDate.month &&
        date.day == _selectedDate.day;
  }

  String _formatTime(DateTime date) {
    final manila = _manilaTime(date);

    final hour = manila.hour % 12 == 0 ? 12 : manila.hour % 12;

    final minute = manila.minute.toString().padLeft(2, '0');

    final period = manila.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  String _formatDate(DateTime date) {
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

    return '${months[date.month - 1]} '
        '${date.day}, ${date.year}';
  }

  Future<void> _selectDate() async {
    final now = _manilaTime(DateTime.now());

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year, now.month, now.day),
    );

    if (picked == null || !mounted) return;

    setState(() {
      _selectedDate = DateTime(picked.year, picked.month, picked.day);
    });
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
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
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
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _doseCard(Dose dose) {
    final color = _statusColor(dose.status);

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                    _statusIcon(dose.status),
                    size: 16,
                    color: color,
                  ),
                  label: Text(_statusLabel(dose.status)),
                  backgroundColor: color.withValues(alpha: 0.10),
                  side: BorderSide.none,
                ),
              ],
            ),

            if (dose.doseNote != null && dose.doseNote!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(dose.doseNote!),
            ],

            if (dose.isTaken && dose.takenAt != null) ...[
              const SizedBox(height: 12),
              Text(
                _l10n.doseRecordedTaken(
                  _formatDate(_manilaTime(dose.takenAt!)),
                  _formatTime(dose.takenAt!),
                ),
                style: const TextStyle(color: Colors.green, fontSize: 12),
              ),
            ],

            if (dose.isSkipped && dose.skippedAt != null) ...[
              const SizedBox(height: 12),
              Text(
                _l10n.doseRecordedSkipped(
                  _formatDate(_manilaTime(dose.skippedAt!)),
                  _formatTime(dose.skippedAt!),
                ),
                style: const TextStyle(color: Colors.orange, fontSize: 12),
              ),
            ],

            if (dose.isSkipped &&
                dose.skipReason != null &&
                dose.skipReason!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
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
        title: Text(_l10n.doseUi022),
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
                  _l10n.doseMsg13(snapshot.error.toString()),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final selectedDoses =
              snapshot.data!
                  .where((dose) => _isSelectedDate(dose.scheduledAt))
                  .toList()
                ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

          final total = selectedDoses.length;

          final taken = selectedDoses.where((dose) => dose.isTaken).length;

          final skipped = selectedDoses.where((dose) => dose.isSkipped).length;

          final pending = selectedDoses.where((dose) => dose.isPending).length;

          final missed = selectedDoses.where((dose) => dose.isMissed).length;

          final takenPercentage = total == 0 ? 0.0 : (taken / total) * 100;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                _l10n.doseMsg08(widget.seniorName),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _l10n.doseUi023,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),

              // Date picker
              OutlinedButton.icon(
                onPressed: _selectDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(_formatDate(_selectedDate)),
              ),

              const SizedBox(height: 20),

              // Summary cards
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: 125,
                children: [
                  _summaryCard(
                    label: _l10n.doseUi013,
                    count: total,
                    color: const Color(0xFF0F766E),
                    icon: Icons.calendar_today_outlined,
                  ),
                  _summaryCard(
                    label: _l10n.doseUi000,
                    count: taken,
                    color: Colors.green,
                    icon: Icons.check_circle_outline,
                  ),
                  _summaryCard(
                    label: _l10n.doseUi001,
                    count: skipped,
                    color: Colors.orange,
                    icon: Icons.remove_circle_outline,
                  ),
                  _summaryCard(
                    label: _l10n.doseUi003,
                    count: pending,
                    color: Colors.blueGrey,
                    icon: Icons.schedule,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Taken percentage
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _l10n.doseUi024,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '${takenPercentage.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F766E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: total == 0 ? 0 : taken / total,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                      backgroundColor: const Color(0xFFE5E7EB),
                      color: const Color(0xFF0F766E),
                    ),
                    if (missed > 0) ...[
                      const SizedBox(height: 8),
                      Text(
                        _l10n.doseMsg09(missed.toString()),
                        style: const TextStyle(fontSize: 12, color: Colors.red),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Text(
                _l10n.doseMsg10(total.toString()),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (selectedDoses.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.history_outlined,
                        size: 44,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 12),
                      Text(_l10n.doseUi025, textAlign: TextAlign.center),
                    ],
                  ),
                )
              else
                ...selectedDoses.map(_doseCard),
            ],
          );
        },
      ),
    );
  }
}
