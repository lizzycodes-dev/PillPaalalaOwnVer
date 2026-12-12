import '../../l10n/app_localizations.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/subscription.dart';
import '../../services/subscription_service.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context);
  final _service = SubscriptionService();

  late final Stream<Subscription> _stream;
  late final Timer _timer;

  static const _primaryColor = Color(0xFF0F766E);

  @override
  void initState() {
    super.initState();

    _stream = _service.watchSubscription();

    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _checkout() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_l10n.subCheckout),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('PillPaalala Premium'),
            const SizedBox(height: 12),
            Text(
              _l10n.subPremiumPrice,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(_l10n.subDemoNotice),
            const SizedBox(height: 12),
            Text(_l10n.subAdminNotice),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_l10n.subFinishDemo),
          ),
        ],
      ),
    );
  }

  Widget _feature(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: _primaryColor,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _planCard({
    required String name,
    required String price,
    required String description,
    required List<String> features,
    required bool current,
    required bool premium,
    VoidCallback? onPressed,
  }) {
    return Card(
      elevation: 0,
      color: premium ? const Color(0xFFE7F3EF) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: premium ? _primaryColor : Colors.grey.shade300,
          width: premium ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (current) Chip(label: Text(_l10n.subCurrentPlan)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              price,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: _primaryColor,
              ),
            ),
            Text(description),
            const SizedBox(height: 16),
            const Divider(),
            ...features.map(_feature),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: null,
              child: FilledButton(
                onPressed: current ? null : onPressed,
                child: Text(
                  current
                      ? _l10n.subCurrentPlan
                      : premium
                      ? _l10n.subUpgrade
                      : _l10n.subFreePlan,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _currentSubscription(Subscription subscription) {
    final expiry = subscription.expiresAt;

    return Card(
      color: _primaryColor,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.workspace_premium, color: Colors.white, size: 40),
            const SizedBox(height: 12),
            Text(
              _l10n.subYourSubscription,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 6),
            Text(
              subscription.isPremium ? _l10n.subPremiumPlan : _l10n.subFreePlan,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subscription.isExpired
                  ? _l10n.subExpired
                  : subscription.isPremium
                  ? _l10n.subActive
                  : _l10n.subNoPaid,
              style: const TextStyle(color: Colors.white),
            ),
            if (expiry != null) ...[
              const SizedBox(height: 8),
              Text(
                _l10n.subExpiration(
                  DateFormat(
                    'MMM d, yyyy',
                    _l10n.localeName == 'ceb' ? 'en' : _l10n.localeName,
                  ).format(expiry.toLocal()),
                ),
                style: const TextStyle(color: Colors.white),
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
      appBar: AppBar(title: Text(_l10n.subTitle)),
      body: StreamBuilder<Subscription>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(_l10n.subLoadError));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final subscription = snapshot.data!;

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _currentSubscription(subscription),

                    const SizedBox(height: 24),

                    Text(
                      _l10n.subChoosePlan,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(_l10n.subIntroduction),

                    const SizedBox(height: 20),

                    _planCard(
                      name: _l10n.subFree,
                      price: _l10n.subFreePrice,
                      description: _l10n.subFreeDescription,
                      current: !subscription.isPremium,
                      premium: false,
                      features: [
                        _l10n.subOneSenior,
                        _l10n.subOneFamily,
                        _l10n.subUnlimitedMedicines,
                        _l10n.subAutomaticAlarms,
                        _l10n.subSnooze,
                        _l10n.subHistory,
                        _l10n.subMultilingual,
                        _l10n.subAccessibility,
                      ],
                    ),

                    const SizedBox(height: 16),

                    _planCard(
                      name: _l10n.subPremium,
                      price: _l10n.subPremiumPrice,
                      description: _l10n.subPremiumDescription,
                      current: subscription.isPremium,
                      premium: true,
                      onPressed: _checkout,
                      features: [
                        _l10n.subTenSeniors,
                        _l10n.subFiveFamily,
                        _l10n.subUnlimitedMedicines,
                        _l10n.subAllFreeFeatures,
                      ],
                    ),

                    const SizedBox(height: 20),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.health_and_safety_outlined,
                              color: _primaryColor,
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(_l10n.subPreserveRecords)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
