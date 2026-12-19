// Event List screen (home) — owned by Muaz
// Holds the list of events in state, loads/saves it, search + filters,
// swipe to delete with Undo (E4), favourites filter (E1), empty state (E7).
import 'package:flutter/material.dart';
import '../data/dummy_events.dart';
import '../models/event.dart';
import '../services/event_storage.dart';
import '../widgets/empty_state.dart';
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
  final _storage = EventStorage();
  List<Event> _events = []; // core item 2: list held in state
  bool _loading = true;
  String _search = '';
  String _category = 'All';
  bool _favouritesOnly = false;

  @override
  void initState() {
    super.initState();
    // Core item 4: load saved events once. First run -> use dummy data.
    _storage.load().then((saved) {
      setState(() {
        _events = saved ?? dummyEvents();
        _loading = false;
      });
    });
  }

  // Called after every change (add, edit, delete, register, favourite)
  Future<void> _save() => _storage.save(_events);

  // Core item 5: search by title or club as you type + category + favourites
  List<Event> get _filteredEvents {
    final query = _search.toLowerCase();
    final result = _events.where((e) {
      final matchesSearch = e.title.toLowerCase().contains(query) ||
          e.clubName.toLowerCase().contains(query);
      final matchesCategory = _category == 'All' || e.category == _category;
      final matchesFavourite = !_favouritesOnly || e.isFavourite;
      return matchesSearch && matchesCategory && matchesFavourite;
    }).toList();
    result.sort((a, b) => a.dateTime.compareTo(b.dateTime)); // soonest first
    return result;
  }

  Future<void> _openDetail(Event event) async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(event: event, onChanged: _save),
      ),
    );
    if (!mounted) return;
    if (deleted == true) {
      _deleteEvent(event);
    } else {
      setState(() {}); // refresh seat count / edits after coming back
    }
  }

  // Create (core item 3)
  Future<void> _openAddForm() async {
    final newEvent = await Navigator.push<Event>(
      context,
      MaterialPageRoute(builder: (_) => const EventFormScreen()),
    );
    if (newEvent == null || !mounted) return;
    setState(() => _events.add(newEvent));
    _save();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${newEvent.title}" added')),
    );
  }

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(events: _events, onChanged: _save),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  void _toggleFavourite(Event event) {
    setState(() => event.isFavourite = !event.isFavourite);
    _save();
  }

  // Delete + Undo SnackBar (used by swipe and by the detail screen's delete)
  void _deleteEvent(Event event) {
    final index = _events.indexOf(event);
    setState(() => _events.remove(event));
    _save();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${event.title}" deleted'),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () {
              setState(() => _events.insert(index, event));
              _save();
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final events = _filteredEvents;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('IIUM EventHub',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Discover what\'s happening on campus',
                style: TextStyle(fontSize: 13, color: Colors.grey)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton.filledTonal(
              icon: const Icon(Icons.person_rounded),
              tooltip: 'My Events & About',
              onPressed: _openProfile,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Search by event or club',
              ),
              onChanged: (value) => setState(() => _search = value),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                // Extension E1: favourites only filter
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    avatar: Icon(
                      Icons.star_rounded,
                      color: _favouritesOnly ? null : Colors.amber.shade700,
                    ),
                    label: const Text('Favourites'),
                    selected: _favouritesOnly,
                    showCheckmark: false,
                    onSelected: (v) => setState(() => _favouritesOnly = v),
                  ),
                ),
                ...['All', ...kEventCategories].map((c) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  );
                }),
              ],
            ),
          ),
          Expanded(child: _buildList(events)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New event'),
      ),
    );
  }

  Widget _buildList(List<Event> events) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Extension E7: empty state
    if (events.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          child: _events.isEmpty
              ? const EmptyState(
                  icon: Icons.event_busy_rounded,
                  title: 'No events yet',
                  message: 'Tap "New event" to add the first one.',
                )
              : const EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matching events',
                  message: 'Try another search word or filter.',
                ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 96),
      itemCount: events.length,
      itemBuilder: (context, i) {
        final event = events[i];
        // Extension E4: swipe left to delete, with Undo
        return Dismissible(
          key: ValueKey(event.id),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            padding: const EdgeInsets.only(right: 24),
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(
              color: Colors.red.shade400,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.delete_rounded, color: Colors.white),
          ),
          onDismissed: (_) => _deleteEvent(event),
          child: EventCard(
            event: event,
            onTap: () => _openDetail(event),
            onFavouriteTap: () => _toggleFavourite(event),
          ),
        );
      },
    );
  }
}