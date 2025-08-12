import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/todo.dart';
import 'dart:convert';
import 'package:weekly_date_picker/weekly_date_picker.dart';
import 'package:todo_app/add_todo_page.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Todo> todos = [];
  DateTime selectedDay = DateTime.now();
  String newTodoText = "";

  void addTodo() async {
    final newTodo = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddTodoPage(onAdd: (todo) {})),
    );

    if (newTodo != null && newTodo is Todo) {
      setState(() {
        todos.add(newTodo);
      });
      saveTask();
    }
  }

  void saveTask() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> stringList = todos
        .map((todo) => jsonEncode(todo.toJson()))
        .toList();
    await prefs.setStringList("duty_list", stringList);
  }

  void loadTask() async {
    final prefs = await SharedPreferences.getInstance();
    final storedList = prefs.getStringList("duty_list");
    if (storedList != null) {
      setState(() {
        todos = storedList
            .map((item) => Todo.fromJson(jsonDecode(item)))
            .toList();
      });
    }
  }

  void toggleTask(int index) {
    setState(() {
      todos[index].completed = !todos[index].completed;
    });
    saveTask();
  }

  @override
  void initState() {
    super.initState();
    loadTask();
  }

  Color getPriorityColor(int priority) {
    switch (priority) {
      case 1:
        return const Color.fromARGB(135, 255, 97, 85);
      case 2:
        return const Color.fromARGB(174, 252, 255, 62);
      case 3:
        return const Color.fromARGB(195, 103, 250, 108);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 229, 249),
      appBar: AppBar(
        title: const Text("To-Do List"),
        backgroundColor: const Color.fromARGB(255, 240, 220, 149),
      ),

      body: Column(
        children: [
          WeeklyDatePicker(
            selectedDay: selectedDay,
            changeDay: (day) {
              setState(() {
                selectedDay = day;
              });
            },
            enableWeeknumberText: false,
            backgroundColor: Colors.transparent,
            selectedDigitBackgroundColor: Colors.orange,
            weekdayTextColor: Colors.black,
            digitsColor: Colors.black,
            selectedDigitColor: Colors.white,
            weekdays: const ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
            daysInWeek: 7,
          ),
          Expanded(
            child: ListView(
              children: todos
                  .where(
                    (todo) =>
                        todo.date.year == selectedDay.year &&
                        todo.date.month == selectedDay.month &&
                        todo.date.day == selectedDay.day,
                  )
                  .map((todo) {
                    int index = todos.indexOf(todo);
                    return ListTile(
                      leading: Container(
                        width: 15,
                        height: 15,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: getPriorityColor(todo.priority),
                        ),
                      ),
                      title: Text(todo.text),

                      trailing: Checkbox(
                        value: todo.completed,
                        onChanged: (value) => toggleTask(index),
                        activeColor: const Color.fromARGB(255, 255, 175, 54),
                      ),
                      onTap: () => toggleTask(index),
                      onLongPress: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text("Delete Task?"),
                            content: Text(
                              "${todo.text} is not your purpose anymore",
                            ),
                            actions: [
                              TextButton(
                                child: const Text("Cancel"),
                                onPressed: () => Navigator.pop(context),
                              ),
                              TextButton(
                                child: const Text("Delete"),
                                onPressed: () {
                                  setState(() {
                                    todos.removeAt(index);
                                  });
                                  saveTask();
                                  Navigator.pop(context);
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  })
                  .toList(),
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: addTodo,
        backgroundColor: const Color.fromARGB(255, 240, 220, 149),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
