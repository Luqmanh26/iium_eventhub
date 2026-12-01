// Add / Edit Event form — owned by Syahmi
import 'package:flutter/material.dart';
import '../models/event.dart';

class EventFormScreen extends StatefulWidget {
  final Event? event; // null = add new, not null = edit existing

  const EventFormScreen({super.key, this.event});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _clubCtrl;
  late final TextEditingController _venueCtrl;
  late final TextEditingController _capacityCtrl;
  late final TextEditingController _descCtrl;
  late String _category;
  late DateTime _dateTime;

  bool get _isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _clubCtrl = TextEditingController(text: e?.clubName ?? '');
    _venueCtrl = TextEditingController(text: e?.venue ?? '');
    _capacityCtrl = TextEditingController(text: e?.capacity.toString() ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _category = e?.category ?? kEventCategories.first;
    _dateTime = e?.dateTime ?? DateTime.now().add(const Duration(days: 7));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _clubCtrl.dispose();
    _venueCtrl.dispose();
    _capacityCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (!mounted) return;
    setState(() {
      _dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _dateTime.hour,
        time?.minute ?? _dateTime.minute,
      );
    });
  }

  // Validation rule 1 & 2: text must not be empty
  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label must not be empty';
    return null;
  }

  // Validation rule 3: capacity must be a whole number > 0
  // (and not less than seats already taken when editing)
  String? _validateCapacity(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number <= 0) {
      return 'Capacity must be a number greater than 0';
    }
    final taken = widget.event?.seatsTaken ?? 0;
    if (number < taken) return 'Capacity cannot be less than $taken (seats taken)';
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final capacity = int.parse(_capacityCtrl.text.trim());
    final existing = widget.event;

    if (existing != null) {
      // Edit: update the same object
      existing
        ..title = _titleCtrl.text.trim()
        ..clubName = _clubCtrl.text.trim()
        ..venue = _venueCtrl.text.trim()
        ..category = _category
        ..dateTime = _dateTime
        ..capacity = capacity
        ..description = _descCtrl.text.trim();
      Navigator.pop(context, existing);
    } else {
      // Add: create a new event
      final newEvent = Event(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleCtrl.text.trim(),
        clubName: _clubCtrl.text.trim(),
        category: _category,
        venue: _venueCtrl.text.trim(),
        dateTime: _dateTime,
        capacity: capacity,
        description: _descCtrl.text.trim(),
      );
      Navigator.pop(context, newEvent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Event' : 'Add Event')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Event title',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _required(v, 'Title'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _clubCtrl,
              decoration: const InputDecoration(
                labelText: 'Organising club',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _required(v, 'Club name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _venueCtrl,
              decoration: const InputDecoration(
                labelText: 'Venue',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _required(v, 'Venue'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: kEventCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 12),
            ListTile(
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date and time'),
              subtitle: Text(formatDateTime(_dateTime)),
              trailing: const Icon(Icons.edit),
              onTap: _pickDateTime,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _capacityCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Capacity (seats)',
                border: OutlineInputBorder(),
              ),
              validator: _validateCapacity,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Save changes' : 'Add event'),
            ),
          ],
        ),
      ),
    );
  }
}
