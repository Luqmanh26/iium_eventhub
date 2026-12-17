// Shared look of the app, so every screen looks the same.
// Owned by Luqman (shared helpers)
import 'package:flutter/material.dart';

// White card with a thin border, used by every Card in the app
const Color kCardColor = Colors.white;
const RoundedRectangleBorder kCardShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(16)),
  side: BorderSide(color: Color(0xFFE2E8E5)),
);

// One colour and one icon per category

Color categoryColor(String category) {
  switch (category) {
    case 'Talk':
      return const Color(0xFF3F51B5); // indigo
    case 'Workshop':
      return const Color(0xFF00897B); // teal
    case 'Sports':
      return const Color(0xFFEF6C00); // orange
    case 'Competition':
      return const Color(0xFF8E24AA); // purple
    case 'Volunteering':
      return const Color(0xFF43A047); // green
    default:
      return Colors.blueGrey;
  }
}

IconData categoryIcon(String category) {
  switch (category) {
    case 'Talk':
      return Icons.mic_rounded;
    case 'Workshop':
      return Icons.build_rounded;
    case 'Sports':
      return Icons.sports_soccer_rounded;
    case 'Competition':
      return Icons.emoji_events_rounded;
    case 'Volunteering':
      return Icons.volunteer_activism_rounded;
    default:
      return Icons.event_rounded;
  }
}
