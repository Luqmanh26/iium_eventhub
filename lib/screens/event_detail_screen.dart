// Event Details screen — owned by Naqib
// Shows one event, register/cancel (live seat count), favourite, edit, delete.
import 'package:flutter/material.dart';
import '../models/event.dart';
import '../utils/app_style.dart';
import '../widgets/seat_bar.dart';
import 'event_form_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final Event event;
  final VoidCallback onChanged; // tells the list screen to save

  const EventDetailScreen({
    super.key,
    required this.event,
    required this.onChanged,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  // Topic 3 twist: register / cancel updates the live seat count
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
    widget.onChanged();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(e.isRegistered
              ? 'You are registered for ${e.title}'
              : 'Registration cancelled'),
        ),
      );
  }

  void _toggleFavourite() {
    setState(() => widget.event.isFavourite = !widget.event.isFavourite);
    widget.onChanged();
  }

  // Update (core item 3)
  Future<void> _openEditForm() async {
    final updated = await Navigator.push<Event>(
      context,
      MaterialPageRoute(builder: (_) => EventFormScreen(event: widget.event)),
    );
    if (updated == null || !mounted) return;
    widget.onChanged();
    setState(() {}); // show the edited details
  }

  // Delete with a confirm dialog (core item 3)
  Future<void> _confirmDelete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded),
        title: const Text('Delete event?'),
        content: Text('"${widget.event.title}" will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      Navigator.pop(context, true); // true = "please delete this event"
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final color = categoryColor(e.category);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          IconButton(
            icon: Icon(
              e.isFavourite ? Icons.star_rounded : Icons.star_border_rounded,
              color: e.isFavourite ? Colors.amber.shade700 : null,
            ),
            tooltip: 'Favourite',
            onPressed: _toggleFavourite,
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            tooltip: 'Edit',
            onPressed: _openEditForm,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete',
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _header(e, color),
          const SizedBox(height: 16),
          Card(
            color: kCardColor,
            elevation: 0,
            shape: kCardShape,
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                _infoTile(Icons.calendar_month_rounded, 'Date & time',
                    formatDateTime(e.dateTime)),
                const Divider(height: 1, indent: 56),
                _infoTile(Icons.place_rounded, 'Venue', e.venue),
                const Divider(height: 1, indent: 56),
                _infoTile(Icons.groups_rounded, 'Organised by', e.clubName),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: kCardColor,
            elevation: 0,
            shape: kCardShape,
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Live seat count',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  SeatBar(event: e, large: true),
                ],
              ),
            ),
          ),
          if (e.description.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('About this event',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            Text(e.description,
                style: TextStyle(color: Colors.grey.shade800, height: 1.4)),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 52,
            child: e.isRegistered
                ? OutlinedButton.icon(
                    onPressed: _toggleRegister,
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Cancel registration'),
                  )
                : FilledButton.icon(
                    onPressed: e.isFull ? null : _toggleRegister,
                    icon: Icon(e.isFull
                        ? Icons.block_rounded
                        : Icons.how_to_reg_rounded),
                    label: Text(e.isFull ? 'Event full' : 'Register now'),
                  ),
          ),
        ),
      ),
    );
  }

  // Coloured banner with category, title and "Registered" badge
  Widget _header(Event e, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [color, color.withAlpha(179)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(64),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(categoryIcon(e.category),
                          size: 14, color: Colors.white),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(e.category,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (e.isRegistered)
                const Chip(
                  avatar: Icon(Icons.check_circle, color: Colors.green),
                  label: Text('Registered'),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 40),
          Text(
            e.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      subtitle: Text(value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
    );
  }
}
