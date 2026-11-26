// ignore_for_file: use_build_context_synchronously
// Praktikum 10: Client Flutter untuk Web Service note_app (PHP + MySQL)
// Base URL API diatur lewat --dart-define=NOTE_API=http://localhost:8077
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:http/http.dart' as http;

const String apiBase =
    String.fromEnvironment('NOTE_API', defaultValue: 'http://localhost:8077');

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter + PHP CRUD',
      theme: ThemeData(
        primaryColor: Colors.blueGrey.shade900,
        scaffoldBackgroundColor: Colors.blueGrey.shade900,
        appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent, elevation: 0),
      ),
      initialRoute: '/',
      routes: {'/': (context) => const Home()},
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => HomeState();
}

class HomeState extends State<Home> {
  List _get = [];
  final _lightColors = [
    Colors.amber.shade300,
    Colors.lightGreen.shade300,
    Colors.lightBlue.shade300,
    Colors.orange.shade300,
    Colors.pinkAccent.shade100,
    Colors.tealAccent.shade100,
  ];

  @override
  void initState() {
    super.initState();
    _getData();
  }

  Future _getData() async {
    try {
      final response = await http.get(Uri.parse('$apiBase/list.php'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _get = data;
        });
      }
    } catch (e) {
      // ignore: avoid_print
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Note List')),
      body: _get.isNotEmpty
          ? MasonryGridView.count(
              crossAxisCount: 2,
              itemCount: _get.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            Edit(id: _get[index]['id'].toString()),
                      ),
                    );
                    _getData();
                  },
                  child: Card(
                    color: _lightColors[index % _lightColors.length],
                    child: Container(
                      constraints:
                          BoxConstraints(minHeight: (index % 2 + 1) * 85),
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${_get[index]['date']}',
                              style: const TextStyle(color: Colors.black)),
                          const SizedBox(height: 10),
                          Text(
                            '${_get[index]['title']}',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text('${_get[index]['content']}',
                              style: const TextStyle(color: Colors.black87)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            )
          : const Center(
              child: Text(
                'No Data Available',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const Add()),
          );
          _getData();
        },
      ),
    );
  }
}

class Add extends StatefulWidget {
  const Add({super.key});

  @override
  State<Add> createState() => _AddState();
}

class _AddState extends State<Add> {
  final _formKey = GlobalKey<FormState>();
  var title = TextEditingController();
  var content = TextEditingController();

  Future _onSubmit() async {
    try {
      return await http.post(
        Uri.parse('$apiBase/create.php'),
        body: {'title': title.text, 'content': content.text},
      ).then((value) {
        var data = jsonDecode(value.body);
        // ignore: avoid_print
        print(data['message']);
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/', (Route<dynamic> route) => false);
      });
    } catch (e) {
      // ignore: avoid_print
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create New Note')),
      body: Form(
        key: _formKey,
        child: Container(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Title',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              TextFormField(
                controller: title,
                decoration: InputDecoration(
                  hintText: 'Type Note Title',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15.0)),
                  fillColor: Colors.white,
                  filled: true,
                ),
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                validator: (value) =>
                    value!.isEmpty ? 'Note Title is Required!' : null,
              ),
              const SizedBox(height: 20),
              const Text('Content',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              TextFormField(
                controller: content,
                keyboardType: TextInputType.multiline,
                minLines: 5,
                maxLines: null,
                decoration: InputDecoration(
                  hintText: 'Type Note Content',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15.0)),
                  fillColor: Colors.white,
                  filled: true,
                ),
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                validator: (value) =>
                    value!.isEmpty ? 'Note Content is Required!' : null,
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('Submit',
                    style: TextStyle(color: Colors.white)),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _onSubmit();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Edit extends StatefulWidget {
  final String id;
  const Edit({super.key, required this.id});

  @override
  State<Edit> createState() => _EditState();
}

class _EditState extends State<Edit> {
  final _formKey = GlobalKey<FormState>();
  var title = TextEditingController();
  var content = TextEditingController();

  @override
  void initState() {
    super.initState();
    _getData();
  }

  Future _getData() async {
    try {
      final response =
          await http.get(Uri.parse("$apiBase/detail.php?id=${widget.id}"));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          title = TextEditingController(text: data['title']);
          content = TextEditingController(text: data['content']);
        });
      }
    } catch (e) {
      // ignore: avoid_print
      print(e);
    }
  }

  Future _onUpdate(context) async {
    try {
      return await http.post(
        Uri.parse('$apiBase/update.php'),
        body: {'id': widget.id, 'title': title.text, 'content': content.text},
      ).then((value) {
        var data = jsonDecode(value.body);
        // ignore: avoid_print
        print(data['message']);
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/', (Route<dynamic> route) => false);
      });
    } catch (e) {
      // ignore: avoid_print
      print(e);
    }
  }

  Future _onDelete(context) async {
    try {
      return await http.post(
        Uri.parse('$apiBase/delete.php'),
        body: {'id': widget.id},
      ).then((value) {
        var data = jsonDecode(value.body);
        // ignore: avoid_print
        print(data['message']);
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/', (Route<dynamic> route) => false);
      });
    } catch (e) {
      // ignore: avoid_print
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Note'),
        actions: [
          Container(
            padding: const EdgeInsets.only(right: 20),
            child: IconButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      content:
                          const Text('Are you sure you want to delete this?'),
                      actions: <Widget>[
                        ElevatedButton(
                          child: const Icon(Icons.cancel),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        ElevatedButton(
                          child: const Icon(Icons.check_circle),
                          onPressed: () => _onDelete(context),
                        ),
                      ],
                    );
                  },
                );
              },
              icon: const Icon(Icons.delete),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Container(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Title',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              TextFormField(
                controller: title,
                decoration: InputDecoration(
                  hintText: 'Type Note Title',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15.0)),
                  fillColor: Colors.white,
                  filled: true,
                ),
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                validator: (value) =>
                    value!.isEmpty ? 'Note Title is Required!' : null,
              ),
              const SizedBox(height: 20),
              const Text('Content',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              TextFormField(
                controller: content,
                keyboardType: TextInputType.multiline,
                minLines: 5,
                maxLines: null,
                decoration: InputDecoration(
                  hintText: 'Type Note Content',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15.0)),
                  fillColor: Colors.white,
                  filled: true,
                ),
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                validator: (value) =>
                    value!.isEmpty ? 'Note Content is Required!' : null,
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('Submit',
                    style: TextStyle(color: Colors.white)),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    _onUpdate(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
