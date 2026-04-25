// Flutter Live Preview App - main.dart

import 'package:flutter/material.dart';

void main() {
  runApp(const LivePreviewApp());
}

class LivePreviewApp extends StatelessWidget {
  const LivePreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Live Preview',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: const EditorScreen(),
    );
  }
}

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final TextEditingController controller = TextEditingController(
    text: 'title: My App\ntext: Hello\ncolor: blue',
  );

  Map<String, String> parseCode(String code) {
    final lines = code.split('\n');
    final map = <String, String>{};
    for (var l in lines) {
      if (l.contains(':')) {
        final parts = l.split(':');
        map[parts[0].trim()] = parts.sublist(1).join(':').trim();
      }
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final data = parseCode(controller.text);

    Color bg;
    switch (data['color']) {
      case 'red':
        bg = Colors.red;
        break;
      case 'green':
        bg = Colors.green;
        break;
      default:
        bg = Colors.blue;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Live Preview'),
      ),
      body: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: controller,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Write pseudo Flutter code...',
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Container(
                width: 250,
                height: 500,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      data['title'] ?? 'My App',
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      data['text'] ?? 'Hello',
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
