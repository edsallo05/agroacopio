// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SesionTable extends Sesion with TableInfo<$SesionTable, SesionData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SesionTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: Constant(1));
  static const VerificationMeta _codigoMeta = const VerificationMeta('codigo');
  @override
  late final GeneratedColumn<String> codigo = GeneratedColumn<String>(
      'codigo', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _productorIdMeta =
      const VerificationMeta('productorId');
  @override
  late final GeneratedColumn<String> productorId = GeneratedColumn<String>(
      'productor_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _servidorUrlMeta =
      const VerificationMeta('servidorUrl');
  @override
  late final GeneratedColumn<String> servidorUrl = GeneratedColumn<String>(
      'servidor_url', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, codigo, productorId, servidorUrl];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sesion';
  @override
  VerificationContext validateIntegrity(Insertable<SesionData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('codigo')) {
      context.handle(_codigoMeta,
          codigo.isAcceptableOrUnknown(data['codigo']!, _codigoMeta));
    }
    if (data.containsKey('productor_id')) {
      context.handle(
          _productorIdMeta,
          productorId.isAcceptableOrUnknown(
              data['productor_id']!, _productorIdMeta));
    }
    if (data.containsKey('servidor_url')) {
      context.handle(
          _servidorUrlMeta,
          servidorUrl.isAcceptableOrUnknown(
              data['servidor_url']!, _servidorUrlMeta));
    } else if (isInserting) {
      context.missing(_servidorUrlMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SesionData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SesionData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      codigo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}codigo']),
      productorId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}productor_id']),
      servidorUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}servidor_url'])!,
    );
  }

  @override
  $SesionTable createAlias(String alias) {
    return $SesionTable(attachedDatabase, alias);
  }
}

