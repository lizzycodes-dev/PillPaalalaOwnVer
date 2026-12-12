import '../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../../models/senior.dart';
import '../../services/firestore_service.dart';

class EditSeniorScreen extends StatefulWidget {
  final Senior senior;

  const EditSeniorScreen({super.key, required this.senior});

  @override
  State<EditSeniorScreen> createState() => _EditSeniorScreenState();
}

class _EditSeniorScreenState extends State<EditSeniorScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context);
  final _formKey = GlobalKey<FormState>();
  final _service = FirestoreService();

  late final TextEditingController _nameController;
  late final TextEditingController _birthYearController;
  late final TextEditingController _notesController;
  late final TextEditingController _contactController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.senior.name);

    _birthYearController = TextEditingController(
      text: widget.senior.birthYear?.toString() ?? '',
    );

    _notesController = TextEditingController(text: widget.senior.notes ?? '');

    _contactController = TextEditingController(
      text: widget.senior.emergencyContact ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthYearController.dispose();
    _notesController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      await _service.updateSenior(
        seniorId: widget.senior.id,
        name: _nameController.text,
        birthYear: _birthYearController.text.trim().isEmpty
            ? null
            : int.parse(_birthYearController.text.trim()),
        notes: _notesController.text,
        emergencyContact: _contactController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.mgmt026)));

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_l10n.mgmtMessage19(e.toString()))),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFF6F8F5);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(_l10n.mgmt027),
        backgroundColor: backgroundColor,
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
                  Text(
                    _l10n.mgmt028,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(_l10n.mgmt029),
                  const SizedBox(height: 24),

                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 100,
                    decoration: InputDecoration(
                      labelText: _l10n.mgmt013,
                      prefixIcon: const Icon(Icons.person_outline),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return _l10n.mgmt015;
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
                      prefixIcon: const Icon(Icons.notes_outlined),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _contactController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: _l10n.mgmt021,
                      prefixIcon: const Icon(Icons.phone_outlined),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _saveChanges,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(_isSaving ? _l10n.mgmt023 : _l10n.mgmt030),
                    ),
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
