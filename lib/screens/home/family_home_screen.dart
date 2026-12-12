import '../../l10n/app_localizations.dart';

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
    final l10n = AppLocalizations.of(context);
    final joined = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const JoinInvitationScreen(expectedRole: 'family'),
      ),
    );

    if (!context.mounted) return;

    if (joined == true) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.profileConnected)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
            tooltip: l10n.logout,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.welcome(displayName),
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(
                  Icons.people_outline,
                  color: _primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.familyAccount,
                  style: const TextStyle(
                    color: _primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(l10n.familyIntroduction),

            const SizedBox(height: 24),

            if (provider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (provider.error != null)
              _buildErrorState(context, provider)
            else ...[
              _buildSummaryCard(context, provider.familyMemberships.length),

              const SizedBox(height: 24),

              Text(
                l10n.myLovedOnes,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              if (provider.familyMemberships.isEmpty)
                _buildEmptyState(context)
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
                  label: Text(l10n.joinUsingCode),
                ),
              ),

              const SizedBox(height: 24),

              _buildAccessInformation(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, int count) {
    final l10n = AppLocalizations.of(context);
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

            Text(
              l10n.linkedSeniorProfiles,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembershipTile(BuildContext context, Membership membership) {
    final l10n = AppLocalizations.of(context);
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
        subtitle: Text(l10n.viewMedicationStatus),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openFamilyDashboard(context, membership),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.link_off, size: 48, color: _primaryColor),

            const SizedBox(height: 12),

            Text(
              l10n.noLinkedProfiles,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(l10n.askFamilyInvitation, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, MembershipProvider provider) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.error_outline, size: 40),

            const SizedBox(height: 12),

            Text(l10n.unableLoadLinkedProfiles, textAlign: TextAlign.center),

            const SizedBox(height: 12),

            OutlinedButton(
              onPressed: provider.startListening,
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccessInformation(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                  Text(
                    l10n.readOnlyAccess,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _primaryColor,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    l10n.familyAccessDescription,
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
