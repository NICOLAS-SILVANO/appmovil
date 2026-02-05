import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:tahoe/model/Reporte.dart';
import 'dart:convert';

class ReportesDatabase {
  static final ReportesDatabase _instance = ReportesDatabase._internal();
  factory ReportesDatabase() => _instance;
  ReportesDatabase._internal();

  static Database? _database;
  static const String tableName = 'reportes_perdidos';
  static bool _initialized = false;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      String databasesPath = await getDatabasesPath();
      String path = join(databasesPath, 'perros_perdidos.db');

      // 🚨 DESCOMENTA solo para borrar y reiniciar
      // await deleteDatabase(path);

      return await openDatabase(
        path,
        version: 3, // Cambiado a versión 3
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
          precioRecompensa REAL NOT NULL,
          ubicacionPerdido TEXT NOT NULL,
          fechaPerdida TEXT NOT NULL,
          telefonoContacto TEXT NOT NULL,
          estado TEXT DEFAULT 'Perdido'
        )
      ''');

      if (!_initialized) {
        await _insertInitialData(db);
        _initialized = true;
      }
    } catch (e) {
      print('❌ Error creando tabla: $e');
      rethrow;
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Migración de versión 2 a 3
    if (oldVersion < 3) {
      try {
        print('🔄 Migrando base de datos de versión $oldVersion a $newVersion');

        // Verificar si la tabla vieja existe con columnas antiguas
        final columns = await db.rawQuery(
          "PRAGMA table_info($tableName)"
        );

        bool tienePrecio = false;
        bool tieneUbicacion = false;
        bool tieneCostoPorPersona = false;

        for (var column in columns) {
          final name = column['name'] as String;
          if (name == 'precio') tienePrecio = true;
          if (name == 'ubicacion') tieneUbicacion = true;
          if (name == 'costoPorPersona') tieneCostoPorPersona = true;
        }

        // Si tiene columnas antiguas, migrar
        if (tienePrecio && tieneUbicacion && tieneCostoPorPersona) {
          print('📋 Migrando datos de estructura antigua...');

          // Crear tabla temporal
          await db.execute('''
            CREATE TABLE ${tableName}_temp(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nombre TEXT NOT NULL,
              fotos TEXT,
              videos TEXT,
              descripcion TEXT NOT NULL,
              precioRecompensa REAL NOT NULL,
              ubicacionPerdido TEXT NOT NULL,
              fechaPerdida TEXT NOT NULL,
              telefonoContacto TEXT NOT NULL,
              estado TEXT DEFAULT 'Perdido'
            )
          ''');

          // Copiar datos con transformación
          await db.execute('''
            INSERT INTO ${tableName}_temp
            (id, nombre, fotos, videos, descripcion, precioRecompensa,
             ubicacionPerdido, fechaPerdida, telefonoContacto, estado)
            SELECT
              id,
              nombre,
              fotos,
              videos,
              descripcion,
              precio,  -- precio -> precioRecompensa
              ubicacion,  -- ubicacion -> ubicacionPerdido
              date('now'),  -- fecha actual como default
              '555-000-0000',  -- teléfono default
              'Perdido'  -- estado default
            FROM $tableName
          ''');

          // Borrar tabla vieja
          await db.execute('DROP TABLE $tableName');

          // Renombrar tabla temporal
          await db.execute('ALTER TABLE ${tableName}_temp RENAME TO $tableName');

          print('✅ Migración completada exitosamente');
        } else {
          print('✅ La tabla ya tiene la estructura correcta');
        }

        if (oldVersion < 2) {
          await db.execute('ALTER TABLE $tableName ADD COLUMN estado TEXT DEFAULT "Perdido"');
          print('✅ Base de datos actualizada - Columna estado agregada');
        }

      } catch (e) {
        print('❌ Error en migración: $e');
        // En caso de error, recrear la tabla
        await db.execute('DROP TABLE IF EXISTS $tableName');
        await _onCreate(db, newVersion);
      }
    }
  }

  Future<void> _insertInitialData(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM $tableName')
    );

    if (count != null && count > 0) {
      print('⚠️ La tabla ya tiene $count registros');
      return;
    }

    final reportesIniciales = [
      {
        'nombre': "Firulais",
        'fotos': jsonEncode([
          "assets/car1.jpg",
          "assets/car2.jpg",
          "assets/car3.jpg",
        ]),
        'videos': jsonEncode([
          "assets/videos/car5.MP4",
        ]),
        'descripcion': "Perro labrador color amarillo, collar rojo, microchip #12345. Se perdió cerca del parque.",
        'precioRecompensa': 500.0,
        'ubicacionPerdido': "Calle Principal #123, Ocosingo, Chiapas",
        'fechaPerdida': "2024-01-15",
        'telefonoContacto': "555-123-4567",
        'estado': "Perdido",
      },
      {
        'nombre': "Rocky",
        'fotos': jsonEncode([
          "assets/car1.jpg",
          "assets/car2.jpg",
        ]),
        'videos': jsonEncode([
          "assets/videos/car6.mp4",
        ]),
        'descripcion': "Pastor alemán, 3 años, orejas puntiagudas, muy juguetón. Se escapó del jardín.",
        'precioRecompensa': 1000.0,
        'ubicacionPerdido': "Col. Centro, Ocosingo, Chiapas",
        'fechaPerdida': "2024-01-10",
        'telefonoContacto': "555-987-6543",
        'estado': "Perdido",
      },
      {
        'nombre': "Luna",
        'fotos': jsonEncode([
          "assets/car1.jpg",
          "assets/car2.jpg",
        ]),
        'videos': jsonEncode([
          "assets/videos/car6.mp4",
        ]),
        'descripcion': "Husky siberiano, ojos azules, collar con placa de identificación. Es muy tímida.",
        'precioRecompensa': 0.0,
        'ubicacionPerdido': "Av. Reforma, Ocosingo, Chiapas",
        'fechaPerdida': "2024-01-05",
        'telefonoContacto': "555-456-7890",
        'estado': "Perdido",
      },
    ];

    for (final reporte in reportesIniciales) {
      await db.insert(tableName, reporte, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    print('✅ Datos iniciales insertados: ${reportesIniciales.length} perros perdidos');
  }

  Future<List<Reporte>> getAllReportes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(tableName);

    print('📊 Obteniendo ${maps.length} reportes de la base de datos');

    return List.generate(maps.length, (i) {
      final map = maps[i];

      // Decodificar fotos
      List<String> fotosList = [];
      if (map['fotos'] != null && (map['fotos'] as String).isNotEmpty) {
        try {
          final decoded = jsonDecode(map['fotos'] as String);
          fotosList = List<String>.from(decoded);
        } catch (e) {
          print('❌ Error decodificando fotos para ${map['nombre']}: $e');
        }
      }

      // Decodificar videos
      List<String> videosList = [];
      if (map['videos'] != null && (map['videos'] as String).isNotEmpty) {
        try {
          final decoded = jsonDecode(map['videos'] as String);
          videosList = List<String>.from(decoded);
        } catch (e) {
          print('❌ Error decodificando videos para ${map['nombre']}: $e');
        }
      }

      return Reporte(
        id: map['id'] as int?,
        nombre: map['nombre'] as String,
        fotos: fotosList,
        videos: videosList,
        descripcion: map['descripcion'] as String,
        precioRecompensa: (map['precioRecompensa'] as num).toDouble(),
        ubicacionPerdido: map['ubicacionPerdido'] as String,
        fechaPerdida: map['fechaPerdida'] as String,
        telefonoContacto: map['telefonoContacto'] as String,
        estado: map['estado'] as String? ?? 'Perdido',
      );
    });
  }

  Future<int> insertReporte(Reporte reporte) async {
    final db = await database;

    final mapaReporte = {
      'nombre': reporte.nombre,
      'fotos': jsonEncode(reporte.fotos ?? []),
      'videos': jsonEncode(reporte.videos ?? []),
      'descripcion': reporte.descripcion,
      'precioRecompensa': reporte.precioRecompensa,
      'ubicacionPerdido': reporte.ubicacionPerdido,
      'fechaPerdida': reporte.fechaPerdida,
      'telefonoContacto': reporte.telefonoContacto,
      'estado': reporte.estado,
    };

    final id = await db.insert(tableName, mapaReporte);
    print('✅ Reporte insertado con ID: $id');
    return id;
  }

  Future<int> getReportCount() async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM $tableName')
    );
    return count ?? 0;
  }

  // Método para limpiar la base de datos (solo para debug)
  Future<void> clearDatabase() async {
    final db = await database;
    await db.delete(tableName);
    _initialized = false;
    print('🗑️ Base de datos limpiada');
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}