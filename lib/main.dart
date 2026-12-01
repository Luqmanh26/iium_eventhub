import 'package:flutter/material.dart';
import 'screens/event_list_screen.dart';

void main() => runApp(const EventHubApp());

class EventHubApp extends StatelessWidget {
  const EventHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IIUM EventHub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const EventListScreen(),
    );
  }
}
