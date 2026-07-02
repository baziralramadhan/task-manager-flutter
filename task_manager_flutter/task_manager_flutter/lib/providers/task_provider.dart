import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../database/database_helper.dart';
import '../services/notification_service.dart';

class TaskProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Task> _tasks = [];
  bool _isLoading = false;

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;

  List<Task> get pendingTasks =>
      _tasks.where((t) => !t.isCompleted).toList();

  List<Task> get completedTasks =>
      _tasks.where((t) => t.isCompleted).toList();

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();
    _tasks = await _dbHelper.getAllTasks();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    final id = await _dbHelper.insertTask(task);
    await NotificationService.instance.scheduleTaskNotification(
      id: id,
      title: task.title,
      body: task.description,
      scheduledDate: task.deadline,
    );
    await loadTasks();
  }

  Future<void> updateTask(Task task) async {
    await _dbHelper.updateTask(task);
    if (task.id != null) {
      await NotificationService.instance.cancelNotification(task.id!);
      if (!task.isCompleted) {
        await NotificationService.instance.scheduleTaskNotification(
          id: task.id!,
          title: task.title,
          body: task.description,
          scheduledDate: task.deadline,
        );
      }
    }
    await loadTasks();
  }

  Future<void> deleteTask(int id) async {
    await _dbHelper.deleteTask(id);
    await NotificationService.instance.cancelNotification(id);
    await loadTasks();
  }

  Future<void> toggleComplete(Task task) async {
    final updated = task.copyWith(isCompleted: !task.isCompleted);
    await updateTask(updated);
  }
}