class SesionData extends DataClass implements Insertable<SesionData> {
  final int id;
  final String? codigo;
  final String? productorId;
  final String servidorUrl;
  const SesionData(
      {required this.id,
      this.codigo,
      this.productorId,
      required this.servidorUrl});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || codigo != null) {
      map['codigo'] = Variable<String>(codigo);
    }
    if (!nullToAbsent || productorId != null) {
      map['productor_id'] = Variable<String>(productorId);
    }
    map['servidor_url'] = Variable<String>(servidorUrl);
    return map;
  }

  SesionCompanion toCompanion(bool nullToAbsent) {
    return SesionCompanion(
      id: Value(id),
      codigo:
          codigo == null && nullToAbsent ? const Value.absent() : Value(codigo),
      productorId: productorId == null && nullToAbsent
          ? const Value.absent()
          : Value(productorId),
      servidorUrl: Value(servidorUrl),
    );
  }

  factory SesionData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SesionData(
      id: serializer.fromJson<int>(json['id']),
      codigo: serializer.fromJson<String?>(json['codigo']),
      productorId: serializer.fromJson<String?>(json['productorId']),
      servidorUrl: serializer.fromJson<String>(json['servidorUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'codigo': serializer.toJson<String?>(codigo),
      'productorId': serializer.toJson<String?>(productorId),
      'servidorUrl': serializer.toJson<String>(servidorUrl),
    };
  }

  SesionData copyWith(
          {int? id,
          Value<String?> codigo = const Value.absent(),
          Value<String?> productorId = const Value.absent(),
          String? servidorUrl}) =>
      SesionData(
        id: id ?? this.id,
        codigo: codigo.present ? codigo.value : this.codigo,
        productorId: productorId.present ? productorId.value : this.productorId,
        servidorUrl: servidorUrl ?? this.servidorUrl,
      );
  SesionData copyWithCompanion(SesionCompanion data) {
    return SesionData(
      id: data.id.present ? data.id.value : this.id,
      codigo: data.codigo.present ? data.codigo.value : this.codigo,
      productorId:
          data.productorId.present ? data.productorId.value : this.productorId,
      servidorUrl:
          data.servidorUrl.present ? data.servidorUrl.value : this.servidorUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SesionData(')
          ..write('id: $id, ')
          ..write('codigo: $codigo, ')
          ..write('productorId: $productorId, ')
          ..write('servidorUrl: $servidorUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, codigo, productorId, servidorUrl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SesionData &&
          other.id == this.id &&
          other.codigo == this.codigo &&
          other.productorId == this.productorId &&
          other.servidorUrl == this.servidorUrl);
}

class SesionCompanion extends UpdateCompanion<SesionData> {
  final Value<int> id;
  final Value<String?> codigo;
  final Value<String?> productorId;
  final Value<String> servidorUrl;
  const SesionCompanion({
    this.id = const Value.absent(),
    this.codigo = const Value.absent(),
    this.productorId = const Value.absent(),
    this.servidorUrl = const Value.absent(),
  });
  SesionCompanion.insert({
    this.id = const Value.absent(),
    this.codigo = const Value.absent(),
    this.productorId = const Value.absent(),
    required String servidorUrl,
  }) : servidorUrl = Value(servidorUrl);
  static Insertable<SesionData> custom({
    Expression<int>? id,
    Expression<String>? codigo,
    Expression<String>? productorId,
    Expression<String>? servidorUrl,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (codigo != null) 'codigo': codigo,
      if (productorId != null) 'productor_id': productorId,
      if (servidorUrl != null) 'servidor_url': servidorUrl,
    });
  }

  SesionCompanion copyWith(
      {Value<int>? id,
      Value<String?>? codigo,
      Value<String?>? productorId,
      Value<String>? servidorUrl}) {
    return SesionCompanion(
      id: id ?? this.id,
      codigo: codigo ?? this.codigo,
      productorId: productorId ?? this.productorId,
      servidorUrl: servidorUrl ?? this.servidorUrl,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (codigo.present) {
      map['codigo'] = Variable<String>(codigo.value);
    }
    if (productorId.present) {
      map['productor_id'] = Variable<String>(productorId.value);
    }
    if (servidorUrl.present) {
      map['servidor_url'] = Variable<String>(servidorUrl.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SesionCompanion(')
          ..write('id: $id, ')
          ..write('codigo: $codigo, ')
          ..write('productorId: $productorId, ')
          ..write('servidorUrl: $servidorUrl')
          ..write(')'))
        .toString();
  }
}

class $CacheEntriesTable extends CacheEntries
    with TableInfo<$CacheEntriesTable, CacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CacheEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
      'clave', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contenidoMeta =
      const VerificationMeta('contenido');
  @override
  late final GeneratedColumn<String> contenido = GeneratedColumn<String>(
      'contenido', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actualizadoMeta =
      const VerificationMeta('actualizado');
  @override
  late final GeneratedColumn<DateTime> actualizado = GeneratedColumn<DateTime>(
      'actualizado', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [clave, contenido, actualizado];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cache_entries';
  @override
  VerificationContext validateIntegrity(Insertable<CacheData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
          _claveMeta, clave.isAcceptableOrUnknown(data['clave']!, _claveMeta));
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('contenido')) {
      context.handle(_contenidoMeta,
          contenido.isAcceptableOrUnknown(data['contenido']!, _contenidoMeta));
    } else if (isInserting) {
      context.missing(_contenidoMeta);
    }
    if (data.containsKey('actualizado')) {
      context.handle(
          _actualizadoMeta,
          actualizado.isAcceptableOrUnknown(
              data['actualizado']!, _actualizadoMeta));
    } else if (isInserting) {
      context.missing(_actualizadoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  CacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CacheData(
      clave: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}clave'])!,
      contenido: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contenido'])!,
      actualizado: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}actualizado'])!,
    );
  }

  @override
  $CacheEntriesTable createAlias(String alias) {
    return $CacheEntriesTable(attachedDatabase, alias);
  }
}

class CacheData extends DataClass implements Insertable<CacheData> {
  final String clave;
  final String contenido;
  final DateTime actualizado;
  const CacheData(
      {required this.clave,
      required this.contenido,
      required this.actualizado});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['contenido'] = Variable<String>(contenido);
    map['actualizado'] = Variable<DateTime>(actualizado);
    return map;
  }

  CacheEntriesCompanion toCompanion(bool nullToAbsent) {
    return CacheEntriesCompanion(
      clave: Value(clave),
      contenido: Value(contenido),
      actualizado: Value(actualizado),
    );
  }

  factory CacheData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CacheData(
      clave: serializer.fromJson<String>(json['clave']),
      contenido: serializer.fromJson<String>(json['contenido']),
      actualizado: serializer.fromJson<DateTime>(json['actualizado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'contenido': serializer.toJson<String>(contenido),
      'actualizado': serializer.toJson<DateTime>(actualizado),
    };
  }

  CacheData copyWith(
          {String? clave, String? contenido, DateTime? actualizado}) =>
      CacheData(
        clave: clave ?? this.clave,
        contenido: contenido ?? this.contenido,
        actualizado: actualizado ?? this.actualizado,
      );
  CacheData copyWithCompanion(CacheEntriesCompanion data) {
    return CacheData(
      clave: data.clave.present ? data.clave.value : this.clave,
      contenido: data.contenido.present ? data.contenido.value : this.contenido,
      actualizado:
          data.actualizado.present ? data.actualizado.value : this.actualizado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CacheData(')
          ..write('clave: $clave, ')
          ..write('contenido: $contenido, ')
          ..write('actualizado: $actualizado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, contenido, actualizado);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CacheData &&
          other.clave == this.clave &&
          other.contenido == this.contenido &&
          other.actualizado == this.actualizado);
}

class CacheEntriesCompanion extends UpdateCompanion<CacheData> {
  final Value<String> clave;
  final Value<String> contenido;
  final Value<DateTime> actualizado;
  final Value<int> rowid;
  const CacheEntriesCompanion({
    this.clave = const Value.absent(),
    this.contenido = const Value.absent(),
    this.actualizado = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CacheEntriesCompanion.insert({
    required String clave,
    required String contenido,
    required DateTime actualizado,
    this.rowid = const Value.absent(),
  })  : clave = Value(clave),
        contenido = Value(contenido),
        actualizado = Value(actualizado);
  static Insertable<CacheData> custom({
    Expression<String>? clave,
    Expression<String>? contenido,
    Expression<DateTime>? actualizado,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (contenido != null) 'contenido': contenido,
      if (actualizado != null) 'actualizado': actualizado,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CacheEntriesCompanion copyWith(
      {Value<String>? clave,
      Value<String>? contenido,
      Value<DateTime>? actualizado,
      Value<int>? rowid}) {
    return CacheEntriesCompanion(
      clave: clave ?? this.clave,
      contenido: contenido ?? this.contenido,
      actualizado: actualizado ?? this.actualizado,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (contenido.present) {
      map['contenido'] = Variable<String>(contenido.value);
    }
    if (actualizado.present) {
      map['actualizado'] = Variable<DateTime>(actualizado.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CacheEntriesCompanion(')
          ..write('clave: $clave, ')
          ..write('contenido: $contenido, ')
          ..write('actualizado: $actualizado, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SesionTable sesion = $SesionTable(this);
  late final $CacheEntriesTable cacheEntries = $CacheEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [sesion, cacheEntries];
}

typedef $$SesionTableCreateCompanionBuilder = SesionCompanion Function({
  Value<int> id,
  Value<String?> codigo,
  Value<String?> productorId,
  required String servidorUrl,
});
typedef $$SesionTableUpdateCompanionBuilder = SesionCompanion Function({
  Value<int> id,
  Value<String?> codigo,
  Value<String?> productorId,
  Value<String> servidorUrl,
});

class $$SesionTableFilterComposer
    extends Composer<_$AppDatabase, $SesionTable> {
  $$SesionTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get codigo => $composableBuilder(
      column: $table.codigo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get productorId => $composableBuilder(
      column: $table.productorId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get servidorUrl => $composableBuilder(
      column: $table.servidorUrl, builder: (column) => ColumnFilters(column));
}

class $$SesionTableOrderingComposer
    extends Composer<_$AppDatabase, $SesionTable> {
  $$SesionTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get codigo => $composableBuilder(
      column: $table.codigo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get productorId => $composableBuilder(
      column: $table.productorId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get servidorUrl => $composableBuilder(
      column: $table.servidorUrl, builder: (column) => ColumnOrderings(column));
}

class $$SesionTableAnnotationComposer
    extends Composer<_$AppDatabase, $SesionTable> {
  $$SesionTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get codigo =>
      $composableBuilder(column: $table.codigo, builder: (column) => column);

  GeneratedColumn<String> get productorId => $composableBuilder(
      column: $table.productorId, builder: (column) => column);

  GeneratedColumn<String> get servidorUrl => $composableBuilder(
      column: $table.servidorUrl, builder: (column) => column);
}

class $$SesionTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SesionTable,
    SesionData,
    $$SesionTableFilterComposer,
    $$SesionTableOrderingComposer,
    $$SesionTableAnnotationComposer,
    $$SesionTableCreateCompanionBuilder,
    $$SesionTableUpdateCompanionBuilder,
    (SesionData, BaseReferences<_$AppDatabase, $SesionTable, SesionData>),
    SesionData,
    PrefetchHooks Function()> {
  $$SesionTableTableManager(_$AppDatabase db, $SesionTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SesionTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SesionTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SesionTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> codigo = const Value.absent(),
            Value<String?> productorId = const Value.absent(),
            Value<String> servidorUrl = const Value.absent(),
          }) =>
              SesionCompanion(
            id: id,
            codigo: codigo,
            productorId: productorId,
            servidorUrl: servidorUrl,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> codigo = const Value.absent(),
            Value<String?> productorId = const Value.absent(),
            required String servidorUrl,
          }) =>
              SesionCompanion.insert(
            id: id,
            codigo: codigo,
            productorId: productorId,
            servidorUrl: servidorUrl,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SesionTable, SesionData>(table),
                    BaseReferences<_$AppDatabase, $SesionTable, SesionData>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SesionTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SesionTable,
    SesionData,
    $$SesionTableFilterComposer,
    $$SesionTableOrderingComposer,
    $$SesionTableAnnotationComposer,
    $$SesionTableCreateCompanionBuilder,
    $$SesionTableUpdateCompanionBuilder,
    (SesionData, BaseReferences<_$AppDatabase, $SesionTable, SesionData>),
    SesionData,
    PrefetchHooks Function()>;
typedef $$CacheEntriesTableCreateCompanionBuilder = CacheEntriesCompanion
    Function({
  required String clave,
  required String contenido,
  required DateTime actualizado,
  Value<int> rowid,
});
typedef $$CacheEntriesTableUpdateCompanionBuilder = CacheEntriesCompanion
    Function({
  Value<String> clave,
  Value<String> contenido,
  Value<DateTime> actualizado,
  Value<int> rowid,
});

class $$CacheEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $CacheEntriesTable> {
  $$CacheEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
      column: $table.clave, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contenido => $composableBuilder(
      column: $table.contenido, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get actualizado => $composableBuilder(
      column: $table.actualizado, builder: (column) => ColumnFilters(column));
}

class $$CacheEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CacheEntriesTable> {
  $$CacheEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
      column: $table.clave, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contenido => $composableBuilder(
      column: $table.contenido, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get actualizado => $composableBuilder(
      column: $table.actualizado, builder: (column) => ColumnOrderings(column));
}

class $$CacheEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CacheEntriesTable> {
  $$CacheEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get contenido =>
      $composableBuilder(column: $table.contenido, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizado => $composableBuilder(
      column: $table.actualizado, builder: (column) => column);
}

class $$CacheEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CacheEntriesTable,
    CacheData,
    $$CacheEntriesTableFilterComposer,
    $$CacheEntriesTableOrderingComposer,
    $$CacheEntriesTableAnnotationComposer,
    $$CacheEntriesTableCreateCompanionBuilder,
    $$CacheEntriesTableUpdateCompanionBuilder,
    (CacheData, BaseReferences<_$AppDatabase, $CacheEntriesTable, CacheData>),
    CacheData,
    PrefetchHooks Function()> {
  $$CacheEntriesTableTableManager(_$AppDatabase db, $CacheEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CacheEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CacheEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CacheEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clave = const Value.absent(),
            Value<String> contenido = const Value.absent(),
            Value<DateTime> actualizado = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CacheEntriesCompanion(
            clave: clave,
            contenido: contenido,
            actualizado: actualizado,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String clave,
            required String contenido,
            required DateTime actualizado,
            Value<int> rowid = const Value.absent(),
          }) =>
              CacheEntriesCompanion.insert(
            clave: clave,
            contenido: contenido,
            actualizado: actualizado,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CacheEntriesTable, CacheData>(table),
                    BaseReferences<_$AppDatabase, $CacheEntriesTable,
                        CacheData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CacheEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CacheEntriesTable,
    CacheData,
    $$CacheEntriesTableFilterComposer,
    $$CacheEntriesTableOrderingComposer,
    $$CacheEntriesTableAnnotationComposer,
    $$CacheEntriesTableCreateCompanionBuilder,
    $$CacheEntriesTableUpdateCompanionBuilder,
    (CacheData, BaseReferences<_$AppDatabase, $CacheEntriesTable, CacheData>),
    CacheData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SesionTableTableManager get sesion =>
      $$SesionTableTableManager(_db, _db.sesion);
  $$CacheEntriesTableTableManager get cacheEntries =>
      $$CacheEntriesTableTableManager(_db, _db.cacheEntries);
}
