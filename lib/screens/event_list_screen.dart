// PLACEHOLDER — Muaz replaces this whole file with his real version.
import 'package:flutter/material.dart';
import '../data/dummy_events.dart';

class EventListScreen extends StatelessWidget {
  const EventListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final events = dummyEvents();
    return Scaffold(
      appBar: AppBar(title: const Text('IIUM EventHub')),
      body: ListView(
        children: events.map((e) => ListTile(title: Text(e.title))).toList(),
      ),
    );
  }
}
