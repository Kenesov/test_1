// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/book.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();
  List<Book> books = [];
  final _titleCtrl = TextEditingController();
  final _authorCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();

  String _selectedStorage = 'SharedPreferences';

  final List<String> storages = [
    'SharedPreferences',
    'SecureStorage',
    'Hive',
    'Isar',
  ];

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    books = await _storage.getAllBooks(_selectedStorage);
    setState(() {});
  }

  Future<void> _addBook() async {
    if (_titleCtrl.text.isEmpty || _authorCtrl.text.isEmpty) return;

    final book = Book(
      title: _titleCtrl.text,
      author: _authorCtrl.text,
      year: int.tryParse(_yearCtrl.text) ?? 2024,
    );

    await _storage.saveBook(_selectedStorage, book);
    _titleCtrl.clear();
    _authorCtrl.clear();
    _yearCtrl.clear();
    _loadBooks();
  }

  Future<void> _deleteBook(Book book) async {
    await _storage.deleteBook(_selectedStorage, book);
    _loadBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Storage Tester'),
        actions: [
          DropdownButton<String>(
            value: _selectedStorage,
            items: storages
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (val) {
              setState(() => _selectedStorage = val!);
              _loadBooks();
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Hozirgi storage: $_selectedStorage',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            TextField(controller: _authorCtrl, decoration: const InputDecoration(labelText: 'Author')),
            TextField(
              controller: _yearCtrl,
              decoration: const InputDecoration(labelText: 'Year'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _addBook, child: const Text('Add Book')),
            const Divider(height: 40),
            Expanded(
              child: books.isEmpty
                  ? const Center(child: Text('No books yet'))
                  : ListView.builder(
                itemCount: books.length,
                itemBuilder: (_, i) {
                  final book = books[i];
                  return ListTile(
                    title: Text(book.title),
                    subtitle: Text('${book.author} — ${book.year}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteBook(book),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}