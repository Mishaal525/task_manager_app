import 'task_model.dart';

class TaskService {
  // This simulates your cloud-based data handling
  static List<Task> _mockDatabase = [];

  // Mimics a real-time fetch from a database
  static Future<List<Task>> fetchTasks() async {
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate network lag
    return _mockDatabase;
  }

  static Future<void> saveToDatabase(Task task) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _mockDatabase.add(task);
  }

  static Future<void> updateInDatabase(String id, bool status) async {
    int index = _mockDatabase.indexWhere((t) => t.id == id);
    if (index != -1) _mockDatabase[index].isCompleted = status;
  }

  static Future<void> removeFromDatabase(String id) async {
    _mockDatabase.removeWhere((t) => t.id == id);
  }
}