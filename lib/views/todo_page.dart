import 'package:flutter/material.dart';
import 'package:todo_set_state/models/todo.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});
  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final List<Todo> _todos = [];
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  void _addTodo(Todo todo) {
    setState(() {
      _todos.add(todo);
      print(_todos);
      _sortTodos();
    });
  }

  void _delete(int index) {
    setState(() {
      _todos.removeAt(index);
      _sortTodos();
    });
  }

  void _onOffTogger(Todo todo) {
    setState(() {
      todo.isCompleted = !todo.isCompleted;
      _sortTodos();
    });
  }

  void _clear() {
    _titleController.clear();
    _descriptionController.clear();
  }

  void _sortTodos() {
    _todos.sort(
      (a, b) => a.isCompleted.toString().compareTo(b.isCompleted.toString()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Text("Title"),
          TextField(controller: _titleController),
          SizedBox(height: 30),
          Text("Title"),
          TextField(controller: _descriptionController),
          SizedBox(height: 50),
          ElevatedButton(
            onPressed: () {
              if (_titleController.text.isNotEmpty) {
                _addTodo(
                  Todo(
                    title: _titleController.text,
                    description: _descriptionController.text,
                  ),
                );
                _clear();
              }
            },
            child: Text("タスク新規作成"),
          ),
          Expanded(
            child: ListView.builder(
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(
                    _todos[index].title.toString(),
                    style: TextStyle(
                      decoration: _todos[index].isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  subtitle: Text(_todos[index].description),
                  leading: IconButton(
                    onPressed: () {
                      _onOffTogger(_todos[index]);
                    },
                    icon: _todos[index].isCompleted
                        ? Icon((Icons.check_box))
                        : Icon((Icons.check_box_outline_blank)),
                  ),
                  trailing: IconButton(
                    onPressed: () {
                      _delete(index);
                    },
                    icon: Icon(Icons.delete),
                  ),
                );
              },
              itemCount: _todos.length,
            ),
          ),
        ],
      ),
    );
  }
}
