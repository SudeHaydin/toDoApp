import 'package:flutter/material.dart';
import 'todo.dart';
import 'package:weekly_date_picker/weekly_date_picker.dart';
import 'package:intl/intl.dart';

class AddTodoPage extends StatefulWidget {
  final Function(Todo) onAdd;

  AddTodoPage({Key? key, required this.onAdd}) : super(key: key);

  @override
  State<AddTodoPage> createState() => AddTodoPageState();
}

class AddTodoPageState extends State<AddTodoPage> {
  final textController = TextEditingController();
  int priority = 2;
  DateTime selectedDate = DateTime.now();

  void selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  void saveTodo() {
    if (textController.text.isNotEmpty) {
      final todo = Todo(
        // buraya bak
        text: textController.text,
        priority: priority,
        date: selectedDate,
      );
      widget.onAdd(todo);
      Navigator.pop(context, todo);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 229, 249),
      appBar: AppBar(
        title: const Text("Add new duty"),
        backgroundColor: const Color.fromARGB(255, 240, 220, 149),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: textController,
              //kullanıcının görev metni yazacağı kutu
              decoration: const InputDecoration(labelText: "Duty"),
            ),
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange, width: 2),
              ),
              child: DropdownButton<int>(
                value: priority,
                underline: const SizedBox(), // Alt çizgiyi kaldırdık
                dropdownColor: const Color.fromARGB(255, 240, 220, 149),
                items: const [
                  DropdownMenuItem(value: 1, child: Text("high priority")),
                  DropdownMenuItem(value: 2, child: Text("normal priority")),
                  DropdownMenuItem(value: 3, child: Text("low priority")),
                ],
                onChanged: (value) {
                  setState(() {
                    priority = value!;
                  });
                },
              ),
            ),

            const SizedBox(height: 10),
            WeeklyDatePicker(
              selectedDay: selectedDate,
              changeDay: (value) {
                setState(() {
                  selectedDate = value;
                });
              },
              enableWeeknumberText: false,
              backgroundColor: Colors.transparent,
              selectedDigitBackgroundColor: Colors.orangeAccent,
              weekdayTextColor: Colors.black,
              digitsColor: Colors.black,
              selectedDigitColor: Colors.white,
              weekdays: const ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
            ),

            const Spacer(),
            ElevatedButton(
              onPressed: saveTodo,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 240, 220, 149),
              ),

              child: const Text("save"),
            ),

            // aradaki boşulukları doldurarak butonun alta yapışmasını sağlar.
          ],
        ),
      ),
    );
  }
}
