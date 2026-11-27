import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/membership.dart';
import '../../providers/membership_provider.dart';
import '../seniors/seniors_list_screen.dart';
import '../family/family_dashboard_screen.dart';

class StandardHomeScreen extends StatelessWidget {
  final String displayName;
  final VoidCallback onLogout;

  const StandardHomeScreen({
    super.key,
    required this.displayName,
    required this.onLogout,
  });

  void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _openSeniorsList(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SeniorsListScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MembershipProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('PillPaalala'),
        actions: [
          IconButton(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Welcome, $displayName!',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Manage and monitor your loved ones' "
              'medications.',
            ),
            const SizedBox(height: 24),

            if (provider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (provider.error != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Icon(Icons.error_outline),
                      const SizedBox(height: 8),
                      const Text('Unable to load memberships.'),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: provider.startListening,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Caregiver profiles',
                      count: provider.caregiverMemberships.length,
                      icon: Icons.shield_outlined,
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Family profiles',
                      count: provider.familyMemberships.length,
                      icon: Icons.people_outline,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Caregiver section
              Text(
                'My Caregiver Profiles',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),

              if (provider.caregiverMemberships.isEmpty)
                const _EmptyState(message: 'No caregiver memberships yet.')
              else
                ...provider.caregiverMemberships.map(
                  (membership) => _MembershipTile(
                    membership: membership,
                    icon: Icons.shield_outlined,
                    color: Colors.teal,
                    onTap: () => _openSeniorsList(context),
                  ),
                ),

              const SizedBox(height: 12),

              FilledButton.icon(
                onPressed: () => _openSeniorsList(context),
                icon: const Icon(Icons.manage_accounts),
                label: const Text('Manage My Seniors'),
              ),

              const SizedBox(height: 24),

              // Family section
              Text(
                'My Family Profiles',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),

              if (provider.familyMemberships.isEmpty)
                const _EmptyState(message: 'No family memberships yet.')
              else
                ...provider.familyMemberships.map(
                  (membership) => _MembershipTile(
                    membership: membership,
                    icon: Icons.people_outline,
                    color: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FamilyDashboardScreen(
                            seniorId: membership.seniorId,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: () =>
                  _showComingSoon(context, 'Invitation system coming soon.'),
              icon: const Icon(Icons.vpn_key_outlined),
              label: const Text('Join Using Invitation Code'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final int count;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.1),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              '$count',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(title),
          ],
        ),
      ),
    );
  }
}

class _MembershipTile extends StatelessWidget {
  final Membership membership;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MembershipTile({
    required this.membership,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(membership.seniorName),
        subtitle: Text(
          membership.isCaregiver ? 'Caregiver' : 'Family - Read only',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;

  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.people_outline, size: 36),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
