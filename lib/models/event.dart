// Event model — owned by Luqman (data layer)

const List<String> kEventCategories = [
  'Talk',
  'Workshop',
  'Sports',
  'Competition',
  'Volunteering',
];

class Event {
  String id;
  String title;
  String clubName;
  String category;
  String venue;
  DateTime dateTime;
  int capacity;
  int seatsTaken;
  String description;
  bool isRegistered;
  bool isFavourite; // Extension E1: favourite / pin events

  Event({
    required this.id,
    required this.title,
    required this.clubName,
    required this.category,
    required this.venue,
    required this.dateTime,
    required this.capacity,
    this.seatsTaken = 0,
    this.description = '',
    this.isRegistered = false,
    this.isFavourite = false,
  });

  // Topic 3 twist: live seat count per event
  int get seatsLeft => capacity - seatsTaken;
  bool get isFull => seatsLeft <= 0;

  // Object -> Map (so it can be saved as JSON text in shared_preferences)
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'clubName': clubName,
        'category': category,
        'venue': venue,
        'dateTime': dateTime.toIso8601String(),
        'capacity': capacity,
        'seatsTaken': seatsTaken,
        'description': description,
        'isRegistered': isRegistered,
        'isFavourite': isFavourite,
      };

  // Map -> Object (when loading back from shared_preferences)
  factory Event.fromJson(Map<String, dynamic> j) => Event(
        id: j['id'],
        title: j['title'],
        clubName: j['clubName'],
        category: j['category'],
        venue: j['venue'],
        dateTime: DateTime.parse(j['dateTime']),
        capacity: j['capacity'],
        seatsTaken: j['seatsTaken'] ?? 0,
        description: j['description'] ?? '',
        isRegistered: j['isRegistered'] ?? false,
        isFavourite: j['isFavourite'] ?? false,
      );
}

const List<String> kMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

// Shared helper: 09:00
String formatTime(DateTime d) {
  final hour = d.hour.toString().padLeft(2, '0');
  final minute = d.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

// Shared helper: 15 Jan 2027, 09:00
String formatDateTime(DateTime d) {
  return '${d.day} ${kMonths[d.month - 1]} ${d.year}, ${formatTime(d)}';
}
