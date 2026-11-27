import 'package:flutter/material.dart';

import '../../models/dose.dart';
import '../../models/senior.dart';
import '../../services/firestore_service.dart';
import '../../services/membership_service.dart';
import '../doses/dose_history_screen.dart';
import '../doses/todays_doses_screen.dart';
import '../medicines/medicine_list_screen.dart';

class FamilyDashboardScreen extends StatefulWidget {
  final String seniorId;

  const FamilyDashboardScreen({super.key, required this.seniorId});

  @override
  State<FamilyDashboardScreen> createState() => _FamilyDashboardScreenState();
}

class _FamilyDashboardScreenState extends State<FamilyDashboardScreen> {
  final MembershipService _membershipService = MembershipService();

  final FirestoreService _firestoreService = FirestoreService();

  late final Stream<Senior?> _seniorStream;
  late final Stream<List<Dose>> _doseStream;

  static const Color _primaryColor = Color(0xFF0F766E);
  static const Color _backgroundColor = Color(0xFFF6F8F5);

  @override
  void initState() {
    super.initState();

    _seniorStream = _membershipService.watchSeniorById(widget.seniorId);

    _doseStream = _firestoreService.watchDoses(widget.seniorId);
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now().toUtc().add(const Duration(hours: 8));

    final scheduled = date.toUtc().add(const Duration(hours: 8));

    return now.year == scheduled.year &&
        now.month == scheduled.month &&
        now.day == scheduled.day;
  }

  Widget _summaryItem({
    required String label,
    required int count,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _medicationSummary() {
    return StreamBuilder<List<Dose>>(
      stream: _doseStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Unable to load medication summary.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final doses = snapshot.data!
            .where((dose) => _isToday(dose.scheduledAt))
            .toList();

        final total = doses.length;

        final taken = doses.where((dose) => dose.isTaken).length;

        final pending = doses.where((dose) => dose.isPending).length;

        final skipped = doses.where((dose) => dose.isSkipped).length;

        final missed = doses.where((dose) => dose.isMissed).length;

        final overdue = doses.where((dose) => dose.isOverdue).length;

        final progress = total == 0 ? 0.0 : taken / total;

        return Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Today's Medication Summary",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: _summaryItem(
                        label: 'Scheduled',
                        count: total,
                        color: _primaryColor,
                      ),
                    ),
                    Expanded(
                      child: _summaryItem(
                        label: 'Taken',
                        count: taken,
                        color: Colors.green,
                      ),
                    ),
                    Expanded(
                      child: _summaryItem(
                        label: 'Pending',
                        count: pending,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: _summaryItem(
                        label: 'Skipped',
                        count: skipped,
                        color: Colors.orange,
                      ),
                    ),
                    Expanded(
                      child: _summaryItem(
                        label: 'Missed',
                        count: missed,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  color: _primaryColor,
                  backgroundColor: const Color(0xFFE5E7EB),
                ),

                const SizedBox(height: 10),

                Text(
                  total == 0
                      ? 'No doses scheduled today.'
                      : '$taken of $total doses recorded as taken.',
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),

                if (overdue > 0) ...[
                  const SizedBox(height: 16),
                  Text(
                    '$overdue pending dose(s) are overdue.',
                    style: const TextStyle(
                      color: Colors.deepOrange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFD6EEE9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: _primaryColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text('Family Dashboard'),
        backgroundColor: _backgroundColor,
      ),
      body: StreamBuilder<Senior?>(
        stream: _seniorStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Unable to access this senior profile.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final senior = snapshot.data;

          if (senior == null || senior.archived) {
            return const Center(
              child: Text('This senior profile is unavailable.'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(0xFFD6EEE9),
                    child: Icon(
                      Icons.person_outline,
                      size: 32,
                      color: _primaryColor,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          senior.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 4),

                        const Text(
                          'Family access - Read only',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              _medicationSummary(),

              const SizedBox(height: 24),

              const Text(
                'Medication Information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              _actionCard(
                icon: Icons.medication_outlined,
                title: 'Medicines',
                subtitle: 'View medicines and schedules',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MedicineListScreen(
                        seniorId: senior.id,
                        seniorName: senior.name,
                        readOnly: true,
                      ),
                    ),
                  );
                },
              ),

              _actionCard(
                icon: Icons.calendar_today_outlined,
                title: "Today's Doses",
                subtitle: "Monitor today's medication status",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TodaysDosesScreen(
                        seniorId: senior.id,
                        seniorName: senior.name,
                        readOnly: true,
                      ),
                    ),
                  );
                },
              ),

              _actionCard(
                icon: Icons.history,
                title: 'Medication History',
                subtitle: 'Review previous medication records',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DoseHistoryScreen(
                        seniorId: senior.id,
                        seniorName: senior.name,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shield_outlined, color: Colors.grey, size: 18),

                  SizedBox(width: 8),

                  Flexible(
                    child: Text(
                      'You have read-only access to this profile.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
