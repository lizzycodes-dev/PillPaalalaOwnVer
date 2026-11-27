import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/membership.dart';
import '../../providers/membership_provider.dart';

class SeniorHomeScreen extends StatelessWidget {
  final String displayName;
  final VoidCallback onLogout;

  const SeniorHomeScreen({
    super.key,
    required this.displayName,
    required this.onLogout,
  });

  void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
          padding: const EdgeInsets.all(20),
          children: [
            const Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Color(0xFFCCFBF1),
                child: Icon(Icons.person_outline, size: 44, color: Colors.teal),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'Hello, $displayName!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            const Text(
              "Let's keep track of your medicines today.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 28),

            if (provider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (provider.error != null)
              _buildErrorState(provider)
            else if (provider.seniorMemberships.isEmpty)
              _buildUnlinkedState(context)
            else
              ...provider.seniorMemberships.map(
                (membership) => _buildLinkedProfile(context, membership),
              ),
          ],
        ),
      ),
    );
  }

  // Displayed when membership retrieval fails.
  Widget _buildErrorState(MembershipProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Unable to load your profile.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: provider.startListening,
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
              ),
              child: const Text('Try Again', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }

  // Displayed when the senior has no linked profile.
  Widget _buildUnlinkedState(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.link_off, size: 48, color: Colors.teal),

            const SizedBox(height: 16),

            const Text(
              'Connect Your Profile',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            const Text(
              'Ask your caregiver for an invitation '
              'code to access your medicines.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: () =>
                  _showComingSoon(context, 'Invitation system coming soon.'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 64),
              ),
              icon: const Icon(Icons.vpn_key_outlined),
              label: const Text(
                'Enter Invitation Code',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Displayed when the senior has a linked profile.
  Widget _buildLinkedProfile(BuildContext context, Membership membership) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR MEDICATION PROFILE',
                  style: TextStyle(fontSize: 14),
                ),

                const SizedBox(height: 8),

                Text(
                  membership.seniorName,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Row(
                  children: [
                    Icon(Icons.link, color: Colors.teal),
                    SizedBox(width: 8),
                    Text(
                      'Linked profile',
                      style: TextStyle(fontSize: 16, color: Colors.teal),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        _SeniorActionButton(
          label: 'My Medicines',
          icon: Icons.medication_outlined,
          color: Colors.teal,
          onPressed: () =>
              _showComingSoon(context, 'Senior medicine list coming soon.'),
        ),

        const SizedBox(height: 12),

        _SeniorActionButton(
          label: "Today's Doses",
          icon: Icons.calendar_today_outlined,
          color: Colors.blue,
          onPressed: () =>
              _showComingSoon(context, 'Senior dose screen coming soon.'),
        ),

        const SizedBox(height: 12),

        _SeniorActionButton(
          label: 'Medication History',
          icon: Icons.history,
          color: Colors.blueGrey,
          onPressed: () => _showComingSoon(
            context,
            'Senior medication history coming soon.',
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }
}

class _SeniorActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _SeniorActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 90),
        padding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
