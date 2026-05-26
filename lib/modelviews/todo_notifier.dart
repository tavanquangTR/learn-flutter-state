import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_set_state/models/todo.dart';

final todoProvider = NotifierProvider<TodoNotifier, List<Todo>>(
  TodoNotifier.new,
);

class TodoNotifier extends Notifier<List<Todo>> {
  final List<Todo> _todos = [];
  List<Todo> get todos => _todos;

  @override
  List<Todo> build() {
    return [];
  }

  void addTodo(Todo todo) {
    state = [...state, todo];
    _sort();
  }

  void delete(int index) {
    final list = [...state];
    list.removeAt(index);
    state = list;
  }

  void toggle(Todo todo) {
    state = state.map((t) {
      if (t == todo) return t..isCompleted = !t.isCompleted;
      return t;
    }).toList();
    _sort();
  }

  void _sort() {
    state = [...state]
      ..sort(
        (a, b) => a.isCompleted.toString().compareTo(b.isCompleted.toString()),
      );
  }
}
