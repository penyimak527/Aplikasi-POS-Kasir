// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nama];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class Category extends DataClass implements Insertable<Category> {
  final int id;
  final String nama;
  const Category({required this.id, required this.nama});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(id: Value(id), nama: Value(nama));
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
    };
  }

  Category copyWith({int? id, String? nama}) =>
      Category(id: id ?? this.id, nama: nama ?? this.nama);
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('nama: $nama')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nama);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category && other.id == this.id && other.nama == this.nama);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<int> id;
  final Value<String> nama;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
  }) : nama = Value(nama);
  static Insertable<Category> custom({
    Expression<int>? id,
    Expression<String>? nama,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
    });
  }

  CategoriesCompanion copyWith({Value<int>? id, Value<String>? nama}) {
    return CategoriesCompanion(id: id ?? this.id, nama: nama ?? this.nama);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kodeMeta = const VerificationMeta('kode');
  @override
  late final GeneratedColumn<String> kode = GeneratedColumn<String>(
    'kode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kategoriIdMeta = const VerificationMeta(
    'kategoriId',
  );
  @override
  late final GeneratedColumn<int> kategoriId = GeneratedColumn<int>(
    'kategori_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jenisMeta = const VerificationMeta('jenis');
  @override
  late final GeneratedColumn<String> jenis = GeneratedColumn<String>(
    'jenis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(JenisProduk.dagangan),
  );
  static const VerificationMeta _satuanMeta = const VerificationMeta('satuan');
  @override
  late final GeneratedColumn<String> satuan = GeneratedColumn<String>(
    'satuan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Pcs'),
  );
  static const VerificationMeta _hargaModalMeta = const VerificationMeta(
    'hargaModal',
  );
  @override
  late final GeneratedColumn<int> hargaModal = GeneratedColumn<int>(
    'harga_modal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hargaJualMeta = const VerificationMeta(
    'hargaJual',
  );
  @override
  late final GeneratedColumn<int> hargaJual = GeneratedColumn<int>(
    'harga_jual',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stokMeta = const VerificationMeta('stok');
  @override
  late final GeneratedColumn<double> stok = GeneratedColumn<double>(
    'stok',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _stokMinimumMeta = const VerificationMeta(
    'stokMinimum',
  );
  @override
  late final GeneratedColumn<double> stokMinimum = GeneratedColumn<double>(
    'stok_minimum',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fotoMeta = const VerificationMeta('foto');
  @override
  late final GeneratedColumn<String> foto = GeneratedColumn<String>(
    'foto',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aktifMeta = const VerificationMeta('aktif');
  @override
  late final GeneratedColumn<bool> aktif = GeneratedColumn<bool>(
    'aktif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("aktif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _dibuatPadaMeta = const VerificationMeta(
    'dibuatPada',
  );
  @override
  late final GeneratedColumn<DateTime> dibuatPada = GeneratedColumn<DateTime>(
    'dibuat_pada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nama,
    kode,
    kategoriId,
    jenis,
    satuan,
    hargaModal,
    hargaJual,
    stok,
    stokMinimum,
    foto,
    aktif,
    dibuatPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<Product> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('kode')) {
      context.handle(
        _kodeMeta,
        kode.isAcceptableOrUnknown(data['kode']!, _kodeMeta),
      );
    }
    if (data.containsKey('kategori_id')) {
      context.handle(
        _kategoriIdMeta,
        kategoriId.isAcceptableOrUnknown(data['kategori_id']!, _kategoriIdMeta),
      );
    }
    if (data.containsKey('jenis')) {
      context.handle(
        _jenisMeta,
        jenis.isAcceptableOrUnknown(data['jenis']!, _jenisMeta),
      );
    }
    if (data.containsKey('satuan')) {
      context.handle(
        _satuanMeta,
        satuan.isAcceptableOrUnknown(data['satuan']!, _satuanMeta),
      );
    }
    if (data.containsKey('harga_modal')) {
      context.handle(
        _hargaModalMeta,
        hargaModal.isAcceptableOrUnknown(data['harga_modal']!, _hargaModalMeta),
      );
    }
    if (data.containsKey('harga_jual')) {
      context.handle(
        _hargaJualMeta,
        hargaJual.isAcceptableOrUnknown(data['harga_jual']!, _hargaJualMeta),
      );
    } else if (isInserting) {
      context.missing(_hargaJualMeta);
    }
    if (data.containsKey('stok')) {
      context.handle(
        _stokMeta,
        stok.isAcceptableOrUnknown(data['stok']!, _stokMeta),
      );
    }
    if (data.containsKey('stok_minimum')) {
      context.handle(
        _stokMinimumMeta,
        stokMinimum.isAcceptableOrUnknown(
          data['stok_minimum']!,
          _stokMinimumMeta,
        ),
      );
    }
    if (data.containsKey('foto')) {
      context.handle(
        _fotoMeta,
        foto.isAcceptableOrUnknown(data['foto']!, _fotoMeta),
      );
    }
    if (data.containsKey('aktif')) {
      context.handle(
        _aktifMeta,
        aktif.isAcceptableOrUnknown(data['aktif']!, _aktifMeta),
      );
    }
    if (data.containsKey('dibuat_pada')) {
      context.handle(
        _dibuatPadaMeta,
        dibuatPada.isAcceptableOrUnknown(data['dibuat_pada']!, _dibuatPadaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      kode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kode'],
      ),
      kategoriId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kategori_id'],
      ),
      jenis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jenis'],
      )!,
      satuan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}satuan'],
      )!,
      hargaModal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_modal'],
      )!,
      hargaJual: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_jual'],
      )!,
      stok: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stok'],
      )!,
      stokMinimum: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stok_minimum'],
      )!,
      foto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto'],
      ),
      aktif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}aktif'],
      )!,
      dibuatPada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dibuat_pada'],
      )!,
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class Product extends DataClass implements Insertable<Product> {
  final int id;
  final String nama;
  final String? kode;
  final int? kategoriId;
  final String jenis;
  final String satuan;
  final int hargaModal;
  final int hargaJual;
  final double stok;
  final double stokMinimum;
  final String? foto;
  final bool aktif;
  final DateTime dibuatPada;
  const Product({
    required this.id,
    required this.nama,
    this.kode,
    this.kategoriId,
    required this.jenis,
    required this.satuan,
    required this.hargaModal,
    required this.hargaJual,
    required this.stok,
    required this.stokMinimum,
    this.foto,
    required this.aktif,
    required this.dibuatPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || kode != null) {
      map['kode'] = Variable<String>(kode);
    }
    if (!nullToAbsent || kategoriId != null) {
      map['kategori_id'] = Variable<int>(kategoriId);
    }
    map['jenis'] = Variable<String>(jenis);
    map['satuan'] = Variable<String>(satuan);
    map['harga_modal'] = Variable<int>(hargaModal);
    map['harga_jual'] = Variable<int>(hargaJual);
    map['stok'] = Variable<double>(stok);
    map['stok_minimum'] = Variable<double>(stokMinimum);
    if (!nullToAbsent || foto != null) {
      map['foto'] = Variable<String>(foto);
    }
    map['aktif'] = Variable<bool>(aktif);
    map['dibuat_pada'] = Variable<DateTime>(dibuatPada);
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      nama: Value(nama),
      kode: kode == null && nullToAbsent ? const Value.absent() : Value(kode),
      kategoriId: kategoriId == null && nullToAbsent
          ? const Value.absent()
          : Value(kategoriId),
      jenis: Value(jenis),
      satuan: Value(satuan),
      hargaModal: Value(hargaModal),
      hargaJual: Value(hargaJual),
      stok: Value(stok),
      stokMinimum: Value(stokMinimum),
      foto: foto == null && nullToAbsent ? const Value.absent() : Value(foto),
      aktif: Value(aktif),
      dibuatPada: Value(dibuatPada),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      kode: serializer.fromJson<String?>(json['kode']),
      kategoriId: serializer.fromJson<int?>(json['kategoriId']),
      jenis: serializer.fromJson<String>(json['jenis']),
      satuan: serializer.fromJson<String>(json['satuan']),
      hargaModal: serializer.fromJson<int>(json['hargaModal']),
      hargaJual: serializer.fromJson<int>(json['hargaJual']),
      stok: serializer.fromJson<double>(json['stok']),
      stokMinimum: serializer.fromJson<double>(json['stokMinimum']),
      foto: serializer.fromJson<String?>(json['foto']),
      aktif: serializer.fromJson<bool>(json['aktif']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
      'kode': serializer.toJson<String?>(kode),
      'kategoriId': serializer.toJson<int?>(kategoriId),
      'jenis': serializer.toJson<String>(jenis),
      'satuan': serializer.toJson<String>(satuan),
      'hargaModal': serializer.toJson<int>(hargaModal),
      'hargaJual': serializer.toJson<int>(hargaJual),
      'stok': serializer.toJson<double>(stok),
      'stokMinimum': serializer.toJson<double>(stokMinimum),
      'foto': serializer.toJson<String?>(foto),
      'aktif': serializer.toJson<bool>(aktif),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
    };
  }

  Product copyWith({
    int? id,
    String? nama,
    Value<String?> kode = const Value.absent(),
    Value<int?> kategoriId = const Value.absent(),
    String? jenis,
    String? satuan,
    int? hargaModal,
    int? hargaJual,
    double? stok,
    double? stokMinimum,
    Value<String?> foto = const Value.absent(),
    bool? aktif,
    DateTime? dibuatPada,
  }) => Product(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    kode: kode.present ? kode.value : this.kode,
    kategoriId: kategoriId.present ? kategoriId.value : this.kategoriId,
    jenis: jenis ?? this.jenis,
    satuan: satuan ?? this.satuan,
    hargaModal: hargaModal ?? this.hargaModal,
    hargaJual: hargaJual ?? this.hargaJual,
    stok: stok ?? this.stok,
    stokMinimum: stokMinimum ?? this.stokMinimum,
    foto: foto.present ? foto.value : this.foto,
    aktif: aktif ?? this.aktif,
    dibuatPada: dibuatPada ?? this.dibuatPada,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      kode: data.kode.present ? data.kode.value : this.kode,
      kategoriId: data.kategoriId.present
          ? data.kategoriId.value
          : this.kategoriId,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      satuan: data.satuan.present ? data.satuan.value : this.satuan,
      hargaModal: data.hargaModal.present
          ? data.hargaModal.value
          : this.hargaModal,
      hargaJual: data.hargaJual.present ? data.hargaJual.value : this.hargaJual,
      stok: data.stok.present ? data.stok.value : this.stok,
      stokMinimum: data.stokMinimum.present
          ? data.stokMinimum.value
          : this.stokMinimum,
      foto: data.foto.present ? data.foto.value : this.foto,
      aktif: data.aktif.present ? data.aktif.value : this.aktif,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('kode: $kode, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('jenis: $jenis, ')
          ..write('satuan: $satuan, ')
          ..write('hargaModal: $hargaModal, ')
          ..write('hargaJual: $hargaJual, ')
          ..write('stok: $stok, ')
          ..write('stokMinimum: $stokMinimum, ')
          ..write('foto: $foto, ')
          ..write('aktif: $aktif, ')
          ..write('dibuatPada: $dibuatPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nama,
    kode,
    kategoriId,
    jenis,
    satuan,
    hargaModal,
    hargaJual,
    stok,
    stokMinimum,
    foto,
    aktif,
    dibuatPada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.kode == this.kode &&
          other.kategoriId == this.kategoriId &&
          other.jenis == this.jenis &&
          other.satuan == this.satuan &&
          other.hargaModal == this.hargaModal &&
          other.hargaJual == this.hargaJual &&
          other.stok == this.stok &&
          other.stokMinimum == this.stokMinimum &&
          other.foto == this.foto &&
          other.aktif == this.aktif &&
          other.dibuatPada == this.dibuatPada);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<int> id;
  final Value<String> nama;
  final Value<String?> kode;
  final Value<int?> kategoriId;
  final Value<String> jenis;
  final Value<String> satuan;
  final Value<int> hargaModal;
  final Value<int> hargaJual;
  final Value<double> stok;
  final Value<double> stokMinimum;
  final Value<String?> foto;
  final Value<bool> aktif;
  final Value<DateTime> dibuatPada;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.kode = const Value.absent(),
    this.kategoriId = const Value.absent(),
    this.jenis = const Value.absent(),
    this.satuan = const Value.absent(),
    this.hargaModal = const Value.absent(),
    this.hargaJual = const Value.absent(),
    this.stok = const Value.absent(),
    this.stokMinimum = const Value.absent(),
    this.foto = const Value.absent(),
    this.aktif = const Value.absent(),
    this.dibuatPada = const Value.absent(),
  });
  ProductsCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
    this.kode = const Value.absent(),
    this.kategoriId = const Value.absent(),
    this.jenis = const Value.absent(),
    this.satuan = const Value.absent(),
    this.hargaModal = const Value.absent(),
    required int hargaJual,
    this.stok = const Value.absent(),
    this.stokMinimum = const Value.absent(),
    this.foto = const Value.absent(),
    this.aktif = const Value.absent(),
    this.dibuatPada = const Value.absent(),
  }) : nama = Value(nama),
       hargaJual = Value(hargaJual);
  static Insertable<Product> custom({
    Expression<int>? id,
    Expression<String>? nama,
    Expression<String>? kode,
    Expression<int>? kategoriId,
    Expression<String>? jenis,
    Expression<String>? satuan,
    Expression<int>? hargaModal,
    Expression<int>? hargaJual,
    Expression<double>? stok,
    Expression<double>? stokMinimum,
    Expression<String>? foto,
    Expression<bool>? aktif,
    Expression<DateTime>? dibuatPada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (kode != null) 'kode': kode,
      if (kategoriId != null) 'kategori_id': kategoriId,
      if (jenis != null) 'jenis': jenis,
      if (satuan != null) 'satuan': satuan,
      if (hargaModal != null) 'harga_modal': hargaModal,
      if (hargaJual != null) 'harga_jual': hargaJual,
      if (stok != null) 'stok': stok,
      if (stokMinimum != null) 'stok_minimum': stokMinimum,
      if (foto != null) 'foto': foto,
      if (aktif != null) 'aktif': aktif,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
    });
  }

  ProductsCompanion copyWith({
    Value<int>? id,
    Value<String>? nama,
    Value<String?>? kode,
    Value<int?>? kategoriId,
    Value<String>? jenis,
    Value<String>? satuan,
    Value<int>? hargaModal,
    Value<int>? hargaJual,
    Value<double>? stok,
    Value<double>? stokMinimum,
    Value<String?>? foto,
    Value<bool>? aktif,
    Value<DateTime>? dibuatPada,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      kode: kode ?? this.kode,
      kategoriId: kategoriId ?? this.kategoriId,
      jenis: jenis ?? this.jenis,
      satuan: satuan ?? this.satuan,
      hargaModal: hargaModal ?? this.hargaModal,
      hargaJual: hargaJual ?? this.hargaJual,
      stok: stok ?? this.stok,
      stokMinimum: stokMinimum ?? this.stokMinimum,
      foto: foto ?? this.foto,
      aktif: aktif ?? this.aktif,
      dibuatPada: dibuatPada ?? this.dibuatPada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (kode.present) {
      map['kode'] = Variable<String>(kode.value);
    }
    if (kategoriId.present) {
      map['kategori_id'] = Variable<int>(kategoriId.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<String>(jenis.value);
    }
    if (satuan.present) {
      map['satuan'] = Variable<String>(satuan.value);
    }
    if (hargaModal.present) {
      map['harga_modal'] = Variable<int>(hargaModal.value);
    }
    if (hargaJual.present) {
      map['harga_jual'] = Variable<int>(hargaJual.value);
    }
    if (stok.present) {
      map['stok'] = Variable<double>(stok.value);
    }
    if (stokMinimum.present) {
      map['stok_minimum'] = Variable<double>(stokMinimum.value);
    }
    if (foto.present) {
      map['foto'] = Variable<String>(foto.value);
    }
    if (aktif.present) {
      map['aktif'] = Variable<bool>(aktif.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<DateTime>(dibuatPada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('kode: $kode, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('jenis: $jenis, ')
          ..write('satuan: $satuan, ')
          ..write('hargaModal: $hargaModal, ')
          ..write('hargaJual: $hargaJual, ')
          ..write('stok: $stok, ')
          ..write('stokMinimum: $stokMinimum, ')
          ..write('foto: $foto, ')
          ..write('aktif: $aktif, ')
          ..write('dibuatPada: $dibuatPada')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, Customer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _teleponMeta = const VerificationMeta(
    'telepon',
  );
  @override
  late final GeneratedColumn<String> telepon = GeneratedColumn<String>(
    'telepon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alamatMeta = const VerificationMeta('alamat');
  @override
  late final GeneratedColumn<String> alamat = GeneratedColumn<String>(
    'alamat',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nama, telepon, alamat, catatan];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Customer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('telepon')) {
      context.handle(
        _teleponMeta,
        telepon.isAcceptableOrUnknown(data['telepon']!, _teleponMeta),
      );
    }
    if (data.containsKey('alamat')) {
      context.handle(
        _alamatMeta,
        alamat.isAcceptableOrUnknown(data['alamat']!, _alamatMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Customer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Customer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      telepon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telepon'],
      ),
      alamat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alamat'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class Customer extends DataClass implements Insertable<Customer> {
  final int id;
  final String nama;
  final String? telepon;
  final String? alamat;
  final String? catatan;
  const Customer({
    required this.id,
    required this.nama,
    this.telepon,
    this.alamat,
    this.catatan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || telepon != null) {
      map['telepon'] = Variable<String>(telepon);
    }
    if (!nullToAbsent || alamat != null) {
      map['alamat'] = Variable<String>(alamat);
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      nama: Value(nama),
      telepon: telepon == null && nullToAbsent
          ? const Value.absent()
          : Value(telepon),
      alamat: alamat == null && nullToAbsent
          ? const Value.absent()
          : Value(alamat),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
    );
  }

  factory Customer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Customer(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      telepon: serializer.fromJson<String?>(json['telepon']),
      alamat: serializer.fromJson<String?>(json['alamat']),
      catatan: serializer.fromJson<String?>(json['catatan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
      'telepon': serializer.toJson<String?>(telepon),
      'alamat': serializer.toJson<String?>(alamat),
      'catatan': serializer.toJson<String?>(catatan),
    };
  }

  Customer copyWith({
    int? id,
    String? nama,
    Value<String?> telepon = const Value.absent(),
    Value<String?> alamat = const Value.absent(),
    Value<String?> catatan = const Value.absent(),
  }) => Customer(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    telepon: telepon.present ? telepon.value : this.telepon,
    alamat: alamat.present ? alamat.value : this.alamat,
    catatan: catatan.present ? catatan.value : this.catatan,
  );
  Customer copyWithCompanion(CustomersCompanion data) {
    return Customer(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      telepon: data.telepon.present ? data.telepon.value : this.telepon,
      alamat: data.alamat.present ? data.alamat.value : this.alamat,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Customer(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('telepon: $telepon, ')
          ..write('alamat: $alamat, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nama, telepon, alamat, catatan);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Customer &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.telepon == this.telepon &&
          other.alamat == this.alamat &&
          other.catatan == this.catatan);
}

class CustomersCompanion extends UpdateCompanion<Customer> {
  final Value<int> id;
  final Value<String> nama;
  final Value<String?> telepon;
  final Value<String?> alamat;
  final Value<String?> catatan;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.telepon = const Value.absent(),
    this.alamat = const Value.absent(),
    this.catatan = const Value.absent(),
  });
  CustomersCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
    this.telepon = const Value.absent(),
    this.alamat = const Value.absent(),
    this.catatan = const Value.absent(),
  }) : nama = Value(nama);
  static Insertable<Customer> custom({
    Expression<int>? id,
    Expression<String>? nama,
    Expression<String>? telepon,
    Expression<String>? alamat,
    Expression<String>? catatan,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (telepon != null) 'telepon': telepon,
      if (alamat != null) 'alamat': alamat,
      if (catatan != null) 'catatan': catatan,
    });
  }

  CustomersCompanion copyWith({
    Value<int>? id,
    Value<String>? nama,
    Value<String?>? telepon,
    Value<String?>? alamat,
    Value<String?>? catatan,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      telepon: telepon ?? this.telepon,
      alamat: alamat ?? this.alamat,
      catatan: catatan ?? this.catatan,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (telepon.present) {
      map['telepon'] = Variable<String>(telepon.value);
    }
    if (alamat.present) {
      map['alamat'] = Variable<String>(alamat.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('telepon: $telepon, ')
          ..write('alamat: $alamat, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }
}

class $SuppliersTable extends Suppliers
    with TableInfo<$SuppliersTable, Supplier> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuppliersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _teleponMeta = const VerificationMeta(
    'telepon',
  );
  @override
  late final GeneratedColumn<String> telepon = GeneratedColumn<String>(
    'telepon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alamatMeta = const VerificationMeta('alamat');
  @override
  late final GeneratedColumn<String> alamat = GeneratedColumn<String>(
    'alamat',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nama, telepon, alamat, catatan];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suppliers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Supplier> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('telepon')) {
      context.handle(
        _teleponMeta,
        telepon.isAcceptableOrUnknown(data['telepon']!, _teleponMeta),
      );
    }
    if (data.containsKey('alamat')) {
      context.handle(
        _alamatMeta,
        alamat.isAcceptableOrUnknown(data['alamat']!, _alamatMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Supplier map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Supplier(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      telepon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telepon'],
      ),
      alamat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alamat'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
    );
  }

  @override
  $SuppliersTable createAlias(String alias) {
    return $SuppliersTable(attachedDatabase, alias);
  }
}

class Supplier extends DataClass implements Insertable<Supplier> {
  final int id;
  final String nama;
  final String? telepon;
  final String? alamat;
  final String? catatan;
  const Supplier({
    required this.id,
    required this.nama,
    this.telepon,
    this.alamat,
    this.catatan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || telepon != null) {
      map['telepon'] = Variable<String>(telepon);
    }
    if (!nullToAbsent || alamat != null) {
      map['alamat'] = Variable<String>(alamat);
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    return map;
  }

  SuppliersCompanion toCompanion(bool nullToAbsent) {
    return SuppliersCompanion(
      id: Value(id),
      nama: Value(nama),
      telepon: telepon == null && nullToAbsent
          ? const Value.absent()
          : Value(telepon),
      alamat: alamat == null && nullToAbsent
          ? const Value.absent()
          : Value(alamat),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
    );
  }

  factory Supplier.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Supplier(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      telepon: serializer.fromJson<String?>(json['telepon']),
      alamat: serializer.fromJson<String?>(json['alamat']),
      catatan: serializer.fromJson<String?>(json['catatan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
      'telepon': serializer.toJson<String?>(telepon),
      'alamat': serializer.toJson<String?>(alamat),
      'catatan': serializer.toJson<String?>(catatan),
    };
  }

  Supplier copyWith({
    int? id,
    String? nama,
    Value<String?> telepon = const Value.absent(),
    Value<String?> alamat = const Value.absent(),
    Value<String?> catatan = const Value.absent(),
  }) => Supplier(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    telepon: telepon.present ? telepon.value : this.telepon,
    alamat: alamat.present ? alamat.value : this.alamat,
    catatan: catatan.present ? catatan.value : this.catatan,
  );
  Supplier copyWithCompanion(SuppliersCompanion data) {
    return Supplier(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      telepon: data.telepon.present ? data.telepon.value : this.telepon,
      alamat: data.alamat.present ? data.alamat.value : this.alamat,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Supplier(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('telepon: $telepon, ')
          ..write('alamat: $alamat, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nama, telepon, alamat, catatan);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Supplier &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.telepon == this.telepon &&
          other.alamat == this.alamat &&
          other.catatan == this.catatan);
}

class SuppliersCompanion extends UpdateCompanion<Supplier> {
  final Value<int> id;
  final Value<String> nama;
  final Value<String?> telepon;
  final Value<String?> alamat;
  final Value<String?> catatan;
  const SuppliersCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.telepon = const Value.absent(),
    this.alamat = const Value.absent(),
    this.catatan = const Value.absent(),
  });
  SuppliersCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
    this.telepon = const Value.absent(),
    this.alamat = const Value.absent(),
    this.catatan = const Value.absent(),
  }) : nama = Value(nama);
  static Insertable<Supplier> custom({
    Expression<int>? id,
    Expression<String>? nama,
    Expression<String>? telepon,
    Expression<String>? alamat,
    Expression<String>? catatan,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (telepon != null) 'telepon': telepon,
      if (alamat != null) 'alamat': alamat,
      if (catatan != null) 'catatan': catatan,
    });
  }

  SuppliersCompanion copyWith({
    Value<int>? id,
    Value<String>? nama,
    Value<String?>? telepon,
    Value<String?>? alamat,
    Value<String?>? catatan,
  }) {
    return SuppliersCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      telepon: telepon ?? this.telepon,
      alamat: alamat ?? this.alamat,
      catatan: catatan ?? this.catatan,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (telepon.present) {
      map['telepon'] = Variable<String>(telepon.value);
    }
    if (alamat.present) {
      map['alamat'] = Variable<String>(alamat.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SuppliersCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('telepon: $telepon, ')
          ..write('alamat: $alamat, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }
}

class $SalesTable extends Sales with TableInfo<$SalesTable, Sale> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomorMeta = const VerificationMeta('nomor');
  @override
  late final GeneratedColumn<String> nomor = GeneratedColumn<String>(
    'nomor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _pelangganIdMeta = const VerificationMeta(
    'pelangganId',
  );
  @override
  late final GeneratedColumn<int> pelangganId = GeneratedColumn<int>(
    'pelanggan_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<int> subtotal = GeneratedColumn<int>(
    'subtotal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _diskonMeta = const VerificationMeta('diskon');
  @override
  late final GeneratedColumn<int> diskon = GeneratedColumn<int>(
    'diskon',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metodeMeta = const VerificationMeta('metode');
  @override
  late final GeneratedColumn<String> metode = GeneratedColumn<String>(
    'metode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tunai'),
  );
  static const VerificationMeta _uangDiterimaMeta = const VerificationMeta(
    'uangDiterima',
  );
  @override
  late final GeneratedColumn<int> uangDiterima = GeneratedColumn<int>(
    'uang_diterima',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kembalianMeta = const VerificationMeta(
    'kembalian',
  );
  @override
  late final GeneratedColumn<int> kembalian = GeneratedColumn<int>(
    'kembalian',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('selesai'),
  );
  static const VerificationMeta _kasirIdMeta = const VerificationMeta(
    'kasirId',
  );
  @override
  late final GeneratedColumn<int> kasirId = GeneratedColumn<int>(
    'kasir_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nomor,
    tanggal,
    pelangganId,
    subtotal,
    diskon,
    total,
    metode,
    uangDiterima,
    kembalian,
    status,
    kasirId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sales';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sale> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nomor')) {
      context.handle(
        _nomorMeta,
        nomor.isAcceptableOrUnknown(data['nomor']!, _nomorMeta),
      );
    } else if (isInserting) {
      context.missing(_nomorMeta);
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    }
    if (data.containsKey('pelanggan_id')) {
      context.handle(
        _pelangganIdMeta,
        pelangganId.isAcceptableOrUnknown(
          data['pelanggan_id']!,
          _pelangganIdMeta,
        ),
      );
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    }
    if (data.containsKey('diskon')) {
      context.handle(
        _diskonMeta,
        diskon.isAcceptableOrUnknown(data['diskon']!, _diskonMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('metode')) {
      context.handle(
        _metodeMeta,
        metode.isAcceptableOrUnknown(data['metode']!, _metodeMeta),
      );
    }
    if (data.containsKey('uang_diterima')) {
      context.handle(
        _uangDiterimaMeta,
        uangDiterima.isAcceptableOrUnknown(
          data['uang_diterima']!,
          _uangDiterimaMeta,
        ),
      );
    }
    if (data.containsKey('kembalian')) {
      context.handle(
        _kembalianMeta,
        kembalian.isAcceptableOrUnknown(data['kembalian']!, _kembalianMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('kasir_id')) {
      context.handle(
        _kasirIdMeta,
        kasirId.isAcceptableOrUnknown(data['kasir_id']!, _kasirIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sale map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sale(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nomor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nomor'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
      pelangganId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pelanggan_id'],
      ),
      subtotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal'],
      )!,
      diskon: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      metode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metode'],
      )!,
      uangDiterima: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uang_diterima'],
      ),
      kembalian: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kembalian'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      kasirId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kasir_id'],
      ),
    );
  }

  @override
  $SalesTable createAlias(String alias) {
    return $SalesTable(attachedDatabase, alias);
  }
}

class Sale extends DataClass implements Insertable<Sale> {
  final int id;
  final String nomor;
  final DateTime tanggal;
  final int? pelangganId;
  final int subtotal;
  final int diskon;
  final int total;
  final String metode;
  final int? uangDiterima;
  final int? kembalian;
  final String status;
  final int? kasirId;
  const Sale({
    required this.id,
    required this.nomor,
    required this.tanggal,
    this.pelangganId,
    required this.subtotal,
    required this.diskon,
    required this.total,
    required this.metode,
    this.uangDiterima,
    this.kembalian,
    required this.status,
    this.kasirId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nomor'] = Variable<String>(nomor);
    map['tanggal'] = Variable<DateTime>(tanggal);
    if (!nullToAbsent || pelangganId != null) {
      map['pelanggan_id'] = Variable<int>(pelangganId);
    }
    map['subtotal'] = Variable<int>(subtotal);
    map['diskon'] = Variable<int>(diskon);
    map['total'] = Variable<int>(total);
    map['metode'] = Variable<String>(metode);
    if (!nullToAbsent || uangDiterima != null) {
      map['uang_diterima'] = Variable<int>(uangDiterima);
    }
    if (!nullToAbsent || kembalian != null) {
      map['kembalian'] = Variable<int>(kembalian);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || kasirId != null) {
      map['kasir_id'] = Variable<int>(kasirId);
    }
    return map;
  }

  SalesCompanion toCompanion(bool nullToAbsent) {
    return SalesCompanion(
      id: Value(id),
      nomor: Value(nomor),
      tanggal: Value(tanggal),
      pelangganId: pelangganId == null && nullToAbsent
          ? const Value.absent()
          : Value(pelangganId),
      subtotal: Value(subtotal),
      diskon: Value(diskon),
      total: Value(total),
      metode: Value(metode),
      uangDiterima: uangDiterima == null && nullToAbsent
          ? const Value.absent()
          : Value(uangDiterima),
      kembalian: kembalian == null && nullToAbsent
          ? const Value.absent()
          : Value(kembalian),
      status: Value(status),
      kasirId: kasirId == null && nullToAbsent
          ? const Value.absent()
          : Value(kasirId),
    );
  }

  factory Sale.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sale(
      id: serializer.fromJson<int>(json['id']),
      nomor: serializer.fromJson<String>(json['nomor']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
      pelangganId: serializer.fromJson<int?>(json['pelangganId']),
      subtotal: serializer.fromJson<int>(json['subtotal']),
      diskon: serializer.fromJson<int>(json['diskon']),
      total: serializer.fromJson<int>(json['total']),
      metode: serializer.fromJson<String>(json['metode']),
      uangDiterima: serializer.fromJson<int?>(json['uangDiterima']),
      kembalian: serializer.fromJson<int?>(json['kembalian']),
      status: serializer.fromJson<String>(json['status']),
      kasirId: serializer.fromJson<int?>(json['kasirId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nomor': serializer.toJson<String>(nomor),
      'tanggal': serializer.toJson<DateTime>(tanggal),
      'pelangganId': serializer.toJson<int?>(pelangganId),
      'subtotal': serializer.toJson<int>(subtotal),
      'diskon': serializer.toJson<int>(diskon),
      'total': serializer.toJson<int>(total),
      'metode': serializer.toJson<String>(metode),
      'uangDiterima': serializer.toJson<int?>(uangDiterima),
      'kembalian': serializer.toJson<int?>(kembalian),
      'status': serializer.toJson<String>(status),
      'kasirId': serializer.toJson<int?>(kasirId),
    };
  }

  Sale copyWith({
    int? id,
    String? nomor,
    DateTime? tanggal,
    Value<int?> pelangganId = const Value.absent(),
    int? subtotal,
    int? diskon,
    int? total,
    String? metode,
    Value<int?> uangDiterima = const Value.absent(),
    Value<int?> kembalian = const Value.absent(),
    String? status,
    Value<int?> kasirId = const Value.absent(),
  }) => Sale(
    id: id ?? this.id,
    nomor: nomor ?? this.nomor,
    tanggal: tanggal ?? this.tanggal,
    pelangganId: pelangganId.present ? pelangganId.value : this.pelangganId,
    subtotal: subtotal ?? this.subtotal,
    diskon: diskon ?? this.diskon,
    total: total ?? this.total,
    metode: metode ?? this.metode,
    uangDiterima: uangDiterima.present ? uangDiterima.value : this.uangDiterima,
    kembalian: kembalian.present ? kembalian.value : this.kembalian,
    status: status ?? this.status,
    kasirId: kasirId.present ? kasirId.value : this.kasirId,
  );
  Sale copyWithCompanion(SalesCompanion data) {
    return Sale(
      id: data.id.present ? data.id.value : this.id,
      nomor: data.nomor.present ? data.nomor.value : this.nomor,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      pelangganId: data.pelangganId.present
          ? data.pelangganId.value
          : this.pelangganId,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      diskon: data.diskon.present ? data.diskon.value : this.diskon,
      total: data.total.present ? data.total.value : this.total,
      metode: data.metode.present ? data.metode.value : this.metode,
      uangDiterima: data.uangDiterima.present
          ? data.uangDiterima.value
          : this.uangDiterima,
      kembalian: data.kembalian.present ? data.kembalian.value : this.kembalian,
      status: data.status.present ? data.status.value : this.status,
      kasirId: data.kasirId.present ? data.kasirId.value : this.kasirId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sale(')
          ..write('id: $id, ')
          ..write('nomor: $nomor, ')
          ..write('tanggal: $tanggal, ')
          ..write('pelangganId: $pelangganId, ')
          ..write('subtotal: $subtotal, ')
          ..write('diskon: $diskon, ')
          ..write('total: $total, ')
          ..write('metode: $metode, ')
          ..write('uangDiterima: $uangDiterima, ')
          ..write('kembalian: $kembalian, ')
          ..write('status: $status, ')
          ..write('kasirId: $kasirId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nomor,
    tanggal,
    pelangganId,
    subtotal,
    diskon,
    total,
    metode,
    uangDiterima,
    kembalian,
    status,
    kasirId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sale &&
          other.id == this.id &&
          other.nomor == this.nomor &&
          other.tanggal == this.tanggal &&
          other.pelangganId == this.pelangganId &&
          other.subtotal == this.subtotal &&
          other.diskon == this.diskon &&
          other.total == this.total &&
          other.metode == this.metode &&
          other.uangDiterima == this.uangDiterima &&
          other.kembalian == this.kembalian &&
          other.status == this.status &&
          other.kasirId == this.kasirId);
}

class SalesCompanion extends UpdateCompanion<Sale> {
  final Value<int> id;
  final Value<String> nomor;
  final Value<DateTime> tanggal;
  final Value<int?> pelangganId;
  final Value<int> subtotal;
  final Value<int> diskon;
  final Value<int> total;
  final Value<String> metode;
  final Value<int?> uangDiterima;
  final Value<int?> kembalian;
  final Value<String> status;
  final Value<int?> kasirId;
  const SalesCompanion({
    this.id = const Value.absent(),
    this.nomor = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.pelangganId = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.diskon = const Value.absent(),
    this.total = const Value.absent(),
    this.metode = const Value.absent(),
    this.uangDiterima = const Value.absent(),
    this.kembalian = const Value.absent(),
    this.status = const Value.absent(),
    this.kasirId = const Value.absent(),
  });
  SalesCompanion.insert({
    this.id = const Value.absent(),
    required String nomor,
    this.tanggal = const Value.absent(),
    this.pelangganId = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.diskon = const Value.absent(),
    required int total,
    this.metode = const Value.absent(),
    this.uangDiterima = const Value.absent(),
    this.kembalian = const Value.absent(),
    this.status = const Value.absent(),
    this.kasirId = const Value.absent(),
  }) : nomor = Value(nomor),
       total = Value(total);
  static Insertable<Sale> custom({
    Expression<int>? id,
    Expression<String>? nomor,
    Expression<DateTime>? tanggal,
    Expression<int>? pelangganId,
    Expression<int>? subtotal,
    Expression<int>? diskon,
    Expression<int>? total,
    Expression<String>? metode,
    Expression<int>? uangDiterima,
    Expression<int>? kembalian,
    Expression<String>? status,
    Expression<int>? kasirId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nomor != null) 'nomor': nomor,
      if (tanggal != null) 'tanggal': tanggal,
      if (pelangganId != null) 'pelanggan_id': pelangganId,
      if (subtotal != null) 'subtotal': subtotal,
      if (diskon != null) 'diskon': diskon,
      if (total != null) 'total': total,
      if (metode != null) 'metode': metode,
      if (uangDiterima != null) 'uang_diterima': uangDiterima,
      if (kembalian != null) 'kembalian': kembalian,
      if (status != null) 'status': status,
      if (kasirId != null) 'kasir_id': kasirId,
    });
  }

  SalesCompanion copyWith({
    Value<int>? id,
    Value<String>? nomor,
    Value<DateTime>? tanggal,
    Value<int?>? pelangganId,
    Value<int>? subtotal,
    Value<int>? diskon,
    Value<int>? total,
    Value<String>? metode,
    Value<int?>? uangDiterima,
    Value<int?>? kembalian,
    Value<String>? status,
    Value<int?>? kasirId,
  }) {
    return SalesCompanion(
      id: id ?? this.id,
      nomor: nomor ?? this.nomor,
      tanggal: tanggal ?? this.tanggal,
      pelangganId: pelangganId ?? this.pelangganId,
      subtotal: subtotal ?? this.subtotal,
      diskon: diskon ?? this.diskon,
      total: total ?? this.total,
      metode: metode ?? this.metode,
      uangDiterima: uangDiterima ?? this.uangDiterima,
      kembalian: kembalian ?? this.kembalian,
      status: status ?? this.status,
      kasirId: kasirId ?? this.kasirId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nomor.present) {
      map['nomor'] = Variable<String>(nomor.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    if (pelangganId.present) {
      map['pelanggan_id'] = Variable<int>(pelangganId.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<int>(subtotal.value);
    }
    if (diskon.present) {
      map['diskon'] = Variable<int>(diskon.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (metode.present) {
      map['metode'] = Variable<String>(metode.value);
    }
    if (uangDiterima.present) {
      map['uang_diterima'] = Variable<int>(uangDiterima.value);
    }
    if (kembalian.present) {
      map['kembalian'] = Variable<int>(kembalian.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (kasirId.present) {
      map['kasir_id'] = Variable<int>(kasirId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalesCompanion(')
          ..write('id: $id, ')
          ..write('nomor: $nomor, ')
          ..write('tanggal: $tanggal, ')
          ..write('pelangganId: $pelangganId, ')
          ..write('subtotal: $subtotal, ')
          ..write('diskon: $diskon, ')
          ..write('total: $total, ')
          ..write('metode: $metode, ')
          ..write('uangDiterima: $uangDiterima, ')
          ..write('kembalian: $kembalian, ')
          ..write('status: $status, ')
          ..write('kasirId: $kasirId')
          ..write(')'))
        .toString();
  }
}

class $SaleItemsTable extends SaleItems
    with TableInfo<$SaleItemsTable, SaleItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<int> saleId = GeneratedColumn<int>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _namaSnapshotMeta = const VerificationMeta(
    'namaSnapshot',
  );
  @override
  late final GeneratedColumn<String> namaSnapshot = GeneratedColumn<String>(
    'nama_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaSnapshotMeta = const VerificationMeta(
    'hargaSnapshot',
  );
  @override
  late final GeneratedColumn<int> hargaSnapshot = GeneratedColumn<int>(
    'harga_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaModalMeta = const VerificationMeta(
    'hargaModal',
  );
  @override
  late final GeneratedColumn<int> hargaModal = GeneratedColumn<int>(
    'harga_modal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<double> jumlah = GeneratedColumn<double>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<int> subtotal = GeneratedColumn<int>(
    'subtotal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    productId,
    namaSnapshot,
    hargaSnapshot,
    hargaModal,
    jumlah,
    subtotal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('nama_snapshot')) {
      context.handle(
        _namaSnapshotMeta,
        namaSnapshot.isAcceptableOrUnknown(
          data['nama_snapshot']!,
          _namaSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaSnapshotMeta);
    }
    if (data.containsKey('harga_snapshot')) {
      context.handle(
        _hargaSnapshotMeta,
        hargaSnapshot.isAcceptableOrUnknown(
          data['harga_snapshot']!,
          _hargaSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hargaSnapshotMeta);
    }
    if (data.containsKey('harga_modal')) {
      context.handle(
        _hargaModalMeta,
        hargaModal.isAcceptableOrUnknown(data['harga_modal']!, _hargaModalMeta),
      );
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    } else if (isInserting) {
      context.missing(_subtotalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SaleItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      ),
      namaSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_snapshot'],
      )!,
      hargaSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_snapshot'],
      )!,
      hargaModal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_modal'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}jumlah'],
      )!,
      subtotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal'],
      )!,
    );
  }

  @override
  $SaleItemsTable createAlias(String alias) {
    return $SaleItemsTable(attachedDatabase, alias);
  }
}

class SaleItem extends DataClass implements Insertable<SaleItem> {
  final int id;
  final int saleId;
  final int? productId;
  final String namaSnapshot;
  final int hargaSnapshot;

  /// Snapshot harga modal produk saat penjualan terjadi (Tahap 6).
  /// Dipakai laporan Keuntungan supaya harga modal yang diedit
  /// belakangan tidak mengubah keuntungan penjualan lama.
  final int hargaModal;
  final double jumlah;
  final int subtotal;
  const SaleItem({
    required this.id,
    required this.saleId,
    this.productId,
    required this.namaSnapshot,
    required this.hargaSnapshot,
    required this.hargaModal,
    required this.jumlah,
    required this.subtotal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sale_id'] = Variable<int>(saleId);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<int>(productId);
    }
    map['nama_snapshot'] = Variable<String>(namaSnapshot);
    map['harga_snapshot'] = Variable<int>(hargaSnapshot);
    map['harga_modal'] = Variable<int>(hargaModal);
    map['jumlah'] = Variable<double>(jumlah);
    map['subtotal'] = Variable<int>(subtotal);
    return map;
  }

  SaleItemsCompanion toCompanion(bool nullToAbsent) {
    return SaleItemsCompanion(
      id: Value(id),
      saleId: Value(saleId),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      namaSnapshot: Value(namaSnapshot),
      hargaSnapshot: Value(hargaSnapshot),
      hargaModal: Value(hargaModal),
      jumlah: Value(jumlah),
      subtotal: Value(subtotal),
    );
  }

  factory SaleItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleItem(
      id: serializer.fromJson<int>(json['id']),
      saleId: serializer.fromJson<int>(json['saleId']),
      productId: serializer.fromJson<int?>(json['productId']),
      namaSnapshot: serializer.fromJson<String>(json['namaSnapshot']),
      hargaSnapshot: serializer.fromJson<int>(json['hargaSnapshot']),
      hargaModal: serializer.fromJson<int>(json['hargaModal']),
      jumlah: serializer.fromJson<double>(json['jumlah']),
      subtotal: serializer.fromJson<int>(json['subtotal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'saleId': serializer.toJson<int>(saleId),
      'productId': serializer.toJson<int?>(productId),
      'namaSnapshot': serializer.toJson<String>(namaSnapshot),
      'hargaSnapshot': serializer.toJson<int>(hargaSnapshot),
      'hargaModal': serializer.toJson<int>(hargaModal),
      'jumlah': serializer.toJson<double>(jumlah),
      'subtotal': serializer.toJson<int>(subtotal),
    };
  }

  SaleItem copyWith({
    int? id,
    int? saleId,
    Value<int?> productId = const Value.absent(),
    String? namaSnapshot,
    int? hargaSnapshot,
    int? hargaModal,
    double? jumlah,
    int? subtotal,
  }) => SaleItem(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    productId: productId.present ? productId.value : this.productId,
    namaSnapshot: namaSnapshot ?? this.namaSnapshot,
    hargaSnapshot: hargaSnapshot ?? this.hargaSnapshot,
    hargaModal: hargaModal ?? this.hargaModal,
    jumlah: jumlah ?? this.jumlah,
    subtotal: subtotal ?? this.subtotal,
  );
  SaleItem copyWithCompanion(SaleItemsCompanion data) {
    return SaleItem(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      productId: data.productId.present ? data.productId.value : this.productId,
      namaSnapshot: data.namaSnapshot.present
          ? data.namaSnapshot.value
          : this.namaSnapshot,
      hargaSnapshot: data.hargaSnapshot.present
          ? data.hargaSnapshot.value
          : this.hargaSnapshot,
      hargaModal: data.hargaModal.present
          ? data.hargaModal.value
          : this.hargaModal,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleItem(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('productId: $productId, ')
          ..write('namaSnapshot: $namaSnapshot, ')
          ..write('hargaSnapshot: $hargaSnapshot, ')
          ..write('hargaModal: $hargaModal, ')
          ..write('jumlah: $jumlah, ')
          ..write('subtotal: $subtotal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    saleId,
    productId,
    namaSnapshot,
    hargaSnapshot,
    hargaModal,
    jumlah,
    subtotal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleItem &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.productId == this.productId &&
          other.namaSnapshot == this.namaSnapshot &&
          other.hargaSnapshot == this.hargaSnapshot &&
          other.hargaModal == this.hargaModal &&
          other.jumlah == this.jumlah &&
          other.subtotal == this.subtotal);
}

class SaleItemsCompanion extends UpdateCompanion<SaleItem> {
  final Value<int> id;
  final Value<int> saleId;
  final Value<int?> productId;
  final Value<String> namaSnapshot;
  final Value<int> hargaSnapshot;
  final Value<int> hargaModal;
  final Value<double> jumlah;
  final Value<int> subtotal;
  const SaleItemsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.productId = const Value.absent(),
    this.namaSnapshot = const Value.absent(),
    this.hargaSnapshot = const Value.absent(),
    this.hargaModal = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.subtotal = const Value.absent(),
  });
  SaleItemsCompanion.insert({
    this.id = const Value.absent(),
    required int saleId,
    this.productId = const Value.absent(),
    required String namaSnapshot,
    required int hargaSnapshot,
    this.hargaModal = const Value.absent(),
    required double jumlah,
    required int subtotal,
  }) : saleId = Value(saleId),
       namaSnapshot = Value(namaSnapshot),
       hargaSnapshot = Value(hargaSnapshot),
       jumlah = Value(jumlah),
       subtotal = Value(subtotal);
  static Insertable<SaleItem> custom({
    Expression<int>? id,
    Expression<int>? saleId,
    Expression<int>? productId,
    Expression<String>? namaSnapshot,
    Expression<int>? hargaSnapshot,
    Expression<int>? hargaModal,
    Expression<double>? jumlah,
    Expression<int>? subtotal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (productId != null) 'product_id': productId,
      if (namaSnapshot != null) 'nama_snapshot': namaSnapshot,
      if (hargaSnapshot != null) 'harga_snapshot': hargaSnapshot,
      if (hargaModal != null) 'harga_modal': hargaModal,
      if (jumlah != null) 'jumlah': jumlah,
      if (subtotal != null) 'subtotal': subtotal,
    });
  }

  SaleItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? saleId,
    Value<int?>? productId,
    Value<String>? namaSnapshot,
    Value<int>? hargaSnapshot,
    Value<int>? hargaModal,
    Value<double>? jumlah,
    Value<int>? subtotal,
  }) {
    return SaleItemsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      productId: productId ?? this.productId,
      namaSnapshot: namaSnapshot ?? this.namaSnapshot,
      hargaSnapshot: hargaSnapshot ?? this.hargaSnapshot,
      hargaModal: hargaModal ?? this.hargaModal,
      jumlah: jumlah ?? this.jumlah,
      subtotal: subtotal ?? this.subtotal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<int>(saleId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (namaSnapshot.present) {
      map['nama_snapshot'] = Variable<String>(namaSnapshot.value);
    }
    if (hargaSnapshot.present) {
      map['harga_snapshot'] = Variable<int>(hargaSnapshot.value);
    }
    if (hargaModal.present) {
      map['harga_modal'] = Variable<int>(hargaModal.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<double>(jumlah.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<int>(subtotal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleItemsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('productId: $productId, ')
          ..write('namaSnapshot: $namaSnapshot, ')
          ..write('hargaSnapshot: $hargaSnapshot, ')
          ..write('hargaModal: $hargaModal, ')
          ..write('jumlah: $jumlah, ')
          ..write('subtotal: $subtotal')
          ..write(')'))
        .toString();
  }
}

class $PurchasesTable extends Purchases
    with TableInfo<$PurchasesTable, Purchase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomorMeta = const VerificationMeta('nomor');
  @override
  late final GeneratedColumn<String> nomor = GeneratedColumn<String>(
    'nomor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _supplierIdMeta = const VerificationMeta(
    'supplierId',
  );
  @override
  late final GeneratedColumn<int> supplierId = GeneratedColumn<int>(
    'supplier_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metodeMeta = const VerificationMeta('metode');
  @override
  late final GeneratedColumn<String> metode = GeneratedColumn<String>(
    'metode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tunai'),
  );
  static const VerificationMeta _statusBayarMeta = const VerificationMeta(
    'statusBayar',
  );
  @override
  late final GeneratedColumn<String> statusBayar = GeneratedColumn<String>(
    'status_bayar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('lunas'),
  );
  static const VerificationMeta _statusTerimaMeta = const VerificationMeta(
    'statusTerima',
  );
  @override
  late final GeneratedColumn<String> statusTerima = GeneratedColumn<String>(
    'status_terima',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('diterima'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nomor,
    supplierId,
    tanggal,
    total,
    metode,
    statusBayar,
    statusTerima,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchases';
  @override
  VerificationContext validateIntegrity(
    Insertable<Purchase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nomor')) {
      context.handle(
        _nomorMeta,
        nomor.isAcceptableOrUnknown(data['nomor']!, _nomorMeta),
      );
    } else if (isInserting) {
      context.missing(_nomorMeta);
    }
    if (data.containsKey('supplier_id')) {
      context.handle(
        _supplierIdMeta,
        supplierId.isAcceptableOrUnknown(data['supplier_id']!, _supplierIdMeta),
      );
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('metode')) {
      context.handle(
        _metodeMeta,
        metode.isAcceptableOrUnknown(data['metode']!, _metodeMeta),
      );
    }
    if (data.containsKey('status_bayar')) {
      context.handle(
        _statusBayarMeta,
        statusBayar.isAcceptableOrUnknown(
          data['status_bayar']!,
          _statusBayarMeta,
        ),
      );
    }
    if (data.containsKey('status_terima')) {
      context.handle(
        _statusTerimaMeta,
        statusTerima.isAcceptableOrUnknown(
          data['status_terima']!,
          _statusTerimaMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Purchase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Purchase(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nomor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nomor'],
      )!,
      supplierId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}supplier_id'],
      ),
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      metode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metode'],
      )!,
      statusBayar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_bayar'],
      )!,
      statusTerima: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_terima'],
      )!,
    );
  }

  @override
  $PurchasesTable createAlias(String alias) {
    return $PurchasesTable(attachedDatabase, alias);
  }
}

class Purchase extends DataClass implements Insertable<Purchase> {
  final int id;
  final String nomor;
  final int? supplierId;
  final DateTime tanggal;
  final int total;
  final String metode;
  final String statusBayar;
  final String statusTerima;
  const Purchase({
    required this.id,
    required this.nomor,
    this.supplierId,
    required this.tanggal,
    required this.total,
    required this.metode,
    required this.statusBayar,
    required this.statusTerima,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nomor'] = Variable<String>(nomor);
    if (!nullToAbsent || supplierId != null) {
      map['supplier_id'] = Variable<int>(supplierId);
    }
    map['tanggal'] = Variable<DateTime>(tanggal);
    map['total'] = Variable<int>(total);
    map['metode'] = Variable<String>(metode);
    map['status_bayar'] = Variable<String>(statusBayar);
    map['status_terima'] = Variable<String>(statusTerima);
    return map;
  }

  PurchasesCompanion toCompanion(bool nullToAbsent) {
    return PurchasesCompanion(
      id: Value(id),
      nomor: Value(nomor),
      supplierId: supplierId == null && nullToAbsent
          ? const Value.absent()
          : Value(supplierId),
      tanggal: Value(tanggal),
      total: Value(total),
      metode: Value(metode),
      statusBayar: Value(statusBayar),
      statusTerima: Value(statusTerima),
    );
  }

  factory Purchase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Purchase(
      id: serializer.fromJson<int>(json['id']),
      nomor: serializer.fromJson<String>(json['nomor']),
      supplierId: serializer.fromJson<int?>(json['supplierId']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
      total: serializer.fromJson<int>(json['total']),
      metode: serializer.fromJson<String>(json['metode']),
      statusBayar: serializer.fromJson<String>(json['statusBayar']),
      statusTerima: serializer.fromJson<String>(json['statusTerima']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nomor': serializer.toJson<String>(nomor),
      'supplierId': serializer.toJson<int?>(supplierId),
      'tanggal': serializer.toJson<DateTime>(tanggal),
      'total': serializer.toJson<int>(total),
      'metode': serializer.toJson<String>(metode),
      'statusBayar': serializer.toJson<String>(statusBayar),
      'statusTerima': serializer.toJson<String>(statusTerima),
    };
  }

  Purchase copyWith({
    int? id,
    String? nomor,
    Value<int?> supplierId = const Value.absent(),
    DateTime? tanggal,
    int? total,
    String? metode,
    String? statusBayar,
    String? statusTerima,
  }) => Purchase(
    id: id ?? this.id,
    nomor: nomor ?? this.nomor,
    supplierId: supplierId.present ? supplierId.value : this.supplierId,
    tanggal: tanggal ?? this.tanggal,
    total: total ?? this.total,
    metode: metode ?? this.metode,
    statusBayar: statusBayar ?? this.statusBayar,
    statusTerima: statusTerima ?? this.statusTerima,
  );
  Purchase copyWithCompanion(PurchasesCompanion data) {
    return Purchase(
      id: data.id.present ? data.id.value : this.id,
      nomor: data.nomor.present ? data.nomor.value : this.nomor,
      supplierId: data.supplierId.present
          ? data.supplierId.value
          : this.supplierId,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      total: data.total.present ? data.total.value : this.total,
      metode: data.metode.present ? data.metode.value : this.metode,
      statusBayar: data.statusBayar.present
          ? data.statusBayar.value
          : this.statusBayar,
      statusTerima: data.statusTerima.present
          ? data.statusTerima.value
          : this.statusTerima,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Purchase(')
          ..write('id: $id, ')
          ..write('nomor: $nomor, ')
          ..write('supplierId: $supplierId, ')
          ..write('tanggal: $tanggal, ')
          ..write('total: $total, ')
          ..write('metode: $metode, ')
          ..write('statusBayar: $statusBayar, ')
          ..write('statusTerima: $statusTerima')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nomor,
    supplierId,
    tanggal,
    total,
    metode,
    statusBayar,
    statusTerima,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Purchase &&
          other.id == this.id &&
          other.nomor == this.nomor &&
          other.supplierId == this.supplierId &&
          other.tanggal == this.tanggal &&
          other.total == this.total &&
          other.metode == this.metode &&
          other.statusBayar == this.statusBayar &&
          other.statusTerima == this.statusTerima);
}

class PurchasesCompanion extends UpdateCompanion<Purchase> {
  final Value<int> id;
  final Value<String> nomor;
  final Value<int?> supplierId;
  final Value<DateTime> tanggal;
  final Value<int> total;
  final Value<String> metode;
  final Value<String> statusBayar;
  final Value<String> statusTerima;
  const PurchasesCompanion({
    this.id = const Value.absent(),
    this.nomor = const Value.absent(),
    this.supplierId = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.total = const Value.absent(),
    this.metode = const Value.absent(),
    this.statusBayar = const Value.absent(),
    this.statusTerima = const Value.absent(),
  });
  PurchasesCompanion.insert({
    this.id = const Value.absent(),
    required String nomor,
    this.supplierId = const Value.absent(),
    this.tanggal = const Value.absent(),
    required int total,
    this.metode = const Value.absent(),
    this.statusBayar = const Value.absent(),
    this.statusTerima = const Value.absent(),
  }) : nomor = Value(nomor),
       total = Value(total);
  static Insertable<Purchase> custom({
    Expression<int>? id,
    Expression<String>? nomor,
    Expression<int>? supplierId,
    Expression<DateTime>? tanggal,
    Expression<int>? total,
    Expression<String>? metode,
    Expression<String>? statusBayar,
    Expression<String>? statusTerima,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nomor != null) 'nomor': nomor,
      if (supplierId != null) 'supplier_id': supplierId,
      if (tanggal != null) 'tanggal': tanggal,
      if (total != null) 'total': total,
      if (metode != null) 'metode': metode,
      if (statusBayar != null) 'status_bayar': statusBayar,
      if (statusTerima != null) 'status_terima': statusTerima,
    });
  }

  PurchasesCompanion copyWith({
    Value<int>? id,
    Value<String>? nomor,
    Value<int?>? supplierId,
    Value<DateTime>? tanggal,
    Value<int>? total,
    Value<String>? metode,
    Value<String>? statusBayar,
    Value<String>? statusTerima,
  }) {
    return PurchasesCompanion(
      id: id ?? this.id,
      nomor: nomor ?? this.nomor,
      supplierId: supplierId ?? this.supplierId,
      tanggal: tanggal ?? this.tanggal,
      total: total ?? this.total,
      metode: metode ?? this.metode,
      statusBayar: statusBayar ?? this.statusBayar,
      statusTerima: statusTerima ?? this.statusTerima,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nomor.present) {
      map['nomor'] = Variable<String>(nomor.value);
    }
    if (supplierId.present) {
      map['supplier_id'] = Variable<int>(supplierId.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (metode.present) {
      map['metode'] = Variable<String>(metode.value);
    }
    if (statusBayar.present) {
      map['status_bayar'] = Variable<String>(statusBayar.value);
    }
    if (statusTerima.present) {
      map['status_terima'] = Variable<String>(statusTerima.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchasesCompanion(')
          ..write('id: $id, ')
          ..write('nomor: $nomor, ')
          ..write('supplierId: $supplierId, ')
          ..write('tanggal: $tanggal, ')
          ..write('total: $total, ')
          ..write('metode: $metode, ')
          ..write('statusBayar: $statusBayar, ')
          ..write('statusTerima: $statusTerima')
          ..write(')'))
        .toString();
  }
}

class $PurchaseItemsTable extends PurchaseItems
    with TableInfo<$PurchaseItemsTable, PurchaseItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchaseItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _purchaseIdMeta = const VerificationMeta(
    'purchaseId',
  );
  @override
  late final GeneratedColumn<int> purchaseId = GeneratedColumn<int>(
    'purchase_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _namaSnapshotMeta = const VerificationMeta(
    'namaSnapshot',
  );
  @override
  late final GeneratedColumn<String> namaSnapshot = GeneratedColumn<String>(
    'nama_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<double> jumlah = GeneratedColumn<double>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaBeliMeta = const VerificationMeta(
    'hargaBeli',
  );
  @override
  late final GeneratedColumn<int> hargaBeli = GeneratedColumn<int>(
    'harga_beli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<int> subtotal = GeneratedColumn<int>(
    'subtotal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    purchaseId,
    productId,
    namaSnapshot,
    jumlah,
    hargaBeli,
    subtotal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchaseItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('purchase_id')) {
      context.handle(
        _purchaseIdMeta,
        purchaseId.isAcceptableOrUnknown(data['purchase_id']!, _purchaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_purchaseIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('nama_snapshot')) {
      context.handle(
        _namaSnapshotMeta,
        namaSnapshot.isAcceptableOrUnknown(
          data['nama_snapshot']!,
          _namaSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaSnapshotMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('harga_beli')) {
      context.handle(
        _hargaBeliMeta,
        hargaBeli.isAcceptableOrUnknown(data['harga_beli']!, _hargaBeliMeta),
      );
    } else if (isInserting) {
      context.missing(_hargaBeliMeta);
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    } else if (isInserting) {
      context.missing(_subtotalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchaseItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      purchaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      ),
      namaSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_snapshot'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}jumlah'],
      )!,
      hargaBeli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_beli'],
      )!,
      subtotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal'],
      )!,
    );
  }

  @override
  $PurchaseItemsTable createAlias(String alias) {
    return $PurchaseItemsTable(attachedDatabase, alias);
  }
}

class PurchaseItem extends DataClass implements Insertable<PurchaseItem> {
  final int id;
  final int purchaseId;
  final int? productId;
  final String namaSnapshot;
  final double jumlah;
  final int hargaBeli;
  final int subtotal;
  const PurchaseItem({
    required this.id,
    required this.purchaseId,
    this.productId,
    required this.namaSnapshot,
    required this.jumlah,
    required this.hargaBeli,
    required this.subtotal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['purchase_id'] = Variable<int>(purchaseId);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<int>(productId);
    }
    map['nama_snapshot'] = Variable<String>(namaSnapshot);
    map['jumlah'] = Variable<double>(jumlah);
    map['harga_beli'] = Variable<int>(hargaBeli);
    map['subtotal'] = Variable<int>(subtotal);
    return map;
  }

  PurchaseItemsCompanion toCompanion(bool nullToAbsent) {
    return PurchaseItemsCompanion(
      id: Value(id),
      purchaseId: Value(purchaseId),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      namaSnapshot: Value(namaSnapshot),
      jumlah: Value(jumlah),
      hargaBeli: Value(hargaBeli),
      subtotal: Value(subtotal),
    );
  }

  factory PurchaseItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseItem(
      id: serializer.fromJson<int>(json['id']),
      purchaseId: serializer.fromJson<int>(json['purchaseId']),
      productId: serializer.fromJson<int?>(json['productId']),
      namaSnapshot: serializer.fromJson<String>(json['namaSnapshot']),
      jumlah: serializer.fromJson<double>(json['jumlah']),
      hargaBeli: serializer.fromJson<int>(json['hargaBeli']),
      subtotal: serializer.fromJson<int>(json['subtotal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'purchaseId': serializer.toJson<int>(purchaseId),
      'productId': serializer.toJson<int?>(productId),
      'namaSnapshot': serializer.toJson<String>(namaSnapshot),
      'jumlah': serializer.toJson<double>(jumlah),
      'hargaBeli': serializer.toJson<int>(hargaBeli),
      'subtotal': serializer.toJson<int>(subtotal),
    };
  }

  PurchaseItem copyWith({
    int? id,
    int? purchaseId,
    Value<int?> productId = const Value.absent(),
    String? namaSnapshot,
    double? jumlah,
    int? hargaBeli,
    int? subtotal,
  }) => PurchaseItem(
    id: id ?? this.id,
    purchaseId: purchaseId ?? this.purchaseId,
    productId: productId.present ? productId.value : this.productId,
    namaSnapshot: namaSnapshot ?? this.namaSnapshot,
    jumlah: jumlah ?? this.jumlah,
    hargaBeli: hargaBeli ?? this.hargaBeli,
    subtotal: subtotal ?? this.subtotal,
  );
  PurchaseItem copyWithCompanion(PurchaseItemsCompanion data) {
    return PurchaseItem(
      id: data.id.present ? data.id.value : this.id,
      purchaseId: data.purchaseId.present
          ? data.purchaseId.value
          : this.purchaseId,
      productId: data.productId.present ? data.productId.value : this.productId,
      namaSnapshot: data.namaSnapshot.present
          ? data.namaSnapshot.value
          : this.namaSnapshot,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      hargaBeli: data.hargaBeli.present ? data.hargaBeli.value : this.hargaBeli,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseItem(')
          ..write('id: $id, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('productId: $productId, ')
          ..write('namaSnapshot: $namaSnapshot, ')
          ..write('jumlah: $jumlah, ')
          ..write('hargaBeli: $hargaBeli, ')
          ..write('subtotal: $subtotal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    purchaseId,
    productId,
    namaSnapshot,
    jumlah,
    hargaBeli,
    subtotal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseItem &&
          other.id == this.id &&
          other.purchaseId == this.purchaseId &&
          other.productId == this.productId &&
          other.namaSnapshot == this.namaSnapshot &&
          other.jumlah == this.jumlah &&
          other.hargaBeli == this.hargaBeli &&
          other.subtotal == this.subtotal);
}

class PurchaseItemsCompanion extends UpdateCompanion<PurchaseItem> {
  final Value<int> id;
  final Value<int> purchaseId;
  final Value<int?> productId;
  final Value<String> namaSnapshot;
  final Value<double> jumlah;
  final Value<int> hargaBeli;
  final Value<int> subtotal;
  const PurchaseItemsCompanion({
    this.id = const Value.absent(),
    this.purchaseId = const Value.absent(),
    this.productId = const Value.absent(),
    this.namaSnapshot = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.hargaBeli = const Value.absent(),
    this.subtotal = const Value.absent(),
  });
  PurchaseItemsCompanion.insert({
    this.id = const Value.absent(),
    required int purchaseId,
    this.productId = const Value.absent(),
    required String namaSnapshot,
    required double jumlah,
    required int hargaBeli,
    required int subtotal,
  }) : purchaseId = Value(purchaseId),
       namaSnapshot = Value(namaSnapshot),
       jumlah = Value(jumlah),
       hargaBeli = Value(hargaBeli),
       subtotal = Value(subtotal);
  static Insertable<PurchaseItem> custom({
    Expression<int>? id,
    Expression<int>? purchaseId,
    Expression<int>? productId,
    Expression<String>? namaSnapshot,
    Expression<double>? jumlah,
    Expression<int>? hargaBeli,
    Expression<int>? subtotal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (purchaseId != null) 'purchase_id': purchaseId,
      if (productId != null) 'product_id': productId,
      if (namaSnapshot != null) 'nama_snapshot': namaSnapshot,
      if (jumlah != null) 'jumlah': jumlah,
      if (hargaBeli != null) 'harga_beli': hargaBeli,
      if (subtotal != null) 'subtotal': subtotal,
    });
  }

  PurchaseItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? purchaseId,
    Value<int?>? productId,
    Value<String>? namaSnapshot,
    Value<double>? jumlah,
    Value<int>? hargaBeli,
    Value<int>? subtotal,
  }) {
    return PurchaseItemsCompanion(
      id: id ?? this.id,
      purchaseId: purchaseId ?? this.purchaseId,
      productId: productId ?? this.productId,
      namaSnapshot: namaSnapshot ?? this.namaSnapshot,
      jumlah: jumlah ?? this.jumlah,
      hargaBeli: hargaBeli ?? this.hargaBeli,
      subtotal: subtotal ?? this.subtotal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (purchaseId.present) {
      map['purchase_id'] = Variable<int>(purchaseId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (namaSnapshot.present) {
      map['nama_snapshot'] = Variable<String>(namaSnapshot.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<double>(jumlah.value);
    }
    if (hargaBeli.present) {
      map['harga_beli'] = Variable<int>(hargaBeli.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<int>(subtotal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseItemsCompanion(')
          ..write('id: $id, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('productId: $productId, ')
          ..write('namaSnapshot: $namaSnapshot, ')
          ..write('jumlah: $jumlah, ')
          ..write('hargaBeli: $hargaBeli, ')
          ..write('subtotal: $subtotal')
          ..write(')'))
        .toString();
  }
}

class $StockMovementsTable extends StockMovements
    with TableInfo<$StockMovementsTable, StockMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaSnapshotMeta = const VerificationMeta(
    'namaSnapshot',
  );
  @override
  late final GeneratedColumn<String> namaSnapshot = GeneratedColumn<String>(
    'nama_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jenisMeta = const VerificationMeta('jenis');
  @override
  late final GeneratedColumn<String> jenis = GeneratedColumn<String>(
    'jenis',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<double> jumlah = GeneratedColumn<double>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stokSebelumMeta = const VerificationMeta(
    'stokSebelum',
  );
  @override
  late final GeneratedColumn<double> stokSebelum = GeneratedColumn<double>(
    'stok_sebelum',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stokSesudahMeta = const VerificationMeta(
    'stokSesudah',
  );
  @override
  late final GeneratedColumn<double> stokSesudah = GeneratedColumn<double>(
    'stok_sesudah',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referensiIdMeta = const VerificationMeta(
    'referensiId',
  );
  @override
  late final GeneratedColumn<String> referensiId = GeneratedColumn<String>(
    'referensi_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    namaSnapshot,
    jenis,
    jumlah,
    stokSebelum,
    stokSesudah,
    referensiId,
    tanggal,
    catatan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('nama_snapshot')) {
      context.handle(
        _namaSnapshotMeta,
        namaSnapshot.isAcceptableOrUnknown(
          data['nama_snapshot']!,
          _namaSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaSnapshotMeta);
    }
    if (data.containsKey('jenis')) {
      context.handle(
        _jenisMeta,
        jenis.isAcceptableOrUnknown(data['jenis']!, _jenisMeta),
      );
    } else if (isInserting) {
      context.missing(_jenisMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('stok_sebelum')) {
      context.handle(
        _stokSebelumMeta,
        stokSebelum.isAcceptableOrUnknown(
          data['stok_sebelum']!,
          _stokSebelumMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stokSebelumMeta);
    }
    if (data.containsKey('stok_sesudah')) {
      context.handle(
        _stokSesudahMeta,
        stokSesudah.isAcceptableOrUnknown(
          data['stok_sesudah']!,
          _stokSesudahMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stokSesudahMeta);
    }
    if (data.containsKey('referensi_id')) {
      context.handle(
        _referensiIdMeta,
        referensiId.isAcceptableOrUnknown(
          data['referensi_id']!,
          _referensiIdMeta,
        ),
      );
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      )!,
      namaSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_snapshot'],
      )!,
      jenis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jenis'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}jumlah'],
      )!,
      stokSebelum: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stok_sebelum'],
      )!,
      stokSesudah: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stok_sesudah'],
      )!,
      referensiId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referensi_id'],
      ),
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
    );
  }

  @override
  $StockMovementsTable createAlias(String alias) {
    return $StockMovementsTable(attachedDatabase, alias);
  }
}

class StockMovement extends DataClass implements Insertable<StockMovement> {
  final int id;
  final int productId;
  final String namaSnapshot;
  final String jenis;
  final double jumlah;
  final double stokSebelum;
  final double stokSesudah;
  final String? referensiId;
  final DateTime tanggal;
  final String? catatan;
  const StockMovement({
    required this.id,
    required this.productId,
    required this.namaSnapshot,
    required this.jenis,
    required this.jumlah,
    required this.stokSebelum,
    required this.stokSesudah,
    this.referensiId,
    required this.tanggal,
    this.catatan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['product_id'] = Variable<int>(productId);
    map['nama_snapshot'] = Variable<String>(namaSnapshot);
    map['jenis'] = Variable<String>(jenis);
    map['jumlah'] = Variable<double>(jumlah);
    map['stok_sebelum'] = Variable<double>(stokSebelum);
    map['stok_sesudah'] = Variable<double>(stokSesudah);
    if (!nullToAbsent || referensiId != null) {
      map['referensi_id'] = Variable<String>(referensiId);
    }
    map['tanggal'] = Variable<DateTime>(tanggal);
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    return map;
  }

  StockMovementsCompanion toCompanion(bool nullToAbsent) {
    return StockMovementsCompanion(
      id: Value(id),
      productId: Value(productId),
      namaSnapshot: Value(namaSnapshot),
      jenis: Value(jenis),
      jumlah: Value(jumlah),
      stokSebelum: Value(stokSebelum),
      stokSesudah: Value(stokSesudah),
      referensiId: referensiId == null && nullToAbsent
          ? const Value.absent()
          : Value(referensiId),
      tanggal: Value(tanggal),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
    );
  }

  factory StockMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMovement(
      id: serializer.fromJson<int>(json['id']),
      productId: serializer.fromJson<int>(json['productId']),
      namaSnapshot: serializer.fromJson<String>(json['namaSnapshot']),
      jenis: serializer.fromJson<String>(json['jenis']),
      jumlah: serializer.fromJson<double>(json['jumlah']),
      stokSebelum: serializer.fromJson<double>(json['stokSebelum']),
      stokSesudah: serializer.fromJson<double>(json['stokSesudah']),
      referensiId: serializer.fromJson<String?>(json['referensiId']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
      catatan: serializer.fromJson<String?>(json['catatan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'productId': serializer.toJson<int>(productId),
      'namaSnapshot': serializer.toJson<String>(namaSnapshot),
      'jenis': serializer.toJson<String>(jenis),
      'jumlah': serializer.toJson<double>(jumlah),
      'stokSebelum': serializer.toJson<double>(stokSebelum),
      'stokSesudah': serializer.toJson<double>(stokSesudah),
      'referensiId': serializer.toJson<String?>(referensiId),
      'tanggal': serializer.toJson<DateTime>(tanggal),
      'catatan': serializer.toJson<String?>(catatan),
    };
  }

  StockMovement copyWith({
    int? id,
    int? productId,
    String? namaSnapshot,
    String? jenis,
    double? jumlah,
    double? stokSebelum,
    double? stokSesudah,
    Value<String?> referensiId = const Value.absent(),
    DateTime? tanggal,
    Value<String?> catatan = const Value.absent(),
  }) => StockMovement(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    namaSnapshot: namaSnapshot ?? this.namaSnapshot,
    jenis: jenis ?? this.jenis,
    jumlah: jumlah ?? this.jumlah,
    stokSebelum: stokSebelum ?? this.stokSebelum,
    stokSesudah: stokSesudah ?? this.stokSesudah,
    referensiId: referensiId.present ? referensiId.value : this.referensiId,
    tanggal: tanggal ?? this.tanggal,
    catatan: catatan.present ? catatan.value : this.catatan,
  );
  StockMovement copyWithCompanion(StockMovementsCompanion data) {
    return StockMovement(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      namaSnapshot: data.namaSnapshot.present
          ? data.namaSnapshot.value
          : this.namaSnapshot,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      stokSebelum: data.stokSebelum.present
          ? data.stokSebelum.value
          : this.stokSebelum,
      stokSesudah: data.stokSesudah.present
          ? data.stokSesudah.value
          : this.stokSesudah,
      referensiId: data.referensiId.present
          ? data.referensiId.value
          : this.referensiId,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMovement(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('namaSnapshot: $namaSnapshot, ')
          ..write('jenis: $jenis, ')
          ..write('jumlah: $jumlah, ')
          ..write('stokSebelum: $stokSebelum, ')
          ..write('stokSesudah: $stokSesudah, ')
          ..write('referensiId: $referensiId, ')
          ..write('tanggal: $tanggal, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productId,
    namaSnapshot,
    jenis,
    jumlah,
    stokSebelum,
    stokSesudah,
    referensiId,
    tanggal,
    catatan,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMovement &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.namaSnapshot == this.namaSnapshot &&
          other.jenis == this.jenis &&
          other.jumlah == this.jumlah &&
          other.stokSebelum == this.stokSebelum &&
          other.stokSesudah == this.stokSesudah &&
          other.referensiId == this.referensiId &&
          other.tanggal == this.tanggal &&
          other.catatan == this.catatan);
}

class StockMovementsCompanion extends UpdateCompanion<StockMovement> {
  final Value<int> id;
  final Value<int> productId;
  final Value<String> namaSnapshot;
  final Value<String> jenis;
  final Value<double> jumlah;
  final Value<double> stokSebelum;
  final Value<double> stokSesudah;
  final Value<String?> referensiId;
  final Value<DateTime> tanggal;
  final Value<String?> catatan;
  const StockMovementsCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.namaSnapshot = const Value.absent(),
    this.jenis = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.stokSebelum = const Value.absent(),
    this.stokSesudah = const Value.absent(),
    this.referensiId = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.catatan = const Value.absent(),
  });
  StockMovementsCompanion.insert({
    this.id = const Value.absent(),
    required int productId,
    required String namaSnapshot,
    required String jenis,
    required double jumlah,
    required double stokSebelum,
    required double stokSesudah,
    this.referensiId = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.catatan = const Value.absent(),
  }) : productId = Value(productId),
       namaSnapshot = Value(namaSnapshot),
       jenis = Value(jenis),
       jumlah = Value(jumlah),
       stokSebelum = Value(stokSebelum),
       stokSesudah = Value(stokSesudah);
  static Insertable<StockMovement> custom({
    Expression<int>? id,
    Expression<int>? productId,
    Expression<String>? namaSnapshot,
    Expression<String>? jenis,
    Expression<double>? jumlah,
    Expression<double>? stokSebelum,
    Expression<double>? stokSesudah,
    Expression<String>? referensiId,
    Expression<DateTime>? tanggal,
    Expression<String>? catatan,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (namaSnapshot != null) 'nama_snapshot': namaSnapshot,
      if (jenis != null) 'jenis': jenis,
      if (jumlah != null) 'jumlah': jumlah,
      if (stokSebelum != null) 'stok_sebelum': stokSebelum,
      if (stokSesudah != null) 'stok_sesudah': stokSesudah,
      if (referensiId != null) 'referensi_id': referensiId,
      if (tanggal != null) 'tanggal': tanggal,
      if (catatan != null) 'catatan': catatan,
    });
  }

  StockMovementsCompanion copyWith({
    Value<int>? id,
    Value<int>? productId,
    Value<String>? namaSnapshot,
    Value<String>? jenis,
    Value<double>? jumlah,
    Value<double>? stokSebelum,
    Value<double>? stokSesudah,
    Value<String?>? referensiId,
    Value<DateTime>? tanggal,
    Value<String?>? catatan,
  }) {
    return StockMovementsCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      namaSnapshot: namaSnapshot ?? this.namaSnapshot,
      jenis: jenis ?? this.jenis,
      jumlah: jumlah ?? this.jumlah,
      stokSebelum: stokSebelum ?? this.stokSebelum,
      stokSesudah: stokSesudah ?? this.stokSesudah,
      referensiId: referensiId ?? this.referensiId,
      tanggal: tanggal ?? this.tanggal,
      catatan: catatan ?? this.catatan,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (namaSnapshot.present) {
      map['nama_snapshot'] = Variable<String>(namaSnapshot.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<String>(jenis.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<double>(jumlah.value);
    }
    if (stokSebelum.present) {
      map['stok_sebelum'] = Variable<double>(stokSebelum.value);
    }
    if (stokSesudah.present) {
      map['stok_sesudah'] = Variable<double>(stokSesudah.value);
    }
    if (referensiId.present) {
      map['referensi_id'] = Variable<String>(referensiId.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementsCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('namaSnapshot: $namaSnapshot, ')
          ..write('jenis: $jenis, ')
          ..write('jumlah: $jumlah, ')
          ..write('stokSebelum: $stokSebelum, ')
          ..write('stokSesudah: $stokSesudah, ')
          ..write('referensiId: $referensiId, ')
          ..write('tanggal: $tanggal, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }
}

class $ProductionsTable extends Productions
    with TableInfo<$ProductionsTable, Production> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomorMeta = const VerificationMeta('nomor');
  @override
  late final GeneratedColumn<String> nomor = GeneratedColumn<String>(
    'nomor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaSnapshotMeta = const VerificationMeta(
    'namaSnapshot',
  );
  @override
  late final GeneratedColumn<String> namaSnapshot = GeneratedColumn<String>(
    'nama_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<double> jumlah = GeneratedColumn<double>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _totalBiayaMeta = const VerificationMeta(
    'totalBiaya',
  );
  @override
  late final GeneratedColumn<int> totalBiaya = GeneratedColumn<int>(
    'total_biaya',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hargaModalHasilMeta = const VerificationMeta(
    'hargaModalHasil',
  );
  @override
  late final GeneratedColumn<int> hargaModalHasil = GeneratedColumn<int>(
    'harga_modal_hasil',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kedaluwarsaMeta = const VerificationMeta(
    'kedaluwarsa',
  );
  @override
  late final GeneratedColumn<DateTime> kedaluwarsa = GeneratedColumn<DateTime>(
    'kedaluwarsa',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nomor,
    productId,
    namaSnapshot,
    jumlah,
    tanggal,
    totalBiaya,
    hargaModalHasil,
    kedaluwarsa,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'productions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Production> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nomor')) {
      context.handle(
        _nomorMeta,
        nomor.isAcceptableOrUnknown(data['nomor']!, _nomorMeta),
      );
    } else if (isInserting) {
      context.missing(_nomorMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('nama_snapshot')) {
      context.handle(
        _namaSnapshotMeta,
        namaSnapshot.isAcceptableOrUnknown(
          data['nama_snapshot']!,
          _namaSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaSnapshotMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    }
    if (data.containsKey('total_biaya')) {
      context.handle(
        _totalBiayaMeta,
        totalBiaya.isAcceptableOrUnknown(data['total_biaya']!, _totalBiayaMeta),
      );
    }
    if (data.containsKey('harga_modal_hasil')) {
      context.handle(
        _hargaModalHasilMeta,
        hargaModalHasil.isAcceptableOrUnknown(
          data['harga_modal_hasil']!,
          _hargaModalHasilMeta,
        ),
      );
    }
    if (data.containsKey('kedaluwarsa')) {
      context.handle(
        _kedaluwarsaMeta,
        kedaluwarsa.isAcceptableOrUnknown(
          data['kedaluwarsa']!,
          _kedaluwarsaMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Production map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Production(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nomor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nomor'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      )!,
      namaSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_snapshot'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}jumlah'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
      totalBiaya: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_biaya'],
      ),
      hargaModalHasil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_modal_hasil'],
      ),
      kedaluwarsa: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}kedaluwarsa'],
      ),
    );
  }

  @override
  $ProductionsTable createAlias(String alias) {
    return $ProductionsTable(attachedDatabase, alias);
  }
}

class Production extends DataClass implements Insertable<Production> {
  final int id;
  final String nomor;
  final int productId;
  final String namaSnapshot;
  final double jumlah;
  final DateTime tanggal;
  final int? totalBiaya;
  final int? hargaModalHasil;
  final DateTime? kedaluwarsa;
  const Production({
    required this.id,
    required this.nomor,
    required this.productId,
    required this.namaSnapshot,
    required this.jumlah,
    required this.tanggal,
    this.totalBiaya,
    this.hargaModalHasil,
    this.kedaluwarsa,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nomor'] = Variable<String>(nomor);
    map['product_id'] = Variable<int>(productId);
    map['nama_snapshot'] = Variable<String>(namaSnapshot);
    map['jumlah'] = Variable<double>(jumlah);
    map['tanggal'] = Variable<DateTime>(tanggal);
    if (!nullToAbsent || totalBiaya != null) {
      map['total_biaya'] = Variable<int>(totalBiaya);
    }
    if (!nullToAbsent || hargaModalHasil != null) {
      map['harga_modal_hasil'] = Variable<int>(hargaModalHasil);
    }
    if (!nullToAbsent || kedaluwarsa != null) {
      map['kedaluwarsa'] = Variable<DateTime>(kedaluwarsa);
    }
    return map;
  }

  ProductionsCompanion toCompanion(bool nullToAbsent) {
    return ProductionsCompanion(
      id: Value(id),
      nomor: Value(nomor),
      productId: Value(productId),
      namaSnapshot: Value(namaSnapshot),
      jumlah: Value(jumlah),
      tanggal: Value(tanggal),
      totalBiaya: totalBiaya == null && nullToAbsent
          ? const Value.absent()
          : Value(totalBiaya),
      hargaModalHasil: hargaModalHasil == null && nullToAbsent
          ? const Value.absent()
          : Value(hargaModalHasil),
      kedaluwarsa: kedaluwarsa == null && nullToAbsent
          ? const Value.absent()
          : Value(kedaluwarsa),
    );
  }

  factory Production.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Production(
      id: serializer.fromJson<int>(json['id']),
      nomor: serializer.fromJson<String>(json['nomor']),
      productId: serializer.fromJson<int>(json['productId']),
      namaSnapshot: serializer.fromJson<String>(json['namaSnapshot']),
      jumlah: serializer.fromJson<double>(json['jumlah']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
      totalBiaya: serializer.fromJson<int?>(json['totalBiaya']),
      hargaModalHasil: serializer.fromJson<int?>(json['hargaModalHasil']),
      kedaluwarsa: serializer.fromJson<DateTime?>(json['kedaluwarsa']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nomor': serializer.toJson<String>(nomor),
      'productId': serializer.toJson<int>(productId),
      'namaSnapshot': serializer.toJson<String>(namaSnapshot),
      'jumlah': serializer.toJson<double>(jumlah),
      'tanggal': serializer.toJson<DateTime>(tanggal),
      'totalBiaya': serializer.toJson<int?>(totalBiaya),
      'hargaModalHasil': serializer.toJson<int?>(hargaModalHasil),
      'kedaluwarsa': serializer.toJson<DateTime?>(kedaluwarsa),
    };
  }

  Production copyWith({
    int? id,
    String? nomor,
    int? productId,
    String? namaSnapshot,
    double? jumlah,
    DateTime? tanggal,
    Value<int?> totalBiaya = const Value.absent(),
    Value<int?> hargaModalHasil = const Value.absent(),
    Value<DateTime?> kedaluwarsa = const Value.absent(),
  }) => Production(
    id: id ?? this.id,
    nomor: nomor ?? this.nomor,
    productId: productId ?? this.productId,
    namaSnapshot: namaSnapshot ?? this.namaSnapshot,
    jumlah: jumlah ?? this.jumlah,
    tanggal: tanggal ?? this.tanggal,
    totalBiaya: totalBiaya.present ? totalBiaya.value : this.totalBiaya,
    hargaModalHasil: hargaModalHasil.present
        ? hargaModalHasil.value
        : this.hargaModalHasil,
    kedaluwarsa: kedaluwarsa.present ? kedaluwarsa.value : this.kedaluwarsa,
  );
  Production copyWithCompanion(ProductionsCompanion data) {
    return Production(
      id: data.id.present ? data.id.value : this.id,
      nomor: data.nomor.present ? data.nomor.value : this.nomor,
      productId: data.productId.present ? data.productId.value : this.productId,
      namaSnapshot: data.namaSnapshot.present
          ? data.namaSnapshot.value
          : this.namaSnapshot,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      totalBiaya: data.totalBiaya.present
          ? data.totalBiaya.value
          : this.totalBiaya,
      hargaModalHasil: data.hargaModalHasil.present
          ? data.hargaModalHasil.value
          : this.hargaModalHasil,
      kedaluwarsa: data.kedaluwarsa.present
          ? data.kedaluwarsa.value
          : this.kedaluwarsa,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Production(')
          ..write('id: $id, ')
          ..write('nomor: $nomor, ')
          ..write('productId: $productId, ')
          ..write('namaSnapshot: $namaSnapshot, ')
          ..write('jumlah: $jumlah, ')
          ..write('tanggal: $tanggal, ')
          ..write('totalBiaya: $totalBiaya, ')
          ..write('hargaModalHasil: $hargaModalHasil, ')
          ..write('kedaluwarsa: $kedaluwarsa')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nomor,
    productId,
    namaSnapshot,
    jumlah,
    tanggal,
    totalBiaya,
    hargaModalHasil,
    kedaluwarsa,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Production &&
          other.id == this.id &&
          other.nomor == this.nomor &&
          other.productId == this.productId &&
          other.namaSnapshot == this.namaSnapshot &&
          other.jumlah == this.jumlah &&
          other.tanggal == this.tanggal &&
          other.totalBiaya == this.totalBiaya &&
          other.hargaModalHasil == this.hargaModalHasil &&
          other.kedaluwarsa == this.kedaluwarsa);
}

class ProductionsCompanion extends UpdateCompanion<Production> {
  final Value<int> id;
  final Value<String> nomor;
  final Value<int> productId;
  final Value<String> namaSnapshot;
  final Value<double> jumlah;
  final Value<DateTime> tanggal;
  final Value<int?> totalBiaya;
  final Value<int?> hargaModalHasil;
  final Value<DateTime?> kedaluwarsa;
  const ProductionsCompanion({
    this.id = const Value.absent(),
    this.nomor = const Value.absent(),
    this.productId = const Value.absent(),
    this.namaSnapshot = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.totalBiaya = const Value.absent(),
    this.hargaModalHasil = const Value.absent(),
    this.kedaluwarsa = const Value.absent(),
  });
  ProductionsCompanion.insert({
    this.id = const Value.absent(),
    required String nomor,
    required int productId,
    required String namaSnapshot,
    required double jumlah,
    this.tanggal = const Value.absent(),
    this.totalBiaya = const Value.absent(),
    this.hargaModalHasil = const Value.absent(),
    this.kedaluwarsa = const Value.absent(),
  }) : nomor = Value(nomor),
       productId = Value(productId),
       namaSnapshot = Value(namaSnapshot),
       jumlah = Value(jumlah);
  static Insertable<Production> custom({
    Expression<int>? id,
    Expression<String>? nomor,
    Expression<int>? productId,
    Expression<String>? namaSnapshot,
    Expression<double>? jumlah,
    Expression<DateTime>? tanggal,
    Expression<int>? totalBiaya,
    Expression<int>? hargaModalHasil,
    Expression<DateTime>? kedaluwarsa,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nomor != null) 'nomor': nomor,
      if (productId != null) 'product_id': productId,
      if (namaSnapshot != null) 'nama_snapshot': namaSnapshot,
      if (jumlah != null) 'jumlah': jumlah,
      if (tanggal != null) 'tanggal': tanggal,
      if (totalBiaya != null) 'total_biaya': totalBiaya,
      if (hargaModalHasil != null) 'harga_modal_hasil': hargaModalHasil,
      if (kedaluwarsa != null) 'kedaluwarsa': kedaluwarsa,
    });
  }

  ProductionsCompanion copyWith({
    Value<int>? id,
    Value<String>? nomor,
    Value<int>? productId,
    Value<String>? namaSnapshot,
    Value<double>? jumlah,
    Value<DateTime>? tanggal,
    Value<int?>? totalBiaya,
    Value<int?>? hargaModalHasil,
    Value<DateTime?>? kedaluwarsa,
  }) {
    return ProductionsCompanion(
      id: id ?? this.id,
      nomor: nomor ?? this.nomor,
      productId: productId ?? this.productId,
      namaSnapshot: namaSnapshot ?? this.namaSnapshot,
      jumlah: jumlah ?? this.jumlah,
      tanggal: tanggal ?? this.tanggal,
      totalBiaya: totalBiaya ?? this.totalBiaya,
      hargaModalHasil: hargaModalHasil ?? this.hargaModalHasil,
      kedaluwarsa: kedaluwarsa ?? this.kedaluwarsa,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nomor.present) {
      map['nomor'] = Variable<String>(nomor.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (namaSnapshot.present) {
      map['nama_snapshot'] = Variable<String>(namaSnapshot.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<double>(jumlah.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    if (totalBiaya.present) {
      map['total_biaya'] = Variable<int>(totalBiaya.value);
    }
    if (hargaModalHasil.present) {
      map['harga_modal_hasil'] = Variable<int>(hargaModalHasil.value);
    }
    if (kedaluwarsa.present) {
      map['kedaluwarsa'] = Variable<DateTime>(kedaluwarsa.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductionsCompanion(')
          ..write('id: $id, ')
          ..write('nomor: $nomor, ')
          ..write('productId: $productId, ')
          ..write('namaSnapshot: $namaSnapshot, ')
          ..write('jumlah: $jumlah, ')
          ..write('tanggal: $tanggal, ')
          ..write('totalBiaya: $totalBiaya, ')
          ..write('hargaModalHasil: $hargaModalHasil, ')
          ..write('kedaluwarsa: $kedaluwarsa')
          ..write(')'))
        .toString();
  }
}

class $ReturnsTable extends Returns with TableInfo<$ReturnsTable, Return> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReturnsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<int> saleId = GeneratedColumn<int>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _alasanMeta = const VerificationMeta('alasan');
  @override
  late final GeneratedColumn<String> alasan = GeneratedColumn<String>(
    'alasan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kondisiMeta = const VerificationMeta(
    'kondisi',
  );
  @override
  late final GeneratedColumn<String> kondisi = GeneratedColumn<String>(
    'kondisi',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    tanggal,
    alasan,
    kondisi,
    total,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'returns';
  @override
  VerificationContext validateIntegrity(
    Insertable<Return> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    }
    if (data.containsKey('alasan')) {
      context.handle(
        _alasanMeta,
        alasan.isAcceptableOrUnknown(data['alasan']!, _alasanMeta),
      );
    }
    if (data.containsKey('kondisi')) {
      context.handle(
        _kondisiMeta,
        kondisi.isAcceptableOrUnknown(data['kondisi']!, _kondisiMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Return map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Return(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_id'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
      alasan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alasan'],
      ),
      kondisi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kondisi'],
      ),
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
    );
  }

  @override
  $ReturnsTable createAlias(String alias) {
    return $ReturnsTable(attachedDatabase, alias);
  }
}

class Return extends DataClass implements Insertable<Return> {
  final int id;
  final int saleId;
  final DateTime tanggal;
  final String? alasan;
  final String? kondisi;
  final int total;
  const Return({
    required this.id,
    required this.saleId,
    required this.tanggal,
    this.alasan,
    this.kondisi,
    required this.total,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sale_id'] = Variable<int>(saleId);
    map['tanggal'] = Variable<DateTime>(tanggal);
    if (!nullToAbsent || alasan != null) {
      map['alasan'] = Variable<String>(alasan);
    }
    if (!nullToAbsent || kondisi != null) {
      map['kondisi'] = Variable<String>(kondisi);
    }
    map['total'] = Variable<int>(total);
    return map;
  }

  ReturnsCompanion toCompanion(bool nullToAbsent) {
    return ReturnsCompanion(
      id: Value(id),
      saleId: Value(saleId),
      tanggal: Value(tanggal),
      alasan: alasan == null && nullToAbsent
          ? const Value.absent()
          : Value(alasan),
      kondisi: kondisi == null && nullToAbsent
          ? const Value.absent()
          : Value(kondisi),
      total: Value(total),
    );
  }

  factory Return.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Return(
      id: serializer.fromJson<int>(json['id']),
      saleId: serializer.fromJson<int>(json['saleId']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
      alasan: serializer.fromJson<String?>(json['alasan']),
      kondisi: serializer.fromJson<String?>(json['kondisi']),
      total: serializer.fromJson<int>(json['total']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'saleId': serializer.toJson<int>(saleId),
      'tanggal': serializer.toJson<DateTime>(tanggal),
      'alasan': serializer.toJson<String?>(alasan),
      'kondisi': serializer.toJson<String?>(kondisi),
      'total': serializer.toJson<int>(total),
    };
  }

  Return copyWith({
    int? id,
    int? saleId,
    DateTime? tanggal,
    Value<String?> alasan = const Value.absent(),
    Value<String?> kondisi = const Value.absent(),
    int? total,
  }) => Return(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    tanggal: tanggal ?? this.tanggal,
    alasan: alasan.present ? alasan.value : this.alasan,
    kondisi: kondisi.present ? kondisi.value : this.kondisi,
    total: total ?? this.total,
  );
  Return copyWithCompanion(ReturnsCompanion data) {
    return Return(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      alasan: data.alasan.present ? data.alasan.value : this.alasan,
      kondisi: data.kondisi.present ? data.kondisi.value : this.kondisi,
      total: data.total.present ? data.total.value : this.total,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Return(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('tanggal: $tanggal, ')
          ..write('alasan: $alasan, ')
          ..write('kondisi: $kondisi, ')
          ..write('total: $total')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, saleId, tanggal, alasan, kondisi, total);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Return &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.tanggal == this.tanggal &&
          other.alasan == this.alasan &&
          other.kondisi == this.kondisi &&
          other.total == this.total);
}

class ReturnsCompanion extends UpdateCompanion<Return> {
  final Value<int> id;
  final Value<int> saleId;
  final Value<DateTime> tanggal;
  final Value<String?> alasan;
  final Value<String?> kondisi;
  final Value<int> total;
  const ReturnsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.alasan = const Value.absent(),
    this.kondisi = const Value.absent(),
    this.total = const Value.absent(),
  });
  ReturnsCompanion.insert({
    this.id = const Value.absent(),
    required int saleId,
    this.tanggal = const Value.absent(),
    this.alasan = const Value.absent(),
    this.kondisi = const Value.absent(),
    this.total = const Value.absent(),
  }) : saleId = Value(saleId);
  static Insertable<Return> custom({
    Expression<int>? id,
    Expression<int>? saleId,
    Expression<DateTime>? tanggal,
    Expression<String>? alasan,
    Expression<String>? kondisi,
    Expression<int>? total,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (tanggal != null) 'tanggal': tanggal,
      if (alasan != null) 'alasan': alasan,
      if (kondisi != null) 'kondisi': kondisi,
      if (total != null) 'total': total,
    });
  }

  ReturnsCompanion copyWith({
    Value<int>? id,
    Value<int>? saleId,
    Value<DateTime>? tanggal,
    Value<String?>? alasan,
    Value<String?>? kondisi,
    Value<int>? total,
  }) {
    return ReturnsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      tanggal: tanggal ?? this.tanggal,
      alasan: alasan ?? this.alasan,
      kondisi: kondisi ?? this.kondisi,
      total: total ?? this.total,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<int>(saleId.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    if (alasan.present) {
      map['alasan'] = Variable<String>(alasan.value);
    }
    if (kondisi.present) {
      map['kondisi'] = Variable<String>(kondisi.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReturnsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('tanggal: $tanggal, ')
          ..write('alasan: $alasan, ')
          ..write('kondisi: $kondisi, ')
          ..write('total: $total')
          ..write(')'))
        .toString();
  }
}

class $ReturnItemsTable extends ReturnItems
    with TableInfo<$ReturnItemsTable, ReturnItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReturnItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _returnIdMeta = const VerificationMeta(
    'returnId',
  );
  @override
  late final GeneratedColumn<int> returnId = GeneratedColumn<int>(
    'return_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _namaSnapshotMeta = const VerificationMeta(
    'namaSnapshot',
  );
  @override
  late final GeneratedColumn<String> namaSnapshot = GeneratedColumn<String>(
    'nama_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<double> jumlah = GeneratedColumn<double>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _layakJualMeta = const VerificationMeta(
    'layakJual',
  );
  @override
  late final GeneratedColumn<bool> layakJual = GeneratedColumn<bool>(
    'layak_jual',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("layak_jual" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    returnId,
    productId,
    namaSnapshot,
    jumlah,
    layakJual,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'return_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReturnItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('return_id')) {
      context.handle(
        _returnIdMeta,
        returnId.isAcceptableOrUnknown(data['return_id']!, _returnIdMeta),
      );
    } else if (isInserting) {
      context.missing(_returnIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('nama_snapshot')) {
      context.handle(
        _namaSnapshotMeta,
        namaSnapshot.isAcceptableOrUnknown(
          data['nama_snapshot']!,
          _namaSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaSnapshotMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('layak_jual')) {
      context.handle(
        _layakJualMeta,
        layakJual.isAcceptableOrUnknown(data['layak_jual']!, _layakJualMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReturnItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReturnItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      returnId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}return_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      ),
      namaSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_snapshot'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}jumlah'],
      )!,
      layakJual: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}layak_jual'],
      )!,
    );
  }

  @override
  $ReturnItemsTable createAlias(String alias) {
    return $ReturnItemsTable(attachedDatabase, alias);
  }
}

class ReturnItem extends DataClass implements Insertable<ReturnItem> {
  final int id;
  final int returnId;
  final int? productId;
  final String namaSnapshot;
  final double jumlah;
  final bool layakJual;
  const ReturnItem({
    required this.id,
    required this.returnId,
    this.productId,
    required this.namaSnapshot,
    required this.jumlah,
    required this.layakJual,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['return_id'] = Variable<int>(returnId);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<int>(productId);
    }
    map['nama_snapshot'] = Variable<String>(namaSnapshot);
    map['jumlah'] = Variable<double>(jumlah);
    map['layak_jual'] = Variable<bool>(layakJual);
    return map;
  }

  ReturnItemsCompanion toCompanion(bool nullToAbsent) {
    return ReturnItemsCompanion(
      id: Value(id),
      returnId: Value(returnId),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      namaSnapshot: Value(namaSnapshot),
      jumlah: Value(jumlah),
      layakJual: Value(layakJual),
    );
  }

  factory ReturnItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReturnItem(
      id: serializer.fromJson<int>(json['id']),
      returnId: serializer.fromJson<int>(json['returnId']),
      productId: serializer.fromJson<int?>(json['productId']),
      namaSnapshot: serializer.fromJson<String>(json['namaSnapshot']),
      jumlah: serializer.fromJson<double>(json['jumlah']),
      layakJual: serializer.fromJson<bool>(json['layakJual']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'returnId': serializer.toJson<int>(returnId),
      'productId': serializer.toJson<int?>(productId),
      'namaSnapshot': serializer.toJson<String>(namaSnapshot),
      'jumlah': serializer.toJson<double>(jumlah),
      'layakJual': serializer.toJson<bool>(layakJual),
    };
  }

  ReturnItem copyWith({
    int? id,
    int? returnId,
    Value<int?> productId = const Value.absent(),
    String? namaSnapshot,
    double? jumlah,
    bool? layakJual,
  }) => ReturnItem(
    id: id ?? this.id,
    returnId: returnId ?? this.returnId,
    productId: productId.present ? productId.value : this.productId,
    namaSnapshot: namaSnapshot ?? this.namaSnapshot,
    jumlah: jumlah ?? this.jumlah,
    layakJual: layakJual ?? this.layakJual,
  );
  ReturnItem copyWithCompanion(ReturnItemsCompanion data) {
    return ReturnItem(
      id: data.id.present ? data.id.value : this.id,
      returnId: data.returnId.present ? data.returnId.value : this.returnId,
      productId: data.productId.present ? data.productId.value : this.productId,
      namaSnapshot: data.namaSnapshot.present
          ? data.namaSnapshot.value
          : this.namaSnapshot,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      layakJual: data.layakJual.present ? data.layakJual.value : this.layakJual,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReturnItem(')
          ..write('id: $id, ')
          ..write('returnId: $returnId, ')
          ..write('productId: $productId, ')
          ..write('namaSnapshot: $namaSnapshot, ')
          ..write('jumlah: $jumlah, ')
          ..write('layakJual: $layakJual')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, returnId, productId, namaSnapshot, jumlah, layakJual);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReturnItem &&
          other.id == this.id &&
          other.returnId == this.returnId &&
          other.productId == this.productId &&
          other.namaSnapshot == this.namaSnapshot &&
          other.jumlah == this.jumlah &&
          other.layakJual == this.layakJual);
}

class ReturnItemsCompanion extends UpdateCompanion<ReturnItem> {
  final Value<int> id;
  final Value<int> returnId;
  final Value<int?> productId;
  final Value<String> namaSnapshot;
  final Value<double> jumlah;
  final Value<bool> layakJual;
  const ReturnItemsCompanion({
    this.id = const Value.absent(),
    this.returnId = const Value.absent(),
    this.productId = const Value.absent(),
    this.namaSnapshot = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.layakJual = const Value.absent(),
  });
  ReturnItemsCompanion.insert({
    this.id = const Value.absent(),
    required int returnId,
    this.productId = const Value.absent(),
    required String namaSnapshot,
    required double jumlah,
    this.layakJual = const Value.absent(),
  }) : returnId = Value(returnId),
       namaSnapshot = Value(namaSnapshot),
       jumlah = Value(jumlah);
  static Insertable<ReturnItem> custom({
    Expression<int>? id,
    Expression<int>? returnId,
    Expression<int>? productId,
    Expression<String>? namaSnapshot,
    Expression<double>? jumlah,
    Expression<bool>? layakJual,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (returnId != null) 'return_id': returnId,
      if (productId != null) 'product_id': productId,
      if (namaSnapshot != null) 'nama_snapshot': namaSnapshot,
      if (jumlah != null) 'jumlah': jumlah,
      if (layakJual != null) 'layak_jual': layakJual,
    });
  }

  ReturnItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? returnId,
    Value<int?>? productId,
    Value<String>? namaSnapshot,
    Value<double>? jumlah,
    Value<bool>? layakJual,
  }) {
    return ReturnItemsCompanion(
      id: id ?? this.id,
      returnId: returnId ?? this.returnId,
      productId: productId ?? this.productId,
      namaSnapshot: namaSnapshot ?? this.namaSnapshot,
      jumlah: jumlah ?? this.jumlah,
      layakJual: layakJual ?? this.layakJual,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (returnId.present) {
      map['return_id'] = Variable<int>(returnId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (namaSnapshot.present) {
      map['nama_snapshot'] = Variable<String>(namaSnapshot.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<double>(jumlah.value);
    }
    if (layakJual.present) {
      map['layak_jual'] = Variable<bool>(layakJual.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReturnItemsCompanion(')
          ..write('id: $id, ')
          ..write('returnId: $returnId, ')
          ..write('productId: $productId, ')
          ..write('namaSnapshot: $namaSnapshot, ')
          ..write('jumlah: $jumlah, ')
          ..write('layakJual: $layakJual')
          ..write(')'))
        .toString();
  }
}

class $PurchaseReturnsTable extends PurchaseReturns
    with TableInfo<$PurchaseReturnsTable, PurchaseReturn> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchaseReturnsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _purchaseIdMeta = const VerificationMeta(
    'purchaseId',
  );
  @override
  late final GeneratedColumn<int> purchaseId = GeneratedColumn<int>(
    'purchase_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _alasanMeta = const VerificationMeta('alasan');
  @override
  late final GeneratedColumn<String> alasan = GeneratedColumn<String>(
    'alasan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    purchaseId,
    tanggal,
    alasan,
    total,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase_returns';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchaseReturn> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('purchase_id')) {
      context.handle(
        _purchaseIdMeta,
        purchaseId.isAcceptableOrUnknown(data['purchase_id']!, _purchaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_purchaseIdMeta);
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    }
    if (data.containsKey('alasan')) {
      context.handle(
        _alasanMeta,
        alasan.isAcceptableOrUnknown(data['alasan']!, _alasanMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchaseReturn map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseReturn(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      purchaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_id'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
      alasan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alasan'],
      ),
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
    );
  }

  @override
  $PurchaseReturnsTable createAlias(String alias) {
    return $PurchaseReturnsTable(attachedDatabase, alias);
  }
}

class PurchaseReturn extends DataClass implements Insertable<PurchaseReturn> {
  final int id;
  final int purchaseId;
  final DateTime tanggal;
  final String? alasan;
  final int total;
  const PurchaseReturn({
    required this.id,
    required this.purchaseId,
    required this.tanggal,
    this.alasan,
    required this.total,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['purchase_id'] = Variable<int>(purchaseId);
    map['tanggal'] = Variable<DateTime>(tanggal);
    if (!nullToAbsent || alasan != null) {
      map['alasan'] = Variable<String>(alasan);
    }
    map['total'] = Variable<int>(total);
    return map;
  }

  PurchaseReturnsCompanion toCompanion(bool nullToAbsent) {
    return PurchaseReturnsCompanion(
      id: Value(id),
      purchaseId: Value(purchaseId),
      tanggal: Value(tanggal),
      alasan: alasan == null && nullToAbsent
          ? const Value.absent()
          : Value(alasan),
      total: Value(total),
    );
  }

  factory PurchaseReturn.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseReturn(
      id: serializer.fromJson<int>(json['id']),
      purchaseId: serializer.fromJson<int>(json['purchaseId']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
      alasan: serializer.fromJson<String?>(json['alasan']),
      total: serializer.fromJson<int>(json['total']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'purchaseId': serializer.toJson<int>(purchaseId),
      'tanggal': serializer.toJson<DateTime>(tanggal),
      'alasan': serializer.toJson<String?>(alasan),
      'total': serializer.toJson<int>(total),
    };
  }

  PurchaseReturn copyWith({
    int? id,
    int? purchaseId,
    DateTime? tanggal,
    Value<String?> alasan = const Value.absent(),
    int? total,
  }) => PurchaseReturn(
    id: id ?? this.id,
    purchaseId: purchaseId ?? this.purchaseId,
    tanggal: tanggal ?? this.tanggal,
    alasan: alasan.present ? alasan.value : this.alasan,
    total: total ?? this.total,
  );
  PurchaseReturn copyWithCompanion(PurchaseReturnsCompanion data) {
    return PurchaseReturn(
      id: data.id.present ? data.id.value : this.id,
      purchaseId: data.purchaseId.present
          ? data.purchaseId.value
          : this.purchaseId,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      alasan: data.alasan.present ? data.alasan.value : this.alasan,
      total: data.total.present ? data.total.value : this.total,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseReturn(')
          ..write('id: $id, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('tanggal: $tanggal, ')
          ..write('alasan: $alasan, ')
          ..write('total: $total')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, purchaseId, tanggal, alasan, total);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseReturn &&
          other.id == this.id &&
          other.purchaseId == this.purchaseId &&
          other.tanggal == this.tanggal &&
          other.alasan == this.alasan &&
          other.total == this.total);
}

class PurchaseReturnsCompanion extends UpdateCompanion<PurchaseReturn> {
  final Value<int> id;
  final Value<int> purchaseId;
  final Value<DateTime> tanggal;
  final Value<String?> alasan;
  final Value<int> total;
  const PurchaseReturnsCompanion({
    this.id = const Value.absent(),
    this.purchaseId = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.alasan = const Value.absent(),
    this.total = const Value.absent(),
  });
  PurchaseReturnsCompanion.insert({
    this.id = const Value.absent(),
    required int purchaseId,
    this.tanggal = const Value.absent(),
    this.alasan = const Value.absent(),
    this.total = const Value.absent(),
  }) : purchaseId = Value(purchaseId);
  static Insertable<PurchaseReturn> custom({
    Expression<int>? id,
    Expression<int>? purchaseId,
    Expression<DateTime>? tanggal,
    Expression<String>? alasan,
    Expression<int>? total,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (purchaseId != null) 'purchase_id': purchaseId,
      if (tanggal != null) 'tanggal': tanggal,
      if (alasan != null) 'alasan': alasan,
      if (total != null) 'total': total,
    });
  }

  PurchaseReturnsCompanion copyWith({
    Value<int>? id,
    Value<int>? purchaseId,
    Value<DateTime>? tanggal,
    Value<String?>? alasan,
    Value<int>? total,
  }) {
    return PurchaseReturnsCompanion(
      id: id ?? this.id,
      purchaseId: purchaseId ?? this.purchaseId,
      tanggal: tanggal ?? this.tanggal,
      alasan: alasan ?? this.alasan,
      total: total ?? this.total,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (purchaseId.present) {
      map['purchase_id'] = Variable<int>(purchaseId.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    if (alasan.present) {
      map['alasan'] = Variable<String>(alasan.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseReturnsCompanion(')
          ..write('id: $id, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('tanggal: $tanggal, ')
          ..write('alasan: $alasan, ')
          ..write('total: $total')
          ..write(')'))
        .toString();
  }
}

class $PurchaseReturnItemsTable extends PurchaseReturnItems
    with TableInfo<$PurchaseReturnItemsTable, PurchaseReturnItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchaseReturnItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _purchaseReturnIdMeta = const VerificationMeta(
    'purchaseReturnId',
  );
  @override
  late final GeneratedColumn<int> purchaseReturnId = GeneratedColumn<int>(
    'purchase_return_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _namaSnapshotMeta = const VerificationMeta(
    'namaSnapshot',
  );
  @override
  late final GeneratedColumn<String> namaSnapshot = GeneratedColumn<String>(
    'nama_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<double> jumlah = GeneratedColumn<double>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    purchaseReturnId,
    productId,
    namaSnapshot,
    jumlah,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchase_return_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PurchaseReturnItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('purchase_return_id')) {
      context.handle(
        _purchaseReturnIdMeta,
        purchaseReturnId.isAcceptableOrUnknown(
          data['purchase_return_id']!,
          _purchaseReturnIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_purchaseReturnIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('nama_snapshot')) {
      context.handle(
        _namaSnapshotMeta,
        namaSnapshot.isAcceptableOrUnknown(
          data['nama_snapshot']!,
          _namaSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaSnapshotMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PurchaseReturnItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PurchaseReturnItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      purchaseReturnId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_return_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      ),
      namaSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_snapshot'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}jumlah'],
      )!,
    );
  }

  @override
  $PurchaseReturnItemsTable createAlias(String alias) {
    return $PurchaseReturnItemsTable(attachedDatabase, alias);
  }
}

class PurchaseReturnItem extends DataClass
    implements Insertable<PurchaseReturnItem> {
  final int id;
  final int purchaseReturnId;
  final int? productId;
  final String namaSnapshot;
  final double jumlah;
  const PurchaseReturnItem({
    required this.id,
    required this.purchaseReturnId,
    this.productId,
    required this.namaSnapshot,
    required this.jumlah,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['purchase_return_id'] = Variable<int>(purchaseReturnId);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<int>(productId);
    }
    map['nama_snapshot'] = Variable<String>(namaSnapshot);
    map['jumlah'] = Variable<double>(jumlah);
    return map;
  }

  PurchaseReturnItemsCompanion toCompanion(bool nullToAbsent) {
    return PurchaseReturnItemsCompanion(
      id: Value(id),
      purchaseReturnId: Value(purchaseReturnId),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      namaSnapshot: Value(namaSnapshot),
      jumlah: Value(jumlah),
    );
  }

  factory PurchaseReturnItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PurchaseReturnItem(
      id: serializer.fromJson<int>(json['id']),
      purchaseReturnId: serializer.fromJson<int>(json['purchaseReturnId']),
      productId: serializer.fromJson<int?>(json['productId']),
      namaSnapshot: serializer.fromJson<String>(json['namaSnapshot']),
      jumlah: serializer.fromJson<double>(json['jumlah']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'purchaseReturnId': serializer.toJson<int>(purchaseReturnId),
      'productId': serializer.toJson<int?>(productId),
      'namaSnapshot': serializer.toJson<String>(namaSnapshot),
      'jumlah': serializer.toJson<double>(jumlah),
    };
  }

  PurchaseReturnItem copyWith({
    int? id,
    int? purchaseReturnId,
    Value<int?> productId = const Value.absent(),
    String? namaSnapshot,
    double? jumlah,
  }) => PurchaseReturnItem(
    id: id ?? this.id,
    purchaseReturnId: purchaseReturnId ?? this.purchaseReturnId,
    productId: productId.present ? productId.value : this.productId,
    namaSnapshot: namaSnapshot ?? this.namaSnapshot,
    jumlah: jumlah ?? this.jumlah,
  );
  PurchaseReturnItem copyWithCompanion(PurchaseReturnItemsCompanion data) {
    return PurchaseReturnItem(
      id: data.id.present ? data.id.value : this.id,
      purchaseReturnId: data.purchaseReturnId.present
          ? data.purchaseReturnId.value
          : this.purchaseReturnId,
      productId: data.productId.present ? data.productId.value : this.productId,
      namaSnapshot: data.namaSnapshot.present
          ? data.namaSnapshot.value
          : this.namaSnapshot,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseReturnItem(')
          ..write('id: $id, ')
          ..write('purchaseReturnId: $purchaseReturnId, ')
          ..write('productId: $productId, ')
          ..write('namaSnapshot: $namaSnapshot, ')
          ..write('jumlah: $jumlah')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, purchaseReturnId, productId, namaSnapshot, jumlah);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PurchaseReturnItem &&
          other.id == this.id &&
          other.purchaseReturnId == this.purchaseReturnId &&
          other.productId == this.productId &&
          other.namaSnapshot == this.namaSnapshot &&
          other.jumlah == this.jumlah);
}

class PurchaseReturnItemsCompanion extends UpdateCompanion<PurchaseReturnItem> {
  final Value<int> id;
  final Value<int> purchaseReturnId;
  final Value<int?> productId;
  final Value<String> namaSnapshot;
  final Value<double> jumlah;
  const PurchaseReturnItemsCompanion({
    this.id = const Value.absent(),
    this.purchaseReturnId = const Value.absent(),
    this.productId = const Value.absent(),
    this.namaSnapshot = const Value.absent(),
    this.jumlah = const Value.absent(),
  });
  PurchaseReturnItemsCompanion.insert({
    this.id = const Value.absent(),
    required int purchaseReturnId,
    this.productId = const Value.absent(),
    required String namaSnapshot,
    required double jumlah,
  }) : purchaseReturnId = Value(purchaseReturnId),
       namaSnapshot = Value(namaSnapshot),
       jumlah = Value(jumlah);
  static Insertable<PurchaseReturnItem> custom({
    Expression<int>? id,
    Expression<int>? purchaseReturnId,
    Expression<int>? productId,
    Expression<String>? namaSnapshot,
    Expression<double>? jumlah,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (purchaseReturnId != null) 'purchase_return_id': purchaseReturnId,
      if (productId != null) 'product_id': productId,
      if (namaSnapshot != null) 'nama_snapshot': namaSnapshot,
      if (jumlah != null) 'jumlah': jumlah,
    });
  }

  PurchaseReturnItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? purchaseReturnId,
    Value<int?>? productId,
    Value<String>? namaSnapshot,
    Value<double>? jumlah,
  }) {
    return PurchaseReturnItemsCompanion(
      id: id ?? this.id,
      purchaseReturnId: purchaseReturnId ?? this.purchaseReturnId,
      productId: productId ?? this.productId,
      namaSnapshot: namaSnapshot ?? this.namaSnapshot,
      jumlah: jumlah ?? this.jumlah,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (purchaseReturnId.present) {
      map['purchase_return_id'] = Variable<int>(purchaseReturnId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (namaSnapshot.present) {
      map['nama_snapshot'] = Variable<String>(namaSnapshot.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<double>(jumlah.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchaseReturnItemsCompanion(')
          ..write('id: $id, ')
          ..write('purchaseReturnId: $purchaseReturnId, ')
          ..write('productId: $productId, ')
          ..write('namaSnapshot: $namaSnapshot, ')
          ..write('jumlah: $jumlah')
          ..write(')'))
        .toString();
  }
}

class $DebtsTable extends Debts with TableInfo<$DebtsTable, Debt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DebtsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tipeMeta = const VerificationMeta('tipe');
  @override
  late final GeneratedColumn<String> tipe = GeneratedColumn<String>(
    'tipe',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kontakIdMeta = const VerificationMeta(
    'kontakId',
  );
  @override
  late final GeneratedColumn<int> kontakId = GeneratedColumn<int>(
    'kontak_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<int> saleId = GeneratedColumn<int>(
    'sale_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchaseIdMeta = const VerificationMeta(
    'purchaseId',
  );
  @override
  late final GeneratedColumn<int> purchaseId = GeneratedColumn<int>(
    'purchase_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sudahDibayarMeta = const VerificationMeta(
    'sudahDibayar',
  );
  @override
  late final GeneratedColumn<int> sudahDibayar = GeneratedColumn<int>(
    'sudah_dibayar',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sisaMeta = const VerificationMeta('sisa');
  @override
  late final GeneratedColumn<int> sisa = GeneratedColumn<int>(
    'sisa',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jatuhTempoMeta = const VerificationMeta(
    'jatuhTempo',
  );
  @override
  late final GeneratedColumn<DateTime> jatuhTempo = GeneratedColumn<DateTime>(
    'jatuh_tempo',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('belum_lunas'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tipe,
    kontakId,
    saleId,
    purchaseId,
    total,
    sudahDibayar,
    sisa,
    jatuhTempo,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'debts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Debt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tipe')) {
      context.handle(
        _tipeMeta,
        tipe.isAcceptableOrUnknown(data['tipe']!, _tipeMeta),
      );
    } else if (isInserting) {
      context.missing(_tipeMeta);
    }
    if (data.containsKey('kontak_id')) {
      context.handle(
        _kontakIdMeta,
        kontakId.isAcceptableOrUnknown(data['kontak_id']!, _kontakIdMeta),
      );
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    }
    if (data.containsKey('purchase_id')) {
      context.handle(
        _purchaseIdMeta,
        purchaseId.isAcceptableOrUnknown(data['purchase_id']!, _purchaseIdMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('sudah_dibayar')) {
      context.handle(
        _sudahDibayarMeta,
        sudahDibayar.isAcceptableOrUnknown(
          data['sudah_dibayar']!,
          _sudahDibayarMeta,
        ),
      );
    }
    if (data.containsKey('sisa')) {
      context.handle(
        _sisaMeta,
        sisa.isAcceptableOrUnknown(data['sisa']!, _sisaMeta),
      );
    } else if (isInserting) {
      context.missing(_sisaMeta);
    }
    if (data.containsKey('jatuh_tempo')) {
      context.handle(
        _jatuhTempoMeta,
        jatuhTempo.isAcceptableOrUnknown(data['jatuh_tempo']!, _jatuhTempoMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Debt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Debt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tipe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipe'],
      )!,
      kontakId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kontak_id'],
      ),
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_id'],
      ),
      purchaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_id'],
      ),
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      sudahDibayar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sudah_dibayar'],
      )!,
      sisa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sisa'],
      )!,
      jatuhTempo: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}jatuh_tempo'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $DebtsTable createAlias(String alias) {
    return $DebtsTable(attachedDatabase, alias);
  }
}

class Debt extends DataClass implements Insertable<Debt> {
  final int id;
  final String tipe;
  final int? kontakId;
  final int? saleId;
  final int? purchaseId;
  final int total;
  final int sudahDibayar;
  final int sisa;
  final DateTime? jatuhTempo;
  final String status;
  const Debt({
    required this.id,
    required this.tipe,
    this.kontakId,
    this.saleId,
    this.purchaseId,
    required this.total,
    required this.sudahDibayar,
    required this.sisa,
    this.jatuhTempo,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tipe'] = Variable<String>(tipe);
    if (!nullToAbsent || kontakId != null) {
      map['kontak_id'] = Variable<int>(kontakId);
    }
    if (!nullToAbsent || saleId != null) {
      map['sale_id'] = Variable<int>(saleId);
    }
    if (!nullToAbsent || purchaseId != null) {
      map['purchase_id'] = Variable<int>(purchaseId);
    }
    map['total'] = Variable<int>(total);
    map['sudah_dibayar'] = Variable<int>(sudahDibayar);
    map['sisa'] = Variable<int>(sisa);
    if (!nullToAbsent || jatuhTempo != null) {
      map['jatuh_tempo'] = Variable<DateTime>(jatuhTempo);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  DebtsCompanion toCompanion(bool nullToAbsent) {
    return DebtsCompanion(
      id: Value(id),
      tipe: Value(tipe),
      kontakId: kontakId == null && nullToAbsent
          ? const Value.absent()
          : Value(kontakId),
      saleId: saleId == null && nullToAbsent
          ? const Value.absent()
          : Value(saleId),
      purchaseId: purchaseId == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseId),
      total: Value(total),
      sudahDibayar: Value(sudahDibayar),
      sisa: Value(sisa),
      jatuhTempo: jatuhTempo == null && nullToAbsent
          ? const Value.absent()
          : Value(jatuhTempo),
      status: Value(status),
    );
  }

  factory Debt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Debt(
      id: serializer.fromJson<int>(json['id']),
      tipe: serializer.fromJson<String>(json['tipe']),
      kontakId: serializer.fromJson<int?>(json['kontakId']),
      saleId: serializer.fromJson<int?>(json['saleId']),
      purchaseId: serializer.fromJson<int?>(json['purchaseId']),
      total: serializer.fromJson<int>(json['total']),
      sudahDibayar: serializer.fromJson<int>(json['sudahDibayar']),
      sisa: serializer.fromJson<int>(json['sisa']),
      jatuhTempo: serializer.fromJson<DateTime?>(json['jatuhTempo']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tipe': serializer.toJson<String>(tipe),
      'kontakId': serializer.toJson<int?>(kontakId),
      'saleId': serializer.toJson<int?>(saleId),
      'purchaseId': serializer.toJson<int?>(purchaseId),
      'total': serializer.toJson<int>(total),
      'sudahDibayar': serializer.toJson<int>(sudahDibayar),
      'sisa': serializer.toJson<int>(sisa),
      'jatuhTempo': serializer.toJson<DateTime?>(jatuhTempo),
      'status': serializer.toJson<String>(status),
    };
  }

  Debt copyWith({
    int? id,
    String? tipe,
    Value<int?> kontakId = const Value.absent(),
    Value<int?> saleId = const Value.absent(),
    Value<int?> purchaseId = const Value.absent(),
    int? total,
    int? sudahDibayar,
    int? sisa,
    Value<DateTime?> jatuhTempo = const Value.absent(),
    String? status,
  }) => Debt(
    id: id ?? this.id,
    tipe: tipe ?? this.tipe,
    kontakId: kontakId.present ? kontakId.value : this.kontakId,
    saleId: saleId.present ? saleId.value : this.saleId,
    purchaseId: purchaseId.present ? purchaseId.value : this.purchaseId,
    total: total ?? this.total,
    sudahDibayar: sudahDibayar ?? this.sudahDibayar,
    sisa: sisa ?? this.sisa,
    jatuhTempo: jatuhTempo.present ? jatuhTempo.value : this.jatuhTempo,
    status: status ?? this.status,
  );
  Debt copyWithCompanion(DebtsCompanion data) {
    return Debt(
      id: data.id.present ? data.id.value : this.id,
      tipe: data.tipe.present ? data.tipe.value : this.tipe,
      kontakId: data.kontakId.present ? data.kontakId.value : this.kontakId,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      purchaseId: data.purchaseId.present
          ? data.purchaseId.value
          : this.purchaseId,
      total: data.total.present ? data.total.value : this.total,
      sudahDibayar: data.sudahDibayar.present
          ? data.sudahDibayar.value
          : this.sudahDibayar,
      sisa: data.sisa.present ? data.sisa.value : this.sisa,
      jatuhTempo: data.jatuhTempo.present
          ? data.jatuhTempo.value
          : this.jatuhTempo,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Debt(')
          ..write('id: $id, ')
          ..write('tipe: $tipe, ')
          ..write('kontakId: $kontakId, ')
          ..write('saleId: $saleId, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('total: $total, ')
          ..write('sudahDibayar: $sudahDibayar, ')
          ..write('sisa: $sisa, ')
          ..write('jatuhTempo: $jatuhTempo, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tipe,
    kontakId,
    saleId,
    purchaseId,
    total,
    sudahDibayar,
    sisa,
    jatuhTempo,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Debt &&
          other.id == this.id &&
          other.tipe == this.tipe &&
          other.kontakId == this.kontakId &&
          other.saleId == this.saleId &&
          other.purchaseId == this.purchaseId &&
          other.total == this.total &&
          other.sudahDibayar == this.sudahDibayar &&
          other.sisa == this.sisa &&
          other.jatuhTempo == this.jatuhTempo &&
          other.status == this.status);
}

class DebtsCompanion extends UpdateCompanion<Debt> {
  final Value<int> id;
  final Value<String> tipe;
  final Value<int?> kontakId;
  final Value<int?> saleId;
  final Value<int?> purchaseId;
  final Value<int> total;
  final Value<int> sudahDibayar;
  final Value<int> sisa;
  final Value<DateTime?> jatuhTempo;
  final Value<String> status;
  const DebtsCompanion({
    this.id = const Value.absent(),
    this.tipe = const Value.absent(),
    this.kontakId = const Value.absent(),
    this.saleId = const Value.absent(),
    this.purchaseId = const Value.absent(),
    this.total = const Value.absent(),
    this.sudahDibayar = const Value.absent(),
    this.sisa = const Value.absent(),
    this.jatuhTempo = const Value.absent(),
    this.status = const Value.absent(),
  });
  DebtsCompanion.insert({
    this.id = const Value.absent(),
    required String tipe,
    this.kontakId = const Value.absent(),
    this.saleId = const Value.absent(),
    this.purchaseId = const Value.absent(),
    required int total,
    this.sudahDibayar = const Value.absent(),
    required int sisa,
    this.jatuhTempo = const Value.absent(),
    this.status = const Value.absent(),
  }) : tipe = Value(tipe),
       total = Value(total),
       sisa = Value(sisa);
  static Insertable<Debt> custom({
    Expression<int>? id,
    Expression<String>? tipe,
    Expression<int>? kontakId,
    Expression<int>? saleId,
    Expression<int>? purchaseId,
    Expression<int>? total,
    Expression<int>? sudahDibayar,
    Expression<int>? sisa,
    Expression<DateTime>? jatuhTempo,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tipe != null) 'tipe': tipe,
      if (kontakId != null) 'kontak_id': kontakId,
      if (saleId != null) 'sale_id': saleId,
      if (purchaseId != null) 'purchase_id': purchaseId,
      if (total != null) 'total': total,
      if (sudahDibayar != null) 'sudah_dibayar': sudahDibayar,
      if (sisa != null) 'sisa': sisa,
      if (jatuhTempo != null) 'jatuh_tempo': jatuhTempo,
      if (status != null) 'status': status,
    });
  }

  DebtsCompanion copyWith({
    Value<int>? id,
    Value<String>? tipe,
    Value<int?>? kontakId,
    Value<int?>? saleId,
    Value<int?>? purchaseId,
    Value<int>? total,
    Value<int>? sudahDibayar,
    Value<int>? sisa,
    Value<DateTime?>? jatuhTempo,
    Value<String>? status,
  }) {
    return DebtsCompanion(
      id: id ?? this.id,
      tipe: tipe ?? this.tipe,
      kontakId: kontakId ?? this.kontakId,
      saleId: saleId ?? this.saleId,
      purchaseId: purchaseId ?? this.purchaseId,
      total: total ?? this.total,
      sudahDibayar: sudahDibayar ?? this.sudahDibayar,
      sisa: sisa ?? this.sisa,
      jatuhTempo: jatuhTempo ?? this.jatuhTempo,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tipe.present) {
      map['tipe'] = Variable<String>(tipe.value);
    }
    if (kontakId.present) {
      map['kontak_id'] = Variable<int>(kontakId.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<int>(saleId.value);
    }
    if (purchaseId.present) {
      map['purchase_id'] = Variable<int>(purchaseId.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (sudahDibayar.present) {
      map['sudah_dibayar'] = Variable<int>(sudahDibayar.value);
    }
    if (sisa.present) {
      map['sisa'] = Variable<int>(sisa.value);
    }
    if (jatuhTempo.present) {
      map['jatuh_tempo'] = Variable<DateTime>(jatuhTempo.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DebtsCompanion(')
          ..write('id: $id, ')
          ..write('tipe: $tipe, ')
          ..write('kontakId: $kontakId, ')
          ..write('saleId: $saleId, ')
          ..write('purchaseId: $purchaseId, ')
          ..write('total: $total, ')
          ..write('sudahDibayar: $sudahDibayar, ')
          ..write('sisa: $sisa, ')
          ..write('jatuhTempo: $jatuhTempo, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $DebtPaymentsTable extends DebtPayments
    with TableInfo<$DebtPaymentsTable, DebtPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DebtPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _debtIdMeta = const VerificationMeta('debtId');
  @override
  late final GeneratedColumn<int> debtId = GeneratedColumn<int>(
    'debt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metodeMeta = const VerificationMeta('metode');
  @override
  late final GeneratedColumn<String> metode = GeneratedColumn<String>(
    'metode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    debtId,
    tanggal,
    jumlah,
    metode,
    catatan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'debt_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<DebtPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('debt_id')) {
      context.handle(
        _debtIdMeta,
        debtId.isAcceptableOrUnknown(data['debt_id']!, _debtIdMeta),
      );
    } else if (isInserting) {
      context.missing(_debtIdMeta);
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('metode')) {
      context.handle(
        _metodeMeta,
        metode.isAcceptableOrUnknown(data['metode']!, _metodeMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DebtPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DebtPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      debtId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}debt_id'],
      )!,
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      metode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metode'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
    );
  }

  @override
  $DebtPaymentsTable createAlias(String alias) {
    return $DebtPaymentsTable(attachedDatabase, alias);
  }
}

class DebtPayment extends DataClass implements Insertable<DebtPayment> {
  final int id;
  final int debtId;
  final DateTime tanggal;
  final int jumlah;
  final String? metode;
  final String? catatan;
  const DebtPayment({
    required this.id,
    required this.debtId,
    required this.tanggal,
    required this.jumlah,
    this.metode,
    this.catatan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['debt_id'] = Variable<int>(debtId);
    map['tanggal'] = Variable<DateTime>(tanggal);
    map['jumlah'] = Variable<int>(jumlah);
    if (!nullToAbsent || metode != null) {
      map['metode'] = Variable<String>(metode);
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    return map;
  }

  DebtPaymentsCompanion toCompanion(bool nullToAbsent) {
    return DebtPaymentsCompanion(
      id: Value(id),
      debtId: Value(debtId),
      tanggal: Value(tanggal),
      jumlah: Value(jumlah),
      metode: metode == null && nullToAbsent
          ? const Value.absent()
          : Value(metode),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
    );
  }

  factory DebtPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DebtPayment(
      id: serializer.fromJson<int>(json['id']),
      debtId: serializer.fromJson<int>(json['debtId']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      metode: serializer.fromJson<String?>(json['metode']),
      catatan: serializer.fromJson<String?>(json['catatan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'debtId': serializer.toJson<int>(debtId),
      'tanggal': serializer.toJson<DateTime>(tanggal),
      'jumlah': serializer.toJson<int>(jumlah),
      'metode': serializer.toJson<String?>(metode),
      'catatan': serializer.toJson<String?>(catatan),
    };
  }

  DebtPayment copyWith({
    int? id,
    int? debtId,
    DateTime? tanggal,
    int? jumlah,
    Value<String?> metode = const Value.absent(),
    Value<String?> catatan = const Value.absent(),
  }) => DebtPayment(
    id: id ?? this.id,
    debtId: debtId ?? this.debtId,
    tanggal: tanggal ?? this.tanggal,
    jumlah: jumlah ?? this.jumlah,
    metode: metode.present ? metode.value : this.metode,
    catatan: catatan.present ? catatan.value : this.catatan,
  );
  DebtPayment copyWithCompanion(DebtPaymentsCompanion data) {
    return DebtPayment(
      id: data.id.present ? data.id.value : this.id,
      debtId: data.debtId.present ? data.debtId.value : this.debtId,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      metode: data.metode.present ? data.metode.value : this.metode,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DebtPayment(')
          ..write('id: $id, ')
          ..write('debtId: $debtId, ')
          ..write('tanggal: $tanggal, ')
          ..write('jumlah: $jumlah, ')
          ..write('metode: $metode, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, debtId, tanggal, jumlah, metode, catatan);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DebtPayment &&
          other.id == this.id &&
          other.debtId == this.debtId &&
          other.tanggal == this.tanggal &&
          other.jumlah == this.jumlah &&
          other.metode == this.metode &&
          other.catatan == this.catatan);
}

class DebtPaymentsCompanion extends UpdateCompanion<DebtPayment> {
  final Value<int> id;
  final Value<int> debtId;
  final Value<DateTime> tanggal;
  final Value<int> jumlah;
  final Value<String?> metode;
  final Value<String?> catatan;
  const DebtPaymentsCompanion({
    this.id = const Value.absent(),
    this.debtId = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.metode = const Value.absent(),
    this.catatan = const Value.absent(),
  });
  DebtPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int debtId,
    this.tanggal = const Value.absent(),
    required int jumlah,
    this.metode = const Value.absent(),
    this.catatan = const Value.absent(),
  }) : debtId = Value(debtId),
       jumlah = Value(jumlah);
  static Insertable<DebtPayment> custom({
    Expression<int>? id,
    Expression<int>? debtId,
    Expression<DateTime>? tanggal,
    Expression<int>? jumlah,
    Expression<String>? metode,
    Expression<String>? catatan,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (debtId != null) 'debt_id': debtId,
      if (tanggal != null) 'tanggal': tanggal,
      if (jumlah != null) 'jumlah': jumlah,
      if (metode != null) 'metode': metode,
      if (catatan != null) 'catatan': catatan,
    });
  }

  DebtPaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? debtId,
    Value<DateTime>? tanggal,
    Value<int>? jumlah,
    Value<String?>? metode,
    Value<String?>? catatan,
  }) {
    return DebtPaymentsCompanion(
      id: id ?? this.id,
      debtId: debtId ?? this.debtId,
      tanggal: tanggal ?? this.tanggal,
      jumlah: jumlah ?? this.jumlah,
      metode: metode ?? this.metode,
      catatan: catatan ?? this.catatan,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (debtId.present) {
      map['debt_id'] = Variable<int>(debtId.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (metode.present) {
      map['metode'] = Variable<String>(metode.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DebtPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('debtId: $debtId, ')
          ..write('tanggal: $tanggal, ')
          ..write('jumlah: $jumlah, ')
          ..write('metode: $metode, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }
}

class $CashAccountsTable extends CashAccounts
    with TableInfo<$CashAccountsTable, CashAccount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saldoMeta = const VerificationMeta('saldo');
  @override
  late final GeneratedColumn<int> saldo = GeneratedColumn<int>(
    'saldo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, nama, saldo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashAccount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('saldo')) {
      context.handle(
        _saldoMeta,
        saldo.isAcceptableOrUnknown(data['saldo']!, _saldoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashAccount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashAccount(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      saldo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saldo'],
      )!,
    );
  }

  @override
  $CashAccountsTable createAlias(String alias) {
    return $CashAccountsTable(attachedDatabase, alias);
  }
}

class CashAccount extends DataClass implements Insertable<CashAccount> {
  final int id;
  final String nama;
  final int saldo;
  const CashAccount({
    required this.id,
    required this.nama,
    required this.saldo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    map['saldo'] = Variable<int>(saldo);
    return map;
  }

  CashAccountsCompanion toCompanion(bool nullToAbsent) {
    return CashAccountsCompanion(
      id: Value(id),
      nama: Value(nama),
      saldo: Value(saldo),
    );
  }

  factory CashAccount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashAccount(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      saldo: serializer.fromJson<int>(json['saldo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
      'saldo': serializer.toJson<int>(saldo),
    };
  }

  CashAccount copyWith({int? id, String? nama, int? saldo}) => CashAccount(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    saldo: saldo ?? this.saldo,
  );
  CashAccount copyWithCompanion(CashAccountsCompanion data) {
    return CashAccount(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      saldo: data.saldo.present ? data.saldo.value : this.saldo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashAccount(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('saldo: $saldo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nama, saldo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashAccount &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.saldo == this.saldo);
}

class CashAccountsCompanion extends UpdateCompanion<CashAccount> {
  final Value<int> id;
  final Value<String> nama;
  final Value<int> saldo;
  const CashAccountsCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.saldo = const Value.absent(),
  });
  CashAccountsCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
    this.saldo = const Value.absent(),
  }) : nama = Value(nama);
  static Insertable<CashAccount> custom({
    Expression<int>? id,
    Expression<String>? nama,
    Expression<int>? saldo,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (saldo != null) 'saldo': saldo,
    });
  }

  CashAccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? nama,
    Value<int>? saldo,
  }) {
    return CashAccountsCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      saldo: saldo ?? this.saldo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (saldo.present) {
      map['saldo'] = Variable<int>(saldo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashAccountsCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('saldo: $saldo')
          ..write(')'))
        .toString();
  }
}

class $CashMovementsTable extends CashMovements
    with TableInfo<$CashMovementsTable, CashMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _akunIdMeta = const VerificationMeta('akunId');
  @override
  late final GeneratedColumn<int> akunId = GeneratedColumn<int>(
    'akun_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipeMeta = const VerificationMeta('tipe');
  @override
  late final GeneratedColumn<String> tipe = GeneratedColumn<String>(
    'tipe',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kategoriMeta = const VerificationMeta(
    'kategori',
  );
  @override
  late final GeneratedColumn<String> kategori = GeneratedColumn<String>(
    'kategori',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referensiMeta = const VerificationMeta(
    'referensi',
  );
  @override
  late final GeneratedColumn<String> referensi = GeneratedColumn<String>(
    'referensi',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tanggalMeta = const VerificationMeta(
    'tanggal',
  );
  @override
  late final GeneratedColumn<DateTime> tanggal = GeneratedColumn<DateTime>(
    'tanggal',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    akunId,
    tipe,
    kategori,
    jumlah,
    referensi,
    tanggal,
    catatan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('akun_id')) {
      context.handle(
        _akunIdMeta,
        akunId.isAcceptableOrUnknown(data['akun_id']!, _akunIdMeta),
      );
    } else if (isInserting) {
      context.missing(_akunIdMeta);
    }
    if (data.containsKey('tipe')) {
      context.handle(
        _tipeMeta,
        tipe.isAcceptableOrUnknown(data['tipe']!, _tipeMeta),
      );
    } else if (isInserting) {
      context.missing(_tipeMeta);
    }
    if (data.containsKey('kategori')) {
      context.handle(
        _kategoriMeta,
        kategori.isAcceptableOrUnknown(data['kategori']!, _kategoriMeta),
      );
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('referensi')) {
      context.handle(
        _referensiMeta,
        referensi.isAcceptableOrUnknown(data['referensi']!, _referensiMeta),
      );
    }
    if (data.containsKey('tanggal')) {
      context.handle(
        _tanggalMeta,
        tanggal.isAcceptableOrUnknown(data['tanggal']!, _tanggalMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      akunId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}akun_id'],
      )!,
      tipe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipe'],
      )!,
      kategori: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kategori'],
      ),
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      referensi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}referensi'],
      ),
      tanggal: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tanggal'],
      )!,
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
    );
  }

  @override
  $CashMovementsTable createAlias(String alias) {
    return $CashMovementsTable(attachedDatabase, alias);
  }
}

class CashMovement extends DataClass implements Insertable<CashMovement> {
  final int id;
  final int akunId;
  final String tipe;
  final String? kategori;
  final int jumlah;
  final String? referensi;
  final DateTime tanggal;
  final String? catatan;
  const CashMovement({
    required this.id,
    required this.akunId,
    required this.tipe,
    this.kategori,
    required this.jumlah,
    this.referensi,
    required this.tanggal,
    this.catatan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['akun_id'] = Variable<int>(akunId);
    map['tipe'] = Variable<String>(tipe);
    if (!nullToAbsent || kategori != null) {
      map['kategori'] = Variable<String>(kategori);
    }
    map['jumlah'] = Variable<int>(jumlah);
    if (!nullToAbsent || referensi != null) {
      map['referensi'] = Variable<String>(referensi);
    }
    map['tanggal'] = Variable<DateTime>(tanggal);
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    return map;
  }

  CashMovementsCompanion toCompanion(bool nullToAbsent) {
    return CashMovementsCompanion(
      id: Value(id),
      akunId: Value(akunId),
      tipe: Value(tipe),
      kategori: kategori == null && nullToAbsent
          ? const Value.absent()
          : Value(kategori),
      jumlah: Value(jumlah),
      referensi: referensi == null && nullToAbsent
          ? const Value.absent()
          : Value(referensi),
      tanggal: Value(tanggal),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
    );
  }

  factory CashMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashMovement(
      id: serializer.fromJson<int>(json['id']),
      akunId: serializer.fromJson<int>(json['akunId']),
      tipe: serializer.fromJson<String>(json['tipe']),
      kategori: serializer.fromJson<String?>(json['kategori']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      referensi: serializer.fromJson<String?>(json['referensi']),
      tanggal: serializer.fromJson<DateTime>(json['tanggal']),
      catatan: serializer.fromJson<String?>(json['catatan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'akunId': serializer.toJson<int>(akunId),
      'tipe': serializer.toJson<String>(tipe),
      'kategori': serializer.toJson<String?>(kategori),
      'jumlah': serializer.toJson<int>(jumlah),
      'referensi': serializer.toJson<String?>(referensi),
      'tanggal': serializer.toJson<DateTime>(tanggal),
      'catatan': serializer.toJson<String?>(catatan),
    };
  }

  CashMovement copyWith({
    int? id,
    int? akunId,
    String? tipe,
    Value<String?> kategori = const Value.absent(),
    int? jumlah,
    Value<String?> referensi = const Value.absent(),
    DateTime? tanggal,
    Value<String?> catatan = const Value.absent(),
  }) => CashMovement(
    id: id ?? this.id,
    akunId: akunId ?? this.akunId,
    tipe: tipe ?? this.tipe,
    kategori: kategori.present ? kategori.value : this.kategori,
    jumlah: jumlah ?? this.jumlah,
    referensi: referensi.present ? referensi.value : this.referensi,
    tanggal: tanggal ?? this.tanggal,
    catatan: catatan.present ? catatan.value : this.catatan,
  );
  CashMovement copyWithCompanion(CashMovementsCompanion data) {
    return CashMovement(
      id: data.id.present ? data.id.value : this.id,
      akunId: data.akunId.present ? data.akunId.value : this.akunId,
      tipe: data.tipe.present ? data.tipe.value : this.tipe,
      kategori: data.kategori.present ? data.kategori.value : this.kategori,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      referensi: data.referensi.present ? data.referensi.value : this.referensi,
      tanggal: data.tanggal.present ? data.tanggal.value : this.tanggal,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashMovement(')
          ..write('id: $id, ')
          ..write('akunId: $akunId, ')
          ..write('tipe: $tipe, ')
          ..write('kategori: $kategori, ')
          ..write('jumlah: $jumlah, ')
          ..write('referensi: $referensi, ')
          ..write('tanggal: $tanggal, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    akunId,
    tipe,
    kategori,
    jumlah,
    referensi,
    tanggal,
    catatan,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashMovement &&
          other.id == this.id &&
          other.akunId == this.akunId &&
          other.tipe == this.tipe &&
          other.kategori == this.kategori &&
          other.jumlah == this.jumlah &&
          other.referensi == this.referensi &&
          other.tanggal == this.tanggal &&
          other.catatan == this.catatan);
}

class CashMovementsCompanion extends UpdateCompanion<CashMovement> {
  final Value<int> id;
  final Value<int> akunId;
  final Value<String> tipe;
  final Value<String?> kategori;
  final Value<int> jumlah;
  final Value<String?> referensi;
  final Value<DateTime> tanggal;
  final Value<String?> catatan;
  const CashMovementsCompanion({
    this.id = const Value.absent(),
    this.akunId = const Value.absent(),
    this.tipe = const Value.absent(),
    this.kategori = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.referensi = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.catatan = const Value.absent(),
  });
  CashMovementsCompanion.insert({
    this.id = const Value.absent(),
    required int akunId,
    required String tipe,
    this.kategori = const Value.absent(),
    required int jumlah,
    this.referensi = const Value.absent(),
    this.tanggal = const Value.absent(),
    this.catatan = const Value.absent(),
  }) : akunId = Value(akunId),
       tipe = Value(tipe),
       jumlah = Value(jumlah);
  static Insertable<CashMovement> custom({
    Expression<int>? id,
    Expression<int>? akunId,
    Expression<String>? tipe,
    Expression<String>? kategori,
    Expression<int>? jumlah,
    Expression<String>? referensi,
    Expression<DateTime>? tanggal,
    Expression<String>? catatan,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (akunId != null) 'akun_id': akunId,
      if (tipe != null) 'tipe': tipe,
      if (kategori != null) 'kategori': kategori,
      if (jumlah != null) 'jumlah': jumlah,
      if (referensi != null) 'referensi': referensi,
      if (tanggal != null) 'tanggal': tanggal,
      if (catatan != null) 'catatan': catatan,
    });
  }

  CashMovementsCompanion copyWith({
    Value<int>? id,
    Value<int>? akunId,
    Value<String>? tipe,
    Value<String?>? kategori,
    Value<int>? jumlah,
    Value<String?>? referensi,
    Value<DateTime>? tanggal,
    Value<String?>? catatan,
  }) {
    return CashMovementsCompanion(
      id: id ?? this.id,
      akunId: akunId ?? this.akunId,
      tipe: tipe ?? this.tipe,
      kategori: kategori ?? this.kategori,
      jumlah: jumlah ?? this.jumlah,
      referensi: referensi ?? this.referensi,
      tanggal: tanggal ?? this.tanggal,
      catatan: catatan ?? this.catatan,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (akunId.present) {
      map['akun_id'] = Variable<int>(akunId.value);
    }
    if (tipe.present) {
      map['tipe'] = Variable<String>(tipe.value);
    }
    if (kategori.present) {
      map['kategori'] = Variable<String>(kategori.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (referensi.present) {
      map['referensi'] = Variable<String>(referensi.value);
    }
    if (tanggal.present) {
      map['tanggal'] = Variable<DateTime>(tanggal.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashMovementsCompanion(')
          ..write('id: $id, ')
          ..write('akunId: $akunId, ')
          ..write('tipe: $tipe, ')
          ..write('kategori: $kategori, ')
          ..write('jumlah: $jumlah, ')
          ..write('referensi: $referensi, ')
          ..write('tanggal: $tanggal, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }
}

class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _peranMeta = const VerificationMeta('peran');
  @override
  late final GeneratedColumn<String> peran = GeneratedColumn<String>(
    'peran',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kasir'),
  );
  static const VerificationMeta _pinMeta = const VerificationMeta('pin');
  @override
  late final GeneratedColumn<String> pin = GeneratedColumn<String>(
    'pin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nama, peran, pin];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('peran')) {
      context.handle(
        _peranMeta,
        peran.isAcceptableOrUnknown(data['peran']!, _peranMeta),
      );
    }
    if (data.containsKey('pin')) {
      context.handle(
        _pinMeta,
        pin.isAcceptableOrUnknown(data['pin']!, _pinMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      peran: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peran'],
      )!,
      pin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin'],
      ),
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final int id;
  final String nama;
  final String peran;
  final String? pin;
  const User({
    required this.id,
    required this.nama,
    required this.peran,
    this.pin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    map['peran'] = Variable<String>(peran);
    if (!nullToAbsent || pin != null) {
      map['pin'] = Variable<String>(pin);
    }
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      nama: Value(nama),
      peran: Value(peran),
      pin: pin == null && nullToAbsent ? const Value.absent() : Value(pin),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      peran: serializer.fromJson<String>(json['peran']),
      pin: serializer.fromJson<String?>(json['pin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
      'peran': serializer.toJson<String>(peran),
      'pin': serializer.toJson<String?>(pin),
    };
  }

  User copyWith({
    int? id,
    String? nama,
    String? peran,
    Value<String?> pin = const Value.absent(),
  }) => User(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    peran: peran ?? this.peran,
    pin: pin.present ? pin.value : this.pin,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      peran: data.peran.present ? data.peran.value : this.peran,
      pin: data.pin.present ? data.pin.value : this.pin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('peran: $peran, ')
          ..write('pin: $pin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nama, peran, pin);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.peran == this.peran &&
          other.pin == this.pin);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<int> id;
  final Value<String> nama;
  final Value<String> peran;
  final Value<String?> pin;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.peran = const Value.absent(),
    this.pin = const Value.absent(),
  });
  UsersCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
    this.peran = const Value.absent(),
    this.pin = const Value.absent(),
  }) : nama = Value(nama);
  static Insertable<User> custom({
    Expression<int>? id,
    Expression<String>? nama,
    Expression<String>? peran,
    Expression<String>? pin,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (peran != null) 'peran': peran,
      if (pin != null) 'pin': pin,
    });
  }

  UsersCompanion copyWith({
    Value<int>? id,
    Value<String>? nama,
    Value<String>? peran,
    Value<String?>? pin,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      peran: peran ?? this.peran,
      pin: pin ?? this.pin,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (peran.present) {
      map['peran'] = Variable<String>(peran.value);
    }
    if (pin.present) {
      map['pin'] = Variable<String>(pin.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('peran: $peran, ')
          ..write('pin: $pin')
          ..write(')'))
        .toString();
  }
}

class $RekeningTable extends Rekening
    with TableInfo<$RekeningTable, RekeningData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RekeningTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomorMeta = const VerificationMeta('nomor');
  @override
  late final GeneratedColumn<String> nomor = GeneratedColumn<String>(
    'nomor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atasNamaMeta = const VerificationMeta(
    'atasNama',
  );
  @override
  late final GeneratedColumn<String> atasNama = GeneratedColumn<String>(
    'atas_nama',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aktifMeta = const VerificationMeta('aktif');
  @override
  late final GeneratedColumn<bool> aktif = GeneratedColumn<bool>(
    'aktif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("aktif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _dibuatPadaMeta = const VerificationMeta(
    'dibuatPada',
  );
  @override
  late final GeneratedColumn<DateTime> dibuatPada = GeneratedColumn<DateTime>(
    'dibuat_pada',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bank,
    nomor,
    atasNama,
    aktif,
    dibuatPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rekening';
  @override
  VerificationContext validateIntegrity(
    Insertable<RekeningData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    } else if (isInserting) {
      context.missing(_bankMeta);
    }
    if (data.containsKey('nomor')) {
      context.handle(
        _nomorMeta,
        nomor.isAcceptableOrUnknown(data['nomor']!, _nomorMeta),
      );
    } else if (isInserting) {
      context.missing(_nomorMeta);
    }
    if (data.containsKey('atas_nama')) {
      context.handle(
        _atasNamaMeta,
        atasNama.isAcceptableOrUnknown(data['atas_nama']!, _atasNamaMeta),
      );
    }
    if (data.containsKey('aktif')) {
      context.handle(
        _aktifMeta,
        aktif.isAcceptableOrUnknown(data['aktif']!, _aktifMeta),
      );
    }
    if (data.containsKey('dibuat_pada')) {
      context.handle(
        _dibuatPadaMeta,
        dibuatPada.isAcceptableOrUnknown(data['dibuat_pada']!, _dibuatPadaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RekeningData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RekeningData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      )!,
      nomor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nomor'],
      )!,
      atasNama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}atas_nama'],
      ),
      aktif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}aktif'],
      )!,
      dibuatPada: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dibuat_pada'],
      )!,
    );
  }

  @override
  $RekeningTable createAlias(String alias) {
    return $RekeningTable(attachedDatabase, alias);
  }
}

class RekeningData extends DataClass implements Insertable<RekeningData> {
  final int id;
  final String bank;
  final String nomor;
  final String? atasNama;
  final bool aktif;
  final DateTime dibuatPada;
  const RekeningData({
    required this.id,
    required this.bank,
    required this.nomor,
    this.atasNama,
    required this.aktif,
    required this.dibuatPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bank'] = Variable<String>(bank);
    map['nomor'] = Variable<String>(nomor);
    if (!nullToAbsent || atasNama != null) {
      map['atas_nama'] = Variable<String>(atasNama);
    }
    map['aktif'] = Variable<bool>(aktif);
    map['dibuat_pada'] = Variable<DateTime>(dibuatPada);
    return map;
  }

  RekeningCompanion toCompanion(bool nullToAbsent) {
    return RekeningCompanion(
      id: Value(id),
      bank: Value(bank),
      nomor: Value(nomor),
      atasNama: atasNama == null && nullToAbsent
          ? const Value.absent()
          : Value(atasNama),
      aktif: Value(aktif),
      dibuatPada: Value(dibuatPada),
    );
  }

  factory RekeningData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RekeningData(
      id: serializer.fromJson<int>(json['id']),
      bank: serializer.fromJson<String>(json['bank']),
      nomor: serializer.fromJson<String>(json['nomor']),
      atasNama: serializer.fromJson<String?>(json['atasNama']),
      aktif: serializer.fromJson<bool>(json['aktif']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bank': serializer.toJson<String>(bank),
      'nomor': serializer.toJson<String>(nomor),
      'atasNama': serializer.toJson<String?>(atasNama),
      'aktif': serializer.toJson<bool>(aktif),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
    };
  }

  RekeningData copyWith({
    int? id,
    String? bank,
    String? nomor,
    Value<String?> atasNama = const Value.absent(),
    bool? aktif,
    DateTime? dibuatPada,
  }) => RekeningData(
    id: id ?? this.id,
    bank: bank ?? this.bank,
    nomor: nomor ?? this.nomor,
    atasNama: atasNama.present ? atasNama.value : this.atasNama,
    aktif: aktif ?? this.aktif,
    dibuatPada: dibuatPada ?? this.dibuatPada,
  );
  RekeningData copyWithCompanion(RekeningCompanion data) {
    return RekeningData(
      id: data.id.present ? data.id.value : this.id,
      bank: data.bank.present ? data.bank.value : this.bank,
      nomor: data.nomor.present ? data.nomor.value : this.nomor,
      atasNama: data.atasNama.present ? data.atasNama.value : this.atasNama,
      aktif: data.aktif.present ? data.aktif.value : this.aktif,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RekeningData(')
          ..write('id: $id, ')
          ..write('bank: $bank, ')
          ..write('nomor: $nomor, ')
          ..write('atasNama: $atasNama, ')
          ..write('aktif: $aktif, ')
          ..write('dibuatPada: $dibuatPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, bank, nomor, atasNama, aktif, dibuatPada);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RekeningData &&
          other.id == this.id &&
          other.bank == this.bank &&
          other.nomor == this.nomor &&
          other.atasNama == this.atasNama &&
          other.aktif == this.aktif &&
          other.dibuatPada == this.dibuatPada);
}

class RekeningCompanion extends UpdateCompanion<RekeningData> {
  final Value<int> id;
  final Value<String> bank;
  final Value<String> nomor;
  final Value<String?> atasNama;
  final Value<bool> aktif;
  final Value<DateTime> dibuatPada;
  const RekeningCompanion({
    this.id = const Value.absent(),
    this.bank = const Value.absent(),
    this.nomor = const Value.absent(),
    this.atasNama = const Value.absent(),
    this.aktif = const Value.absent(),
    this.dibuatPada = const Value.absent(),
  });
  RekeningCompanion.insert({
    this.id = const Value.absent(),
    required String bank,
    required String nomor,
    this.atasNama = const Value.absent(),
    this.aktif = const Value.absent(),
    this.dibuatPada = const Value.absent(),
  }) : bank = Value(bank),
       nomor = Value(nomor);
  static Insertable<RekeningData> custom({
    Expression<int>? id,
    Expression<String>? bank,
    Expression<String>? nomor,
    Expression<String>? atasNama,
    Expression<bool>? aktif,
    Expression<DateTime>? dibuatPada,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bank != null) 'bank': bank,
      if (nomor != null) 'nomor': nomor,
      if (atasNama != null) 'atas_nama': atasNama,
      if (aktif != null) 'aktif': aktif,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
    });
  }

  RekeningCompanion copyWith({
    Value<int>? id,
    Value<String>? bank,
    Value<String>? nomor,
    Value<String?>? atasNama,
    Value<bool>? aktif,
    Value<DateTime>? dibuatPada,
  }) {
    return RekeningCompanion(
      id: id ?? this.id,
      bank: bank ?? this.bank,
      nomor: nomor ?? this.nomor,
      atasNama: atasNama ?? this.atasNama,
      aktif: aktif ?? this.aktif,
      dibuatPada: dibuatPada ?? this.dibuatPada,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (nomor.present) {
      map['nomor'] = Variable<String>(nomor.value);
    }
    if (atasNama.present) {
      map['atas_nama'] = Variable<String>(atasNama.value);
    }
    if (aktif.present) {
      map['aktif'] = Variable<bool>(aktif.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<DateTime>(dibuatPada.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RekeningCompanion(')
          ..write('id: $id, ')
          ..write('bank: $bank, ')
          ..write('nomor: $nomor, ')
          ..write('atasNama: $atasNama, ')
          ..write('aktif: $aktif, ')
          ..write('dibuatPada: $dibuatPada')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kunciMeta = const VerificationMeta('kunci');
  @override
  late final GeneratedColumn<String> kunci = GeneratedColumn<String>(
    'kunci',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nilaiMeta = const VerificationMeta('nilai');
  @override
  late final GeneratedColumn<String> nilai = GeneratedColumn<String>(
    'nilai',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [kunci, nilai];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kunci')) {
      context.handle(
        _kunciMeta,
        kunci.isAcceptableOrUnknown(data['kunci']!, _kunciMeta),
      );
    } else if (isInserting) {
      context.missing(_kunciMeta);
    }
    if (data.containsKey('nilai')) {
      context.handle(
        _nilaiMeta,
        nilai.isAcceptableOrUnknown(data['nilai']!, _nilaiMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kunci};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      kunci: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kunci'],
      )!,
      nilai: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nilai'],
      ),
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String kunci;
  final String? nilai;
  const Setting({required this.kunci, this.nilai});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kunci'] = Variable<String>(kunci);
    if (!nullToAbsent || nilai != null) {
      map['nilai'] = Variable<String>(nilai);
    }
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      kunci: Value(kunci),
      nilai: nilai == null && nullToAbsent
          ? const Value.absent()
          : Value(nilai),
    );
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      kunci: serializer.fromJson<String>(json['kunci']),
      nilai: serializer.fromJson<String?>(json['nilai']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kunci': serializer.toJson<String>(kunci),
      'nilai': serializer.toJson<String?>(nilai),
    };
  }

  Setting copyWith({
    String? kunci,
    Value<String?> nilai = const Value.absent(),
  }) => Setting(
    kunci: kunci ?? this.kunci,
    nilai: nilai.present ? nilai.value : this.nilai,
  );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      kunci: data.kunci.present ? data.kunci.value : this.kunci,
      nilai: data.nilai.present ? data.nilai.value : this.nilai,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('kunci: $kunci, ')
          ..write('nilai: $nilai')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kunci, nilai);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.kunci == this.kunci &&
          other.nilai == this.nilai);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> kunci;
  final Value<String?> nilai;
  final Value<int> rowid;
  const SettingsCompanion({
    this.kunci = const Value.absent(),
    this.nilai = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String kunci,
    this.nilai = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kunci = Value(kunci);
  static Insertable<Setting> custom({
    Expression<String>? kunci,
    Expression<String>? nilai,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kunci != null) 'kunci': kunci,
      if (nilai != null) 'nilai': nilai,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? kunci,
    Value<String?>? nilai,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      kunci: kunci ?? this.kunci,
      nilai: nilai ?? this.nilai,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kunci.present) {
      map['kunci'] = Variable<String>(kunci.value);
    }
    if (nilai.present) {
      map['nilai'] = Variable<String>(nilai.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('kunci: $kunci, ')
          ..write('nilai: $nilai, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $SuppliersTable suppliers = $SuppliersTable(this);
  late final $SalesTable sales = $SalesTable(this);
  late final $SaleItemsTable saleItems = $SaleItemsTable(this);
  late final $PurchasesTable purchases = $PurchasesTable(this);
  late final $PurchaseItemsTable purchaseItems = $PurchaseItemsTable(this);
  late final $StockMovementsTable stockMovements = $StockMovementsTable(this);
  late final $ProductionsTable productions = $ProductionsTable(this);
  late final $ReturnsTable returns = $ReturnsTable(this);
  late final $ReturnItemsTable returnItems = $ReturnItemsTable(this);
  late final $PurchaseReturnsTable purchaseReturns = $PurchaseReturnsTable(
    this,
  );
  late final $PurchaseReturnItemsTable purchaseReturnItems =
      $PurchaseReturnItemsTable(this);
  late final $DebtsTable debts = $DebtsTable(this);
  late final $DebtPaymentsTable debtPayments = $DebtPaymentsTable(this);
  late final $CashAccountsTable cashAccounts = $CashAccountsTable(this);
  late final $CashMovementsTable cashMovements = $CashMovementsTable(this);
  late final $UsersTable users = $UsersTable(this);
  late final $RekeningTable rekening = $RekeningTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    products,
    customers,
    suppliers,
    sales,
    saleItems,
    purchases,
    purchaseItems,
    stockMovements,
    productions,
    returns,
    returnItems,
    purchaseReturns,
    purchaseReturnItems,
    debts,
    debtPayments,
    cashAccounts,
    cashMovements,
    users,
    rekening,
    settings,
  ];
}

typedef $$CategoriesTableCreateCompanionBuilder =
    CategoriesCompanion Function({Value<int> id, required String nama});
typedef $$CategoriesTableUpdateCompanionBuilder =
    CategoriesCompanion Function({Value<int> id, Value<String> nama});

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
          Category,
          PrefetchHooks Function()
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
              }) => CategoriesCompanion(id: id, nama: nama),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String nama}) =>
                  CategoriesCompanion.insert(id: id, nama: nama),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, BaseReferences<_$AppDatabase, $CategoriesTable, Category>),
      Category,
      PrefetchHooks Function()
    >;
typedef $$ProductsTableCreateCompanionBuilder =
    ProductsCompanion Function({
      Value<int> id,
      required String nama,
      Value<String?> kode,
      Value<int?> kategoriId,
      Value<String> jenis,
      Value<String> satuan,
      Value<int> hargaModal,
      required int hargaJual,
      Value<double> stok,
      Value<double> stokMinimum,
      Value<String?> foto,
      Value<bool> aktif,
      Value<DateTime> dibuatPada,
    });
typedef $$ProductsTableUpdateCompanionBuilder =
    ProductsCompanion Function({
      Value<int> id,
      Value<String> nama,
      Value<String?> kode,
      Value<int?> kategoriId,
      Value<String> jenis,
      Value<String> satuan,
      Value<int> hargaModal,
      Value<int> hargaJual,
      Value<double> stok,
      Value<double> stokMinimum,
      Value<String?> foto,
      Value<bool> aktif,
      Value<DateTime> dibuatPada,
    });

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kategoriId => $composableBuilder(
    column: $table.kategoriId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get satuan => $composableBuilder(
    column: $table.satuan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hargaModal => $composableBuilder(
    column: $table.hargaModal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hargaJual => $composableBuilder(
    column: $table.hargaJual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stok => $composableBuilder(
    column: $table.stok,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stokMinimum => $composableBuilder(
    column: $table.stokMinimum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foto => $composableBuilder(
    column: $table.foto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get aktif => $composableBuilder(
    column: $table.aktif,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kode => $composableBuilder(
    column: $table.kode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kategoriId => $composableBuilder(
    column: $table.kategoriId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get satuan => $composableBuilder(
    column: $table.satuan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hargaModal => $composableBuilder(
    column: $table.hargaModal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hargaJual => $composableBuilder(
    column: $table.hargaJual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stok => $composableBuilder(
    column: $table.stok,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stokMinimum => $composableBuilder(
    column: $table.stokMinimum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foto => $composableBuilder(
    column: $table.foto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aktif => $composableBuilder(
    column: $table.aktif,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get kode =>
      $composableBuilder(column: $table.kode, builder: (column) => column);

  GeneratedColumn<int> get kategoriId => $composableBuilder(
    column: $table.kategoriId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jenis =>
      $composableBuilder(column: $table.jenis, builder: (column) => column);

  GeneratedColumn<String> get satuan =>
      $composableBuilder(column: $table.satuan, builder: (column) => column);

  GeneratedColumn<int> get hargaModal => $composableBuilder(
    column: $table.hargaModal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hargaJual =>
      $composableBuilder(column: $table.hargaJual, builder: (column) => column);

  GeneratedColumn<double> get stok =>
      $composableBuilder(column: $table.stok, builder: (column) => column);

  GeneratedColumn<double> get stokMinimum => $composableBuilder(
    column: $table.stokMinimum,
    builder: (column) => column,
  );

  GeneratedColumn<String> get foto =>
      $composableBuilder(column: $table.foto, builder: (column) => column);

  GeneratedColumn<bool> get aktif =>
      $composableBuilder(column: $table.aktif, builder: (column) => column);

  GeneratedColumn<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => column,
  );
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductsTable,
          Product,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
          Product,
          PrefetchHooks Function()
        > {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String?> kode = const Value.absent(),
                Value<int?> kategoriId = const Value.absent(),
                Value<String> jenis = const Value.absent(),
                Value<String> satuan = const Value.absent(),
                Value<int> hargaModal = const Value.absent(),
                Value<int> hargaJual = const Value.absent(),
                Value<double> stok = const Value.absent(),
                Value<double> stokMinimum = const Value.absent(),
                Value<String?> foto = const Value.absent(),
                Value<bool> aktif = const Value.absent(),
                Value<DateTime> dibuatPada = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                nama: nama,
                kode: kode,
                kategoriId: kategoriId,
                jenis: jenis,
                satuan: satuan,
                hargaModal: hargaModal,
                hargaJual: hargaJual,
                stok: stok,
                stokMinimum: stokMinimum,
                foto: foto,
                aktif: aktif,
                dibuatPada: dibuatPada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nama,
                Value<String?> kode = const Value.absent(),
                Value<int?> kategoriId = const Value.absent(),
                Value<String> jenis = const Value.absent(),
                Value<String> satuan = const Value.absent(),
                Value<int> hargaModal = const Value.absent(),
                required int hargaJual,
                Value<double> stok = const Value.absent(),
                Value<double> stokMinimum = const Value.absent(),
                Value<String?> foto = const Value.absent(),
                Value<bool> aktif = const Value.absent(),
                Value<DateTime> dibuatPada = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                nama: nama,
                kode: kode,
                kategoriId: kategoriId,
                jenis: jenis,
                satuan: satuan,
                hargaModal: hargaModal,
                hargaJual: hargaJual,
                stok: stok,
                stokMinimum: stokMinimum,
                foto: foto,
                aktif: aktif,
                dibuatPada: dibuatPada,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductsTable,
      Product,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
      Product,
      PrefetchHooks Function()
    >;
typedef $$CustomersTableCreateCompanionBuilder =
    CustomersCompanion Function({
      Value<int> id,
      required String nama,
      Value<String?> telepon,
      Value<String?> alamat,
      Value<String?> catatan,
    });
typedef $$CustomersTableUpdateCompanionBuilder =
    CustomersCompanion Function({
      Value<int> id,
      Value<String> nama,
      Value<String?> telepon,
      Value<String?> alamat,
      Value<String?> catatan,
    });

class $$CustomersTableFilterComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telepon => $composableBuilder(
    column: $table.telepon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alamat => $composableBuilder(
    column: $table.alamat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomersTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telepon => $composableBuilder(
    column: $table.telepon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alamat => $composableBuilder(
    column: $table.alamat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get telepon =>
      $composableBuilder(column: $table.telepon, builder: (column) => column);

  GeneratedColumn<String> get alamat =>
      $composableBuilder(column: $table.alamat, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomersTable,
          Customer,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (Customer, BaseReferences<_$AppDatabase, $CustomersTable, Customer>),
          Customer,
          PrefetchHooks Function()
        > {
  $$CustomersTableTableManager(_$AppDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String?> telepon = const Value.absent(),
                Value<String?> alamat = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                nama: nama,
                telepon: telepon,
                alamat: alamat,
                catatan: catatan,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nama,
                Value<String?> telepon = const Value.absent(),
                Value<String?> alamat = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
              }) => CustomersCompanion.insert(
                id: id,
                nama: nama,
                telepon: telepon,
                alamat: alamat,
                catatan: catatan,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomersTable,
      Customer,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (Customer, BaseReferences<_$AppDatabase, $CustomersTable, Customer>),
      Customer,
      PrefetchHooks Function()
    >;
typedef $$SuppliersTableCreateCompanionBuilder =
    SuppliersCompanion Function({
      Value<int> id,
      required String nama,
      Value<String?> telepon,
      Value<String?> alamat,
      Value<String?> catatan,
    });
typedef $$SuppliersTableUpdateCompanionBuilder =
    SuppliersCompanion Function({
      Value<int> id,
      Value<String> nama,
      Value<String?> telepon,
      Value<String?> alamat,
      Value<String?> catatan,
    });

class $$SuppliersTableFilterComposer
    extends Composer<_$AppDatabase, $SuppliersTable> {
  $$SuppliersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telepon => $composableBuilder(
    column: $table.telepon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alamat => $composableBuilder(
    column: $table.alamat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SuppliersTableOrderingComposer
    extends Composer<_$AppDatabase, $SuppliersTable> {
  $$SuppliersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telepon => $composableBuilder(
    column: $table.telepon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alamat => $composableBuilder(
    column: $table.alamat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SuppliersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SuppliersTable> {
  $$SuppliersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get telepon =>
      $composableBuilder(column: $table.telepon, builder: (column) => column);

  GeneratedColumn<String> get alamat =>
      $composableBuilder(column: $table.alamat, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);
}

class $$SuppliersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SuppliersTable,
          Supplier,
          $$SuppliersTableFilterComposer,
          $$SuppliersTableOrderingComposer,
          $$SuppliersTableAnnotationComposer,
          $$SuppliersTableCreateCompanionBuilder,
          $$SuppliersTableUpdateCompanionBuilder,
          (Supplier, BaseReferences<_$AppDatabase, $SuppliersTable, Supplier>),
          Supplier,
          PrefetchHooks Function()
        > {
  $$SuppliersTableTableManager(_$AppDatabase db, $SuppliersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SuppliersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SuppliersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SuppliersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String?> telepon = const Value.absent(),
                Value<String?> alamat = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
              }) => SuppliersCompanion(
                id: id,
                nama: nama,
                telepon: telepon,
                alamat: alamat,
                catatan: catatan,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nama,
                Value<String?> telepon = const Value.absent(),
                Value<String?> alamat = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
              }) => SuppliersCompanion.insert(
                id: id,
                nama: nama,
                telepon: telepon,
                alamat: alamat,
                catatan: catatan,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SuppliersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SuppliersTable,
      Supplier,
      $$SuppliersTableFilterComposer,
      $$SuppliersTableOrderingComposer,
      $$SuppliersTableAnnotationComposer,
      $$SuppliersTableCreateCompanionBuilder,
      $$SuppliersTableUpdateCompanionBuilder,
      (Supplier, BaseReferences<_$AppDatabase, $SuppliersTable, Supplier>),
      Supplier,
      PrefetchHooks Function()
    >;
typedef $$SalesTableCreateCompanionBuilder =
    SalesCompanion Function({
      Value<int> id,
      required String nomor,
      Value<DateTime> tanggal,
      Value<int?> pelangganId,
      Value<int> subtotal,
      Value<int> diskon,
      required int total,
      Value<String> metode,
      Value<int?> uangDiterima,
      Value<int?> kembalian,
      Value<String> status,
      Value<int?> kasirId,
    });
typedef $$SalesTableUpdateCompanionBuilder =
    SalesCompanion Function({
      Value<int> id,
      Value<String> nomor,
      Value<DateTime> tanggal,
      Value<int?> pelangganId,
      Value<int> subtotal,
      Value<int> diskon,
      Value<int> total,
      Value<String> metode,
      Value<int?> uangDiterima,
      Value<int?> kembalian,
      Value<String> status,
      Value<int?> kasirId,
    });

class $$SalesTableFilterComposer extends Composer<_$AppDatabase, $SalesTable> {
  $$SalesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pelangganId => $composableBuilder(
    column: $table.pelangganId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diskon => $composableBuilder(
    column: $table.diskon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metode => $composableBuilder(
    column: $table.metode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uangDiterima => $composableBuilder(
    column: $table.uangDiterima,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kembalian => $composableBuilder(
    column: $table.kembalian,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kasirId => $composableBuilder(
    column: $table.kasirId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SalesTableOrderingComposer
    extends Composer<_$AppDatabase, $SalesTable> {
  $$SalesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pelangganId => $composableBuilder(
    column: $table.pelangganId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diskon => $composableBuilder(
    column: $table.diskon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metode => $composableBuilder(
    column: $table.metode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uangDiterima => $composableBuilder(
    column: $table.uangDiterima,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kembalian => $composableBuilder(
    column: $table.kembalian,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kasirId => $composableBuilder(
    column: $table.kasirId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SalesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SalesTable> {
  $$SalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nomor =>
      $composableBuilder(column: $table.nomor, builder: (column) => column);

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<int> get pelangganId => $composableBuilder(
    column: $table.pelangganId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);

  GeneratedColumn<int> get diskon =>
      $composableBuilder(column: $table.diskon, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<String> get metode =>
      $composableBuilder(column: $table.metode, builder: (column) => column);

  GeneratedColumn<int> get uangDiterima => $composableBuilder(
    column: $table.uangDiterima,
    builder: (column) => column,
  );

  GeneratedColumn<int> get kembalian =>
      $composableBuilder(column: $table.kembalian, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get kasirId =>
      $composableBuilder(column: $table.kasirId, builder: (column) => column);
}

class $$SalesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SalesTable,
          Sale,
          $$SalesTableFilterComposer,
          $$SalesTableOrderingComposer,
          $$SalesTableAnnotationComposer,
          $$SalesTableCreateCompanionBuilder,
          $$SalesTableUpdateCompanionBuilder,
          (Sale, BaseReferences<_$AppDatabase, $SalesTable, Sale>),
          Sale,
          PrefetchHooks Function()
        > {
  $$SalesTableTableManager(_$AppDatabase db, $SalesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nomor = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<int?> pelangganId = const Value.absent(),
                Value<int> subtotal = const Value.absent(),
                Value<int> diskon = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<String> metode = const Value.absent(),
                Value<int?> uangDiterima = const Value.absent(),
                Value<int?> kembalian = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> kasirId = const Value.absent(),
              }) => SalesCompanion(
                id: id,
                nomor: nomor,
                tanggal: tanggal,
                pelangganId: pelangganId,
                subtotal: subtotal,
                diskon: diskon,
                total: total,
                metode: metode,
                uangDiterima: uangDiterima,
                kembalian: kembalian,
                status: status,
                kasirId: kasirId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nomor,
                Value<DateTime> tanggal = const Value.absent(),
                Value<int?> pelangganId = const Value.absent(),
                Value<int> subtotal = const Value.absent(),
                Value<int> diskon = const Value.absent(),
                required int total,
                Value<String> metode = const Value.absent(),
                Value<int?> uangDiterima = const Value.absent(),
                Value<int?> kembalian = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> kasirId = const Value.absent(),
              }) => SalesCompanion.insert(
                id: id,
                nomor: nomor,
                tanggal: tanggal,
                pelangganId: pelangganId,
                subtotal: subtotal,
                diskon: diskon,
                total: total,
                metode: metode,
                uangDiterima: uangDiterima,
                kembalian: kembalian,
                status: status,
                kasirId: kasirId,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SalesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SalesTable,
      Sale,
      $$SalesTableFilterComposer,
      $$SalesTableOrderingComposer,
      $$SalesTableAnnotationComposer,
      $$SalesTableCreateCompanionBuilder,
      $$SalesTableUpdateCompanionBuilder,
      (Sale, BaseReferences<_$AppDatabase, $SalesTable, Sale>),
      Sale,
      PrefetchHooks Function()
    >;
typedef $$SaleItemsTableCreateCompanionBuilder =
    SaleItemsCompanion Function({
      Value<int> id,
      required int saleId,
      Value<int?> productId,
      required String namaSnapshot,
      required int hargaSnapshot,
      Value<int> hargaModal,
      required double jumlah,
      required int subtotal,
    });
typedef $$SaleItemsTableUpdateCompanionBuilder =
    SaleItemsCompanion Function({
      Value<int> id,
      Value<int> saleId,
      Value<int?> productId,
      Value<String> namaSnapshot,
      Value<int> hargaSnapshot,
      Value<int> hargaModal,
      Value<double> jumlah,
      Value<int> subtotal,
    });

class $$SaleItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SaleItemsTable> {
  $$SaleItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hargaSnapshot => $composableBuilder(
    column: $table.hargaSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hargaModal => $composableBuilder(
    column: $table.hargaModal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SaleItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SaleItemsTable> {
  $$SaleItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hargaSnapshot => $composableBuilder(
    column: $table.hargaSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hargaModal => $composableBuilder(
    column: $table.hargaModal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SaleItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SaleItemsTable> {
  $$SaleItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get saleId =>
      $composableBuilder(column: $table.saleId, builder: (column) => column);

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hargaSnapshot => $composableBuilder(
    column: $table.hargaSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hargaModal => $composableBuilder(
    column: $table.hargaModal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);

  GeneratedColumn<int> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);
}

class $$SaleItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SaleItemsTable,
          SaleItem,
          $$SaleItemsTableFilterComposer,
          $$SaleItemsTableOrderingComposer,
          $$SaleItemsTableAnnotationComposer,
          $$SaleItemsTableCreateCompanionBuilder,
          $$SaleItemsTableUpdateCompanionBuilder,
          (SaleItem, BaseReferences<_$AppDatabase, $SaleItemsTable, SaleItem>),
          SaleItem,
          PrefetchHooks Function()
        > {
  $$SaleItemsTableTableManager(_$AppDatabase db, $SaleItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> saleId = const Value.absent(),
                Value<int?> productId = const Value.absent(),
                Value<String> namaSnapshot = const Value.absent(),
                Value<int> hargaSnapshot = const Value.absent(),
                Value<int> hargaModal = const Value.absent(),
                Value<double> jumlah = const Value.absent(),
                Value<int> subtotal = const Value.absent(),
              }) => SaleItemsCompanion(
                id: id,
                saleId: saleId,
                productId: productId,
                namaSnapshot: namaSnapshot,
                hargaSnapshot: hargaSnapshot,
                hargaModal: hargaModal,
                jumlah: jumlah,
                subtotal: subtotal,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int saleId,
                Value<int?> productId = const Value.absent(),
                required String namaSnapshot,
                required int hargaSnapshot,
                Value<int> hargaModal = const Value.absent(),
                required double jumlah,
                required int subtotal,
              }) => SaleItemsCompanion.insert(
                id: id,
                saleId: saleId,
                productId: productId,
                namaSnapshot: namaSnapshot,
                hargaSnapshot: hargaSnapshot,
                hargaModal: hargaModal,
                jumlah: jumlah,
                subtotal: subtotal,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SaleItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SaleItemsTable,
      SaleItem,
      $$SaleItemsTableFilterComposer,
      $$SaleItemsTableOrderingComposer,
      $$SaleItemsTableAnnotationComposer,
      $$SaleItemsTableCreateCompanionBuilder,
      $$SaleItemsTableUpdateCompanionBuilder,
      (SaleItem, BaseReferences<_$AppDatabase, $SaleItemsTable, SaleItem>),
      SaleItem,
      PrefetchHooks Function()
    >;
typedef $$PurchasesTableCreateCompanionBuilder =
    PurchasesCompanion Function({
      Value<int> id,
      required String nomor,
      Value<int?> supplierId,
      Value<DateTime> tanggal,
      required int total,
      Value<String> metode,
      Value<String> statusBayar,
      Value<String> statusTerima,
    });
typedef $$PurchasesTableUpdateCompanionBuilder =
    PurchasesCompanion Function({
      Value<int> id,
      Value<String> nomor,
      Value<int?> supplierId,
      Value<DateTime> tanggal,
      Value<int> total,
      Value<String> metode,
      Value<String> statusBayar,
      Value<String> statusTerima,
    });

class $$PurchasesTableFilterComposer
    extends Composer<_$AppDatabase, $PurchasesTable> {
  $$PurchasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metode => $composableBuilder(
    column: $table.metode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusBayar => $composableBuilder(
    column: $table.statusBayar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusTerima => $composableBuilder(
    column: $table.statusTerima,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PurchasesTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchasesTable> {
  $$PurchasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metode => $composableBuilder(
    column: $table.metode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusBayar => $composableBuilder(
    column: $table.statusBayar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusTerima => $composableBuilder(
    column: $table.statusTerima,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PurchasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchasesTable> {
  $$PurchasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nomor =>
      $composableBuilder(column: $table.nomor, builder: (column) => column);

  GeneratedColumn<int> get supplierId => $composableBuilder(
    column: $table.supplierId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<String> get metode =>
      $composableBuilder(column: $table.metode, builder: (column) => column);

  GeneratedColumn<String> get statusBayar => $composableBuilder(
    column: $table.statusBayar,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusTerima => $composableBuilder(
    column: $table.statusTerima,
    builder: (column) => column,
  );
}

class $$PurchasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PurchasesTable,
          Purchase,
          $$PurchasesTableFilterComposer,
          $$PurchasesTableOrderingComposer,
          $$PurchasesTableAnnotationComposer,
          $$PurchasesTableCreateCompanionBuilder,
          $$PurchasesTableUpdateCompanionBuilder,
          (Purchase, BaseReferences<_$AppDatabase, $PurchasesTable, Purchase>),
          Purchase,
          PrefetchHooks Function()
        > {
  $$PurchasesTableTableManager(_$AppDatabase db, $PurchasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nomor = const Value.absent(),
                Value<int?> supplierId = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<String> metode = const Value.absent(),
                Value<String> statusBayar = const Value.absent(),
                Value<String> statusTerima = const Value.absent(),
              }) => PurchasesCompanion(
                id: id,
                nomor: nomor,
                supplierId: supplierId,
                tanggal: tanggal,
                total: total,
                metode: metode,
                statusBayar: statusBayar,
                statusTerima: statusTerima,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nomor,
                Value<int?> supplierId = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                required int total,
                Value<String> metode = const Value.absent(),
                Value<String> statusBayar = const Value.absent(),
                Value<String> statusTerima = const Value.absent(),
              }) => PurchasesCompanion.insert(
                id: id,
                nomor: nomor,
                supplierId: supplierId,
                tanggal: tanggal,
                total: total,
                metode: metode,
                statusBayar: statusBayar,
                statusTerima: statusTerima,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PurchasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PurchasesTable,
      Purchase,
      $$PurchasesTableFilterComposer,
      $$PurchasesTableOrderingComposer,
      $$PurchasesTableAnnotationComposer,
      $$PurchasesTableCreateCompanionBuilder,
      $$PurchasesTableUpdateCompanionBuilder,
      (Purchase, BaseReferences<_$AppDatabase, $PurchasesTable, Purchase>),
      Purchase,
      PrefetchHooks Function()
    >;
typedef $$PurchaseItemsTableCreateCompanionBuilder =
    PurchaseItemsCompanion Function({
      Value<int> id,
      required int purchaseId,
      Value<int?> productId,
      required String namaSnapshot,
      required double jumlah,
      required int hargaBeli,
      required int subtotal,
    });
typedef $$PurchaseItemsTableUpdateCompanionBuilder =
    PurchaseItemsCompanion Function({
      Value<int> id,
      Value<int> purchaseId,
      Value<int?> productId,
      Value<String> namaSnapshot,
      Value<double> jumlah,
      Value<int> hargaBeli,
      Value<int> subtotal,
    });

class $$PurchaseItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PurchaseItemsTable> {
  $$PurchaseItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hargaBeli => $composableBuilder(
    column: $table.hargaBeli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PurchaseItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchaseItemsTable> {
  $$PurchaseItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hargaBeli => $composableBuilder(
    column: $table.hargaBeli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PurchaseItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchaseItemsTable> {
  $$PurchaseItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);

  GeneratedColumn<int> get hargaBeli =>
      $composableBuilder(column: $table.hargaBeli, builder: (column) => column);

  GeneratedColumn<int> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);
}

class $$PurchaseItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PurchaseItemsTable,
          PurchaseItem,
          $$PurchaseItemsTableFilterComposer,
          $$PurchaseItemsTableOrderingComposer,
          $$PurchaseItemsTableAnnotationComposer,
          $$PurchaseItemsTableCreateCompanionBuilder,
          $$PurchaseItemsTableUpdateCompanionBuilder,
          (
            PurchaseItem,
            BaseReferences<_$AppDatabase, $PurchaseItemsTable, PurchaseItem>,
          ),
          PurchaseItem,
          PrefetchHooks Function()
        > {
  $$PurchaseItemsTableTableManager(_$AppDatabase db, $PurchaseItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchaseItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchaseItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchaseItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> purchaseId = const Value.absent(),
                Value<int?> productId = const Value.absent(),
                Value<String> namaSnapshot = const Value.absent(),
                Value<double> jumlah = const Value.absent(),
                Value<int> hargaBeli = const Value.absent(),
                Value<int> subtotal = const Value.absent(),
              }) => PurchaseItemsCompanion(
                id: id,
                purchaseId: purchaseId,
                productId: productId,
                namaSnapshot: namaSnapshot,
                jumlah: jumlah,
                hargaBeli: hargaBeli,
                subtotal: subtotal,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int purchaseId,
                Value<int?> productId = const Value.absent(),
                required String namaSnapshot,
                required double jumlah,
                required int hargaBeli,
                required int subtotal,
              }) => PurchaseItemsCompanion.insert(
                id: id,
                purchaseId: purchaseId,
                productId: productId,
                namaSnapshot: namaSnapshot,
                jumlah: jumlah,
                hargaBeli: hargaBeli,
                subtotal: subtotal,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PurchaseItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PurchaseItemsTable,
      PurchaseItem,
      $$PurchaseItemsTableFilterComposer,
      $$PurchaseItemsTableOrderingComposer,
      $$PurchaseItemsTableAnnotationComposer,
      $$PurchaseItemsTableCreateCompanionBuilder,
      $$PurchaseItemsTableUpdateCompanionBuilder,
      (
        PurchaseItem,
        BaseReferences<_$AppDatabase, $PurchaseItemsTable, PurchaseItem>,
      ),
      PurchaseItem,
      PrefetchHooks Function()
    >;
typedef $$StockMovementsTableCreateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<int> id,
      required int productId,
      required String namaSnapshot,
      required String jenis,
      required double jumlah,
      required double stokSebelum,
      required double stokSesudah,
      Value<String?> referensiId,
      Value<DateTime> tanggal,
      Value<String?> catatan,
    });
typedef $$StockMovementsTableUpdateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<int> id,
      Value<int> productId,
      Value<String> namaSnapshot,
      Value<String> jenis,
      Value<double> jumlah,
      Value<double> stokSebelum,
      Value<double> stokSesudah,
      Value<String?> referensiId,
      Value<DateTime> tanggal,
      Value<String?> catatan,
    });

class $$StockMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stokSebelum => $composableBuilder(
    column: $table.stokSebelum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stokSesudah => $composableBuilder(
    column: $table.stokSesudah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referensiId => $composableBuilder(
    column: $table.referensiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StockMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jenis => $composableBuilder(
    column: $table.jenis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stokSebelum => $composableBuilder(
    column: $table.stokSebelum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stokSesudah => $composableBuilder(
    column: $table.stokSesudah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referensiId => $composableBuilder(
    column: $table.referensiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StockMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jenis =>
      $composableBuilder(column: $table.jenis, builder: (column) => column);

  GeneratedColumn<double> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);

  GeneratedColumn<double> get stokSebelum => $composableBuilder(
    column: $table.stokSebelum,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stokSesudah => $composableBuilder(
    column: $table.stokSesudah,
    builder: (column) => column,
  );

  GeneratedColumn<String> get referensiId => $composableBuilder(
    column: $table.referensiId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);
}

class $$StockMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockMovementsTable,
          StockMovement,
          $$StockMovementsTableFilterComposer,
          $$StockMovementsTableOrderingComposer,
          $$StockMovementsTableAnnotationComposer,
          $$StockMovementsTableCreateCompanionBuilder,
          $$StockMovementsTableUpdateCompanionBuilder,
          (
            StockMovement,
            BaseReferences<_$AppDatabase, $StockMovementsTable, StockMovement>,
          ),
          StockMovement,
          PrefetchHooks Function()
        > {
  $$StockMovementsTableTableManager(
    _$AppDatabase db,
    $StockMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> productId = const Value.absent(),
                Value<String> namaSnapshot = const Value.absent(),
                Value<String> jenis = const Value.absent(),
                Value<double> jumlah = const Value.absent(),
                Value<double> stokSebelum = const Value.absent(),
                Value<double> stokSesudah = const Value.absent(),
                Value<String?> referensiId = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
              }) => StockMovementsCompanion(
                id: id,
                productId: productId,
                namaSnapshot: namaSnapshot,
                jenis: jenis,
                jumlah: jumlah,
                stokSebelum: stokSebelum,
                stokSesudah: stokSesudah,
                referensiId: referensiId,
                tanggal: tanggal,
                catatan: catatan,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int productId,
                required String namaSnapshot,
                required String jenis,
                required double jumlah,
                required double stokSebelum,
                required double stokSesudah,
                Value<String?> referensiId = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
              }) => StockMovementsCompanion.insert(
                id: id,
                productId: productId,
                namaSnapshot: namaSnapshot,
                jenis: jenis,
                jumlah: jumlah,
                stokSebelum: stokSebelum,
                stokSesudah: stokSesudah,
                referensiId: referensiId,
                tanggal: tanggal,
                catatan: catatan,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StockMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockMovementsTable,
      StockMovement,
      $$StockMovementsTableFilterComposer,
      $$StockMovementsTableOrderingComposer,
      $$StockMovementsTableAnnotationComposer,
      $$StockMovementsTableCreateCompanionBuilder,
      $$StockMovementsTableUpdateCompanionBuilder,
      (
        StockMovement,
        BaseReferences<_$AppDatabase, $StockMovementsTable, StockMovement>,
      ),
      StockMovement,
      PrefetchHooks Function()
    >;
typedef $$ProductionsTableCreateCompanionBuilder =
    ProductionsCompanion Function({
      Value<int> id,
      required String nomor,
      required int productId,
      required String namaSnapshot,
      required double jumlah,
      Value<DateTime> tanggal,
      Value<int?> totalBiaya,
      Value<int?> hargaModalHasil,
      Value<DateTime?> kedaluwarsa,
    });
typedef $$ProductionsTableUpdateCompanionBuilder =
    ProductionsCompanion Function({
      Value<int> id,
      Value<String> nomor,
      Value<int> productId,
      Value<String> namaSnapshot,
      Value<double> jumlah,
      Value<DateTime> tanggal,
      Value<int?> totalBiaya,
      Value<int?> hargaModalHasil,
      Value<DateTime?> kedaluwarsa,
    });

class $$ProductionsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductionsTable> {
  $$ProductionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalBiaya => $composableBuilder(
    column: $table.totalBiaya,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hargaModalHasil => $composableBuilder(
    column: $table.hargaModalHasil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get kedaluwarsa => $composableBuilder(
    column: $table.kedaluwarsa,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductionsTable> {
  $$ProductionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalBiaya => $composableBuilder(
    column: $table.totalBiaya,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hargaModalHasil => $composableBuilder(
    column: $table.hargaModalHasil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get kedaluwarsa => $composableBuilder(
    column: $table.kedaluwarsa,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductionsTable> {
  $$ProductionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nomor =>
      $composableBuilder(column: $table.nomor, builder: (column) => column);

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<int> get totalBiaya => $composableBuilder(
    column: $table.totalBiaya,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hargaModalHasil => $composableBuilder(
    column: $table.hargaModalHasil,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get kedaluwarsa => $composableBuilder(
    column: $table.kedaluwarsa,
    builder: (column) => column,
  );
}

class $$ProductionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductionsTable,
          Production,
          $$ProductionsTableFilterComposer,
          $$ProductionsTableOrderingComposer,
          $$ProductionsTableAnnotationComposer,
          $$ProductionsTableCreateCompanionBuilder,
          $$ProductionsTableUpdateCompanionBuilder,
          (
            Production,
            BaseReferences<_$AppDatabase, $ProductionsTable, Production>,
          ),
          Production,
          PrefetchHooks Function()
        > {
  $$ProductionsTableTableManager(_$AppDatabase db, $ProductionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nomor = const Value.absent(),
                Value<int> productId = const Value.absent(),
                Value<String> namaSnapshot = const Value.absent(),
                Value<double> jumlah = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<int?> totalBiaya = const Value.absent(),
                Value<int?> hargaModalHasil = const Value.absent(),
                Value<DateTime?> kedaluwarsa = const Value.absent(),
              }) => ProductionsCompanion(
                id: id,
                nomor: nomor,
                productId: productId,
                namaSnapshot: namaSnapshot,
                jumlah: jumlah,
                tanggal: tanggal,
                totalBiaya: totalBiaya,
                hargaModalHasil: hargaModalHasil,
                kedaluwarsa: kedaluwarsa,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nomor,
                required int productId,
                required String namaSnapshot,
                required double jumlah,
                Value<DateTime> tanggal = const Value.absent(),
                Value<int?> totalBiaya = const Value.absent(),
                Value<int?> hargaModalHasil = const Value.absent(),
                Value<DateTime?> kedaluwarsa = const Value.absent(),
              }) => ProductionsCompanion.insert(
                id: id,
                nomor: nomor,
                productId: productId,
                namaSnapshot: namaSnapshot,
                jumlah: jumlah,
                tanggal: tanggal,
                totalBiaya: totalBiaya,
                hargaModalHasil: hargaModalHasil,
                kedaluwarsa: kedaluwarsa,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductionsTable,
      Production,
      $$ProductionsTableFilterComposer,
      $$ProductionsTableOrderingComposer,
      $$ProductionsTableAnnotationComposer,
      $$ProductionsTableCreateCompanionBuilder,
      $$ProductionsTableUpdateCompanionBuilder,
      (
        Production,
        BaseReferences<_$AppDatabase, $ProductionsTable, Production>,
      ),
      Production,
      PrefetchHooks Function()
    >;
typedef $$ReturnsTableCreateCompanionBuilder =
    ReturnsCompanion Function({
      Value<int> id,
      required int saleId,
      Value<DateTime> tanggal,
      Value<String?> alasan,
      Value<String?> kondisi,
      Value<int> total,
    });
typedef $$ReturnsTableUpdateCompanionBuilder =
    ReturnsCompanion Function({
      Value<int> id,
      Value<int> saleId,
      Value<DateTime> tanggal,
      Value<String?> alasan,
      Value<String?> kondisi,
      Value<int> total,
    });

class $$ReturnsTableFilterComposer
    extends Composer<_$AppDatabase, $ReturnsTable> {
  $$ReturnsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alasan => $composableBuilder(
    column: $table.alasan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kondisi => $composableBuilder(
    column: $table.kondisi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReturnsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReturnsTable> {
  $$ReturnsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alasan => $composableBuilder(
    column: $table.alasan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kondisi => $composableBuilder(
    column: $table.kondisi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReturnsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReturnsTable> {
  $$ReturnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get saleId =>
      $composableBuilder(column: $table.saleId, builder: (column) => column);

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get alasan =>
      $composableBuilder(column: $table.alasan, builder: (column) => column);

  GeneratedColumn<String> get kondisi =>
      $composableBuilder(column: $table.kondisi, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);
}

class $$ReturnsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReturnsTable,
          Return,
          $$ReturnsTableFilterComposer,
          $$ReturnsTableOrderingComposer,
          $$ReturnsTableAnnotationComposer,
          $$ReturnsTableCreateCompanionBuilder,
          $$ReturnsTableUpdateCompanionBuilder,
          (Return, BaseReferences<_$AppDatabase, $ReturnsTable, Return>),
          Return,
          PrefetchHooks Function()
        > {
  $$ReturnsTableTableManager(_$AppDatabase db, $ReturnsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReturnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReturnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReturnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> saleId = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<String?> alasan = const Value.absent(),
                Value<String?> kondisi = const Value.absent(),
                Value<int> total = const Value.absent(),
              }) => ReturnsCompanion(
                id: id,
                saleId: saleId,
                tanggal: tanggal,
                alasan: alasan,
                kondisi: kondisi,
                total: total,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int saleId,
                Value<DateTime> tanggal = const Value.absent(),
                Value<String?> alasan = const Value.absent(),
                Value<String?> kondisi = const Value.absent(),
                Value<int> total = const Value.absent(),
              }) => ReturnsCompanion.insert(
                id: id,
                saleId: saleId,
                tanggal: tanggal,
                alasan: alasan,
                kondisi: kondisi,
                total: total,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReturnsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReturnsTable,
      Return,
      $$ReturnsTableFilterComposer,
      $$ReturnsTableOrderingComposer,
      $$ReturnsTableAnnotationComposer,
      $$ReturnsTableCreateCompanionBuilder,
      $$ReturnsTableUpdateCompanionBuilder,
      (Return, BaseReferences<_$AppDatabase, $ReturnsTable, Return>),
      Return,
      PrefetchHooks Function()
    >;
typedef $$ReturnItemsTableCreateCompanionBuilder =
    ReturnItemsCompanion Function({
      Value<int> id,
      required int returnId,
      Value<int?> productId,
      required String namaSnapshot,
      required double jumlah,
      Value<bool> layakJual,
    });
typedef $$ReturnItemsTableUpdateCompanionBuilder =
    ReturnItemsCompanion Function({
      Value<int> id,
      Value<int> returnId,
      Value<int?> productId,
      Value<String> namaSnapshot,
      Value<double> jumlah,
      Value<bool> layakJual,
    });

class $$ReturnItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ReturnItemsTable> {
  $$ReturnItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get returnId => $composableBuilder(
    column: $table.returnId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get layakJual => $composableBuilder(
    column: $table.layakJual,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReturnItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReturnItemsTable> {
  $$ReturnItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get returnId => $composableBuilder(
    column: $table.returnId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get layakJual => $composableBuilder(
    column: $table.layakJual,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReturnItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReturnItemsTable> {
  $$ReturnItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get returnId =>
      $composableBuilder(column: $table.returnId, builder: (column) => column);

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);

  GeneratedColumn<bool> get layakJual =>
      $composableBuilder(column: $table.layakJual, builder: (column) => column);
}

class $$ReturnItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReturnItemsTable,
          ReturnItem,
          $$ReturnItemsTableFilterComposer,
          $$ReturnItemsTableOrderingComposer,
          $$ReturnItemsTableAnnotationComposer,
          $$ReturnItemsTableCreateCompanionBuilder,
          $$ReturnItemsTableUpdateCompanionBuilder,
          (
            ReturnItem,
            BaseReferences<_$AppDatabase, $ReturnItemsTable, ReturnItem>,
          ),
          ReturnItem,
          PrefetchHooks Function()
        > {
  $$ReturnItemsTableTableManager(_$AppDatabase db, $ReturnItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReturnItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReturnItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReturnItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> returnId = const Value.absent(),
                Value<int?> productId = const Value.absent(),
                Value<String> namaSnapshot = const Value.absent(),
                Value<double> jumlah = const Value.absent(),
                Value<bool> layakJual = const Value.absent(),
              }) => ReturnItemsCompanion(
                id: id,
                returnId: returnId,
                productId: productId,
                namaSnapshot: namaSnapshot,
                jumlah: jumlah,
                layakJual: layakJual,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int returnId,
                Value<int?> productId = const Value.absent(),
                required String namaSnapshot,
                required double jumlah,
                Value<bool> layakJual = const Value.absent(),
              }) => ReturnItemsCompanion.insert(
                id: id,
                returnId: returnId,
                productId: productId,
                namaSnapshot: namaSnapshot,
                jumlah: jumlah,
                layakJual: layakJual,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReturnItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReturnItemsTable,
      ReturnItem,
      $$ReturnItemsTableFilterComposer,
      $$ReturnItemsTableOrderingComposer,
      $$ReturnItemsTableAnnotationComposer,
      $$ReturnItemsTableCreateCompanionBuilder,
      $$ReturnItemsTableUpdateCompanionBuilder,
      (
        ReturnItem,
        BaseReferences<_$AppDatabase, $ReturnItemsTable, ReturnItem>,
      ),
      ReturnItem,
      PrefetchHooks Function()
    >;
typedef $$PurchaseReturnsTableCreateCompanionBuilder =
    PurchaseReturnsCompanion Function({
      Value<int> id,
      required int purchaseId,
      Value<DateTime> tanggal,
      Value<String?> alasan,
      Value<int> total,
    });
typedef $$PurchaseReturnsTableUpdateCompanionBuilder =
    PurchaseReturnsCompanion Function({
      Value<int> id,
      Value<int> purchaseId,
      Value<DateTime> tanggal,
      Value<String?> alasan,
      Value<int> total,
    });

class $$PurchaseReturnsTableFilterComposer
    extends Composer<_$AppDatabase, $PurchaseReturnsTable> {
  $$PurchaseReturnsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alasan => $composableBuilder(
    column: $table.alasan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PurchaseReturnsTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchaseReturnsTable> {
  $$PurchaseReturnsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alasan => $composableBuilder(
    column: $table.alasan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PurchaseReturnsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchaseReturnsTable> {
  $$PurchaseReturnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get alasan =>
      $composableBuilder(column: $table.alasan, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);
}

class $$PurchaseReturnsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PurchaseReturnsTable,
          PurchaseReturn,
          $$PurchaseReturnsTableFilterComposer,
          $$PurchaseReturnsTableOrderingComposer,
          $$PurchaseReturnsTableAnnotationComposer,
          $$PurchaseReturnsTableCreateCompanionBuilder,
          $$PurchaseReturnsTableUpdateCompanionBuilder,
          (
            PurchaseReturn,
            BaseReferences<
              _$AppDatabase,
              $PurchaseReturnsTable,
              PurchaseReturn
            >,
          ),
          PurchaseReturn,
          PrefetchHooks Function()
        > {
  $$PurchaseReturnsTableTableManager(
    _$AppDatabase db,
    $PurchaseReturnsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchaseReturnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchaseReturnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PurchaseReturnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> purchaseId = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<String?> alasan = const Value.absent(),
                Value<int> total = const Value.absent(),
              }) => PurchaseReturnsCompanion(
                id: id,
                purchaseId: purchaseId,
                tanggal: tanggal,
                alasan: alasan,
                total: total,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int purchaseId,
                Value<DateTime> tanggal = const Value.absent(),
                Value<String?> alasan = const Value.absent(),
                Value<int> total = const Value.absent(),
              }) => PurchaseReturnsCompanion.insert(
                id: id,
                purchaseId: purchaseId,
                tanggal: tanggal,
                alasan: alasan,
                total: total,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PurchaseReturnsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PurchaseReturnsTable,
      PurchaseReturn,
      $$PurchaseReturnsTableFilterComposer,
      $$PurchaseReturnsTableOrderingComposer,
      $$PurchaseReturnsTableAnnotationComposer,
      $$PurchaseReturnsTableCreateCompanionBuilder,
      $$PurchaseReturnsTableUpdateCompanionBuilder,
      (
        PurchaseReturn,
        BaseReferences<_$AppDatabase, $PurchaseReturnsTable, PurchaseReturn>,
      ),
      PurchaseReturn,
      PrefetchHooks Function()
    >;
typedef $$PurchaseReturnItemsTableCreateCompanionBuilder =
    PurchaseReturnItemsCompanion Function({
      Value<int> id,
      required int purchaseReturnId,
      Value<int?> productId,
      required String namaSnapshot,
      required double jumlah,
    });
typedef $$PurchaseReturnItemsTableUpdateCompanionBuilder =
    PurchaseReturnItemsCompanion Function({
      Value<int> id,
      Value<int> purchaseReturnId,
      Value<int?> productId,
      Value<String> namaSnapshot,
      Value<double> jumlah,
    });

class $$PurchaseReturnItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PurchaseReturnItemsTable> {
  $$PurchaseReturnItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchaseReturnId => $composableBuilder(
    column: $table.purchaseReturnId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PurchaseReturnItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PurchaseReturnItemsTable> {
  $$PurchaseReturnItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchaseReturnId => $composableBuilder(
    column: $table.purchaseReturnId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PurchaseReturnItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PurchaseReturnItemsTable> {
  $$PurchaseReturnItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get purchaseReturnId => $composableBuilder(
    column: $table.purchaseReturnId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get namaSnapshot => $composableBuilder(
    column: $table.namaSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);
}

class $$PurchaseReturnItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PurchaseReturnItemsTable,
          PurchaseReturnItem,
          $$PurchaseReturnItemsTableFilterComposer,
          $$PurchaseReturnItemsTableOrderingComposer,
          $$PurchaseReturnItemsTableAnnotationComposer,
          $$PurchaseReturnItemsTableCreateCompanionBuilder,
          $$PurchaseReturnItemsTableUpdateCompanionBuilder,
          (
            PurchaseReturnItem,
            BaseReferences<
              _$AppDatabase,
              $PurchaseReturnItemsTable,
              PurchaseReturnItem
            >,
          ),
          PurchaseReturnItem,
          PrefetchHooks Function()
        > {
  $$PurchaseReturnItemsTableTableManager(
    _$AppDatabase db,
    $PurchaseReturnItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PurchaseReturnItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PurchaseReturnItemsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PurchaseReturnItemsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> purchaseReturnId = const Value.absent(),
                Value<int?> productId = const Value.absent(),
                Value<String> namaSnapshot = const Value.absent(),
                Value<double> jumlah = const Value.absent(),
              }) => PurchaseReturnItemsCompanion(
                id: id,
                purchaseReturnId: purchaseReturnId,
                productId: productId,
                namaSnapshot: namaSnapshot,
                jumlah: jumlah,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int purchaseReturnId,
                Value<int?> productId = const Value.absent(),
                required String namaSnapshot,
                required double jumlah,
              }) => PurchaseReturnItemsCompanion.insert(
                id: id,
                purchaseReturnId: purchaseReturnId,
                productId: productId,
                namaSnapshot: namaSnapshot,
                jumlah: jumlah,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PurchaseReturnItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PurchaseReturnItemsTable,
      PurchaseReturnItem,
      $$PurchaseReturnItemsTableFilterComposer,
      $$PurchaseReturnItemsTableOrderingComposer,
      $$PurchaseReturnItemsTableAnnotationComposer,
      $$PurchaseReturnItemsTableCreateCompanionBuilder,
      $$PurchaseReturnItemsTableUpdateCompanionBuilder,
      (
        PurchaseReturnItem,
        BaseReferences<
          _$AppDatabase,
          $PurchaseReturnItemsTable,
          PurchaseReturnItem
        >,
      ),
      PurchaseReturnItem,
      PrefetchHooks Function()
    >;
typedef $$DebtsTableCreateCompanionBuilder =
    DebtsCompanion Function({
      Value<int> id,
      required String tipe,
      Value<int?> kontakId,
      Value<int?> saleId,
      Value<int?> purchaseId,
      required int total,
      Value<int> sudahDibayar,
      required int sisa,
      Value<DateTime?> jatuhTempo,
      Value<String> status,
    });
typedef $$DebtsTableUpdateCompanionBuilder =
    DebtsCompanion Function({
      Value<int> id,
      Value<String> tipe,
      Value<int?> kontakId,
      Value<int?> saleId,
      Value<int?> purchaseId,
      Value<int> total,
      Value<int> sudahDibayar,
      Value<int> sisa,
      Value<DateTime?> jatuhTempo,
      Value<String> status,
    });

class $$DebtsTableFilterComposer extends Composer<_$AppDatabase, $DebtsTable> {
  $$DebtsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipe => $composableBuilder(
    column: $table.tipe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kontakId => $composableBuilder(
    column: $table.kontakId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sudahDibayar => $composableBuilder(
    column: $table.sudahDibayar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sisa => $composableBuilder(
    column: $table.sisa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get jatuhTempo => $composableBuilder(
    column: $table.jatuhTempo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DebtsTableOrderingComposer
    extends Composer<_$AppDatabase, $DebtsTable> {
  $$DebtsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipe => $composableBuilder(
    column: $table.tipe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kontakId => $composableBuilder(
    column: $table.kontakId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sudahDibayar => $composableBuilder(
    column: $table.sudahDibayar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sisa => $composableBuilder(
    column: $table.sisa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get jatuhTempo => $composableBuilder(
    column: $table.jatuhTempo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DebtsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DebtsTable> {
  $$DebtsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipe =>
      $composableBuilder(column: $table.tipe, builder: (column) => column);

  GeneratedColumn<int> get kontakId =>
      $composableBuilder(column: $table.kontakId, builder: (column) => column);

  GeneratedColumn<int> get saleId =>
      $composableBuilder(column: $table.saleId, builder: (column) => column);

  GeneratedColumn<int> get purchaseId => $composableBuilder(
    column: $table.purchaseId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<int> get sudahDibayar => $composableBuilder(
    column: $table.sudahDibayar,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sisa =>
      $composableBuilder(column: $table.sisa, builder: (column) => column);

  GeneratedColumn<DateTime> get jatuhTempo => $composableBuilder(
    column: $table.jatuhTempo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$DebtsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DebtsTable,
          Debt,
          $$DebtsTableFilterComposer,
          $$DebtsTableOrderingComposer,
          $$DebtsTableAnnotationComposer,
          $$DebtsTableCreateCompanionBuilder,
          $$DebtsTableUpdateCompanionBuilder,
          (Debt, BaseReferences<_$AppDatabase, $DebtsTable, Debt>),
          Debt,
          PrefetchHooks Function()
        > {
  $$DebtsTableTableManager(_$AppDatabase db, $DebtsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DebtsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DebtsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DebtsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tipe = const Value.absent(),
                Value<int?> kontakId = const Value.absent(),
                Value<int?> saleId = const Value.absent(),
                Value<int?> purchaseId = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> sudahDibayar = const Value.absent(),
                Value<int> sisa = const Value.absent(),
                Value<DateTime?> jatuhTempo = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => DebtsCompanion(
                id: id,
                tipe: tipe,
                kontakId: kontakId,
                saleId: saleId,
                purchaseId: purchaseId,
                total: total,
                sudahDibayar: sudahDibayar,
                sisa: sisa,
                jatuhTempo: jatuhTempo,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tipe,
                Value<int?> kontakId = const Value.absent(),
                Value<int?> saleId = const Value.absent(),
                Value<int?> purchaseId = const Value.absent(),
                required int total,
                Value<int> sudahDibayar = const Value.absent(),
                required int sisa,
                Value<DateTime?> jatuhTempo = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => DebtsCompanion.insert(
                id: id,
                tipe: tipe,
                kontakId: kontakId,
                saleId: saleId,
                purchaseId: purchaseId,
                total: total,
                sudahDibayar: sudahDibayar,
                sisa: sisa,
                jatuhTempo: jatuhTempo,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DebtsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DebtsTable,
      Debt,
      $$DebtsTableFilterComposer,
      $$DebtsTableOrderingComposer,
      $$DebtsTableAnnotationComposer,
      $$DebtsTableCreateCompanionBuilder,
      $$DebtsTableUpdateCompanionBuilder,
      (Debt, BaseReferences<_$AppDatabase, $DebtsTable, Debt>),
      Debt,
      PrefetchHooks Function()
    >;
typedef $$DebtPaymentsTableCreateCompanionBuilder =
    DebtPaymentsCompanion Function({
      Value<int> id,
      required int debtId,
      Value<DateTime> tanggal,
      required int jumlah,
      Value<String?> metode,
      Value<String?> catatan,
    });
typedef $$DebtPaymentsTableUpdateCompanionBuilder =
    DebtPaymentsCompanion Function({
      Value<int> id,
      Value<int> debtId,
      Value<DateTime> tanggal,
      Value<int> jumlah,
      Value<String?> metode,
      Value<String?> catatan,
    });

class $$DebtPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $DebtPaymentsTable> {
  $$DebtPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get debtId => $composableBuilder(
    column: $table.debtId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metode => $composableBuilder(
    column: $table.metode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DebtPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $DebtPaymentsTable> {
  $$DebtPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get debtId => $composableBuilder(
    column: $table.debtId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metode => $composableBuilder(
    column: $table.metode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DebtPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DebtPaymentsTable> {
  $$DebtPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get debtId =>
      $composableBuilder(column: $table.debtId, builder: (column) => column);

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<int> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);

  GeneratedColumn<String> get metode =>
      $composableBuilder(column: $table.metode, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);
}

class $$DebtPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DebtPaymentsTable,
          DebtPayment,
          $$DebtPaymentsTableFilterComposer,
          $$DebtPaymentsTableOrderingComposer,
          $$DebtPaymentsTableAnnotationComposer,
          $$DebtPaymentsTableCreateCompanionBuilder,
          $$DebtPaymentsTableUpdateCompanionBuilder,
          (
            DebtPayment,
            BaseReferences<_$AppDatabase, $DebtPaymentsTable, DebtPayment>,
          ),
          DebtPayment,
          PrefetchHooks Function()
        > {
  $$DebtPaymentsTableTableManager(_$AppDatabase db, $DebtPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DebtPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DebtPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DebtPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> debtId = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<int> jumlah = const Value.absent(),
                Value<String?> metode = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
              }) => DebtPaymentsCompanion(
                id: id,
                debtId: debtId,
                tanggal: tanggal,
                jumlah: jumlah,
                metode: metode,
                catatan: catatan,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int debtId,
                Value<DateTime> tanggal = const Value.absent(),
                required int jumlah,
                Value<String?> metode = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
              }) => DebtPaymentsCompanion.insert(
                id: id,
                debtId: debtId,
                tanggal: tanggal,
                jumlah: jumlah,
                metode: metode,
                catatan: catatan,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DebtPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DebtPaymentsTable,
      DebtPayment,
      $$DebtPaymentsTableFilterComposer,
      $$DebtPaymentsTableOrderingComposer,
      $$DebtPaymentsTableAnnotationComposer,
      $$DebtPaymentsTableCreateCompanionBuilder,
      $$DebtPaymentsTableUpdateCompanionBuilder,
      (
        DebtPayment,
        BaseReferences<_$AppDatabase, $DebtPaymentsTable, DebtPayment>,
      ),
      DebtPayment,
      PrefetchHooks Function()
    >;
typedef $$CashAccountsTableCreateCompanionBuilder =
    CashAccountsCompanion Function({
      Value<int> id,
      required String nama,
      Value<int> saldo,
    });
typedef $$CashAccountsTableUpdateCompanionBuilder =
    CashAccountsCompanion Function({
      Value<int> id,
      Value<String> nama,
      Value<int> saldo,
    });

class $$CashAccountsTableFilterComposer
    extends Composer<_$AppDatabase, $CashAccountsTable> {
  $$CashAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saldo => $composableBuilder(
    column: $table.saldo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CashAccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $CashAccountsTable> {
  $$CashAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saldo => $composableBuilder(
    column: $table.saldo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashAccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashAccountsTable> {
  $$CashAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<int> get saldo =>
      $composableBuilder(column: $table.saldo, builder: (column) => column);
}

class $$CashAccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashAccountsTable,
          CashAccount,
          $$CashAccountsTableFilterComposer,
          $$CashAccountsTableOrderingComposer,
          $$CashAccountsTableAnnotationComposer,
          $$CashAccountsTableCreateCompanionBuilder,
          $$CashAccountsTableUpdateCompanionBuilder,
          (
            CashAccount,
            BaseReferences<_$AppDatabase, $CashAccountsTable, CashAccount>,
          ),
          CashAccount,
          PrefetchHooks Function()
        > {
  $$CashAccountsTableTableManager(_$AppDatabase db, $CashAccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashAccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<int> saldo = const Value.absent(),
              }) => CashAccountsCompanion(id: id, nama: nama, saldo: saldo),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nama,
                Value<int> saldo = const Value.absent(),
              }) => CashAccountsCompanion.insert(
                id: id,
                nama: nama,
                saldo: saldo,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CashAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashAccountsTable,
      CashAccount,
      $$CashAccountsTableFilterComposer,
      $$CashAccountsTableOrderingComposer,
      $$CashAccountsTableAnnotationComposer,
      $$CashAccountsTableCreateCompanionBuilder,
      $$CashAccountsTableUpdateCompanionBuilder,
      (
        CashAccount,
        BaseReferences<_$AppDatabase, $CashAccountsTable, CashAccount>,
      ),
      CashAccount,
      PrefetchHooks Function()
    >;
typedef $$CashMovementsTableCreateCompanionBuilder =
    CashMovementsCompanion Function({
      Value<int> id,
      required int akunId,
      required String tipe,
      Value<String?> kategori,
      required int jumlah,
      Value<String?> referensi,
      Value<DateTime> tanggal,
      Value<String?> catatan,
    });
typedef $$CashMovementsTableUpdateCompanionBuilder =
    CashMovementsCompanion Function({
      Value<int> id,
      Value<int> akunId,
      Value<String> tipe,
      Value<String?> kategori,
      Value<int> jumlah,
      Value<String?> referensi,
      Value<DateTime> tanggal,
      Value<String?> catatan,
    });

class $$CashMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $CashMovementsTable> {
  $$CashMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get akunId => $composableBuilder(
    column: $table.akunId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipe => $composableBuilder(
    column: $table.tipe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get referensi => $composableBuilder(
    column: $table.referensi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CashMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $CashMovementsTable> {
  $$CashMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get akunId => $composableBuilder(
    column: $table.akunId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipe => $composableBuilder(
    column: $table.tipe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get jumlah => $composableBuilder(
    column: $table.jumlah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get referensi => $composableBuilder(
    column: $table.referensi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tanggal => $composableBuilder(
    column: $table.tanggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashMovementsTable> {
  $$CashMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get akunId =>
      $composableBuilder(column: $table.akunId, builder: (column) => column);

  GeneratedColumn<String> get tipe =>
      $composableBuilder(column: $table.tipe, builder: (column) => column);

  GeneratedColumn<String> get kategori =>
      $composableBuilder(column: $table.kategori, builder: (column) => column);

  GeneratedColumn<int> get jumlah =>
      $composableBuilder(column: $table.jumlah, builder: (column) => column);

  GeneratedColumn<String> get referensi =>
      $composableBuilder(column: $table.referensi, builder: (column) => column);

  GeneratedColumn<DateTime> get tanggal =>
      $composableBuilder(column: $table.tanggal, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);
}

class $$CashMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashMovementsTable,
          CashMovement,
          $$CashMovementsTableFilterComposer,
          $$CashMovementsTableOrderingComposer,
          $$CashMovementsTableAnnotationComposer,
          $$CashMovementsTableCreateCompanionBuilder,
          $$CashMovementsTableUpdateCompanionBuilder,
          (
            CashMovement,
            BaseReferences<_$AppDatabase, $CashMovementsTable, CashMovement>,
          ),
          CashMovement,
          PrefetchHooks Function()
        > {
  $$CashMovementsTableTableManager(_$AppDatabase db, $CashMovementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> akunId = const Value.absent(),
                Value<String> tipe = const Value.absent(),
                Value<String?> kategori = const Value.absent(),
                Value<int> jumlah = const Value.absent(),
                Value<String?> referensi = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
              }) => CashMovementsCompanion(
                id: id,
                akunId: akunId,
                tipe: tipe,
                kategori: kategori,
                jumlah: jumlah,
                referensi: referensi,
                tanggal: tanggal,
                catatan: catatan,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int akunId,
                required String tipe,
                Value<String?> kategori = const Value.absent(),
                required int jumlah,
                Value<String?> referensi = const Value.absent(),
                Value<DateTime> tanggal = const Value.absent(),
                Value<String?> catatan = const Value.absent(),
              }) => CashMovementsCompanion.insert(
                id: id,
                akunId: akunId,
                tipe: tipe,
                kategori: kategori,
                jumlah: jumlah,
                referensi: referensi,
                tanggal: tanggal,
                catatan: catatan,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CashMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashMovementsTable,
      CashMovement,
      $$CashMovementsTableFilterComposer,
      $$CashMovementsTableOrderingComposer,
      $$CashMovementsTableAnnotationComposer,
      $$CashMovementsTableCreateCompanionBuilder,
      $$CashMovementsTableUpdateCompanionBuilder,
      (
        CashMovement,
        BaseReferences<_$AppDatabase, $CashMovementsTable, CashMovement>,
      ),
      CashMovement,
      PrefetchHooks Function()
    >;
typedef $$UsersTableCreateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      required String nama,
      Value<String> peran,
      Value<String?> pin,
    });
typedef $$UsersTableUpdateCompanionBuilder =
    UsersCompanion Function({
      Value<int> id,
      Value<String> nama,
      Value<String> peran,
      Value<String?> pin,
    });

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get peran => $composableBuilder(
    column: $table.peran,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pin => $composableBuilder(
    column: $table.pin,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get peran => $composableBuilder(
    column: $table.peran,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pin => $composableBuilder(
    column: $table.pin,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get peran =>
      $composableBuilder(column: $table.peran, builder: (column) => column);

  GeneratedColumn<String> get pin =>
      $composableBuilder(column: $table.pin, builder: (column) => column);
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
          User,
          PrefetchHooks Function()
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String> peran = const Value.absent(),
                Value<String?> pin = const Value.absent(),
              }) => UsersCompanion(id: id, nama: nama, peran: peran, pin: pin),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nama,
                Value<String> peran = const Value.absent(),
                Value<String?> pin = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                nama: nama,
                peran: peran,
                pin: pin,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, BaseReferences<_$AppDatabase, $UsersTable, User>),
      User,
      PrefetchHooks Function()
    >;
typedef $$RekeningTableCreateCompanionBuilder =
    RekeningCompanion Function({
      Value<int> id,
      required String bank,
      required String nomor,
      Value<String?> atasNama,
      Value<bool> aktif,
      Value<DateTime> dibuatPada,
    });
typedef $$RekeningTableUpdateCompanionBuilder =
    RekeningCompanion Function({
      Value<int> id,
      Value<String> bank,
      Value<String> nomor,
      Value<String?> atasNama,
      Value<bool> aktif,
      Value<DateTime> dibuatPada,
    });

class $$RekeningTableFilterComposer
    extends Composer<_$AppDatabase, $RekeningTable> {
  $$RekeningTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get atasNama => $composableBuilder(
    column: $table.atasNama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get aktif => $composableBuilder(
    column: $table.aktif,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RekeningTableOrderingComposer
    extends Composer<_$AppDatabase, $RekeningTable> {
  $$RekeningTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomor => $composableBuilder(
    column: $table.nomor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get atasNama => $composableBuilder(
    column: $table.atasNama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aktif => $composableBuilder(
    column: $table.aktif,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RekeningTableAnnotationComposer
    extends Composer<_$AppDatabase, $RekeningTable> {
  $$RekeningTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => column);

  GeneratedColumn<String> get nomor =>
      $composableBuilder(column: $table.nomor, builder: (column) => column);

  GeneratedColumn<String> get atasNama =>
      $composableBuilder(column: $table.atasNama, builder: (column) => column);

  GeneratedColumn<bool> get aktif =>
      $composableBuilder(column: $table.aktif, builder: (column) => column);

  GeneratedColumn<DateTime> get dibuatPada => $composableBuilder(
    column: $table.dibuatPada,
    builder: (column) => column,
  );
}

class $$RekeningTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RekeningTable,
          RekeningData,
          $$RekeningTableFilterComposer,
          $$RekeningTableOrderingComposer,
          $$RekeningTableAnnotationComposer,
          $$RekeningTableCreateCompanionBuilder,
          $$RekeningTableUpdateCompanionBuilder,
          (
            RekeningData,
            BaseReferences<_$AppDatabase, $RekeningTable, RekeningData>,
          ),
          RekeningData,
          PrefetchHooks Function()
        > {
  $$RekeningTableTableManager(_$AppDatabase db, $RekeningTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RekeningTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RekeningTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RekeningTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> bank = const Value.absent(),
                Value<String> nomor = const Value.absent(),
                Value<String?> atasNama = const Value.absent(),
                Value<bool> aktif = const Value.absent(),
                Value<DateTime> dibuatPada = const Value.absent(),
              }) => RekeningCompanion(
                id: id,
                bank: bank,
                nomor: nomor,
                atasNama: atasNama,
                aktif: aktif,
                dibuatPada: dibuatPada,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String bank,
                required String nomor,
                Value<String?> atasNama = const Value.absent(),
                Value<bool> aktif = const Value.absent(),
                Value<DateTime> dibuatPada = const Value.absent(),
              }) => RekeningCompanion.insert(
                id: id,
                bank: bank,
                nomor: nomor,
                atasNama: atasNama,
                aktif: aktif,
                dibuatPada: dibuatPada,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RekeningTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RekeningTable,
      RekeningData,
      $$RekeningTableFilterComposer,
      $$RekeningTableOrderingComposer,
      $$RekeningTableAnnotationComposer,
      $$RekeningTableCreateCompanionBuilder,
      $$RekeningTableUpdateCompanionBuilder,
      (
        RekeningData,
        BaseReferences<_$AppDatabase, $RekeningTable, RekeningData>,
      ),
      RekeningData,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String kunci,
      Value<String?> nilai,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> kunci,
      Value<String?> nilai,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kunci => $composableBuilder(
    column: $table.kunci,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nilai => $composableBuilder(
    column: $table.nilai,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kunci => $composableBuilder(
    column: $table.kunci,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nilai => $composableBuilder(
    column: $table.nilai,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kunci =>
      $composableBuilder(column: $table.kunci, builder: (column) => column);

  GeneratedColumn<String> get nilai =>
      $composableBuilder(column: $table.nilai, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kunci = const Value.absent(),
                Value<String?> nilai = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(kunci: kunci, nilai: nilai, rowid: rowid),
          createCompanionCallback:
              ({
                required String kunci,
                Value<String?> nilai = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                kunci: kunci,
                nilai: nilai,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$SuppliersTableTableManager get suppliers =>
      $$SuppliersTableTableManager(_db, _db.suppliers);
  $$SalesTableTableManager get sales =>
      $$SalesTableTableManager(_db, _db.sales);
  $$SaleItemsTableTableManager get saleItems =>
      $$SaleItemsTableTableManager(_db, _db.saleItems);
  $$PurchasesTableTableManager get purchases =>
      $$PurchasesTableTableManager(_db, _db.purchases);
  $$PurchaseItemsTableTableManager get purchaseItems =>
      $$PurchaseItemsTableTableManager(_db, _db.purchaseItems);
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(_db, _db.stockMovements);
  $$ProductionsTableTableManager get productions =>
      $$ProductionsTableTableManager(_db, _db.productions);
  $$ReturnsTableTableManager get returns =>
      $$ReturnsTableTableManager(_db, _db.returns);
  $$ReturnItemsTableTableManager get returnItems =>
      $$ReturnItemsTableTableManager(_db, _db.returnItems);
  $$PurchaseReturnsTableTableManager get purchaseReturns =>
      $$PurchaseReturnsTableTableManager(_db, _db.purchaseReturns);
  $$PurchaseReturnItemsTableTableManager get purchaseReturnItems =>
      $$PurchaseReturnItemsTableTableManager(_db, _db.purchaseReturnItems);
  $$DebtsTableTableManager get debts =>
      $$DebtsTableTableManager(_db, _db.debts);
  $$DebtPaymentsTableTableManager get debtPayments =>
      $$DebtPaymentsTableTableManager(_db, _db.debtPayments);
  $$CashAccountsTableTableManager get cashAccounts =>
      $$CashAccountsTableTableManager(_db, _db.cashAccounts);
  $$CashMovementsTableTableManager get cashMovements =>
      $$CashMovementsTableTableManager(_db, _db.cashMovements);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$RekeningTableTableManager get rekening =>
      $$RekeningTableTableManager(_db, _db.rekening);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
