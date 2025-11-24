// lib/services/storage_service.dart
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';

class StorageService {
  late SharedPreferences _prefs;
  final FlutterSecureStorage _secure = FlutterSecureStorage();
  late Box<Book> _hiveBox;
  late Isar _isar;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    // Hive
    await Hive.initFlutter();
    Hive.registerAdapter(BookAdapter());
    _hiveBox = await Hive.openBox<Book>('booksBox');

    // Isar
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open([BookSchema], directory: dir.path);
  }

  // ==================== SharedPreferences ====================
  Future<void> _saveShared(Book book) async {
    final list = _prefs.getStringList('books') ?? [];
    list.removeWhere((e) => jsonDecode(e)['id'] == book.id);
    list.add(jsonEncode(book.toJson()));
    await _prefs.setStringList('books', list);
  }

  Future<List<Book>> _getAllShared() async {
    final list = _prefs.getStringList('books') ?? [];
    return list.map((e) => Book.fromJson(jsonDecode(e))).toList();
  }

  Future<void> _deleteShared(Book book) async {
    final list = _prefs.getStringList('books') ?? [];
    list.removeWhere((e) => jsonDecode(e)['id'] == book.id);
    await _prefs.setStringList('books', list);
  }

  // ==================== Secure Storage ====================
  Future<void> _saveSecure(Book book) async {
    await _secure.write(key: 'book_${book.id}', value: jsonEncode(book.toJson()));
    final idsRaw = await _secure.read(key: 'book_ids') ?? '';
    final ids = idsRaw.isEmpty ? <String>[] : idsRaw.split(',');
    if (!ids.contains(book.id.toString())) {
      ids.add(book.id.toString());
      await _secure.write(key: 'book_ids', value: ids.join(','));
    }
  }

  Future<List<Book>> _getAllSecure() async {
    final idsRaw = await _secure.read(key: 'book_ids') ?? '';
    if (idsRaw.isEmpty) return <Book>[];

    final ids = idsRaw.split(',');
    final List<Book> books = [];

    for (var id in ids) {
      final data = await _secure.read(key: 'book_$id');
      if (data != null) {
        books.add(Book.fromJson(jsonDecode(data)));
      }
    }
    return books;
  }

  Future<void> _deleteSecure(Book book) async {
    await _secure.delete(key: 'book_${book.id}');
    final idsRaw = await _secure.read(key: 'book_ids') ?? '';
    if (idsRaw.isEmpty) return;

    final ids = idsRaw.split(',')..remove(book.id.toString());
    if (ids.isEmpty) {
      await _secure.delete(key: 'book_ids');
    } else {
      await _secure.write(key: 'book_ids', value: ids.join(','));
    }
  }

  // ==================== Hive ====================
  Future<void> _saveHive(Book book) async => await _hiveBox.put(book.id, book);

  Future<List<Book>> _getAllHive() async => _hiveBox.values.toList();

  Future<void> _deleteHive(Book book) async => await _hiveBox.delete(book.id);

  // ==================== Isar ====================
  Future<void> _saveIsar(Book book) async {
    await _isar.writeTxn(() async {
      await _isar.books.put(book);
    });
  }

  Future<List<Book>> _getAllIsar() async {
    return await _isar.books.where().findAll();
  }

  Future<void> _deleteIsar(Book book) async {
    await _isar.writeTxn(() async {
      await _isar.books.delete(book.id);
    });
  }

  // ==================== UMUMIY METODLAR ====================
  Future<void> saveBook(String storageType, Book book) async {
    // Yangi kitobga ID berish
    if (book.id <= 0) {
      final all = await getAllBooks(storageType);
      final maxId = all.isEmpty ? 0 : all.map((e) => e.id).reduce((a, b) => a > b ? a : b);
      book.id = maxId + 1;
    }

    switch (storageType) {
      case 'SharedPreferences':
        await _saveShared(book);
        break;
      case 'SecureStorage':
        await _saveSecure(book);
        break;
      case 'Hive':
        await _saveHive(book);
        break;
      case 'Isar':
        await _saveIsar(book);
        break;
    }
  }

  Future<List<Book>> getAllBooks(String storageType) async {
    switch (storageType) {
      case 'SharedPreferences':
        return await _getAllShared();
      case 'SecureStorage':
        return await _getAllSecure();
      case 'Hive':
        return await _getAllHive();
      case 'Isar':
        return await _getAllIsar();
      default:
        return <Book>[];
    }
  }

  Future<void> deleteBook(String storageType, Book book) async {
    switch (storageType) {
      case 'SharedPreferences':
        await _deleteShared(book);
        break;
      case 'SecureStorage':
        await _deleteSecure(book);
        break;
      case 'Hive':
        await _deleteHive(book);
        break;
      case 'Isar':
        await _deleteIsar(book);
        break;
    }
  }
}