// SeatBar — owned by Naqib
// Topic 3 twist: shows the live seat count as text + a coloured progress bar.
// Reused in EventCard (list + profile) and on the Event Details screen.
import 'package:flutter/material.dart';
import '../models/event.dart';

class SeatBar extends StatelessWidget {
  final Event event;
  final bool large; // bigger version for the details screen

  const SeatBar({super.key, required this.event, this.large = false});

  @override
  Widget build(BuildContext context) {
    final ratio = event.capacity > 0 ? event.seatsTaken / event.capacity : 0.0;

    // green = plenty of seats, orange = almost full (80%+), red = full
    final Color color;
    if (event.isFull) {
      color = Colors.red.shade600;
    } else if (ratio >= 0.8) {
      color = Colors.orange.shade700;
    } else {
      color = Colors.green.shade600;
    }

    final label = event.isFull
        ? 'FULL'
        : '${event.seatsLeft} seat${event.seatsLeft == 1 ? '' : 's'} left';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.event_seat_rounded, size: large ? 20 : 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: large ? 16 : 12,
              ),
            ),
            const Spacer(),
            Text(
              '${event.seatsTaken}/${event.capacity}',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: large ? 14 : 12,
              ),
            ),
          ],
        ),
        SizedBox(height: large ? 8 : 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: large ? 10 : 6,
            color: color,
            backgroundColor: color.withAlpha(38),
          ),
        ),
      ],
    );
  }
}
