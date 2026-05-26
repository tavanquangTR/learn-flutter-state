import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_set_state/models/todo.dart';
import 'package:todo_set_state/modelviews/todo_notifier.dart';

class TodoPage extends ConsumerStatefulWidget {
  TodoPage({super.key});

  @override
  ConsumerState<TodoPage> createState() {
    return _TodoPageState();
  }
}

class _TodoPageState extends ConsumerState<TodoPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _todos = ref.watch(todoProvider);
    void _clear() {
      _titleController.clear();
      _descriptionController.clear();
    }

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
                ref
                    .read(todoProvider.notifier)
                    .addTodo(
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
                      ref.read(todoProvider.notifier).toggle(_todos[index]);
                    },
                    icon: _todos[index].isCompleted
                        ? Icon((Icons.check_box))
                        : Icon((Icons.check_box_outline_blank)),
                  ),
                  trailing: IconButton(
                    onPressed: () {
                      ref.read(todoProvider.notifier).delete(index);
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
