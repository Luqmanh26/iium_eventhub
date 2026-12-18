// EventCard — owned by Muaz
// Custom widget reused in 2 places: Event List screen + Profile screen (core item 7)
import 'package:flutter/material.dart';
import '../models/event.dart';
import '../utils/app_style.dart';
import 'seat_bar.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback? onTap;
  final VoidCallback? onFavouriteTap; // star button is hidden when null

  const EventCard({
    super.key,
    required this.event,
    this.onTap,
    this.onFavouriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(event.category);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: kCardColor,
      elevation: 0,
      shape: kCardShape,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _dateBadge(color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(child: _categoryPill(color)),
                              if (event.isRegistered) ...[
                                const SizedBox(width: 6),
                                Flexible(child: _goingPill()),
                              ],
                            ],
                          ),
                        ),
                        if (onFavouriteTap != null)
                          InkWell(
                            onTap: onFavouriteTap,
                            customBorder: const CircleBorder(),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                event.isFavourite
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: event.isFavourite
                                    ? Colors.amber.shade700
                                    : Colors.grey,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      event.clubName,
                      style: textTheme.bodySmall
                          ?.copyWith(color: Colors.grey.shade700),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.place_outlined,
                            size: 14, color: Colors.grey.shade600),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            event.venue,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall
                                ?.copyWith(color: Colors.grey.shade600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SeatBar(event: event), // Topic 3 twist: live seat count
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Calendar-style box: 15 / JAN / 09:00
  Widget _dateBadge(Color color) {
    final d = event.dateTime;
    return Container(
      width: 58,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(31),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '${d.day}',
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: color),
          ),
          Text(
            kMonths[d.month - 1].toUpperCase(),
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
          const SizedBox(height: 4),
          Text(formatTime(d),
              style: TextStyle(fontSize: 11, color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  Widget _categoryPill(Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(31),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(categoryIcon(event.category), size: 12, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              event.category,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600, color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goingPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded,
              size: 12, color: Colors.green.shade700),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              'Going',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade700),
            ),
          ),
        ],
      ),
    );
  }
}
