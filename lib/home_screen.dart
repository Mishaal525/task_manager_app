import 'package:flutter/material.dart';
import 'task_model.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSyncing = false;

  void _showStatus(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }

  void _editTask(Task task) {
    final tController = TextEditingController(text: task.title);
    final dController = TextEditingController(text: task.description);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Update Task"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: tController, decoration: const InputDecoration(labelText: "Title")),
            TextField(controller: dController, decoration: const InputDecoration(labelText: "Description")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              setState(() => _isSyncing = true);
              Navigator.pop(context);

              // Simulate Database Update
              task.title = tController.text;
              task.description = dController.text;
              await TaskService.syncRecord("UPDATE", task);

              setState(() => _isSyncing = false);
              _showStatus("Changes saved successfully");
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Task Manager"),
        actions: [if (_isSyncing) const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))],
      ),
      body: TaskService.tasks.isEmpty
          ? const Center(child: Text("No tasks found"))
          : ListView.builder(
        itemCount: TaskService.tasks.length,
        itemBuilder: (ctx, i) {
          final task = TaskService.tasks[i];
          return ListTile(
            leading: Checkbox(
              value: task.isCompleted,
              onChanged: (val) async {
                setState(() {
                  task.isCompleted = val!;
                  _isSyncing = true;
                });
                await TaskService.syncRecord("STATUS_TOGGLE", task);
                setState(() => _isSyncing = false);
              },
            ),
            title: Text(task.title, style: TextStyle(decoration: task.isCompleted ? TextDecoration.lineThrough : null)),
            subtitle: Text(task.description),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editTask(task)),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    setState(() => _isSyncing = true);
                    await TaskService.syncRecord("DELETE", task);
                    setState(() {
                      TaskService.tasks.removeAt(i);
                      _isSyncing = false;
                    });
                    _showStatus("Task deleted");
                  },
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final refresh = await Navigator.push(context, MaterialPageRoute(builder: (c) => const AddTaskScreen()));
          if (refresh == true) setState(() {});
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}