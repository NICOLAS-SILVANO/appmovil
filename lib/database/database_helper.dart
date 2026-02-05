import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:tahoe/model/UsuarioModel.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tahoe.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE usuarios(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        username TEXT NOT NULL UNIQUE,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        isActive INTEGER DEFAULT 1
      )
    ''');

    // Insertar usuarios por defecto al crear la base de datos
    await _insertDefaultUsers(db);
  }

  Future<void> _insertDefaultUsers(Database db) async {
    final defaultUsers = [
      {
        'nombre': 'Nicolas',
        'username': 'nicolas',
        'email': 'nicolas@tahoe.com',
        'password': 'nicolas123',
        'createdAt': DateTime.now().toIso8601String(),
        'isActive': 1
      },
    ];

    for (var user in defaultUsers) {
      await db.insert('usuarios', user);
    }
  }

  // --- OPERACIONES CRUD ---

  Future<int> insertUsuario(Usuario usuario, String nombre, String email) async {
    final db = await database;
    return await db.insert('usuarios', {
      'nombre': nombre,
      'username': usuario.username,
      'email': email,
      'password': usuario.password,
      'createdAt': usuario.createdAt.toIso8601String(),
      'isActive': usuario.isActive ? 1 : 0,
    });
  }

  // CORREGIDO: Ahora retorna todos los campos del usuario
  Future<Usuario?> getUsuarioByUsername(String username) async {
    final db = await database;
    final result = await db.query(
      'usuarios',
      where: 'username = ?',
      whereArgs: [username],
    );

    if (result.isNotEmpty) {
      final map = result.first;
      return Usuario(
        id: map['id'] as int?,
        nombre: map['nombre'] as String,
        username: map['username'] as String,
        email: map['email'] as String,
        password: map['password'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
        isActive: (map['isActive'] as int) == 1,
      );
    }
    return null;
  }

  // Método adicional para obtener usuario por ID
  Future<Usuario?> getUsuarioById(int id) async {
    final db = await database;
    final result = await db.query(
      'usuarios',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      final map = result.first;
      return Usuario(
        id: map['id'] as int?,
        nombre: map['nombre'] as String,
        username: map['username'] as String,
        email: map['email'] as String,
        password: map['password'] as String,
        createdAt: DateTime.parse(map['createdAt'] as String),
        isActive: (map['isActive'] as int) == 1,
      );
    }
    return null;
  }

  // --- VALIDACIONES ---

  Future<bool> usuarioExiste(String username) async {
    final db = await database;
    final result = await db.query(
      'usuarios',
      where: 'username = ?',
      whereArgs: [username],
    );
    return result.isNotEmpty;
  }

  Future<bool> emailExiste(String email) async {
    final db = await database;
    final result = await db.query(
      'usuarios',
      where: 'email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty;
  }

  Future<bool> validarCredenciales(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'usuarios',
      where: 'username = ? AND password = ? AND isActive = 1',
      whereArgs: [username, password],
    );
    return result.isNotEmpty;
  }

  // Método para actualizar usuario
  Future<int> updateUsuario(Usuario usuario) async {
    final db = await database;
    return await db.update(
      'usuarios',
      {
        'nombre': usuario.nombre,
        'username': usuario.username,
        'email': usuario.email,
        'password': usuario.password,
        'isActive': usuario.isActive ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [usuario.id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}