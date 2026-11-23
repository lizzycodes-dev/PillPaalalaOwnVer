import 'package:flutter/material.dart';

import '../../models/medicine.dart';
import '../../services/firestore_service.dart';

class AddMedicineScreen extends StatefulWidget {
  final String seniorId;
  final Medicine? medicine;

  const AddMedicineScreen({super.key, required this.seniorId, this.medicine});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = FirestoreService();

  final _nameController = TextEditingController();
  final _doseController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedForm = 'Tablet';

  final List<String> _medicineForms = [
    'Tablet',
    'Capsule',
    'Syrup',
    'Drops',
    'Inhaler',
    'Injection',
    'Cream',
    'Other',
  ];

  final Set<int> _selectedDays = {1, 2, 3, 4, 5, 6, 7};

  final List<TimeOfDay> _selectedTimes = [const TimeOfDay(hour: 8, minute: 0)];

  DateTime? _startDate;
  DateTime? _endDate;

  bool _saving = false;

  static const _primaryColor = Color(0xFF0F766E);
  static const _backgroundColor = Color(0xFFF6F8F5);

  final List<String> _weekdayLabels = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  void initState() {
    super.initState();

    final medicine = widget.medicine;

    if (medicine == null) return;

    _nameController.text = medicine.name;
    _doseController.text = medicine.doseNote ?? '';
    _notesController.text = medicine.notes ?? '';

    if (medicine.form != null && _medicineForms.contains(medicine.form)) {
      _selectedForm = medicine.form!;
    } else {
      _selectedForm = 'Other';
    }

    _selectedDays
      ..clear()
      ..addAll(medicine.days);

    _selectedTimes
      ..clear()
      ..addAll(
        medicine.times.map((time) {
          final parts = time.split(':');

          return TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
        }),
      );

    _startDate = medicine.startDate;
    _endDate = medicine.endDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatTime24(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _addReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );

    if (picked == null || !mounted) return;

    final newTime = _formatTime24(picked);

    if (_selectedTimes.any((time) => _formatTime24(time) == newTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This reminder time already exists.')),
      );
      return;
    }

    if (_selectedTimes.length >= 12) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum of 12 reminder times.')),
      );
      return;
    }

    setState(() {
      _selectedTimes.add(picked);
      _selectedTimes.sort(
        (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
      );
    });
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null || !mounted) return;

    setState(() {
      _startDate = picked;

      if (_endDate != null && _endDate!.isBefore(picked)) {
        _endDate = null;
      }
    });
  }

  Future<void> _pickEndDate() async {
    final initial = _endDate ?? _startDate ?? DateTime.now();

    final first = _startDate ?? DateTime(2020);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? first : initial,
      firstDate: first,
      lastDate: DateTime(2100),
    );

    if (picked == null || !mounted) return;

    setState(() {
      _endDate = picked;
    });
  }

  Future<void> _saveMedicine() async {
    if (_saving) return;

    if (!_formKey.currentState!.validate()) return;

    if (_selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one reminder day.')),
      );
      return;
    }

    if (_selectedTimes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one reminder time.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      final times = _selectedTimes.map(_formatTime24).toList();

      final days = _selectedDays.toList()..sort();

      if (widget.medicine == null) {
        await _service.createMedicine(
          seniorId: widget.seniorId,
          name: _nameController.text,
          form: _selectedForm,
          doseNote: _doseController.text,
          notes: _notesController.text,
          times: times,
          days: days,
          startDate: _startDate,
          endDate: _endDate,
        );
      } else {
        await _service.updateMedicine(
          seniorId: widget.seniorId,
          medicineId: widget.medicine!.id,
          name: _nameController.text,
          form: _selectedForm,
          doseNote: _doseController.text,
          notes: _notesController.text,
          times: times,
          days: days,
          startDate: _startDate,
          endDate: _endDate,
        );
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to save medicine: $e')));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(widget.medicine == null ? 'Add Medicine' : 'Edit Medicine'),
        backgroundColor: _backgroundColor,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Medicine Information',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _nameController,
              maxLength: 100,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Medicine Name *',
                hintText: 'Enter medicine name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.medication_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Medicine name is required.';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: _selectedForm,
              decoration: const InputDecoration(
                labelText: 'Medicine Form',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: _medicineForms.map((form) {
                return DropdownMenuItem(value: form, child: Text(form));
              }).toList(),
              onChanged: _saving
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => _selectedForm = value);
                      }
                    },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _doseController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Dosage Instructions',
                hintText: 'e.g. 1 tablet after meals',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description_outlined),
              ),
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Additional Notes',
                hintText: 'Enter any additional instructions',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Reminder Schedule',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            const Text(
              'Select the days when the medicine '
              'should be taken.',
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(7, (index) {
                final day = index + 1;

                return FilterChip(
                  label: Text(_weekdayLabels[index]),
                  selected: _selectedDays.contains(day),
                  selectedColor: _primaryColor.withValues(alpha: 0.15),
                  onSelected: _saving
                      ? null
                      : (selected) {
                          setState(() {
                            if (selected) {
                              _selectedDays.add(day);
                            } else {
                              _selectedDays.remove(day);
                            }
                          });
                        },
                );
              }),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Reminder Times',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton.icon(
                  onPressed: _saving ? null : _addReminderTime,
                  icon: const Icon(Icons.add_alarm),
                  label: const Text('Add Time'),
                ),
              ],
            ),

            const SizedBox(height: 8),

            ..._selectedTimes.map((time) {
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.access_time, color: _primaryColor),
                  title: Text(time.format(context)),
                  trailing: IconButton(
                    tooltip: 'Remove time',
                    icon: const Icon(Icons.close),
                    onPressed: _saving
                        ? null
                        : () {
                            setState(() {
                              _selectedTimes.remove(time);
                            });
                          },
                  ),
                ),
              );
            }),

            const SizedBox(height: 24),

            const Text(
              'Schedule Duration (Optional)',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: _saving ? null : _pickStartDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(
                _startDate == null
                    ? 'Choose Start Date'
                    : 'Start: ${_formatDate(_startDate!)}',
              ),
            ),

            if (_startDate != null)
              TextButton(
                onPressed: _saving
                    ? null
                    : () {
                        setState(() => _startDate = null);
                      },
                child: const Text('Clear Start Date'),
              ),

            const SizedBox(height: 8),

            OutlinedButton.icon(
              onPressed: _saving ? null : _pickEndDate,
              icon: const Icon(Icons.event),
              label: Text(
                _endDate == null
                    ? 'Choose End Date'
                    : 'End: ${_formatDate(_endDate!)}',
              ),
            ),

            if (_endDate != null)
              TextButton(
                onPressed: _saving
                    ? null
                    : () {
                        setState(() => _endDate = null);
                      },
                child: const Text('Clear End Date'),
              ),

            const SizedBox(height: 28),

            FilledButton.icon(
              onPressed: _saving ? null : _saveMedicine,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _saving
                    ? 'Saving...'
                    : widget.medicine == null
                    ? 'Save Medicine'
                    : 'Update Medicine',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: _primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
