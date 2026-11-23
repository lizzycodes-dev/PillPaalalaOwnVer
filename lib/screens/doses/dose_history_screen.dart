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
                'Recorded taken: '
                '${_formatDate(_manilaTime(dose.takenAt!))} '
                'at ${_formatTime(dose.takenAt!)}',
                style: const TextStyle(color: Colors.green, fontSize: 12),
              ),
            ],

            if (dose.isSkipped && dose.skippedAt != null) ...[
              const SizedBox(height: 12),
              Text(
                'Recorded skipped: '
                '${_formatDate(_manilaTime(dose.skippedAt!))} '
                'at ${_formatTime(dose.skippedAt!)}',
                style: const TextStyle(color: Colors.orange, fontSize: 12),
              ),
            ],

            if (dose.isSkipped &&
                dose.skipReason != null &&
                dose.skipReason!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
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
        title: const Text('Dose History'),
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
                  'Unable to load dose history: '
                  '${snapshot.error}',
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
                "${widget.seniorName}'s "
                'Medication History',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Review daily medication records.',
                style: TextStyle(color: Colors.black54),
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
                childAspectRatio: 1.8,
                children: [
                  _summaryCard(
                    label: 'Scheduled',
                    count: total,
                    color: const Color(0xFF0F766E),
                    icon: Icons.calendar_today_outlined,
                  ),
                  _summaryCard(
                    label: 'Taken',
                    count: taken,
                    color: Colors.green,
                    icon: Icons.check_circle_outline,
                  ),
                  _summaryCard(
                    label: 'Skipped',
                    count: skipped,
                    color: Colors.orange,
                    icon: Icons.remove_circle_outline,
                  ),
                  _summaryCard(
                    label: 'Pending',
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
                        const Text(
                          'Recorded Taken Rate',
                          style: TextStyle(fontWeight: FontWeight.w600),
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
                        '$missed dose(s) marked missed',
                        style: const TextStyle(fontSize: 12, color: Colors.red),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'Medication Records ($total)',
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
                  child: const Column(
                    children: [
                      Icon(
                        Icons.history_outlined,
                        size: 44,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No dose records for this date.',
                        textAlign: TextAlign.center,
                      ),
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
