import '../../l10n/app_localizations.dart';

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
  AppLocalizations get _l10n => AppLocalizations.of(context);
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
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(_l10n.inviteUi041, textAlign: TextAlign.center),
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
                Text(
                  _l10n.inviteUi042,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: _summaryItem(
                        label: _l10n.inviteUi043,
                        count: total,
                        color: _primaryColor,
                      ),
                    ),
                    Expanded(
                      child: _summaryItem(
                        label: _l10n.inviteUi044,
                        count: taken,
                        color: Colors.green,
                      ),
                    ),
                    Expanded(
                      child: _summaryItem(
                        label: _l10n.inviteUi045,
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
                        label: _l10n.inviteUi046,
                        count: skipped,
                        color: Colors.orange,
                      ),
                    ),
                    Expanded(
                      child: _summaryItem(
                        label: _l10n.inviteUi047,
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
                      ? _l10n.inviteUi048
                      : _l10n.inviteMsg03(taken.toString(), total.toString()),
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),

                if (overdue > 0) ...[
                  const SizedBox(height: 16),
                  Text(
                    _l10n.inviteMsg04(overdue.toString()),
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
        title: Text(_l10n.inviteUi049),
        backgroundColor: _backgroundColor,
      ),
      body: StreamBuilder<Senior?>(
        stream: _seniorStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_l10n.inviteUi050, textAlign: TextAlign.center),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final senior = snapshot.data;

          if (senior == null || senior.archived) {
            return Center(child: Text(_l10n.inviteUi051));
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

                        Text(
                          _l10n.inviteUi052,
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              _medicationSummary(),

              const SizedBox(height: 24),

              Text(
                _l10n.inviteUi053,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              _actionCard(
                icon: Icons.medication_outlined,
                title: _l10n.inviteUi054,
                subtitle: _l10n.inviteUi055,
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
                title: _l10n.inviteUi056,
                subtitle: _l10n.inviteUi057,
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
                title: _l10n.inviteUi058,
                subtitle: _l10n.inviteUi059,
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

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shield_outlined,
                    color: Colors.grey,
                    size: 18,
                  ),

                  const SizedBox(width: 8),

                  Flexible(
                    child: Text(
                      _l10n.inviteUi060,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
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
