// EventCard — owned by Muaz
// Custom widget reused in 2 places: Event List screen + Profile screen (core item 7)
import 'package:flutter/material.dart';
import '../models/event.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback? onTap;

  const EventCard({super.key, required this.event, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(child: Text(event.category[0])),
        title: Text(
          event.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${event.clubName}\n${formatDateTime(event.dateTime)} · ${event.venue}',
        ),
        isThreeLine: true,
        // Topic 3 twist: live seat count
        trailing: Text(
          event.isFull ? 'FULL' : '${event.seatsLeft} left',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: event.isFull ? Colors.red : Colors.green,
          ),
        ),
      ),
    );
  }
}
