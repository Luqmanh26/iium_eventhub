// My Events & About screen (proposal: "My Events screen") — owned by Luqman
// Shows: my stats, my registered events (reuses EventCard), about the app, team.
import 'package:flutter/material.dart';
import '../models/event.dart';
import '../utils/app_style.dart';
import '../widgets/empty_state.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  final List<Event> events; // the same list the Event List screen holds
  final VoidCallback onChanged; // tells the list screen to save

  const ProfileScreen({
    super.key,
    required this.events,
    required this.onChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const List<Map<String, String>> _team = [
    {
      'name': 'Muhammad Muaz bin Zulkifli',
      'matric': '2311157',
      'role': 'Event List + EventCard'
    },
    {
      'name': 'Muhammad Naqib bin Rosli',
      'matric': '2310795',
      'role': 'Event Details + SeatBar'
    },
    {
      'name': 'Muhammad Syahmi Aiman bin Mohd Amin',
      'matric': '2311469',
      'role': 'Add / Edit Form'
    },
    {
      'name': 'Muhammad Luqman Hakim bin Isman',
      'matric': '2318609',
      'role': 'My Events + Data + Storage'
    },
  ];

  Future<void> _openDetail(Event event) async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EventDetailScreen(event: event, onChanged: widget.onChanged),
      ),
    );
    if (!mounted) return;
    if (deleted == true) {
      widget.events.remove(event);
      widget.onChanged();
    }
    setState(() {}); // event may have been unregistered or deleted
  }

  void _toggleFavourite(Event event) {
    setState(() => event.isFavourite = !event.isFavourite);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final registered = widget.events.where((e) => e.isRegistered).toList();
    final favourites = widget.events.where((e) => e.isFavourite).length;

    return Scaffold(
      appBar: AppBar(title: const Text('My Events & About')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _profileHeader(registered.length, favourites),
          _sectionTitle('My registered events'),
          if (registered.isEmpty)
            const EmptyState(
              icon: Icons.confirmation_number_outlined,
              title: 'No registrations yet',
              message: 'Open an event and tap "Register now".',
            )
          else
            ...registered.map(
              (e) => EventCard(
                event: e,
                onTap: () => _openDetail(e),
                onFavouriteTap: () => _toggleFavourite(e),
              ),
            ),
          _sectionTitle('About IIUM EventHub'),
          const Card(
            color: kCardColor,
            elevation: 0,
            shape: kCardShape,
            margin: EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'One place for every IIUM club to post its events, so students '
                'can see what each club does, check how many seats are left, '
                'and register in one tap.\n\n'
                'Version 1.0.0 · CSCI 4311 Mobile Application Development, Section 1',
                style: TextStyle(height: 1.4),
              ),
            ),
          ),
          _sectionTitle('Team'),
          Card(
            color: kCardColor,
            elevation: 0,
            shape: kCardShape,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: _team.map((m) {
                return ListTile(
                  leading: CircleAvatar(
                    child: Text(_initials(m['name']!)),
                  ),
                  title: Text(m['name']!,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${m['matric']} · ${m['role']}'),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // "Muhammad Muaz bin Zulkifli" -> "MZ" (2nd word + last word)
  String _initials(String name) {
    final parts = name.split(' ');
    return '${parts[1][0]}${parts.last[0]}';
  }

  Widget _profileHeader(int registeredCount, int favouriteCount) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white,
            child: Icon(Icons.school_rounded, size: 34),
          ),
          const SizedBox(height: 10),
          const Text(
            'IIUM Student',
            style: TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _stat('${widget.events.length}', 'Events'),
              _stat('$registeredCount', 'Registered'),
              _stat('$favouriteCount', 'Favourites'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 8),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
