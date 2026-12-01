// PLACEHOLDER — Muaz replaces this whole file with his real version.
import 'package:flutter/material.dart';
import '../models/event.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback? onTap;

  const EventCard({super.key, required this.event, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(event.title), onTap: onTap);
  }
}
