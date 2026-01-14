import 'package:flutter/material.dart';

class Task {
  String id;
  String title;
  String description;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
  });
}

class TaskService {
  static List<Task> tasks = [];

  // This logic runs in the background
  static Future<void> syncRecord(String action, Task task) async {
    await Future.delayed(const Duration(milliseconds: 700)); // Simulate network latency
    print("LOG: Database $action Success for ID: ${task.id}");
  }
}