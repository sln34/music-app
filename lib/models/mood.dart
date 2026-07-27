import 'package:flutter/material.dart';

class Mood {
  final String id;
  final String label;
  final String emoji;
  final String lastFmTag;
  final Color color;

  const Mood({
    required this.id,
    required this.label,
    required this.emoji,
    required this.lastFmTag,
    required this.color,
  });

  static const List<Mood> all = [
    Mood(id: 'happy', label: 'Happy', emoji: '😊', lastFmTag: 'happy', color: Colors.amber),
    Mood(id: 'chill', label: 'Chill', emoji: '😌', lastFmTag: 'chillout', color: Colors.teal),
    Mood(id: 'sad', label: 'Sad', emoji: '😢', lastFmTag: 'sad', color: Colors.blueGrey),
    Mood(id: 'energetic', label: 'Energetic', emoji: '⚡', lastFmTag: 'energetic', color: Colors.deepOrange),
    Mood(id: 'focused', label: 'Focused', emoji: '🎯', lastFmTag: 'study', color: Colors.indigo),
    Mood(id: 'romantic', label: 'Romantic', emoji: '💕', lastFmTag: 'romantic', color: Colors.pink),
    Mood(id: 'angry', label: 'Angry', emoji: '😤', lastFmTag: 'aggressive', color: Colors.red),
    Mood(id: 'sleepy', label: 'Sleepy', emoji: '😴', lastFmTag: 'ambient', color: Colors.deepPurple),
  ];
}
