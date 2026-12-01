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
  });

  // Topic 3 twist: live seat count per event
  int get seatsLeft => capacity - seatsTaken;
  bool get isFull => seatsLeft <= 0;

  // Used in Milestone 2 to save/load with shared_preferences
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
      };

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
      );
}

// Shared helper: 15 Jan 2027, 09:00
String formatDateTime(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final hour = d.hour.toString().padLeft(2, '0');
  final minute = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${months[d.month - 1]} ${d.year}, $hour:$minute';
}
