class Todo {
  String text;
  int priority;
  DateTime date;
  bool completed;

  Todo({
    required this.text,
    required this.priority,
    required this.date,
    this.completed = false,
  });

  Map<String, dynamic> toJson() => {
    //nesneyi json'a dönüştürmeden önce ara olan map formatı
    'text': text,
    'priority': priority,
    'date': date.toIso8601String(),
    'completed': completed,
  };

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
    //jsondan gelen veriyi kullanarak todo listesi oluşturma
    text: json['text'],
    priority: json['priority'],
    date: DateTime.parse(json['date']),
    completed: json['completed'],
  );
}
