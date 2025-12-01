// database/zonas_arqueologicas_database.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:tahoe/model/zonaArqueologicas.dart';
import 'dart:convert';

class ZonasArqueologicasDatabase {
  static final ZonasArqueologicasDatabase _instance = ZonasArqueologicasDatabase._internal();
  factory ZonasArqueologicasDatabase() => _instance;
  ZonasArqueologicasDatabase._internal();

  static Database? _database;
  static const String tableName = 'zonas_arqueologicas';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      String databasesPath = await getDatabasesPath();
      String path = join(databasesPath, 'zonas_arqueologicas.db');

      // 🚨 DESCOMENTA para resetear la base de datos (ejecuta una vez y luego comenta)
      await deleteDatabase(path);

      return await openDatabase(
        path,
        version: 2,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      print('❌ Error inicializando la base de datos: $e');
      rethrow;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    try {
      await db.execute('''
        CREATE TABLE $tableName(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nombre TEXT NOT NULL,
          fotos TEXT,
          videos TEXT,
          descripcion TEXT NOT NULL,
          precio REAL NOT NULL,
          ubicacion TEXT NOT NULL,
          costoPorPersona REAL NOT NULL
        )
      ''');
      await _insertInitialData(db);
    } catch (e) {
      print('❌ Error creando tabla o insertando datos: $e');
      rethrow;
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE $tableName ADD COLUMN videos TEXT');
      print('✅ Base de datos actualizada a versión 2 - Columna videos agregada');
    }
  }

  Future<void> _insertInitialData(Database db) async {
    final zonasIniciales = [
      {
        'nombre': "Chichén Itzá",
        'fotos': jsonEncode([
          "assets/car1.jpg",
          "assets/car2.jpg",
          "assets/car3.jpg",
        ]),
        'videos': jsonEncode([
          "assets/videos/car5.MP4",
        ]),
        'descripcion': "Una de las 7 maravillas del mundo moderno, hogar de la Pirámide de Kukulcán.",
        'precio': 85.0,
        'ubicacion': "Yucatán, México",
        'costoPorPersona': 25.0,
      },
      {
        'nombre': "Teotihuacán",
        'fotos': jsonEncode([
          "assets/car1.jpg",
          "assets/car2.jpg",
        ]),
        'videos': jsonEncode([
          "assets/videos/car6.mp4",
        ]),
        'descripcion': "Ciudad de los dioses, famosa por las Pirámides del Sol y la Luna.",
        'precio': 75.0,
        'ubicacion': "Estado de México, México",
        'costoPorPersona': 20.0,
      },
    ];

    for (final zona in zonasIniciales) {
      await db.insert(tableName, zona, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    print('✅ Datos iniciales insertados: ${zonasIniciales.length} zonas con fotos y videos');
  }

  Future<List<ZonaArqueologica>> getAllZonas() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(tableName);

    return List.generate(maps.length, (i) {
      final map = maps[i];

      // Decodificar fotos
      List<String>? fotosList;
      if (map['fotos'] != null && (map['fotos'] as String).isNotEmpty) {
        try {
          final decoded = jsonDecode(map['fotos'] as String);
          fotosList = List<String>.from(decoded);
        } catch (e) {
          print('❌ Error decodificando fotos para ${map['nombre']}: $e');
          fotosList = [];
        }
      } else {
        fotosList = [];
      }

      // Decodificar videos
      List<String>? videosList;
      if (map['videos'] != null && (map['videos'] as String).isNotEmpty) {
        try {
          final decoded = jsonDecode(map['videos'] as String);
          videosList = List<String>.from(decoded);
        } catch (e) {
          print('❌ Error decodificando videos para ${map['nombre']}: $e');
          videosList = [];
        }
      } else {
        videosList = [];
      }

      return ZonaArqueologica(
        id: map['id'] as int,
        nombre: map['nombre'] as String,
        fotos: fotosList,
        videos: videosList,
        descripcion: map['descripcion'] as String,
        precio: (map['precio'] as num).toDouble(),
        ubicacion: map['ubicacion'] as String,
        costoPorPersona: (map['costoPorPersona'] as num).toDouble(),
      );
    });
  }

  Future<int> insertZona(ZonaArqueologica zona) async {
    final db = await database;

    final mapaZona = {
      'nombre': zona.nombre,
      'fotos': jsonEncode(zona.fotos ?? []),
      'videos': jsonEncode(zona.videos ?? []),
      'descripcion': zona.descripcion,
      'precio': zona.precio,
      'ubicacion': zona.ubicacion,
      'costoPorPersona': zona.costoPorPersona,
    };

    return await db.insert(tableName, mapaZona);
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}