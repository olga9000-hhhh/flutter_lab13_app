import 'package:flutter/material.dart';
import 'db_helper.dart';

void main() {
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: NotesPage(),
    );
  }
}

class NotesPage extends StatefulWidget {
  @override
  _NotesPageState createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  List<Map<String, dynamic>> notes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  Future<void> loadNotes() async {
    notes = await DBHelper.instance.getNotes();
    setState(() {});
  }

  Future<void> addNote() async {
    if (!_formKey.currentState!.validate()) return;

    final note = {
      'text': _controller.text.trim(),
      'date': DateTime.now().toString().substring(0, 16)
    };

    await DBHelper.instance.insertNote(note);

    _controller.clear();
    await loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мої нотатки (SQLite)'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Form(
              key: _formKey,
              child: TextFormField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: 'Введіть нотатку...',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Нотатка не може бути пустою!';
                  }
                  return null;
                },
              ),
            ),
          ),
          ElevatedButton(
            onPressed: addNote,
            child: const Text('Додати нотатку'),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: notes.isEmpty
                ? const Center(child: Text('Немає нотаток'))
                : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                return Card(
                  child: ListTile(
                    title: Text(notes[index]['text']),
                    subtitle: Text("Створено: ${notes[index]['date']}"),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
