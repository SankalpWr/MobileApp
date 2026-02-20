import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/providers/todo_provider.dart';
import 'package:mobile_app/models/todo_model.dart';

void main() {
  group('TodoProvider', () {
    late TodoProvider provider;

    setUp(() {
      provider = TodoProvider();
    });

    test('starts with empty list', () {
      expect(provider.totalCount, 0);
      expect(provider.activeCount, 0);
      expect(provider.completedCount, 0);
    });

    test('adds a todo', () {
      provider.addTodo(title: 'Test Task');
      expect(provider.totalCount, 1);
      expect(provider.activeCount, 1);
      expect(provider.todos.first.title, 'Test Task');
    });

    test('toggles a todo', () {
      provider.addTodo(title: 'Test Task');
      final id = provider.todos.first.id;
      provider.toggleTodo(id);
      expect(provider.completedCount, 1);
      expect(provider.activeCount, 0);
    });

    test('deletes a todo', () {
      provider.addTodo(title: 'Test Task');
      final id = provider.todos.first.id;
      provider.deleteTodo(id);
      expect(provider.totalCount, 0);
    });

    test('filters active todos', () {
      provider.addTodo(title: 'Active');
      provider.addTodo(title: 'Done');
      provider.toggleTodo(provider.todos.first.id);
      provider.setFilter(TodoFilter.active);
      expect(provider.todos.length, 1);
      expect(provider.todos.first.title, 'Active');
    });

    test('updates a todo', () {
      provider.addTodo(title: 'Old Title');
      final id = provider.todos.first.id;
      provider.updateTodo(id: id, title: 'New Title', priority: Priority.high);
      expect(provider.todos.first.title, 'New Title');
      expect(provider.todos.first.priority, Priority.high);
    });

    test('clears completed todos', () {
      provider.addTodo(title: 'Keep');
      provider.addTodo(title: 'Remove');
      provider.toggleTodo(provider.todos.first.id);
      provider.clearCompleted();
      expect(provider.totalCount, 1);
      expect(provider.todos.first.title, 'Keep');
    });
  });
}
