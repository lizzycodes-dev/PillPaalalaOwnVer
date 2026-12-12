import '../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../subscription/subscription_screen.dart';
import '../../services/firestore_service.dart';

class AddSeniorScreen extends StatefulWidget {
  const AddSeniorScreen({super.key});

  @override
  State<AddSeniorScreen> createState() => _AddSeniorScreenState();
}

class _AddSeniorScreenState extends State<AddSeniorScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context);
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _birthYearController = TextEditingController();
  final _notesController = TextEditingController();
  final _contactController = TextEditingController();

  final _firestoreService = FirestoreService();

  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _birthYearController.dispose();
    _notesController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _saveSenior() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final seniorId = await _firestoreService.createSenior(
        name: _nameController.text.trim(),
        birthYear: _birthYearController.text.trim().isEmpty
            ? null
            : int.parse(_birthYearController.text.trim()),
        notes: _notesController.text.trim(),
        emergencyContact: _contactController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.mgmt009)));

      Navigator.pop(context, seniorId);
    } catch (e) {
      if (!mounted) return;

      if (e.toString().contains('SUBSCRIPTION_SENIOR_LIMIT')) {
        final upgrade = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(_l10n.subSeniorLimit),
            content: Text(_l10n.subSeniorLimitMessage),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(_l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(_l10n.subViewPlans),
              ),
            ],
          ),
        );

        if (upgrade == true && mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_l10n.mgmtMessage18(e.toString()))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),
      appBar: AppBar(
        title: Text(_l10n.mgmt010),
        backgroundColor: const Color(0xFFF6F8F5),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const CircleAvatar(
                    radius: 38,
                    backgroundColor: Color(0xFFD6EEE9),
                    child: Icon(
                      Icons.elderly,
                      size: 42,
                      color: Color(0xFF0F766E),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    _l10n.mgmt011,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(_l10n.mgmt012),
                  const SizedBox(height: 24),

                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: _l10n.mgmt013,
                      prefixIcon: const Icon(Icons.person_outline),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return _l10n.mgmt014;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _birthYearController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _l10n.mgmt016,
                      hintText: _l10n.mgmt017,
                      prefixIcon: const Icon(Icons.calendar_today_outlined),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return null;
                      }

                      final year = int.tryParse(value.trim());
                      final currentYear = DateTime.now().year;

                      if (year == null || year < 1900 || year > currentYear) {
                        return _l10n.mgmt018;
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: _l10n.mgmt019,
                      hintText: _l10n.mgmt020,
                      prefixIcon: const Icon(Icons.notes),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _contactController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: _l10n.mgmt021,
                      hintText: _l10n.mgmt022,
                      prefixIcon: const Icon(Icons.phone_outlined),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _saveSenior,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(_isSaving ? _l10n.mgmt023 : _l10n.mgmt024),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    _l10n.mgmt025,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
