import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/user_model.dart';

class UserDatabase {
  static final UserDatabase _instance = UserDatabase._internal();
  factory UserDatabase() => _instance;
  UserDatabase._internal();

  static Database? _database;
  bool _isInitialized = false;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      String path = join(await getDatabasesPath(), 'tahoe_users.db');

      return await openDatabase(
        path,
        version: 1,
        onCreate: _createDatabase,
        // ✅ ELIMINAR onConfigure TEMPORALMENTE
      );
    } catch (e) {
      print('❌ Error en _initDatabase: $e');
      rethrow;
    }
  }

  Future<void> _createDatabase(Database db, int version) async {
    try {
      await db.execute('''
        CREATE TABLE users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nombre TEXT NOT NULL,
          email TEXT UNIQUE NOT NULL,
          tipoUsuario TEXT NOT NULL,
          edad INTEGER NOT NULL DEFAULT 0,
          nacionalidad TEXT NOT NULL DEFAULT 'No especificada',
          intereses TEXT NOT NULL DEFAULT 'No especificados',
          fotoPerfil TEXT,
          fechaCreacion TEXT NOT NULL,
          fechaActualizacion TEXT
        )
      ''');

      // Insertar usuario demo
      await _insertDemoUser(db);

      print('✅ Base de datos creada exitosamente');
    } catch (e) {
      print('❌ Error en _createDatabase: $e');
      rethrow;
    }
  }

  Future<void> _insertDemoUser(Database db) async {
    try {
      final demoUser = UserModel(
        nombre: 'Nicolas Martinez',
        email: 'nicolas@gmail.com',
        tipoUsuario: 'Turista',
        edad: 23,
        nacionalidad: 'Mexicano',
        intereses: 'Camping, rodadas, caminatas',
        fechaCreacion: DateTime.now(),
      );

      await db.insert('users', demoUser.toMap());

      print('✅ Usuario demo insertado');
    } catch (e) {
      print('⚠️ Error insertando usuario demo: $e');
      // No rethrow - no es crítico
    }
  }

  // ✅ MÉTODO MEJORADO PARA CONFIGURAR WAL (OPCIONAL)
  Future<void> configureWALMode() async {
    try {
      final db = await database;
      await db.execute('PRAGMA journal_mode = WAL');
      print('✅ Modo WAL configurado');
    } catch (e) {
      print('⚠️ No se pudo configurar WAL: $e');
      // Ignorar el error - no es crítico
    }
  }

  // Obtener usuario principal
  Future<UserModel?> getMainUser() async {
    try {
      final db = await database;
      final maps = await db.query(
        'users',
        orderBy: 'id ASC',
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return UserModel.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('❌ Error en getMainUser(): $e');
      return null;
    }
  }

  // Actualizar usuario
  Future<int> updateUser(UserModel user) async {
    try {
      if (user.id == null) {
        throw ArgumentError('El usuario debe tener un ID para actualizar');
      }

      final db = await database;
      final updatedUser = user.copyWith(
        fechaActualizacion: DateTime.now(),
      );

      final result = await db.update(
        'users',
        updatedUser.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );

      print('✅ Usuario ${user.id} actualizado: $result filas afectadas');
      return result;
    } catch (e) {
      print('❌ Error en updateUser(${user.id}): $e');
      return 0;
    }
  }

  // Actualizar foto de perfil
  Future<bool> updateProfilePhoto(int userId, String photoPath) async {
    try {
      final db = await database;
      final result = await db.update(
        'users',
        {
          'fotoPerfil': photoPath.isEmpty ? null : photoPath,
          'fechaActualizacion': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [userId],
      );

      final success = result > 0;
      print('✅ Foto actualizada para usuario $userId: $success');
      return success;
    } catch (e) {
      print('❌ Error en updateProfilePhoto($userId): $e');
      return false;
    }
  }

  // Cerrar base de datos
  Future<void> close() async {
    try {
      if (_database != null) {
        await _database!.close();
        _database = null;
        _isInitialized = false;
        print('✅ Base de datos cerrada');
      }
    } catch (e) {
      print('❌ Error cerrando base de datos: $e');
    }
  }
}