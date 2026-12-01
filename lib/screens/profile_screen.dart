// PLACEHOLDER — Luqman replaces this whole file with his real version.
import 'package:flutter/material.dart';
import '../models/event.dart';

class ProfileScreen extends StatelessWidget {
  final List<Event> events;

  const ProfileScreen({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & About')),
      body: const Center(child: Text('Profile coming soon')),
    );
  }
}
