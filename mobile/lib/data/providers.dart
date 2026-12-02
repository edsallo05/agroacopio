import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocketbase/pocketbase.dart';

import '../config/app_config.dart';
import '../viewmodels/session_viewmodel.dart';
import 'local/app_database.dart';
import 'repositories/catalog_repository.dart';
import 'repositories/lot_repository.dart';
import 'repositories/session_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Cliente de PocketBase. Se recrea solo si cambia la URL del servidor.
final pocketBaseProvider = Provider<PocketBase>((ref) {
  final url = ref.watch(
    sessionProvider.select((s) => s.valueOrNull?.servidorUrl ?? AppConfig.defaultServerUrl),
  );
  return PocketBase(url);
});

final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepository(ref.watch(databaseProvider)),
);

final lotRepositoryProvider = Provider<LotRepository>(
  (ref) => LotRepository(ref.watch(pocketBaseProvider), ref.watch(databaseProvider)),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(ref.watch(pocketBaseProvider), ref.watch(databaseProvider)),
);

/// false cuando la última consulta al servidor falló. Deshabilita las acciones que requieren servidor.
final conexionProvider = StateProvider<bool>((ref) => true);
