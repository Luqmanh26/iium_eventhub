// PLACEHOLDER — Syahmi replaces this whole file with his real version.
import 'package:flutter/material.dart';
import '../models/event.dart';

class EventFormScreen extends StatelessWidget {
  final Event? event; // null = add, not null = edit

  const EventFormScreen({super.key, this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(event == null ? 'Add Event' : 'Edit Event')),
      body: const Center(child: Text('Form coming soon')),
    );
  }
}
