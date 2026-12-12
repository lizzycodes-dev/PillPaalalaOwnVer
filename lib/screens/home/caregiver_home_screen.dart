import '../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../subscription/subscription_screen.dart';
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
      MaterialPageRoute(builder: (_) => const SeniorsListScreen()),
    );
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
            icon: const Icon(Icons.workspace_premium_outlined),
            tooltip: l10n.subTitle,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
              );
            },
          ),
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
                  Icons.shield_outlined,
                  color: _primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.caregiverAccount,
                  style: const TextStyle(
                    color: _primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(l10n.caregiverIntroduction),

            const SizedBox(height: 24),

            if (provider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (provider.error != null)
              _buildErrorState(context, provider)
            else ...[
              _buildSummaryCard(context, provider.caregiverMemberships.length),

              const SizedBox(height: 24),

              Text(
                l10n.mySeniors,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              if (provider.caregiverMemberships.isEmpty)
                _buildEmptyState(context)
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
                  label: Text(l10n.manageMySeniors),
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

            Text(
              l10n.seniorProfiles,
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
          backgroundColor: Color(0xFFD6EEE9),
          child: Icon(Icons.person_outline, color: _primaryColor),
        ),
        title: Text(
          membership.seniorName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(l10n.manageSeniorProfile),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openSeniorsList(context),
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
            const Icon(Icons.people_outline, size: 48, color: _primaryColor),

            const SizedBox(height: 12),

            Text(
              l10n.noSeniorProfiles,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(l10n.createFirstSenior, textAlign: TextAlign.center),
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

            Text(l10n.unableLoadSeniors, textAlign: TextAlign.center),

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
                  Text(
                    l10n.caregiverAccess,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _primaryColor,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    l10n.caregiverAccessDescription,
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
