import '../../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../../models/medicine.dart';
import '../../services/firestore_service.dart';
import 'add_medicine_screen.dart';
import '../../services/dose_generator_service.dart';

class MedicineListScreen extends StatefulWidget {
  final String seniorId;
  final String seniorName;
  final bool readOnly;

  const MedicineListScreen({
    super.key,
    required this.seniorId,
    required this.seniorName,
    this.readOnly = false,
  });

  @override
  State<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends State<MedicineListScreen> {
  String _managementLabel(String value) {
    switch (value) {
      case "Active":
        return _l10n.mgmt093;
      case "All":
        return _l10n.mgmt103;
      case "Capsule":
        return _l10n.mgmt113;
      case "Cream":
        return _l10n.mgmt118;
      case "Drops":
        return _l10n.mgmt115;
      case "Fri":
        return _l10n.mgmt124;
      case "Inhaler":
        return _l10n.mgmt116;
      case "Injection":
        return _l10n.mgmt117;
      case "Mon":
        return _l10n.mgmt120;
      case "Other":
        return _l10n.mgmt119;
      case "Paused":
        return _l10n.mgmt092;
      case "Sat":
        return _l10n.mgmt125;
      case "Sun":
        return _l10n.mgmt126;
      case "Syrup":
        return _l10n.mgmt114;
      case "Tablet":
        return _l10n.mgmt112;
      case "Thu":
        return _l10n.mgmt123;
      case "Tue":
        return _l10n.mgmt121;
      case "Wed":
        return _l10n.mgmt122;
      default:
        return value;
    }
  }

  AppLocalizations get _l10n => AppLocalizations.of(context);
  final FirestoreService _service = FirestoreService();
  final Set<String> _updatingMedicineIds = <String>{};

  late final Stream<List<Medicine>> _medicineStream;

  String _searchQuery = '';
  String _selectedFilter = 'All';

  bool _generatingDoses = false;

  static const Color _primaryColor = Color(0xFF0F766E);
  static const Color _backgroundColor = Color(0xFFF6F8F5);

  @override
  void initState() {
    super.initState();

    _medicineStream = _service.watchMedicines(widget.seniorId);
  }

  String _formatTime(String time) {
    final parts = time.split(':');

    if (parts.length != 2) return time;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);

    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return time;
    }

    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }

  String _formatDays(List<int> days) {
    final sorted = [...days]..sort();

    if (sorted.length == 7 &&
        sorted.toSet().containsAll([1, 2, 3, 4, 5, 6, 7])) {
      return _l10n.mgmt091;
    }

    const labels = {
      1: 'Mon',
      2: 'Tue',
      3: 'Wed',
      4: 'Thu',
      5: 'Fri',
      6: 'Sat',
      7: 'Sun',
    };

    return sorted.map((day) => _managementLabel(labels[day] ?? '?')).join(', ');
  }

  Widget _summaryCard({
    required String label,
    required int count,
    required IconData icon,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: _primaryColor),

              const SizedBox(height: 8),

              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(label, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _medicineCard(Medicine medicine) {
    final times = medicine.times.map(_formatTime).join(', ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFD6EEE9),
                  child: Icon(Icons.medication_outlined, color: _primaryColor),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    medicine.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Chip(
                  label: Text(medicine.paused ? _l10n.mgmt092 : _l10n.mgmt093),
                  backgroundColor: medicine.paused
                      ? Colors.grey.shade200
                      : const Color(0xFFD6EEE9),
                ),
              ],
            ),

            // Medicine form
            if (medicine.form != null && medicine.form!.isNotEmpty) ...[
              const SizedBox(height: 12),

              Text(_l10n.mgmtMessage08(_managementLabel(medicine.form!))),
            ],

            // Dosage instructions
            if (medicine.doseNote != null && medicine.doseNote!.isNotEmpty) ...[
              const SizedBox(height: 6),

              Text(_l10n.mgmtMessage09(medicine.doseNote!)),
            ],

            const SizedBox(height: 12),

            // Reminder times
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.access_time, size: 20, color: _primaryColor),

                const SizedBox(width: 8),

                Expanded(child: Text(times.isEmpty ? _l10n.mgmt094 : times)),
              ],
            ),

            const SizedBox(height: 8),

            // Scheduled days
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 20,
                  color: _primaryColor,
                ),

                const SizedBox(width: 8),

                Expanded(child: Text(_formatDays(medicine.days))),
              ],
            ),

            // Additional medicine notes
            if (medicine.notes != null && medicine.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),

              Text(
                _l10n.mgmtMessage10(medicine.notes!),
                style: const TextStyle(color: Colors.black54),
              ),
            ],

            // Caregiver-only actions
            if (!widget.readOnly) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _updatingMedicineIds.contains(medicine.id)
                          ? null
                          : () => _editMedicine(medicine),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(_l10n.mgmt095),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _updatingMedicineIds.contains(medicine.id)
                          ? null
                          : () => _toggleMedicinePaused(medicine),
                      icon: Icon(
                        medicine.paused ? Icons.play_arrow : Icons.pause,
                      ),
                      label: Text(
                        medicine.paused ? _l10n.mgmt096 : _l10n.mgmt097,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Caregiver-only: Add medicine
  Future<void> _openAddMedicine() async {
    if (widget.readOnly) return;

    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddMedicineScreen(seniorId: widget.seniorId),
      ),
    );

    if (!mounted) return;

    if (created == true) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.mgmt040)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,

      appBar: AppBar(
        title: Text(_l10n.mgmt048),
        backgroundColor: _backgroundColor,
      ),

      // Hide Add Medicine for read-only users
      floatingActionButton: widget.readOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: _openAddMedicine,
              icon: const Icon(Icons.add),
              label: Text(_l10n.mgmt054),
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
            ),

      body: StreamBuilder<List<Medicine>>(
        stream: _medicineStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _l10n.mgmtMessage12(snapshot.error.toString()),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final medicines = snapshot.data!;

          final activeCount = medicines
              .where((medicine) => !medicine.paused)
              .length;

          final pausedCount = medicines.length - activeCount;

          final filtered = medicines.where((medicine) {
            final matchesSearch = medicine.name.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            );

            final matchesFilter =
                _selectedFilter == 'All' ||
                (_selectedFilter == 'Active' && !medicine.paused) ||
                (_selectedFilter == 'Paused' && medicine.paused);

            return matchesSearch && matchesFilter;
          }).toList();

          return ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              widget.readOnly ? 24 : 100,
            ),

            children: [
              Text(
                _l10n.mgmtMessage11(widget.seniorName),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              // Read-only access indicator
              if (widget.readOnly) ...[
                const SizedBox(height: 8),

                Row(
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: _primaryColor,
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        _l10n.mgmt098,
                        style: const TextStyle(
                          color: _primaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 12),

              // Caregiver-only: Generate doses
              if (!widget.readOnly)
                OutlinedButton.icon(
                  onPressed: _generatingDoses ? null : _generateDoses,
                  icon: _generatingDoses
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.event_repeat),
                  label: Text(_generatingDoses ? _l10n.mgmt099 : _l10n.mgmt100),
                ),

              const SizedBox(height: 16),

              // Medicine summary
              Row(
                children: [
                  _summaryCard(
                    label: _l10n.mgmt101,
                    count: medicines.length,
                    icon: Icons.medication,
                  ),

                  _summaryCard(
                    label: _l10n.mgmt093,
                    count: activeCount,
                    icon: Icons.check_circle_outline,
                  ),

                  _summaryCard(
                    label: _l10n.mgmt092,
                    count: pausedCount,
                    icon: Icons.pause_circle_outline,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Search medicines
              TextField(
                decoration: InputDecoration(
                  hintText: _l10n.mgmt102,
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),

              const SizedBox(height: 12),

              // Medicine filters
              Wrap(
                spacing: 8,
                children: ['All', 'Active', 'Paused'].map((filter) {
                  return ChoiceChip(
                    label: Text(_managementLabel(filter)),
                    selected: _selectedFilter == filter,
                    onSelected: (_) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // Empty medicine list
              if (medicines.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.medication_outlined,
                          size: 64,
                          color: _primaryColor,
                        ),

                        const SizedBox(height: 12),

                        Text(
                          _l10n.mgmt104,
                          style: const TextStyle(fontSize: 16),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          widget.readOnly ? _l10n.mgmt105 : _l10n.mgmt106,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              // No matching search results
              else if (filtered.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_l10n.mgmt107),
                  ),
                )
              // Display medicine cards
              else
                ...filtered.map(_medicineCard),
            ],
          );
        },
      ),
    );
  }

  // Caregiver-only: Edit medicine
  Future<void> _editMedicine(Medicine medicine) async {
    if (widget.readOnly) return;

    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddMedicineScreen(seniorId: widget.seniorId, medicine: medicine),
      ),
    );

    if (!mounted || updated != true || widget.readOnly) {
      return;
    }

    try {
      // Generate doses using the updated medicine schedule.
      await DoseGeneratorService().generateDoses(
        seniorId: widget.seniorId,
        daysAhead: 7,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l10n.mgmt108)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_l10n.mgmtMessage23(e.toString()))),
      );
    }
  }

  // Caregiver-only: Pause or resume medicine
  Future<void> _toggleMedicinePaused(Medicine medicine) async {
    if (widget.readOnly || _updatingMedicineIds.contains(medicine.id)) {
      return;
    }

    final newPaused = !medicine.paused;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(newPaused ? _l10n.mgmt109 : _l10n.mgmt110),

        content: Text(
          newPaused
              ? _l10n.mgmtMessage13(medicine.name)
              : _l10n.mgmtMessage14(medicine.name),
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: Text(_l10n.mgmt032),
          ),

          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: Text(newPaused ? _l10n.mgmt097 : _l10n.mgmt096),
          ),
        ],
      ),
    );

    if (confirmed != true ||
        !mounted ||
        widget.readOnly ||
        _updatingMedicineIds.contains(medicine.id)) {
      return;
    }

    setState(() {
      _updatingMedicineIds.add(medicine.id);
    });

    try {
      await _service.setMedicinePaused(
        seniorId: widget.seniorId,
        medicineId: medicine.id,
        paused: newPaused,
      );

      // Regenerate future doses when resuming.
      if (!newPaused) {
        await DoseGeneratorService().generateDoses(
          seniorId: widget.seniorId,
          daysAhead: 7,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newPaused
                ? _l10n.mgmtMessage15(medicine.name)
                : _l10n.mgmtMessage16(medicine.name),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_l10n.mgmtMessage24(e.toString()))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _updatingMedicineIds.remove(medicine.id);
        });
      }
    }
  }

  // Caregiver-only: Generate next seven days of doses
  Future<void> _generateDoses() async {
    if (widget.readOnly || _generatingDoses) return;

    setState(() {
      _generatingDoses = true;
    });

    try {
      final count = await DoseGeneratorService().generateDoses(
        seniorId: widget.seniorId,
        daysAhead: 7,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count == 0 ? _l10n.mgmt111 : _l10n.mgmtMessage17(count.toString()),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_l10n.mgmtMessage25(e.toString()))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _generatingDoses = false;
        });
      }
    }
  }
}
