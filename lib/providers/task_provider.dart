import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../models/api_response.dart';
import '../services/api_service.dart';

enum TaskStatus2 { loading, loaded, error }

class TaskProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  TaskStatus2 _status = TaskStatus2.loaded;
  List<Task> _tasks = [];
  String? _errorMessage;
  String _selectedFilter = 'All';

  // Getters
  TaskStatus2 get status => _status;
  List<Task> get tasks => _tasks;
  String? get errorMessage => _errorMessage;
  String get selectedFilter => _selectedFilter;
  bool get isLoading => _status == TaskStatus2.loading;

  // Filtered tasks
  List<Task> get filteredTasks {
    switch (_selectedFilter) {
      case 'Pending':
        return _tasks
            .where((task) => task.status == TaskStatus.pending)
            .toList();
      case 'In Progress':
        return _tasks
            .where((task) => task.status == TaskStatus.inProgress)
            .toList();
      case 'Completed':
        return _tasks
            .where((task) => task.status == TaskStatus.completed)
            .toList();
      default:
        return _tasks;
    }
  }

  // Statistics
  int get totalTasks => _tasks.length;
  int get completedTasksCount =>
      _tasks.where((task) => task.status == TaskStatus.completed).length;
  int get pendingTasksCount =>
      _tasks.where((task) => task.status == TaskStatus.pending).length;
  int get inProgressTasksCount =>
      _tasks.where((task) => task.status == TaskStatus.inProgress).length;

  // Set filter
  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  // Load tasks
  Future<void> loadTasks({bool silent = false}) async {
    if (!silent) {
      _setLoading();
    }

    try {
      final response = await _apiService.getTasks();

      if (response.success && response.data != null) {
        _tasks = response.data!;
        _status = TaskStatus2.loaded;
        _errorMessage = null;
      } else {
        if (!silent) {
          _setError(response.message);
        }
      }
    } catch (e) {
      if (!silent) {
        _setError('Failed to load tasks: $e');
      }
    }

    notifyListeners();
  }

  // Create task
  Future<bool> createTask(Task task) async {
    _setLoading();

    try {
      final response = await _apiService.createTask(task);

      if (response.success && response.data != null) {
        // Refresh from server to ensure data consistency
        await loadTasks(silent: true);
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('Failed to create task: $e');
      return false;
    }
  }

  // Update task
  Future<bool> updateTask(int taskId, Task task) async {
    _setLoading();

    try {
      final response = await _apiService.updateTask(taskId, task);

      if (response.success && response.data != null) {
        final index = _tasks.indexWhere((t) => t.id == taskId);
        if (index != -1) {
          _tasks[index] = response.data!;
        }
        _status = TaskStatus2.loaded;
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('Failed to update task: $e');
      return false;
    }
  }

  // Delete task
  Future<bool> deleteTask(int taskId) async {
    _setLoading();

    try {
      final response = await _apiService.deleteTask(taskId);

      if (response.success) {
        _tasks.removeWhere((task) => task.id == taskId);
        _status = TaskStatus2.loaded;
        _errorMessage = null;
        notifyListeners();
        return true;
      } else {
        _setError(response.message);
        return false;
      }
    } catch (e) {
      _setError('Failed to delete task: $e');
      return false;
    }
  }

  // Toggle task completion
  Future<bool> toggleTaskCompletion(Task task) async {
    if (task.id == null) return false;

    try {
      // Store original status before optimistic update
      final originalStatus = task.status;
      final newStatus = originalStatus == TaskStatus.completed
          ? TaskStatus.pending
          : TaskStatus.completed;

      // Optimistic update
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = task.copyWith(status: newStatus);
        notifyListeners();
      }

      ApiResponse response;
      // Always use updateTask for status changes instead of completeTask
      final updatedTask = task.copyWith(status: newStatus);

      response = await _apiService.updateTask(task.id!, updatedTask);

      if (response.data != null) {}

      if (response.success) {
        // Update the specific task with server response if e
        if (response.data != null && response.data is Task) {
          if (index != -1) {
            _tasks[index] = response.data as Task;
            notifyListeners();
          }
        } else {
          // If no data in response, keep the optimistic update
        }
        return true;
      } else {
        // Revert optimistic update on failure
        if (index != -1) {
          _tasks[index] = task;
          notifyListeners();
        }
        // Don't set error state for toggle failures, just return false
        return false;
      }
    } catch (e) {
      // Revert optimistic update on error
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = task;
        notifyListeners();
      }
      // Don't set error state for toggle failures, just return false
      return false;
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Private methods
  void _setLoading() {
    _status = TaskStatus2.loading;
    _errorMessage = null;
  }

  void _setError(String message) {
    _status = TaskStatus2.error;
    _errorMessage = message;
    notifyListeners();
  }
}
