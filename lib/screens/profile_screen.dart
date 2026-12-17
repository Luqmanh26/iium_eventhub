// Profile & About screen — owned by Luqman
// Shows: profile summary, my registered events (reuses EventCard),
// about the app, and the team
import 'package:flutter/material.dart';
import '../models/event.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  final List<Event> events;

  const ProfileScreen({super.key, required this.events});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const List<Map<String, String>> _team = [
    {'initial': 'M', 'name': 'Muhammad Muaz bin Zulkifli', 'matric': '2311157', 'role': 'Event List screen + EventCard'},
    {'initial': 'N', 'name': 'Muhammad Naqib bin Rosli', 'matric': '2310795', 'role': 'Event Details screen'},
    {'initial': 'S', 'name': 'Muhammad Syahmi Aiman bin Mohd Amin', 'matric': '2311469', 'role': 'Add / Edit Event form'},
    {'initial': 'L', 'name': 'Muhammad Luqman Hakim bin Isman', 'matric': '2318609', 'role': 'Profile & About + data layer'},
  ];

  // Open an event's details, then refresh when coming back
  // (the user may have cancelled the registration there)
  Future<void> _openDetail(Event event) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)),
    );
    if (!mounted) return;
    setState(() {});
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  // One number with a label under it, used in the profile summary
  Widget _statBox(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Keep only the events the student registered for, soonest first
    final registered = widget.events.where((e) => e.isRegistered).toList();
    registered.sort((a, b) => a.dateTime.compareTo(b.dateTime));

    // How many different clubs those events come from
    final clubCount = registered.map((e) => e.clubName).toSet().length;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & About')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // 1. Profile summary
          Card(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 32,
                    child: Icon(Icons.person, size: 36),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'IIUM Student',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const Text('Campus event participant'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _statBox('${registered.length}', 'Registered\nevents'),
                      _statBox('$clubCount', 'Clubs'),
                      _statBox('${widget.events.length}', 'Events\non campus'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 2. My registered events (EventCard reused from the list screen)
          _sectionTitle('My registered events'),
          if (registered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'You have not registered for any events yet. '
                'Open an event on the home screen and tap Register.',
              ),
            )
          else
            ...registered.map(
              (e) => EventCard(event: e, onTap: () => _openDetail(e)),
            ),

          // 3. About the app
          _sectionTitle('About IIUM EventHub'),
          const Card(
            margin: EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('What is IIUM EventHub?'),
                  subtitle: Text(
                    'One place for every IIUM club and society to post its '
                    'events, so students can see what each club does and '
                    'register in one tap.',
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.event_seat_outlined),
                  title: Text('Live seat count'),
                  subtitle: Text(
                    'Every event shows how many seats are left. '
                    'Full events cannot be joined.',
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.school_outlined),
                  title: Text('Course'),
                  subtitle: Text(
                    'CSCI 4311 Mobile Application Development, Section 1\n'
                    'Topic 3: Campus Events',
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.groups_outlined),
                  title: Text('Group'),
                  subtitle: Text('Flutter in Heart'),
                ),
                ListTile(
                  leading: Icon(Icons.verified_outlined),
                  title: Text('Version'),
                  subtitle: Text('1.0.0'),
                ),
              ],
            ),
          ),

          // 4. Team
          _sectionTitle('Team'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: _team
                  .map(
                    (m) => ListTile(
                      leading: CircleAvatar(child: Text(m['initial']!)),
                      title: Text(m['name']!),
                      subtitle: Text('${m['matric']} · ${m['role']}'),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}