// lib/models/book.dart
import 'package:hive/hive.dart';
import 'package:isar/isar.dart';

part 'book.g.dart'; // hive_generator va isar_generator uchun

@HiveType(typeId: 0)
@collection // Isar uchun
class Book {
  @HiveField(0)
  Id id = Isar.autoIncrement; // Isar uchun auto increment

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String author;

  @HiveField(3)
  final int year;

  Book({required this.title, required this.author, required this.year});

  // JSON uchun
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'year': year,
  };

  factory Book.fromJson(Map<String, dynamic> json) => Book(
    title: json['title'] as String,
    author: json['author'] as String,
    year: json['year'] as int,
  )..id = json['id'] as int? ?? Isar.autoIncrement;
}