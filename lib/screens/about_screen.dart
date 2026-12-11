// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// About screen required by the project personalization rules:
/// student name, student ID, and app information.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 52,
              backgroundColor: scheme.primaryContainer,
              // TODO: replace these initials with a photo asset of
              // yourself, e.g. backgroundImage: AssetImage('assets/me.jpg').
              child: Text(
                'GM',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'Gaire Muna',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 6),
          const Center(child: Text('Student ID: 2025791004')),
          const SizedBox(height: 6),
          const Center(child: Text('Mobile App Design [2026-2]')),
          const SizedBox(height: 32),
          const Text(
            "Muna's Recipe Explorer",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Browse meal categories, search for recipes, read full '
            'ingredients and instructions, and save your favorite meals '
            'on your device. Recipe data comes from TheMealDB, a free '
            'online recipe database.',
            style: TextStyle(height: 1.5),
          ),
          const SizedBox(height: 24),
          const Text(
            'Extra features',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            '• Random recipe button\n'
            '• Dark mode switch\n'
            '• Pull-to-refresh on category and meal lists',
            style: TextStyle(height: 1.6),
          ),
        ],
      ),
    );
  }
}
