import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/membership.dart';
import '../../providers/membership_provider.dart';
import '../seniors/seniors_list_screen.dart';
import '../../widgets/sync_indicator.dart';

class CaregiverHomeScreen extends StatelessWidget {
  final String displayName;
  final VoidCallback onLogout;

  const CaregiverHomeScreen({
    super.key,
    required this.displayName,
    required this.onLogout,
  });

  static const Color _primaryColor = Color(0xFF0F766E);
  static const Color _backgroundColor = Color(0xFFF6F8F5);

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
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text('PillPaalala'),
        actions: [
          const SyncIndicator(),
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

            const Row(
              children: [
                Icon(Icons.shield_outlined, color: _primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  'Caregiver Account',
                  style: TextStyle(
                    color: _primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            const Text(
              'Manage your seniors and help them '
              'stay on track with their medications.',
            ),

            const SizedBox(height: 24),

            if (provider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (provider.error != null)
              _buildErrorState(provider)
            else ...[
              _buildSummaryCard(context, provider.caregiverMemberships.length),

              const SizedBox(height: 24),

              Text(
                'My Seniors',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              if (provider.caregiverMemberships.isEmpty)
                _buildEmptyState()
              else
                ...provider.caregiverMemberships.map(
                  (membership) => _buildMembershipTile(context, membership),
                ),

              const SizedBox(height: 16),

              SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: () => _openSeniorsList(context),
                  icon: const Icon(Icons.manage_accounts),
                  label: const Text('Manage My Seniors'),
                ),
              ),

              const SizedBox(height: 24),

              _buildAccessInformation(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, int count) {
    return Card(
      elevation: 0,
      color: const Color(0xFFD6EEE9),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.people_outline, color: _primaryColor, size: 32),

            const SizedBox(height: 12),

            Text(
              '$count',
              style: Theme.of(context).textTheme.headlineLarge
                  ?.copyWith(color: _primaryColor, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 4),

            const Text(
              'Senior Profiles',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipTile(BuildContext context, Membership membership) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFD6EEE9),
          child: Icon(Icons.person_outline, color: _primaryColor),
        ),
        title: Text(
          membership.seniorName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: const Text('Manage senior profile'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openSeniorsList(context),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Card(
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.people_outline, size: 48, color: _primaryColor),

            SizedBox(height: 12),

            Text(
              'No Senior Profiles Yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 8),

            Text(
              'Create your first senior profile to '
              'start managing medication schedules.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(MembershipProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.error_outline, size: 40),

            const SizedBox(height: 12),

            const Text(
              'Unable to load senior profiles.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            OutlinedButton(
              onPressed: provider.startListening,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccessInformation() {
    return Card(
      elevation: 0,
      color: const Color(0xFFE7F3EF),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.verified_user_outlined, color: _primaryColor),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Caregiver Access',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _primaryColor,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'You can manage your senior profiles, '
                    'medicines, schedules, and '
                    'medication records.',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
