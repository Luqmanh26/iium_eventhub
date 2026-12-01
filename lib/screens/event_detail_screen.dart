// Event Details screen — owned by Naqib
import 'package:flutter/material.dart';
import '../models/event.dart';
import 'event_form_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final Event event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  // Register / cancel updates the live seat count (topic 3 twist)
  void _toggleRegister() {
    final e = widget.event;
    setState(() {
      if (e.isRegistered) {
        e.isRegistered = false;
        e.seatsTaken--;
      } else if (!e.isFull) {
        e.isRegistered = true;
        e.seatsTaken++;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.isRegistered
            ? 'Registered for ${e.title}'
            : 'Registration cancelled'),
      ),
    );
  }

  Future<void> _openEditForm() async {
    await Navigator.push<Event>(
      context,
      MaterialPageRoute(builder: (_) => EventFormScreen(event: widget.event)),
    );
    if (!mounted) return;
    setState(() {}); // show the edited details
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final progress = e.capacity > 0 ? e.seatsTaken / e.capacity : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit',
            onPressed: _openEditForm,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Poster placeholder (image picker comes later)
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.image, size: 64, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Text(e.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(label: Text(e.category)),
          ),
          _infoRow(Icons.groups, e.clubName),
          _infoRow(Icons.calendar_today, formatDateTime(e.dateTime)),
          _infoRow(Icons.place, e.venue),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${e.seatsTaken} / ${e.capacity} seats taken',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 4),
                  Text(e.isFull ? 'Event is full' : '${e.seatsLeft} seats left'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(e.description),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: (e.isFull && !e.isRegistered) ? null : _toggleRegister,
            icon: Icon(e.isRegistered ? Icons.cancel : Icons.how_to_reg),
            label: Text(e.isRegistered
                ? 'Cancel registration'
                : (e.isFull ? 'Event full' : 'Register')),
          ),
        ],
      ),
    );
  }
}