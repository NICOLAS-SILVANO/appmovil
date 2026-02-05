// database/reportes_controller.dart
import 'package:tahoe/database/Reportes_database.dart';
import 'package:tahoe/model/Reporte.dart';

class ReportesController {
  final ReportesDatabase _database;

  ReportesController() : _database = ReportesDatabase();

  Future<List<Reporte>> getAllReportes() async {
    final reportes = await _database.getAllReportes();

    return reportes.map((reporte) {
      // Agregar información adicional a la descripción
      final tieneRecompensa = reporte.tieneRecompensa ? "Ofrece recompensa" : "Sin recompensa";
      final estadoInfo = "Estado: ${reporte.estado}";

      return reporte.copyWith(
        descripcion: "${reporte.descripcion}\n\n$tieneRecompensa • $estadoInfo"
      );
    }).toList();
  }

  Future<int> insertReporte(Reporte reporte) async {
    return await _database.insertReporte(reporte);
  }

  Future<void> close() async {
    await _database.close();
  }
}