import 'package:flutter/material.dart';
import 'package:todo_set_state/models/todo.dart';

class TodoNotifier extends ChangeNotifier {
  final List<Todo> _todos = [];
  List<Todo> get todos => _todos;

  void addTodo(Todo todo) {
    _todos.add(todo);
    _sortTodo();
    notifyListeners();
  }

  void delete(int index) {
    _todos.removeAt(index);
    notifyListeners();
  }

  void toggle(Todo todo) {
    todo.isCompleted = !todo.isCompleted;
    _sortTodo();
    notifyListeners();
  }

  void _sortTodo() {
    _todos.sort(
      (a, b) => a.isCompleted.toString().compareTo(b.isCompleted.toString()),
    );
  }
}
