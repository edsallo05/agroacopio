import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Una sola fila: la sesión del productor y la URL del servidor.
@DataClassName('SesionData')
class Sesion extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get codigo => text().nullable()();
  TextColumn get productorId => text().nullable()();
  TextColumn get servidorUrl => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Último dato conocido de cada consulta, guardado como JSON.
/// Sirve para abrir la app sin conexión y mostrar lotes, cuenta y precios.
@DataClassName('CacheData')
class CacheEntries extends Table {
  TextColumn get clave => text()();
  TextColumn get contenido => text()();
  DateTimeColumn get actualizado => dateTime()();

  @override
  Set<Column> get primaryKey => {clave};
}

@DriftDatabase(tables: [Sesion, CacheEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_abrir());

  @override
  int get schemaVersion => 1;

  Future<SesionData?> leerSesion() => select(sesion).getSingleOrNull();

  Future<void> guardarSesion(SesionCompanion datos) => into(sesion).insertOnConflictUpdate(datos);

  Future<void> guardarCache(String clave, String json) => into(cacheEntries).insertOnConflictUpdate(
        CacheEntriesCompanion.insert(clave: clave, contenido: json, actualizado: DateTime.now()),
      );

  Future<CacheData?> leerCache(String clave) =>
      (select(cacheEntries)..where((t) => t.clave.equals(clave))).getSingleOrNull();

  static QueryExecutor _abrir() => LazyDatabase(() async {
        final carpeta = await getApplicationDocumentsDirectory();
        return NativeDatabase.createInBackground(File(p.join(carpeta.path, 'agroacopio.sqlite')));
      });
}
