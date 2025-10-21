// lib/database_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'models/libros.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('libros.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE libros(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        autor TEXT NOT NULL,
        paginas INTEGER NOT NULL
      )
    ''');
  }

  // ✅ Insertar libro
  Future<int> insertLibro(Libro libro) async {
    final db = await database;
    final id = await db.insert('libros', libro.toMap());
    print('✅ Libro insertado con id $id');
    return id;
  }

  // ✅ Obtener todos los libros
  Future<List<Libro>> getAllLibros() async {
    final db = await database;
    final maps = await db.query('libros', orderBy: 'id DESC');
    return maps.map((m) => Libro.fromMap(m)).toList();
  }

  // ✅ Actualizar libro
  Future<int> updateLibro(Libro libro) async {
    final db = await database;
    return await db.update(
      'libros',
      libro.toMap(),
      where: 'id = ?',
      whereArgs: [libro.id],
    );
  }

  // ✅ Eliminar libro
  Future<int> deleteLibro(int id) async {
    final db = await database;
    return await db.delete('libros', where: 'id = ?', whereArgs: [id]);
  }

  // Cerrar BD (opcional)
  Future close() async {
    final db = await database;
    db.close();
  }
}
