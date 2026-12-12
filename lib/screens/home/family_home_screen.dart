import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/membership.dart';
import '../../providers/membership_provider.dart';
import '../family/family_dashboard_screen.dart';
import '../invitations/join_invitation_screen.dart';
import '../../widgets/sync_indicator.dart';

class FamilyHomeScreen extends StatelessWidget {
  final String displayName;
  final VoidCallback onLogout;

  const FamilyHomeScreen({
    super.key,
    required this.displayName,
    required this.onLogout,
  });

  static const Color _primaryColor = Color(0xFF2563EB);
  static const Color _backgroundColor = Color(0xFFF6F8F5);
  static const Color _lightBlue = Color(0xFFDBEAFE);

  void _openFamilyDashboard(BuildContext context, Membership membership) {
    if (!membership.isFamily) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FamilyDashboardScreen(seniorId: membership.seniorId),
      ),
    );
  }

  Future<void> _joinUsingCode(BuildContext context) async {
    final joined = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const JoinInvitationScreen(expectedRole: 'family'),
      ),
    );

    if (!context.mounted) return;

    if (joined == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile connected successfully.')),
      );
    }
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
                Icon(Icons.people_outline, color: _primaryColor, size: 20),
                SizedBox(width: 8),
                Text(
                  'Family Account',
                  style: TextStyle(
                    color: _primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            const Text(
              'Stay connected and monitor your loved '
              'ones\' medication status wherever you are.',
            ),

            const SizedBox(height: 24),

            if (provider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (provider.error != null)
              _buildErrorState(provider)
            else ...[
              _buildSummaryCard(context, provider.familyMemberships.length),

              const SizedBox(height: 24),

              Text(
                'My Loved Ones',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              if (provider.familyMemberships.isEmpty)
                _buildEmptyState()
              else
                ...provider.familyMemberships.map(
                  (membership) => _buildMembershipTile(context, membership),
                ),

              const SizedBox(height: 16),

              SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () => _joinUsingCode(context),
                  icon: const Icon(Icons.vpn_key_outlined),
                  label: const Text('Join Using Invitation Code'),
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
      color: _lightBlue,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.favorite_outline, color: _primaryColor, size: 32),

            const SizedBox(height: 12),

            Text(
              '$count',
              style: Theme.of(context).textTheme.headlineLarge
                  ?.copyWith(color: _primaryColor, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 4),

            const Text(
              'Linked Senior Profiles',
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
          backgroundColor: _lightBlue,
          child: Icon(Icons.person_outline, color: _primaryColor),
        ),
        title: Text(
          membership.seniorName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: const Text('View medication status'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openFamilyDashboard(context, membership),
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
            Icon(Icons.link_off, size: 48, color: _primaryColor),

            SizedBox(height: 12),

            Text(
              'No Linked Profiles Yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 8),

            Text(
              'Ask your loved one\'s caregiver for an '
              'invitation code to start monitoring '
              'their medication status.',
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
              'Unable to load linked profiles.',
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
      color: const Color(0xFFE7EFFB),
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
                    'Read-Only Access',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _primaryColor,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'You can monitor medicines, daily '
                    'medication status, and medication '
                    'history. Only the caregiver can '
                    'manage medication schedules.',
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
