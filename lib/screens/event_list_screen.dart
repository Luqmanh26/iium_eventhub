// Event List screen (home) — owned by Muaz
import 'package:flutter/material.dart';
import '../data/dummy_events.dart';
import '../models/event.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';
import 'profile_screen.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  final List<Event> _events = dummyEvents(); // list held in state
  String _search = '';
  String _category = 'All';

  // Search by event title or club name, plus category filter chips
  List<Event> get _filteredEvents {
    final query = _search.toLowerCase();
    return _events.where((e) {
      final matchesSearch = e.title.toLowerCase().contains(query) ||
          e.clubName.toLowerCase().contains(query);
      final matchesCategory = _category == 'All' || e.category == _category;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  Future<void> _openDetail(Event event) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)),
    );
    if (!mounted) return;
    setState(() {}); // refresh seat count after coming back
  }

  Future<void> _openAddForm() async {
    final newEvent = await Navigator.push<Event>(
      context,
      MaterialPageRoute(builder: (_) => const EventFormScreen()),
    );
    if (newEvent == null || !mounted) return;
    setState(() => _events.add(newEvent));
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen(events: _events)),
    );
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final events = _filteredEvents;

    return Scaffold(
      appBar: AppBar(
        title: const Text('IIUM EventHub'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Profile',
            onPressed: _openProfile,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by event or club',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _search = value),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: ['All', ...kEventCategories].map((c) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: events.isEmpty
                ? const Center(child: Text('No events found'))
                : ListView.builder(
                    itemCount: events.length,
                    itemBuilder: (context, i) => EventCard(
                      event: events[i],
                      onTap: () => _openDetail(events[i]),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddForm,
        tooltip: 'Add event',
        child: const Icon(Icons.add),
      ),
    );
  }
}
