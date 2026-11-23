import 'package:flutter/material.dart';

import '../../models/medicine.dart';
import '../../services/firestore_service.dart';
import 'add_medicine_screen.dart';
import '../../services/dose_generator_service.dart';

class MedicineListScreen extends StatefulWidget {
  final String seniorId;
  final String seniorName;

  const MedicineListScreen({
    super.key,
    required this.seniorId,
    required this.seniorName,
  });

  @override
  State<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends State<MedicineListScreen> {
  final FirestoreService _service = FirestoreService();
  final Set<String> _updatingMedicineIds = <String>{};

  late final Stream<List<Medicine>> _medicineStream;

  String _searchQuery = '';
  String _selectedFilter = 'All';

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
      return 'Every day';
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

    return sorted.map((day) => labels[day] ?? '?').join(', ');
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
                  label: Text(medicine.paused ? 'Paused' : 'Active'),
                  backgroundColor: medicine.paused
                      ? Colors.grey.shade200
                      : const Color(0xFFD6EEE9),
                ),
              ],
            ),

            if (medicine.form != null && medicine.form!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Form: ${medicine.form}'),
            ],

            if (medicine.doseNote != null && medicine.doseNote!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Dosage: ${medicine.doseNote}'),
            ],

            const SizedBox(height: 12),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.access_time, size: 20, color: _primaryColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(times.isEmpty ? 'No reminder times' : times),
                ),
              ],
            ),

            const SizedBox(height: 8),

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

            if (medicine.notes != null && medicine.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Notes: ${medicine.notes}',
                style: const TextStyle(color: Colors.black54),
              ),
            ],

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
                    label: const Text('Edit'),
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
                    label: Text(medicine.paused ? 'Resume' : 'Pause'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openAddMedicine() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddMedicineScreen(seniorId: widget.seniorId),
      ),
    );

    if (!mounted) return;

    if (created == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medicine added successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text('Medicines'),
        backgroundColor: _backgroundColor,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddMedicine,
        icon: const Icon(Icons.add),
        label: const Text('Add Medicine'),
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
                  'Failed to load medicines:\n'
                  '${snapshot.error}',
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            children: [
              Text(
                '${widget.seniorName}\'s Medicines',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: _generatingDoses ? null : _generateDoses,
                icon: _generatingDoses
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.event_repeat),
                label: Text(
                  _generatingDoses
                      ? 'Generating doses...'
                      : 'Generate Next 7 Days',
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  _summaryCard(
                    label: 'Total',
                    count: medicines.length,
                    icon: Icons.medication,
                  ),
                  _summaryCard(
                    label: 'Active',
                    count: activeCount,
                    icon: Icons.check_circle_outline,
                  ),
                  _summaryCard(
                    label: 'Paused',
                    count: pausedCount,
                    icon: Icons.pause_circle_outline,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              TextField(
                decoration: const InputDecoration(
                  hintText: 'Search medicines...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                children: ['All', 'Active', 'Paused'].map((filter) {
                  return ChoiceChip(
                    label: Text(filter),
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

              if (medicines.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(
                          Icons.medication_outlined,
                          size: 64,
                          color: _primaryColor,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No medicines added yet.',
                          style: TextStyle(fontSize: 16),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Tap Add Medicine to get started.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else if (filtered.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No medicines match your search or filter.'),
                  ),
                )
              else
                ...filtered.map(_medicineCard),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editMedicine(Medicine medicine) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddMedicineScreen(seniorId: widget.seniorId, medicine: medicine),
      ),
    );

    if (!mounted) return;

    if (updated == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medicine updated successfully!')),
      );
    }
  }

  Future<void> _toggleMedicinePaused(Medicine medicine) async {
    final newPaused = !medicine.paused;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(newPaused ? 'Pause Medicine?' : 'Resume Medicine?'),
        content: Text(
          newPaused
              ? 'Pause reminders for ${medicine.name}? '
                    'Its schedule will be preserved.'
              : 'Resume the saved reminder schedule '
                    'for ${medicine.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(newPaused ? 'Pause' : 'Resume'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _updatingMedicineIds.add(medicine.id);
    });

    try {
      await _service.setMedicinePaused(
        seniorId: widget.seniorId,
        medicineId: medicine.id,
        paused: newPaused,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newPaused
                ? '${medicine.name} paused successfully!'
                : '${medicine.name} resumed successfully!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update medicine: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _updatingMedicineIds.remove(medicine.id);
        });
      }
    }
  }

  bool _generatingDoses = false;

  Future<void> _generateDoses() async {
    if (_generatingDoses) return;

    setState(() => _generatingDoses = true);

    try {
      final count = await DoseGeneratorService().generateDoses(
        seniorId: widget.seniorId,
        daysAhead: 7,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count == 0
                ? 'No new doses generated.'
                : '$count new dose(s) generated successfully!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Dose generation failed: $e')));
    } finally {
      if (mounted) {
        setState(() => _generatingDoses = false);
      }
    }
  }
}
