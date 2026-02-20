import 'package:flutter/foundation.dart';
import '../models/todo_model.dart';

enum TodoFilter { all, active, completed }

class TodoProvider extends ChangeNotifier {
  final List<Todo> _todos = [];
  TodoFilter _currentFilter = TodoFilter.all;

  TodoFilter get currentFilter => _currentFilter;

  List<Todo> get todos {
    switch (_currentFilter) {
      case TodoFilter.all:
        return List.unmodifiable(_todos);
      case TodoFilter.active:
        return List.unmodifiable(_todos.where((t) => !t.isCompleted));
      case TodoFilter.completed:
        return List.unmodifiable(_todos.where((t) => t.isCompleted));
    }
  }

  int get totalCount => _todos.length;
  int get activeCount => _todos.where((t) => !t.isCompleted).length;
  int get completedCount => _todos.where((t) => t.isCompleted).length;

  void setFilter(TodoFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  void addTodo({
    required String title,
    String description = '',
    Priority priority = Priority.medium,
  }) {
    final todo = Todo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
      priority: priority,
    );
    _todos.insert(0, todo);
    notifyListeners();
  }

  void toggleTodo(String id) {
    final index = _todos.indexWhere((t) => t.id == id);
    if (index != -1) {
      _todos[index].isCompleted = !_todos[index].isCompleted;
      notifyListeners();
    }
  }

  void deleteTodo(String id) {
    _todos.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void updateTodo({
    required String id,
    String? title,
    String? description,
    Priority? priority,
  }) {
    final index = _todos.indexWhere((t) => t.id == id);
    if (index != -1) {
      if (title != null) _todos[index].title = title;
      if (description != null) _todos[index].description = description;
      if (priority != null) _todos[index].priority = priority;
      notifyListeners();
    }
  }

  void clearCompleted() {
    _todos.removeWhere((t) => t.isCompleted);
    notifyListeners();
  }
}
