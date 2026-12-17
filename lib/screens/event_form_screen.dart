// Add / Edit Event form — owned by Syahmi
// Core item 6: form validation (empty text, capacity must be a number > 0,
// capacity not below seats already taken).
import 'package:flutter/material.dart';
import '../models/event.dart';
import '../utils/app_style.dart';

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

  // Validation rule 1: text must not be empty
  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label must not be empty';
    }
    return null;
  }

  // Validation rule 2: capacity must be a whole number > 0
  // Validation rule 3: when editing, not less than seats already taken
  String? _validateCapacity(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null || number <= 0) {
      return 'Capacity must be a number greater than 0';
    }
    final taken = widget.event?.seatsTaken ?? 0;
    if (number < taken) {
      return 'Capacity cannot be less than $taken (seats taken)';
    }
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
      appBar: AppBar(title: Text(_isEditing ? 'Edit Event' : 'New Event')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _sectionLabel('Event info'),
            TextFormField(
              controller: _titleCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Event title',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              validator: (v) => _required(v, 'Title'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _clubCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Organising club',
                prefixIcon: Icon(Icons.groups_rounded),
              ),
              validator: (v) => _required(v, 'Club name'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(categoryIcon(_category),
                    color: categoryColor(_category)),
              ),
              items: kEventCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) => setState(() => _category = value!),
            ),
            _sectionLabel('When & where'),
            InkWell(
              onTap: _pickDateTime,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date and time',
                  prefixIcon: Icon(Icons.calendar_month_rounded),
                  suffixIcon: Icon(Icons.edit_calendar_rounded),
                ),
                child: Text(formatDateTime(_dateTime)),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _venueCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Venue',
                prefixIcon: Icon(Icons.place_rounded),
              ),
              validator: (v) => _required(v, 'Venue'),
            ),
            _sectionLabel('Seats & details'),
            TextFormField(
              controller: _capacityCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Capacity (seats)',
                prefixIcon: Icon(Icons.event_seat_rounded),
              ),
              validator: _validateCapacity,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _save,
                icon: Icon(_isEditing ? Icons.save_rounded : Icons.add_rounded),
                label: Text(_isEditing ? 'Save changes' : 'Add event'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 10, left: 4),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          letterSpacing: 1,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
