import '../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../../models/senior.dart';
import '../../services/firestore_service.dart';

class ArchivedSeniorsScreen extends StatefulWidget {
  const ArchivedSeniorsScreen({super.key});

  @override
  State<ArchivedSeniorsScreen> createState() => _ArchivedSeniorsScreenState();
}

class _ArchivedSeniorsScreenState extends State<ArchivedSeniorsScreen> {
  AppLocalizations get _l10n => AppLocalizations.of(context);
  final FirestoreService _service = FirestoreService();

  late final Stream<List<Senior>> _archivedStream;

  final Set<String> _restoringIds = {};

  @override
  void initState() {
    super.initState();
    _archivedStream = _service.watchArchivedSeniors();
  }

  Future<void> _restoreSenior(Senior senior) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_l10n.mgmt031),
        content: Text(_l10n.mgmtMessage02(senior.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_l10n.mgmt032),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(_l10n.mgmt033),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _restoringIds.add(senior.id);
    });

    try {
      await _service.restoreSenior(senior.id);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_l10n.mgmtMessage04(senior.name))));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_l10n.mgmtMessage20(e.toString()))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _restoringIds.remove(senior.id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFF6F8F5);
    const primaryColor = Color(0xFF0F766E);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(_l10n.mgmt001),
        backgroundColor: backgroundColor,
      ),
      body: StreamBuilder<List<Senior>>(
        stream: _archivedStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load archived profiles:\n'
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final seniors = snapshot.data!;

          if (seniors.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 64,
                      color: primaryColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _l10n.mgmt034,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_l10n.mgmt035, textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: seniors.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final senior = seniors[index];
              final isRestoring = _restoringIds.contains(senior.id);

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 25,
                            backgroundColor: Color(0xFFD6EEE9),
                            child: Icon(
                              Icons.person_outline,
                              color: primaryColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  senior.name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  senior.birthYear == null
                                      ? _l10n.mgmt008
                                      : _l10n.mgmtMessage00(
                                          senior.birthYear.toString(),
                                        ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.archive_outlined),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: isRestoring
                              ? null
                              : () => _restoreSenior(senior),
                          icon: isRestoring
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.restore),
                          label: Text(
                            isRestoring ? _l10n.mgmt036 : _l10n.mgmt037,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
