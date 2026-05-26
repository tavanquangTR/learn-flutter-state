import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todo_set_state/modelviews/todo_notifier.dart';
import 'package:todo_set_state/views/todo_page.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TodoNotifier(),
      child: MaterialApp(home: TodoPage()),
    ),
  );
}
