import 'package:flutter/material.dart';

class Event {
  String id;
  String title;
  String category;
  DateTime date;
  TimeOfDay time;
  String description;
  String? imagePath;
  String? videoUrl;

  Event({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.time,
    required this.description,
    this.imagePath,
    this.videoUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'date': date.toIso8601String(),
      'time': '${time.hour}:${time.minute}',
      'description': description,
      'imagePath': imagePath,
      'videoUrl': videoUrl,
    };
  }

  factory Event.fromJson(Map<String, dynamic> json) {
    final timeParts = json['time'].split(':');
    return Event(
      id: json['id'],
      title: json['title'],
      category: json['category'],
      date: DateTime.parse(json['date']),
      time: TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      ),
      description: json['description'],
      imagePath: json['imagePath'],
      videoUrl: json['videoUrl'],
    );
  }
}
