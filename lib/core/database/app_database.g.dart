// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class Categories extends Table with TableInfo<Categories, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Categories(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (archived IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, sortOrder, archived];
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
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
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  Categories createAlias(String alias) {
    return Categories(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Category extends DataClass implements Insertable<Category> {
  final String id;
  final String name;
  final int sortOrder;
  final bool archived;
  const Category({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['sort_order'] = Variable<int>(sortOrder);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      sortOrder: Value(sortOrder),
      archived: Value(archived),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sortOrder: serializer.fromJson<int>(json['sort_order']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'sort_order': serializer.toJson<int>(sortOrder),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  Category copyWith({
    String? id,
    String? name,
    int? sortOrder,
    bool? archived,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    sortOrder: sortOrder ?? this.sortOrder,
    archived: archived ?? this.archived,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, sortOrder, archived);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.sortOrder == this.sortOrder &&
          other.archived == this.archived);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> sortOrder;
  final Value<bool> archived;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    this.sortOrder = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Category> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? sortOrder,
    Expression<bool>? archived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (archived != null) 'archived': archived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? sortOrder,
    Value<bool>? archived,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      archived: archived ?? this.archived,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('archived: $archived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class MediaAssets extends Table with TableInfo<MediaAssets, MediaAsset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MediaAssets(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE',
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _byteSizeMeta = const VerificationMeta(
    'byteSize',
  );
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
    'byte_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (byte_size >= 0)',
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (width > 0)',
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (height > 0)',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    relativePath,
    mime,
    byteSize,
    sha256,
    width,
    height,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaAsset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('byte_size')) {
      context.handle(
        _byteSizeMeta,
        byteSize.isAcceptableOrUnknown(data['byte_size']!, _byteSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_byteSizeMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediaAsset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaAsset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      )!,
      byteSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_size'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  MediaAssets createAlias(String alias) {
    return MediaAssets(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class MediaAsset extends DataClass implements Insertable<MediaAsset> {
  final String id;
  final String relativePath;
  final String mime;
  final int byteSize;
  final String sha256;
  final int width;
  final int height;
  final int createdAt;
  const MediaAsset({
    required this.id,
    required this.relativePath,
    required this.mime,
    required this.byteSize,
    required this.sha256,
    required this.width,
    required this.height,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['relative_path'] = Variable<String>(relativePath);
    map['mime'] = Variable<String>(mime);
    map['byte_size'] = Variable<int>(byteSize);
    map['sha256'] = Variable<String>(sha256);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  MediaAssetsCompanion toCompanion(bool nullToAbsent) {
    return MediaAssetsCompanion(
      id: Value(id),
      relativePath: Value(relativePath),
      mime: Value(mime),
      byteSize: Value(byteSize),
      sha256: Value(sha256),
      width: Value(width),
      height: Value(height),
      createdAt: Value(createdAt),
    );
  }

  factory MediaAsset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaAsset(
      id: serializer.fromJson<String>(json['id']),
      relativePath: serializer.fromJson<String>(json['relative_path']),
      mime: serializer.fromJson<String>(json['mime']),
      byteSize: serializer.fromJson<int>(json['byte_size']),
      sha256: serializer.fromJson<String>(json['sha256']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'relative_path': serializer.toJson<String>(relativePath),
      'mime': serializer.toJson<String>(mime),
      'byte_size': serializer.toJson<int>(byteSize),
      'sha256': serializer.toJson<String>(sha256),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  MediaAsset copyWith({
    String? id,
    String? relativePath,
    String? mime,
    int? byteSize,
    String? sha256,
    int? width,
    int? height,
    int? createdAt,
  }) => MediaAsset(
    id: id ?? this.id,
    relativePath: relativePath ?? this.relativePath,
    mime: mime ?? this.mime,
    byteSize: byteSize ?? this.byteSize,
    sha256: sha256 ?? this.sha256,
    width: width ?? this.width,
    height: height ?? this.height,
    createdAt: createdAt ?? this.createdAt,
  );
  MediaAsset copyWithCompanion(MediaAssetsCompanion data) {
    return MediaAsset(
      id: data.id.present ? data.id.value : this.id,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      mime: data.mime.present ? data.mime.value : this.mime,
      byteSize: data.byteSize.present ? data.byteSize.value : this.byteSize,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaAsset(')
          ..write('id: $id, ')
          ..write('relativePath: $relativePath, ')
          ..write('mime: $mime, ')
          ..write('byteSize: $byteSize, ')
          ..write('sha256: $sha256, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    relativePath,
    mime,
    byteSize,
    sha256,
    width,
    height,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaAsset &&
          other.id == this.id &&
          other.relativePath == this.relativePath &&
          other.mime == this.mime &&
          other.byteSize == this.byteSize &&
          other.sha256 == this.sha256 &&
          other.width == this.width &&
          other.height == this.height &&
          other.createdAt == this.createdAt);
}

class MediaAssetsCompanion extends UpdateCompanion<MediaAsset> {
  final Value<String> id;
  final Value<String> relativePath;
  final Value<String> mime;
  final Value<int> byteSize;
  final Value<String> sha256;
  final Value<int> width;
  final Value<int> height;
  final Value<int> createdAt;
  final Value<int> rowid;
  const MediaAssetsCompanion({
    this.id = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.mime = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaAssetsCompanion.insert({
    required String id,
    required String relativePath,
    required String mime,
    required int byteSize,
    required String sha256,
    required int width,
    required int height,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       relativePath = Value(relativePath),
       mime = Value(mime),
       byteSize = Value(byteSize),
       sha256 = Value(sha256),
       width = Value(width),
       height = Value(height),
       createdAt = Value(createdAt);
  static Insertable<MediaAsset> custom({
    Expression<String>? id,
    Expression<String>? relativePath,
    Expression<String>? mime,
    Expression<int>? byteSize,
    Expression<String>? sha256,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (relativePath != null) 'relative_path': relativePath,
      if (mime != null) 'mime': mime,
      if (byteSize != null) 'byte_size': byteSize,
      if (sha256 != null) 'sha256': sha256,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaAssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? relativePath,
    Value<String>? mime,
    Value<int>? byteSize,
    Value<String>? sha256,
    Value<int>? width,
    Value<int>? height,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return MediaAssetsCompanion(
      id: id ?? this.id,
      relativePath: relativePath ?? this.relativePath,
      mime: mime ?? this.mime,
      byteSize: byteSize ?? this.byteSize,
      sha256: sha256 ?? this.sha256,
      width: width ?? this.width,
      height: height ?? this.height,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (byteSize.present) {
      map['byte_size'] = Variable<int>(byteSize.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaAssetsCompanion(')
          ..write('id: $id, ')
          ..write('relativePath: $relativePath, ')
          ..write('mime: $mime, ')
          ..write('byteSize: $byteSize, ')
          ..write('sha256: $sha256, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Outfits extends Table with TableInfo<Outfits, Outfit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Outfits(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _searchKeyMeta = const VerificationMeta(
    'searchKey',
  );
  late final GeneratedColumn<String> searchKey = GeneratedColumn<String>(
    'search_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (favorite IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    searchKey,
    notes,
    sourceUrl,
    favorite,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Outfit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('search_key')) {
      context.handle(
        _searchKeyMeta,
        searchKey.isAcceptableOrUnknown(data['search_key']!, _searchKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_searchKeyMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Outfit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Outfit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      searchKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_key'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  Outfits createAlias(String alias) {
    return Outfits(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Outfit extends DataClass implements Insertable<Outfit> {
  final String id;
  final String title;
  final String searchKey;
  final String? notes;
  final String? sourceUrl;
  final bool favorite;
  final int createdAt;
  final int updatedAt;
  const Outfit({
    required this.id,
    required this.title,
    required this.searchKey,
    this.notes,
    this.sourceUrl,
    required this.favorite,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['search_key'] = Variable<String>(searchKey);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    map['favorite'] = Variable<bool>(favorite);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  OutfitsCompanion toCompanion(bool nullToAbsent) {
    return OutfitsCompanion(
      id: Value(id),
      title: Value(title),
      searchKey: Value(searchKey),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      favorite: Value(favorite),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Outfit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Outfit(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      searchKey: serializer.fromJson<String>(json['search_key']),
      notes: serializer.fromJson<String?>(json['notes']),
      sourceUrl: serializer.fromJson<String?>(json['source_url']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'search_key': serializer.toJson<String>(searchKey),
      'notes': serializer.toJson<String?>(notes),
      'source_url': serializer.toJson<String?>(sourceUrl),
      'favorite': serializer.toJson<bool>(favorite),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  Outfit copyWith({
    String? id,
    String? title,
    String? searchKey,
    Value<String?> notes = const Value.absent(),
    Value<String?> sourceUrl = const Value.absent(),
    bool? favorite,
    int? createdAt,
    int? updatedAt,
  }) => Outfit(
    id: id ?? this.id,
    title: title ?? this.title,
    searchKey: searchKey ?? this.searchKey,
    notes: notes.present ? notes.value : this.notes,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    favorite: favorite ?? this.favorite,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Outfit copyWithCompanion(OutfitsCompanion data) {
    return Outfit(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      searchKey: data.searchKey.present ? data.searchKey.value : this.searchKey,
      notes: data.notes.present ? data.notes.value : this.notes,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Outfit(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('searchKey: $searchKey, ')
          ..write('notes: $notes, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('favorite: $favorite, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    searchKey,
    notes,
    sourceUrl,
    favorite,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Outfit &&
          other.id == this.id &&
          other.title == this.title &&
          other.searchKey == this.searchKey &&
          other.notes == this.notes &&
          other.sourceUrl == this.sourceUrl &&
          other.favorite == this.favorite &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class OutfitsCompanion extends UpdateCompanion<Outfit> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> searchKey;
  final Value<String?> notes;
  final Value<String?> sourceUrl;
  final Value<bool> favorite;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const OutfitsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.searchKey = const Value.absent(),
    this.notes = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.favorite = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitsCompanion.insert({
    required String id,
    required String title,
    required String searchKey,
    this.notes = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.favorite = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       searchKey = Value(searchKey),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Outfit> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? searchKey,
    Expression<String>? notes,
    Expression<String>? sourceUrl,
    Expression<bool>? favorite,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (searchKey != null) 'search_key': searchKey,
      if (notes != null) 'notes': notes,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (favorite != null) 'favorite': favorite,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? searchKey,
    Value<String?>? notes,
    Value<String?>? sourceUrl,
    Value<bool>? favorite,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return OutfitsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      searchKey: searchKey ?? this.searchKey,
      notes: notes ?? this.notes,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      favorite: favorite ?? this.favorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (searchKey.present) {
      map['search_key'] = Variable<String>(searchKey.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('searchKey: $searchKey, ')
          ..write('notes: $notes, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('favorite: $favorite, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class OutfitImages extends Table with TableInfo<OutfitImages, OutfitImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  OutfitImages(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _outfitIdMeta = const VerificationMeta(
    'outfitId',
  );
  late final GeneratedColumn<String> outfitId = GeneratedColumn<String>(
    'outfit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES outfits(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES media_assets(id)ON DELETE RESTRICT',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (position >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, outfitId, mediaId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfit_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutfitImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('outfit_id')) {
      context.handle(
        _outfitIdMeta,
        outfitId.isAcceptableOrUnknown(data['outfit_id']!, _outfitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outfitIdMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {outfitId, position},
  ];
  @override
  OutfitImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutfitImage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      outfitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outfit_id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  OutfitImages createAlias(String alias) {
    return OutfitImages(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE(outfit_id, position)'];
  @override
  bool get dontWriteConstraints => true;
}

class OutfitImage extends DataClass implements Insertable<OutfitImage> {
  final String id;
  final String outfitId;
  final String mediaId;
  final int position;
  const OutfitImage({
    required this.id,
    required this.outfitId,
    required this.mediaId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['outfit_id'] = Variable<String>(outfitId);
    map['media_id'] = Variable<String>(mediaId);
    map['position'] = Variable<int>(position);
    return map;
  }

  OutfitImagesCompanion toCompanion(bool nullToAbsent) {
    return OutfitImagesCompanion(
      id: Value(id),
      outfitId: Value(outfitId),
      mediaId: Value(mediaId),
      position: Value(position),
    );
  }

  factory OutfitImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutfitImage(
      id: serializer.fromJson<String>(json['id']),
      outfitId: serializer.fromJson<String>(json['outfit_id']),
      mediaId: serializer.fromJson<String>(json['media_id']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'outfit_id': serializer.toJson<String>(outfitId),
      'media_id': serializer.toJson<String>(mediaId),
      'position': serializer.toJson<int>(position),
    };
  }

  OutfitImage copyWith({
    String? id,
    String? outfitId,
    String? mediaId,
    int? position,
  }) => OutfitImage(
    id: id ?? this.id,
    outfitId: outfitId ?? this.outfitId,
    mediaId: mediaId ?? this.mediaId,
    position: position ?? this.position,
  );
  OutfitImage copyWithCompanion(OutfitImagesCompanion data) {
    return OutfitImage(
      id: data.id.present ? data.id.value : this.id,
      outfitId: data.outfitId.present ? data.outfitId.value : this.outfitId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutfitImage(')
          ..write('id: $id, ')
          ..write('outfitId: $outfitId, ')
          ..write('mediaId: $mediaId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, outfitId, mediaId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutfitImage &&
          other.id == this.id &&
          other.outfitId == this.outfitId &&
          other.mediaId == this.mediaId &&
          other.position == this.position);
}

class OutfitImagesCompanion extends UpdateCompanion<OutfitImage> {
  final Value<String> id;
  final Value<String> outfitId;
  final Value<String> mediaId;
  final Value<int> position;
  final Value<int> rowid;
  const OutfitImagesCompanion({
    this.id = const Value.absent(),
    this.outfitId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitImagesCompanion.insert({
    required String id,
    required String outfitId,
    required String mediaId,
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       outfitId = Value(outfitId),
       mediaId = Value(mediaId);
  static Insertable<OutfitImage> custom({
    Expression<String>? id,
    Expression<String>? outfitId,
    Expression<String>? mediaId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (outfitId != null) 'outfit_id': outfitId,
      if (mediaId != null) 'media_id': mediaId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitImagesCompanion copyWith({
    Value<String>? id,
    Value<String>? outfitId,
    Value<String>? mediaId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return OutfitImagesCompanion(
      id: id ?? this.id,
      outfitId: outfitId ?? this.outfitId,
      mediaId: mediaId ?? this.mediaId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (outfitId.present) {
      map['outfit_id'] = Variable<String>(outfitId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitImagesCompanion(')
          ..write('id: $id, ')
          ..write('outfitId: $outfitId, ')
          ..write('mediaId: $mediaId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Products extends Table with TableInfo<Products, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Products(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _searchKeyMeta = const VerificationMeta(
    'searchKey',
  );
  late final GeneratedColumn<String> searchKey = GeneratedColumn<String>(
    'search_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES categories(id)ON DELETE SET NULL',
  );
  static const VerificationMeta _purchaseStatusMeta = const VerificationMeta(
    'purchaseStatus',
  );
  late final GeneratedColumn<String> purchaseStatus = GeneratedColumn<String>(
    'purchase_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints:
        'NOT NULL DEFAULT \'wishlist\' CHECK (purchase_status IN (\'wishlist\', \'ordered\', \'owned\'))',
    defaultValue: const CustomExpression('\'wishlist\''),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (is_archived IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _referencePriceVndMeta = const VerificationMeta(
    'referencePriceVnd',
  );
  late final GeneratedColumn<int> referencePriceVnd = GeneratedColumn<int>(
    'reference_price_vnd',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (reference_price_vnd IS NULL OR reference_price_vnd >= 0)',
  );
  static const VerificationMeta _purchasePriceVndMeta = const VerificationMeta(
    'purchasePriceVnd',
  );
  late final GeneratedColumn<int> purchasePriceVnd = GeneratedColumn<int>(
    'purchase_price_vnd',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints:
        'CHECK (purchase_price_vnd IS NULL OR purchase_price_vnd >= 0)',
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _sizeLabelMeta = const VerificationMeta(
    'sizeLabel',
  );
  late final GeneratedColumn<String> sizeLabel = GeneratedColumn<String>(
    'size_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _shopNameMeta = const VerificationMeta(
    'shopName',
  );
  late final GeneratedColumn<String> shopName = GeneratedColumn<String>(
    'shop_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    searchKey,
    categoryId,
    purchaseStatus,
    isArchived,
    referencePriceVnd,
    purchasePriceVnd,
    color,
    sizeLabel,
    brand,
    shopName,
    notes,
    createdAt,
    updatedAt,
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
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('search_key')) {
      context.handle(
        _searchKeyMeta,
        searchKey.isAcceptableOrUnknown(data['search_key']!, _searchKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_searchKeyMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('purchase_status')) {
      context.handle(
        _purchaseStatusMeta,
        purchaseStatus.isAcceptableOrUnknown(
          data['purchase_status']!,
          _purchaseStatusMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('reference_price_vnd')) {
      context.handle(
        _referencePriceVndMeta,
        referencePriceVnd.isAcceptableOrUnknown(
          data['reference_price_vnd']!,
          _referencePriceVndMeta,
        ),
      );
    }
    if (data.containsKey('purchase_price_vnd')) {
      context.handle(
        _purchasePriceVndMeta,
        purchasePriceVnd.isAcceptableOrUnknown(
          data['purchase_price_vnd']!,
          _purchasePriceVndMeta,
        ),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('size_label')) {
      context.handle(
        _sizeLabelMeta,
        sizeLabel.isAcceptableOrUnknown(data['size_label']!, _sizeLabelMeta),
      );
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('shop_name')) {
      context.handle(
        _shopNameMeta,
        shopName.isAcceptableOrUnknown(data['shop_name']!, _shopNameMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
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
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      searchKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_key'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      purchaseStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_status'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      referencePriceVnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reference_price_vnd'],
      ),
      purchasePriceVnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purchase_price_vnd'],
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      sizeLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}size_label'],
      ),
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      shopName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_name'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  Products createAlias(String alias) {
    return Products(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Product extends DataClass implements Insertable<Product> {
  final String id;
  final String title;
  final String searchKey;
  final String? categoryId;
  final String purchaseStatus;
  final bool isArchived;
  final int? referencePriceVnd;
  final int? purchasePriceVnd;
  final String? color;
  final String? sizeLabel;
  final String? brand;
  final String? shopName;
  final String? notes;
  final int createdAt;
  final int updatedAt;
  const Product({
    required this.id,
    required this.title,
    required this.searchKey,
    this.categoryId,
    required this.purchaseStatus,
    required this.isArchived,
    this.referencePriceVnd,
    this.purchasePriceVnd,
    this.color,
    this.sizeLabel,
    this.brand,
    this.shopName,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['search_key'] = Variable<String>(searchKey);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['purchase_status'] = Variable<String>(purchaseStatus);
    map['is_archived'] = Variable<bool>(isArchived);
    if (!nullToAbsent || referencePriceVnd != null) {
      map['reference_price_vnd'] = Variable<int>(referencePriceVnd);
    }
    if (!nullToAbsent || purchasePriceVnd != null) {
      map['purchase_price_vnd'] = Variable<int>(purchasePriceVnd);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    if (!nullToAbsent || sizeLabel != null) {
      map['size_label'] = Variable<String>(sizeLabel);
    }
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || shopName != null) {
      map['shop_name'] = Variable<String>(shopName);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      title: Value(title),
      searchKey: Value(searchKey),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      purchaseStatus: Value(purchaseStatus),
      isArchived: Value(isArchived),
      referencePriceVnd: referencePriceVnd == null && nullToAbsent
          ? const Value.absent()
          : Value(referencePriceVnd),
      purchasePriceVnd: purchasePriceVnd == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasePriceVnd),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      sizeLabel: sizeLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeLabel),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      shopName: shopName == null && nullToAbsent
          ? const Value.absent()
          : Value(shopName),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      searchKey: serializer.fromJson<String>(json['search_key']),
      categoryId: serializer.fromJson<String?>(json['category_id']),
      purchaseStatus: serializer.fromJson<String>(json['purchase_status']),
      isArchived: serializer.fromJson<bool>(json['is_archived']),
      referencePriceVnd: serializer.fromJson<int?>(json['reference_price_vnd']),
      purchasePriceVnd: serializer.fromJson<int?>(json['purchase_price_vnd']),
      color: serializer.fromJson<String?>(json['color']),
      sizeLabel: serializer.fromJson<String?>(json['size_label']),
      brand: serializer.fromJson<String?>(json['brand']),
      shopName: serializer.fromJson<String?>(json['shop_name']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'search_key': serializer.toJson<String>(searchKey),
      'category_id': serializer.toJson<String?>(categoryId),
      'purchase_status': serializer.toJson<String>(purchaseStatus),
      'is_archived': serializer.toJson<bool>(isArchived),
      'reference_price_vnd': serializer.toJson<int?>(referencePriceVnd),
      'purchase_price_vnd': serializer.toJson<int?>(purchasePriceVnd),
      'color': serializer.toJson<String?>(color),
      'size_label': serializer.toJson<String?>(sizeLabel),
      'brand': serializer.toJson<String?>(brand),
      'shop_name': serializer.toJson<String?>(shopName),
      'notes': serializer.toJson<String?>(notes),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  Product copyWith({
    String? id,
    String? title,
    String? searchKey,
    Value<String?> categoryId = const Value.absent(),
    String? purchaseStatus,
    bool? isArchived,
    Value<int?> referencePriceVnd = const Value.absent(),
    Value<int?> purchasePriceVnd = const Value.absent(),
    Value<String?> color = const Value.absent(),
    Value<String?> sizeLabel = const Value.absent(),
    Value<String?> brand = const Value.absent(),
    Value<String?> shopName = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => Product(
    id: id ?? this.id,
    title: title ?? this.title,
    searchKey: searchKey ?? this.searchKey,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    purchaseStatus: purchaseStatus ?? this.purchaseStatus,
    isArchived: isArchived ?? this.isArchived,
    referencePriceVnd: referencePriceVnd.present
        ? referencePriceVnd.value
        : this.referencePriceVnd,
    purchasePriceVnd: purchasePriceVnd.present
        ? purchasePriceVnd.value
        : this.purchasePriceVnd,
    color: color.present ? color.value : this.color,
    sizeLabel: sizeLabel.present ? sizeLabel.value : this.sizeLabel,
    brand: brand.present ? brand.value : this.brand,
    shopName: shopName.present ? shopName.value : this.shopName,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      searchKey: data.searchKey.present ? data.searchKey.value : this.searchKey,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      purchaseStatus: data.purchaseStatus.present
          ? data.purchaseStatus.value
          : this.purchaseStatus,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      referencePriceVnd: data.referencePriceVnd.present
          ? data.referencePriceVnd.value
          : this.referencePriceVnd,
      purchasePriceVnd: data.purchasePriceVnd.present
          ? data.purchasePriceVnd.value
          : this.purchasePriceVnd,
      color: data.color.present ? data.color.value : this.color,
      sizeLabel: data.sizeLabel.present ? data.sizeLabel.value : this.sizeLabel,
      brand: data.brand.present ? data.brand.value : this.brand,
      shopName: data.shopName.present ? data.shopName.value : this.shopName,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('searchKey: $searchKey, ')
          ..write('categoryId: $categoryId, ')
          ..write('purchaseStatus: $purchaseStatus, ')
          ..write('isArchived: $isArchived, ')
          ..write('referencePriceVnd: $referencePriceVnd, ')
          ..write('purchasePriceVnd: $purchasePriceVnd, ')
          ..write('color: $color, ')
          ..write('sizeLabel: $sizeLabel, ')
          ..write('brand: $brand, ')
          ..write('shopName: $shopName, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    searchKey,
    categoryId,
    purchaseStatus,
    isArchived,
    referencePriceVnd,
    purchasePriceVnd,
    color,
    sizeLabel,
    brand,
    shopName,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.title == this.title &&
          other.searchKey == this.searchKey &&
          other.categoryId == this.categoryId &&
          other.purchaseStatus == this.purchaseStatus &&
          other.isArchived == this.isArchived &&
          other.referencePriceVnd == this.referencePriceVnd &&
          other.purchasePriceVnd == this.purchasePriceVnd &&
          other.color == this.color &&
          other.sizeLabel == this.sizeLabel &&
          other.brand == this.brand &&
          other.shopName == this.shopName &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> searchKey;
  final Value<String?> categoryId;
  final Value<String> purchaseStatus;
  final Value<bool> isArchived;
  final Value<int?> referencePriceVnd;
  final Value<int?> purchasePriceVnd;
  final Value<String?> color;
  final Value<String?> sizeLabel;
  final Value<String?> brand;
  final Value<String?> shopName;
  final Value<String?> notes;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.searchKey = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.purchaseStatus = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.referencePriceVnd = const Value.absent(),
    this.purchasePriceVnd = const Value.absent(),
    this.color = const Value.absent(),
    this.sizeLabel = const Value.absent(),
    this.brand = const Value.absent(),
    this.shopName = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String id,
    required String title,
    required String searchKey,
    this.categoryId = const Value.absent(),
    this.purchaseStatus = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.referencePriceVnd = const Value.absent(),
    this.purchasePriceVnd = const Value.absent(),
    this.color = const Value.absent(),
    this.sizeLabel = const Value.absent(),
    this.brand = const Value.absent(),
    this.shopName = const Value.absent(),
    this.notes = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       searchKey = Value(searchKey),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Product> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? searchKey,
    Expression<String>? categoryId,
    Expression<String>? purchaseStatus,
    Expression<bool>? isArchived,
    Expression<int>? referencePriceVnd,
    Expression<int>? purchasePriceVnd,
    Expression<String>? color,
    Expression<String>? sizeLabel,
    Expression<String>? brand,
    Expression<String>? shopName,
    Expression<String>? notes,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (searchKey != null) 'search_key': searchKey,
      if (categoryId != null) 'category_id': categoryId,
      if (purchaseStatus != null) 'purchase_status': purchaseStatus,
      if (isArchived != null) 'is_archived': isArchived,
      if (referencePriceVnd != null) 'reference_price_vnd': referencePriceVnd,
      if (purchasePriceVnd != null) 'purchase_price_vnd': purchasePriceVnd,
      if (color != null) 'color': color,
      if (sizeLabel != null) 'size_label': sizeLabel,
      if (brand != null) 'brand': brand,
      if (shopName != null) 'shop_name': shopName,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? searchKey,
    Value<String?>? categoryId,
    Value<String>? purchaseStatus,
    Value<bool>? isArchived,
    Value<int?>? referencePriceVnd,
    Value<int?>? purchasePriceVnd,
    Value<String?>? color,
    Value<String?>? sizeLabel,
    Value<String?>? brand,
    Value<String?>? shopName,
    Value<String?>? notes,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      searchKey: searchKey ?? this.searchKey,
      categoryId: categoryId ?? this.categoryId,
      purchaseStatus: purchaseStatus ?? this.purchaseStatus,
      isArchived: isArchived ?? this.isArchived,
      referencePriceVnd: referencePriceVnd ?? this.referencePriceVnd,
      purchasePriceVnd: purchasePriceVnd ?? this.purchasePriceVnd,
      color: color ?? this.color,
      sizeLabel: sizeLabel ?? this.sizeLabel,
      brand: brand ?? this.brand,
      shopName: shopName ?? this.shopName,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (searchKey.present) {
      map['search_key'] = Variable<String>(searchKey.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (purchaseStatus.present) {
      map['purchase_status'] = Variable<String>(purchaseStatus.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (referencePriceVnd.present) {
      map['reference_price_vnd'] = Variable<int>(referencePriceVnd.value);
    }
    if (purchasePriceVnd.present) {
      map['purchase_price_vnd'] = Variable<int>(purchasePriceVnd.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (sizeLabel.present) {
      map['size_label'] = Variable<String>(sizeLabel.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (shopName.present) {
      map['shop_name'] = Variable<String>(shopName.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('searchKey: $searchKey, ')
          ..write('categoryId: $categoryId, ')
          ..write('purchaseStatus: $purchaseStatus, ')
          ..write('isArchived: $isArchived, ')
          ..write('referencePriceVnd: $referencePriceVnd, ')
          ..write('purchasePriceVnd: $purchasePriceVnd, ')
          ..write('color: $color, ')
          ..write('sizeLabel: $sizeLabel, ')
          ..write('brand: $brand, ')
          ..write('shopName: $shopName, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ProductImages extends Table with TableInfo<ProductImages, ProductImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ProductImages(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES products(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES media_assets(id)ON DELETE RESTRICT',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (position >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, productId, mediaId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {productId, position},
  ];
  @override
  ProductImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductImage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  ProductImages createAlias(String alias) {
    return ProductImages(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE(product_id, position)'];
  @override
  bool get dontWriteConstraints => true;
}

class ProductImage extends DataClass implements Insertable<ProductImage> {
  final String id;
  final String productId;
  final String mediaId;
  final int position;
  const ProductImage({
    required this.id,
    required this.productId,
    required this.mediaId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    map['media_id'] = Variable<String>(mediaId);
    map['position'] = Variable<int>(position);
    return map;
  }

  ProductImagesCompanion toCompanion(bool nullToAbsent) {
    return ProductImagesCompanion(
      id: Value(id),
      productId: Value(productId),
      mediaId: Value(mediaId),
      position: Value(position),
    );
  }

  factory ProductImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductImage(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['product_id']),
      mediaId: serializer.fromJson<String>(json['media_id']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'product_id': serializer.toJson<String>(productId),
      'media_id': serializer.toJson<String>(mediaId),
      'position': serializer.toJson<int>(position),
    };
  }

  ProductImage copyWith({
    String? id,
    String? productId,
    String? mediaId,
    int? position,
  }) => ProductImage(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    mediaId: mediaId ?? this.mediaId,
    position: position ?? this.position,
  );
  ProductImage copyWithCompanion(ProductImagesCompanion data) {
    return ProductImage(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductImage(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('mediaId: $mediaId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, productId, mediaId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductImage &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.mediaId == this.mediaId &&
          other.position == this.position);
}

class ProductImagesCompanion extends UpdateCompanion<ProductImage> {
  final Value<String> id;
  final Value<String> productId;
  final Value<String> mediaId;
  final Value<int> position;
  final Value<int> rowid;
  const ProductImagesCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductImagesCompanion.insert({
    required String id,
    required String productId,
    required String mediaId,
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productId = Value(productId),
       mediaId = Value(mediaId);
  static Insertable<ProductImage> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<String>? mediaId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (mediaId != null) 'media_id': mediaId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductImagesCompanion copyWith({
    Value<String>? id,
    Value<String>? productId,
    Value<String>? mediaId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return ProductImagesCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      mediaId: mediaId ?? this.mediaId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductImagesCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('mediaId: $mediaId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ProductLinks extends Table with TableInfo<ProductLinks, ProductLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ProductLinks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES products(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _normalizedUrlMeta = const VerificationMeta(
    'normalizedUrl',
  );
  late final GeneratedColumn<String> normalizedUrl = GeneratedColumn<String>(
    'normalized_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _shopNameMeta = const VerificationMeta(
    'shopName',
  );
  late final GeneratedColumn<String> shopName = GeneratedColumn<String>(
    'shop_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (is_primary IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    url,
    normalizedUrl,
    label,
    shopName,
    isPrimary,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('normalized_url')) {
      context.handle(
        _normalizedUrlMeta,
        normalizedUrl.isAcceptableOrUnknown(
          data['normalized_url']!,
          _normalizedUrlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedUrlMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('shop_name')) {
      context.handle(
        _shopNameMeta,
        shopName.isAcceptableOrUnknown(data['shop_name']!, _shopNameMeta),
      );
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {productId, normalizedUrl},
  ];
  @override
  ProductLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductLink(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      normalizedUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_url'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      shopName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shop_name'],
      ),
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  ProductLinks createAlias(String alias) {
    return ProductLinks(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const [
    'UNIQUE(product_id, normalized_url)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ProductLink extends DataClass implements Insertable<ProductLink> {
  final String id;
  final String productId;
  final String url;
  final String normalizedUrl;
  final String? label;
  final String? shopName;
  final bool isPrimary;
  final int updatedAt;
  const ProductLink({
    required this.id,
    required this.productId,
    required this.url,
    required this.normalizedUrl,
    this.label,
    this.shopName,
    required this.isPrimary,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    map['url'] = Variable<String>(url);
    map['normalized_url'] = Variable<String>(normalizedUrl);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    if (!nullToAbsent || shopName != null) {
      map['shop_name'] = Variable<String>(shopName);
    }
    map['is_primary'] = Variable<bool>(isPrimary);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ProductLinksCompanion toCompanion(bool nullToAbsent) {
    return ProductLinksCompanion(
      id: Value(id),
      productId: Value(productId),
      url: Value(url),
      normalizedUrl: Value(normalizedUrl),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      shopName: shopName == null && nullToAbsent
          ? const Value.absent()
          : Value(shopName),
      isPrimary: Value(isPrimary),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProductLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductLink(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['product_id']),
      url: serializer.fromJson<String>(json['url']),
      normalizedUrl: serializer.fromJson<String>(json['normalized_url']),
      label: serializer.fromJson<String?>(json['label']),
      shopName: serializer.fromJson<String?>(json['shop_name']),
      isPrimary: serializer.fromJson<bool>(json['is_primary']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'product_id': serializer.toJson<String>(productId),
      'url': serializer.toJson<String>(url),
      'normalized_url': serializer.toJson<String>(normalizedUrl),
      'label': serializer.toJson<String?>(label),
      'shop_name': serializer.toJson<String?>(shopName),
      'is_primary': serializer.toJson<bool>(isPrimary),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  ProductLink copyWith({
    String? id,
    String? productId,
    String? url,
    String? normalizedUrl,
    Value<String?> label = const Value.absent(),
    Value<String?> shopName = const Value.absent(),
    bool? isPrimary,
    int? updatedAt,
  }) => ProductLink(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    url: url ?? this.url,
    normalizedUrl: normalizedUrl ?? this.normalizedUrl,
    label: label.present ? label.value : this.label,
    shopName: shopName.present ? shopName.value : this.shopName,
    isPrimary: isPrimary ?? this.isPrimary,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProductLink copyWithCompanion(ProductLinksCompanion data) {
    return ProductLink(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      url: data.url.present ? data.url.value : this.url,
      normalizedUrl: data.normalizedUrl.present
          ? data.normalizedUrl.value
          : this.normalizedUrl,
      label: data.label.present ? data.label.value : this.label,
      shopName: data.shopName.present ? data.shopName.value : this.shopName,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductLink(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('url: $url, ')
          ..write('normalizedUrl: $normalizedUrl, ')
          ..write('label: $label, ')
          ..write('shopName: $shopName, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productId,
    url,
    normalizedUrl,
    label,
    shopName,
    isPrimary,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductLink &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.url == this.url &&
          other.normalizedUrl == this.normalizedUrl &&
          other.label == this.label &&
          other.shopName == this.shopName &&
          other.isPrimary == this.isPrimary &&
          other.updatedAt == this.updatedAt);
}

class ProductLinksCompanion extends UpdateCompanion<ProductLink> {
  final Value<String> id;
  final Value<String> productId;
  final Value<String> url;
  final Value<String> normalizedUrl;
  final Value<String?> label;
  final Value<String?> shopName;
  final Value<bool> isPrimary;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ProductLinksCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.url = const Value.absent(),
    this.normalizedUrl = const Value.absent(),
    this.label = const Value.absent(),
    this.shopName = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductLinksCompanion.insert({
    required String id,
    required String productId,
    required String url,
    required String normalizedUrl,
    this.label = const Value.absent(),
    this.shopName = const Value.absent(),
    this.isPrimary = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productId = Value(productId),
       url = Value(url),
       normalizedUrl = Value(normalizedUrl),
       updatedAt = Value(updatedAt);
  static Insertable<ProductLink> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<String>? url,
    Expression<String>? normalizedUrl,
    Expression<String>? label,
    Expression<String>? shopName,
    Expression<bool>? isPrimary,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (url != null) 'url': url,
      if (normalizedUrl != null) 'normalized_url': normalizedUrl,
      if (label != null) 'label': label,
      if (shopName != null) 'shop_name': shopName,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductLinksCompanion copyWith({
    Value<String>? id,
    Value<String>? productId,
    Value<String>? url,
    Value<String>? normalizedUrl,
    Value<String?>? label,
    Value<String?>? shopName,
    Value<bool>? isPrimary,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProductLinksCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      url: url ?? this.url,
      normalizedUrl: normalizedUrl ?? this.normalizedUrl,
      label: label ?? this.label,
      shopName: shopName ?? this.shopName,
      isPrimary: isPrimary ?? this.isPrimary,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (normalizedUrl.present) {
      map['normalized_url'] = Variable<String>(normalizedUrl.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (shopName.present) {
      map['shop_name'] = Variable<String>(shopName.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductLinksCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('url: $url, ')
          ..write('normalizedUrl: $normalizedUrl, ')
          ..write('label: $label, ')
          ..write('shopName: $shopName, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class OutfitSlots extends Table with TableInfo<OutfitSlots, OutfitSlot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  OutfitSlots(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _outfitIdMeta = const VerificationMeta(
    'outfitId',
  );
  late final GeneratedColumn<String> outfitId = GeneratedColumn<String>(
    'outfit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES outfits(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES categories(id)ON DELETE SET NULL',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (position >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _isRequiredMeta = const VerificationMeta(
    'isRequired',
  );
  late final GeneratedColumn<bool> isRequired = GeneratedColumn<bool>(
    'is_required',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 1 CHECK (is_required IN (0, 1))',
    defaultValue: const CustomExpression('1'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    outfitId,
    label,
    categoryId,
    position,
    isRequired,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfit_slots';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutfitSlot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('outfit_id')) {
      context.handle(
        _outfitIdMeta,
        outfitId.isAcceptableOrUnknown(data['outfit_id']!, _outfitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outfitIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('is_required')) {
      context.handle(
        _isRequiredMeta,
        isRequired.isAcceptableOrUnknown(data['is_required']!, _isRequiredMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutfitSlot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutfitSlot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      outfitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outfit_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      isRequired: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_required'],
      )!,
    );
  }

  @override
  OutfitSlots createAlias(String alias) {
    return OutfitSlots(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class OutfitSlot extends DataClass implements Insertable<OutfitSlot> {
  final String id;
  final String outfitId;
  final String label;
  final String? categoryId;
  final int position;
  final bool isRequired;
  const OutfitSlot({
    required this.id,
    required this.outfitId,
    required this.label,
    this.categoryId,
    required this.position,
    required this.isRequired,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['outfit_id'] = Variable<String>(outfitId);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['position'] = Variable<int>(position);
    map['is_required'] = Variable<bool>(isRequired);
    return map;
  }

  OutfitSlotsCompanion toCompanion(bool nullToAbsent) {
    return OutfitSlotsCompanion(
      id: Value(id),
      outfitId: Value(outfitId),
      label: Value(label),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      position: Value(position),
      isRequired: Value(isRequired),
    );
  }

  factory OutfitSlot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutfitSlot(
      id: serializer.fromJson<String>(json['id']),
      outfitId: serializer.fromJson<String>(json['outfit_id']),
      label: serializer.fromJson<String>(json['label']),
      categoryId: serializer.fromJson<String?>(json['category_id']),
      position: serializer.fromJson<int>(json['position']),
      isRequired: serializer.fromJson<bool>(json['is_required']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'outfit_id': serializer.toJson<String>(outfitId),
      'label': serializer.toJson<String>(label),
      'category_id': serializer.toJson<String?>(categoryId),
      'position': serializer.toJson<int>(position),
      'is_required': serializer.toJson<bool>(isRequired),
    };
  }

  OutfitSlot copyWith({
    String? id,
    String? outfitId,
    String? label,
    Value<String?> categoryId = const Value.absent(),
    int? position,
    bool? isRequired,
  }) => OutfitSlot(
    id: id ?? this.id,
    outfitId: outfitId ?? this.outfitId,
    label: label ?? this.label,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    position: position ?? this.position,
    isRequired: isRequired ?? this.isRequired,
  );
  OutfitSlot copyWithCompanion(OutfitSlotsCompanion data) {
    return OutfitSlot(
      id: data.id.present ? data.id.value : this.id,
      outfitId: data.outfitId.present ? data.outfitId.value : this.outfitId,
      label: data.label.present ? data.label.value : this.label,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      position: data.position.present ? data.position.value : this.position,
      isRequired: data.isRequired.present
          ? data.isRequired.value
          : this.isRequired,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutfitSlot(')
          ..write('id: $id, ')
          ..write('outfitId: $outfitId, ')
          ..write('label: $label, ')
          ..write('categoryId: $categoryId, ')
          ..write('position: $position, ')
          ..write('isRequired: $isRequired')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, outfitId, label, categoryId, position, isRequired);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutfitSlot &&
          other.id == this.id &&
          other.outfitId == this.outfitId &&
          other.label == this.label &&
          other.categoryId == this.categoryId &&
          other.position == this.position &&
          other.isRequired == this.isRequired);
}

class OutfitSlotsCompanion extends UpdateCompanion<OutfitSlot> {
  final Value<String> id;
  final Value<String> outfitId;
  final Value<String> label;
  final Value<String?> categoryId;
  final Value<int> position;
  final Value<bool> isRequired;
  final Value<int> rowid;
  const OutfitSlotsCompanion({
    this.id = const Value.absent(),
    this.outfitId = const Value.absent(),
    this.label = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.position = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitSlotsCompanion.insert({
    required String id,
    required String outfitId,
    required String label,
    this.categoryId = const Value.absent(),
    this.position = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       outfitId = Value(outfitId),
       label = Value(label);
  static Insertable<OutfitSlot> custom({
    Expression<String>? id,
    Expression<String>? outfitId,
    Expression<String>? label,
    Expression<String>? categoryId,
    Expression<int>? position,
    Expression<bool>? isRequired,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (outfitId != null) 'outfit_id': outfitId,
      if (label != null) 'label': label,
      if (categoryId != null) 'category_id': categoryId,
      if (position != null) 'position': position,
      if (isRequired != null) 'is_required': isRequired,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitSlotsCompanion copyWith({
    Value<String>? id,
    Value<String>? outfitId,
    Value<String>? label,
    Value<String?>? categoryId,
    Value<int>? position,
    Value<bool>? isRequired,
    Value<int>? rowid,
  }) {
    return OutfitSlotsCompanion(
      id: id ?? this.id,
      outfitId: outfitId ?? this.outfitId,
      label: label ?? this.label,
      categoryId: categoryId ?? this.categoryId,
      position: position ?? this.position,
      isRequired: isRequired ?? this.isRequired,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (outfitId.present) {
      map['outfit_id'] = Variable<String>(outfitId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (isRequired.present) {
      map['is_required'] = Variable<bool>(isRequired.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitSlotsCompanion(')
          ..write('id: $id, ')
          ..write('outfitId: $outfitId, ')
          ..write('label: $label, ')
          ..write('categoryId: $categoryId, ')
          ..write('position: $position, ')
          ..write('isRequired: $isRequired, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class SlotOptions extends Table with TableInfo<SlotOptions, SlotOption> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SlotOptions(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _slotIdMeta = const VerificationMeta('slotId');
  late final GeneratedColumn<String> slotId = GeneratedColumn<String>(
    'slot_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES outfit_slots(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES products(id)ON DELETE CASCADE',
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (is_primary IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (position >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    slotId,
    productId,
    isPrimary,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'slot_options';
  @override
  VerificationContext validateIntegrity(
    Insertable<SlotOption> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('slot_id')) {
      context.handle(
        _slotIdMeta,
        slotId.isAcceptableOrUnknown(data['slot_id']!, _slotIdMeta),
      );
    } else if (isInserting) {
      context.missing(_slotIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {slotId, productId},
  ];
  @override
  SlotOption map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SlotOption(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      slotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  SlotOptions createAlias(String alias) {
    return SlotOptions(attachedDatabase, alias);
  }

  @override
  List<String> get customConstraints => const ['UNIQUE(slot_id, product_id)'];
  @override
  bool get dontWriteConstraints => true;
}

class SlotOption extends DataClass implements Insertable<SlotOption> {
  final String id;
  final String slotId;
  final String productId;
  final bool isPrimary;
  final int position;
  const SlotOption({
    required this.id,
    required this.slotId,
    required this.productId,
    required this.isPrimary,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['slot_id'] = Variable<String>(slotId);
    map['product_id'] = Variable<String>(productId);
    map['is_primary'] = Variable<bool>(isPrimary);
    map['position'] = Variable<int>(position);
    return map;
  }

  SlotOptionsCompanion toCompanion(bool nullToAbsent) {
    return SlotOptionsCompanion(
      id: Value(id),
      slotId: Value(slotId),
      productId: Value(productId),
      isPrimary: Value(isPrimary),
      position: Value(position),
    );
  }

  factory SlotOption.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SlotOption(
      id: serializer.fromJson<String>(json['id']),
      slotId: serializer.fromJson<String>(json['slot_id']),
      productId: serializer.fromJson<String>(json['product_id']),
      isPrimary: serializer.fromJson<bool>(json['is_primary']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'slot_id': serializer.toJson<String>(slotId),
      'product_id': serializer.toJson<String>(productId),
      'is_primary': serializer.toJson<bool>(isPrimary),
      'position': serializer.toJson<int>(position),
    };
  }

  SlotOption copyWith({
    String? id,
    String? slotId,
    String? productId,
    bool? isPrimary,
    int? position,
  }) => SlotOption(
    id: id ?? this.id,
    slotId: slotId ?? this.slotId,
    productId: productId ?? this.productId,
    isPrimary: isPrimary ?? this.isPrimary,
    position: position ?? this.position,
  );
  SlotOption copyWithCompanion(SlotOptionsCompanion data) {
    return SlotOption(
      id: data.id.present ? data.id.value : this.id,
      slotId: data.slotId.present ? data.slotId.value : this.slotId,
      productId: data.productId.present ? data.productId.value : this.productId,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SlotOption(')
          ..write('id: $id, ')
          ..write('slotId: $slotId, ')
          ..write('productId: $productId, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, slotId, productId, isPrimary, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SlotOption &&
          other.id == this.id &&
          other.slotId == this.slotId &&
          other.productId == this.productId &&
          other.isPrimary == this.isPrimary &&
          other.position == this.position);
}

class SlotOptionsCompanion extends UpdateCompanion<SlotOption> {
  final Value<String> id;
  final Value<String> slotId;
  final Value<String> productId;
  final Value<bool> isPrimary;
  final Value<int> position;
  final Value<int> rowid;
  const SlotOptionsCompanion({
    this.id = const Value.absent(),
    this.slotId = const Value.absent(),
    this.productId = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SlotOptionsCompanion.insert({
    required String id,
    required String slotId,
    required String productId,
    this.isPrimary = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       slotId = Value(slotId),
       productId = Value(productId);
  static Insertable<SlotOption> custom({
    Expression<String>? id,
    Expression<String>? slotId,
    Expression<String>? productId,
    Expression<bool>? isPrimary,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slotId != null) 'slot_id': slotId,
      if (productId != null) 'product_id': productId,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SlotOptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? slotId,
    Value<String>? productId,
    Value<bool>? isPrimary,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return SlotOptionsCompanion(
      id: id ?? this.id,
      slotId: slotId ?? this.slotId,
      productId: productId ?? this.productId,
      isPrimary: isPrimary ?? this.isPrimary,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (slotId.present) {
      map['slot_id'] = Variable<String>(slotId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SlotOptionsCompanion(')
          ..write('id: $id, ')
          ..write('slotId: $slotId, ')
          ..write('productId: $productId, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class AppSettings extends Table with TableInfo<AppSettings, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AppSettings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [key, valueJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      )!,
    );
  }

  @override
  AppSettings createAlias(String alias) {
    return AppSettings(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String valueJson;
  const AppSetting({required this.key, required this.valueJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), valueJson: Value(valueJson));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['value_json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value_json': serializer.toJson<String>(valueJson),
    };
  }

  AppSetting copyWith({String? key, String? valueJson}) =>
      AppSetting(key: key ?? this.key, valueJson: valueJson ?? this.valueJson);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.valueJson == this.valueJson);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String valueJson,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? valueJson,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class DatasetMeta extends Table with TableInfo<DatasetMeta, DatasetMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DatasetMeta(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (id = 1)',
  );
  static const VerificationMeta _dataRevisionMeta = const VerificationMeta(
    'dataRevision',
  );
  late final GeneratedColumn<int> dataRevision = GeneratedColumn<int>(
    'data_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (data_revision >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0',
    defaultValue: const CustomExpression('0'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, dataRevision, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dataset_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<DatasetMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('data_revision')) {
      context.handle(
        _dataRevisionMeta,
        dataRevision.isAcceptableOrUnknown(
          data['data_revision']!,
          _dataRevisionMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DatasetMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DatasetMetaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dataRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}data_revision'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  DatasetMeta createAlias(String alias) {
    return DatasetMeta(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class DatasetMetaData extends DataClass implements Insertable<DatasetMetaData> {
  final int id;
  final int dataRevision;
  final int updatedAt;
  const DatasetMetaData({
    required this.id,
    required this.dataRevision,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['data_revision'] = Variable<int>(dataRevision);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DatasetMetaCompanion toCompanion(bool nullToAbsent) {
    return DatasetMetaCompanion(
      id: Value(id),
      dataRevision: Value(dataRevision),
      updatedAt: Value(updatedAt),
    );
  }

  factory DatasetMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DatasetMetaData(
      id: serializer.fromJson<int>(json['id']),
      dataRevision: serializer.fromJson<int>(json['data_revision']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'data_revision': serializer.toJson<int>(dataRevision),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  DatasetMetaData copyWith({int? id, int? dataRevision, int? updatedAt}) =>
      DatasetMetaData(
        id: id ?? this.id,
        dataRevision: dataRevision ?? this.dataRevision,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  DatasetMetaData copyWithCompanion(DatasetMetaCompanion data) {
    return DatasetMetaData(
      id: data.id.present ? data.id.value : this.id,
      dataRevision: data.dataRevision.present
          ? data.dataRevision.value
          : this.dataRevision,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DatasetMetaData(')
          ..write('id: $id, ')
          ..write('dataRevision: $dataRevision, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, dataRevision, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DatasetMetaData &&
          other.id == this.id &&
          other.dataRevision == this.dataRevision &&
          other.updatedAt == this.updatedAt);
}

class DatasetMetaCompanion extends UpdateCompanion<DatasetMetaData> {
  final Value<int> id;
  final Value<int> dataRevision;
  final Value<int> updatedAt;
  const DatasetMetaCompanion({
    this.id = const Value.absent(),
    this.dataRevision = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DatasetMetaCompanion.insert({
    this.id = const Value.absent(),
    this.dataRevision = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<DatasetMetaData> custom({
    Expression<int>? id,
    Expression<int>? dataRevision,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dataRevision != null) 'data_revision': dataRevision,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DatasetMetaCompanion copyWith({
    Value<int>? id,
    Value<int>? dataRevision,
    Value<int>? updatedAt,
  }) {
    return DatasetMetaCompanion(
      id: id ?? this.id,
      dataRevision: dataRevision ?? this.dataRevision,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dataRevision.present) {
      map['data_revision'] = Variable<int>(dataRevision.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DatasetMetaCompanion(')
          ..write('id: $id, ')
          ..write('dataRevision: $dataRevision, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final Categories categories = Categories(this);
  late final MediaAssets mediaAssets = MediaAssets(this);
  late final Outfits outfits = Outfits(this);
  late final OutfitImages outfitImages = OutfitImages(this);
  late final Products products = Products(this);
  late final ProductImages productImages = ProductImages(this);
  late final ProductLinks productLinks = ProductLinks(this);
  late final OutfitSlots outfitSlots = OutfitSlots(this);
  late final SlotOptions slotOptions = SlotOptions(this);
  late final AppSettings appSettings = AppSettings(this);
  late final DatasetMeta datasetMeta = DatasetMeta(this);
  late final Index uqSlotOptionsPrimary = Index(
    'uq_slot_options_primary',
    'CREATE UNIQUE INDEX uq_slot_options_primary ON slot_options (slot_id) WHERE is_primary = 1',
  );
  late final Index uqProductLinksPrimary = Index(
    'uq_product_links_primary',
    'CREATE UNIQUE INDEX uq_product_links_primary ON product_links (product_id) WHERE is_primary = 1',
  );
  late final Index idxProductsStatus = Index(
    'idx_products_status',
    'CREATE INDEX idx_products_status ON products (purchase_status, is_archived, updated_at)',
  );
  late final Index idxProductsCategory = Index(
    'idx_products_category',
    'CREATE INDEX idx_products_category ON products (category_id)',
  );
  late final Index idxOutfitsUpdated = Index(
    'idx_outfits_updated',
    'CREATE INDEX idx_outfits_updated ON outfits (updated_at)',
  );
  late final Index idxSlotOptionsProduct = Index(
    'idx_slot_options_product',
    'CREATE INDEX idx_slot_options_product ON slot_options (product_id)',
  );
  late final Index idxOutfitSlotsOutfit = Index(
    'idx_outfit_slots_outfit',
    'CREATE INDEX idx_outfit_slots_outfit ON outfit_slots (outfit_id, position)',
  );
  late final Index idxOutfitSlotsCategory = Index(
    'idx_outfit_slots_category',
    'CREATE INDEX idx_outfit_slots_category ON outfit_slots (category_id)',
  );
  late final Index idxProductLinksUrl = Index(
    'idx_product_links_url',
    'CREATE INDEX idx_product_links_url ON product_links (normalized_url)',
  );
  late final Index idxOutfitImagesMedia = Index(
    'idx_outfit_images_media',
    'CREATE INDEX idx_outfit_images_media ON outfit_images (media_id)',
  );
  late final Index idxProductImagesMedia = Index(
    'idx_product_images_media',
    'CREATE INDEX idx_product_images_media ON product_images (media_id)',
  );
  late final Trigger trgOutfitsAi = Trigger(
    'CREATE TRIGGER trg_outfits_ai AFTER INSERT ON outfits BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_outfits_ai',
  );
  late final Trigger trgOutfitsAu = Trigger(
    'CREATE TRIGGER trg_outfits_au AFTER UPDATE ON outfits BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_outfits_au',
  );
  late final Trigger trgOutfitsAd = Trigger(
    'CREATE TRIGGER trg_outfits_ad AFTER DELETE ON outfits BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_outfits_ad',
  );
  late final Trigger trgProductsAi = Trigger(
    'CREATE TRIGGER trg_products_ai AFTER INSERT ON products BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_products_ai',
  );
  late final Trigger trgProductsAu = Trigger(
    'CREATE TRIGGER trg_products_au AFTER UPDATE ON products BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_products_au',
  );
  late final Trigger trgProductsAd = Trigger(
    'CREATE TRIGGER trg_products_ad AFTER DELETE ON products BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_products_ad',
  );
  late final Trigger trgMediaAssetsAi = Trigger(
    'CREATE TRIGGER trg_media_assets_ai AFTER INSERT ON media_assets BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_media_assets_ai',
  );
  late final Trigger trgMediaAssetsAu = Trigger(
    'CREATE TRIGGER trg_media_assets_au AFTER UPDATE ON media_assets BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_media_assets_au',
  );
  late final Trigger trgMediaAssetsAd = Trigger(
    'CREATE TRIGGER trg_media_assets_ad AFTER DELETE ON media_assets BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_media_assets_ad',
  );
  late final Trigger trgOutfitImagesAi = Trigger(
    'CREATE TRIGGER trg_outfit_images_ai AFTER INSERT ON outfit_images BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_outfit_images_ai',
  );
  late final Trigger trgOutfitImagesAu = Trigger(
    'CREATE TRIGGER trg_outfit_images_au AFTER UPDATE ON outfit_images BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_outfit_images_au',
  );
  late final Trigger trgOutfitImagesAd = Trigger(
    'CREATE TRIGGER trg_outfit_images_ad AFTER DELETE ON outfit_images BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_outfit_images_ad',
  );
  late final Trigger trgProductImagesAi = Trigger(
    'CREATE TRIGGER trg_product_images_ai AFTER INSERT ON product_images BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_product_images_ai',
  );
  late final Trigger trgProductImagesAu = Trigger(
    'CREATE TRIGGER trg_product_images_au AFTER UPDATE ON product_images BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_product_images_au',
  );
  late final Trigger trgProductImagesAd = Trigger(
    'CREATE TRIGGER trg_product_images_ad AFTER DELETE ON product_images BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_product_images_ad',
  );
  late final Trigger trgProductLinksAi = Trigger(
    'CREATE TRIGGER trg_product_links_ai AFTER INSERT ON product_links BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_product_links_ai',
  );
  late final Trigger trgProductLinksAu = Trigger(
    'CREATE TRIGGER trg_product_links_au AFTER UPDATE ON product_links BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_product_links_au',
  );
  late final Trigger trgProductLinksAd = Trigger(
    'CREATE TRIGGER trg_product_links_ad AFTER DELETE ON product_links BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_product_links_ad',
  );
  late final Trigger trgOutfitSlotsAi = Trigger(
    'CREATE TRIGGER trg_outfit_slots_ai AFTER INSERT ON outfit_slots BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_outfit_slots_ai',
  );
  late final Trigger trgOutfitSlotsAu = Trigger(
    'CREATE TRIGGER trg_outfit_slots_au AFTER UPDATE ON outfit_slots BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_outfit_slots_au',
  );
  late final Trigger trgOutfitSlotsAd = Trigger(
    'CREATE TRIGGER trg_outfit_slots_ad AFTER DELETE ON outfit_slots BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_outfit_slots_ad',
  );
  late final Trigger trgSlotOptionsAi = Trigger(
    'CREATE TRIGGER trg_slot_options_ai AFTER INSERT ON slot_options BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_slot_options_ai',
  );
  late final Trigger trgSlotOptionsAu = Trigger(
    'CREATE TRIGGER trg_slot_options_au AFTER UPDATE ON slot_options BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_slot_options_au',
  );
  late final Trigger trgSlotOptionsAd = Trigger(
    'CREATE TRIGGER trg_slot_options_ad AFTER DELETE ON slot_options BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_slot_options_ad',
  );
  late final Trigger trgCategoriesAi = Trigger(
    'CREATE TRIGGER trg_categories_ai AFTER INSERT ON categories BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_categories_ai',
  );
  late final Trigger trgCategoriesAu = Trigger(
    'CREATE TRIGGER trg_categories_au AFTER UPDATE ON categories BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_categories_au',
  );
  late final Trigger trgCategoriesAd = Trigger(
    'CREATE TRIGGER trg_categories_ad AFTER DELETE ON categories BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_categories_ad',
  );
  late final Trigger trgAppSettingsAi = Trigger(
    'CREATE TRIGGER trg_app_settings_ai AFTER INSERT ON app_settings BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_app_settings_ai',
  );
  late final Trigger trgAppSettingsAu = Trigger(
    'CREATE TRIGGER trg_app_settings_au AFTER UPDATE ON app_settings BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_app_settings_au',
  );
  late final Trigger trgAppSettingsAd = Trigger(
    'CREATE TRIGGER trg_app_settings_ad AFTER DELETE ON app_settings BEGIN UPDATE dataset_meta SET data_revision = data_revision + 1, updated_at = CAST(strftime(\'%s\', \'now\') AS INTEGER) * 1000 WHERE id = 1;END',
    'trg_app_settings_ad',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    categories,
    mediaAssets,
    outfits,
    outfitImages,
    products,
    productImages,
    productLinks,
    outfitSlots,
    slotOptions,
    appSettings,
    datasetMeta,
    uqSlotOptionsPrimary,
    uqProductLinksPrimary,
    idxProductsStatus,
    idxProductsCategory,
    idxOutfitsUpdated,
    idxSlotOptionsProduct,
    idxOutfitSlotsOutfit,
    idxOutfitSlotsCategory,
    idxProductLinksUrl,
    idxOutfitImagesMedia,
    idxProductImagesMedia,
    trgOutfitsAi,
    trgOutfitsAu,
    trgOutfitsAd,
    trgProductsAi,
    trgProductsAu,
    trgProductsAd,
    trgMediaAssetsAi,
    trgMediaAssetsAu,
    trgMediaAssetsAd,
    trgOutfitImagesAi,
    trgOutfitImagesAu,
    trgOutfitImagesAd,
    trgProductImagesAi,
    trgProductImagesAu,
    trgProductImagesAd,
    trgProductLinksAi,
    trgProductLinksAu,
    trgProductLinksAd,
    trgOutfitSlotsAi,
    trgOutfitSlotsAu,
    trgOutfitSlotsAd,
    trgSlotOptionsAi,
    trgSlotOptionsAu,
    trgSlotOptionsAd,
    trgCategoriesAi,
    trgCategoriesAu,
    trgCategoriesAd,
    trgAppSettingsAi,
    trgAppSettingsAu,
    trgAppSettingsAd,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('outfit_images', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('products', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('product_images', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('product_links', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('outfit_slots', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('outfit_slots', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfit_slots',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('slot_options', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('slot_options', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfits',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfits',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_assets',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_assets',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_assets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfit_images',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfit_images',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfit_images',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'product_images',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'product_images',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'product_images',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'product_links',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'product_links',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'product_links',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfit_slots',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfit_slots',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfit_slots',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'slot_options',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'slot_options',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'slot_options',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'categories',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'app_settings',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'app_settings',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'app_settings',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('dataset_meta', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $CategoriesCreateCompanionBuilder =
    CategoriesCompanion Function({
      required String id,
      required String name,
      Value<int> sortOrder,
      Value<bool> archived,
      Value<int> rowid,
    });
typedef $CategoriesUpdateCompanionBuilder =
    CategoriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> sortOrder,
      Value<bool> archived,
      Value<int> rowid,
    });

final class $CategoriesReferences
    extends BaseReferences<_$AppDatabase, Categories, Category> {
  $CategoriesReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Products, List<Product>> _productsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.products,
    aliasName: 'categories__id__products__category_id',
  );

  $ProductsProcessedTableManager get productsRefs {
    final manager = $ProductsTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<OutfitSlots, List<OutfitSlot>>
  _outfitSlotsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outfitSlots,
    aliasName: 'categories__id__outfit_slots__category_id',
  );

  $OutfitSlotsProcessedTableManager get outfitSlotsRefs {
    final manager = $OutfitSlotsTableManager(
      $_db,
      $_db.outfitSlots,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outfitSlotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $CategoriesFilterComposer extends Composer<_$AppDatabase, Categories> {
  $CategoriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> productsRefs(
    Expression<bool> Function($ProductsFilterComposer f) f,
  ) {
    final $ProductsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outfitSlotsRefs(
    Expression<bool> Function($OutfitSlotsFilterComposer f) f,
  ) {
    final $OutfitSlotsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitSlots,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitSlotsFilterComposer(
            $db: $db,
            $table: $db.outfitSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CategoriesOrderingComposer extends Composer<_$AppDatabase, Categories> {
  $CategoriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CategoriesAnnotationComposer
    extends Composer<_$AppDatabase, Categories> {
  $CategoriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  Expression<T> productsRefs<T extends Object>(
    Expression<T> Function($ProductsAnnotationComposer a) f,
  ) {
    final $ProductsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outfitSlotsRefs<T extends Object>(
    Expression<T> Function($OutfitSlotsAnnotationComposer a) f,
  ) {
    final $OutfitSlotsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitSlots,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitSlotsAnnotationComposer(
            $db: $db,
            $table: $db.outfitSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CategoriesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Categories,
          Category,
          $CategoriesFilterComposer,
          $CategoriesOrderingComposer,
          $CategoriesAnnotationComposer,
          $CategoriesCreateCompanionBuilder,
          $CategoriesUpdateCompanionBuilder,
          (Category, $CategoriesReferences),
          Category,
          PrefetchHooks Function({bool productsRefs, bool outfitSlotsRefs})
        > {
  $CategoriesTableManager(_$AppDatabase db, Categories table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CategoriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CategoriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CategoriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                sortOrder: sortOrder,
                archived: archived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                sortOrder: sortOrder,
                archived: archived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $CategoriesReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({productsRefs = false, outfitSlotsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (productsRefs) db.products,
                    if (outfitSlotsRefs) db.outfitSlots,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (productsRefs)
                        await $_getPrefetchedData<
                          Category,
                          Categories,
                          Product
                        >(
                          currentTable: table,
                          referencedTable: $CategoriesReferences
                              ._productsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CategoriesReferences(db, table, p0).productsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (outfitSlotsRefs)
                        await $_getPrefetchedData<
                          Category,
                          Categories,
                          OutfitSlot
                        >(
                          currentTable: table,
                          referencedTable: $CategoriesReferences
                              ._outfitSlotsRefsTable(db),
                          managerFromTypedResult: (p0) => $CategoriesReferences(
                            db,
                            table,
                            p0,
                          ).outfitSlotsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $CategoriesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Categories,
      Category,
      $CategoriesFilterComposer,
      $CategoriesOrderingComposer,
      $CategoriesAnnotationComposer,
      $CategoriesCreateCompanionBuilder,
      $CategoriesUpdateCompanionBuilder,
      (Category, $CategoriesReferences),
      Category,
      PrefetchHooks Function({bool productsRefs, bool outfitSlotsRefs})
    >;
typedef $MediaAssetsCreateCompanionBuilder =
    MediaAssetsCompanion Function({
      required String id,
      required String relativePath,
      required String mime,
      required int byteSize,
      required String sha256,
      required int width,
      required int height,
      required int createdAt,
      Value<int> rowid,
    });
typedef $MediaAssetsUpdateCompanionBuilder =
    MediaAssetsCompanion Function({
      Value<String> id,
      Value<String> relativePath,
      Value<String> mime,
      Value<int> byteSize,
      Value<String> sha256,
      Value<int> width,
      Value<int> height,
      Value<int> createdAt,
      Value<int> rowid,
    });

final class $MediaAssetsReferences
    extends BaseReferences<_$AppDatabase, MediaAssets, MediaAsset> {
  $MediaAssetsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<OutfitImages, List<OutfitImage>>
  _outfitImagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outfitImages,
    aliasName: 'media_assets__id__outfit_images__media_id',
  );

  $OutfitImagesProcessedTableManager get outfitImagesRefs {
    final manager = $OutfitImagesTableManager(
      $_db,
      $_db.outfitImages,
    ).filter((f) => f.mediaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outfitImagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<ProductImages, List<ProductImage>>
  _productImagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productImages,
    aliasName: 'media_assets__id__product_images__media_id',
  );

  $ProductImagesProcessedTableManager get productImagesRefs {
    final manager = $ProductImagesTableManager(
      $_db,
      $_db.productImages,
    ).filter((f) => f.mediaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productImagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $MediaAssetsFilterComposer extends Composer<_$AppDatabase, MediaAssets> {
  $MediaAssetsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> outfitImagesRefs(
    Expression<bool> Function($OutfitImagesFilterComposer f) f,
  ) {
    final $OutfitImagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitImages,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitImagesFilterComposer(
            $db: $db,
            $table: $db.outfitImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> productImagesRefs(
    Expression<bool> Function($ProductImagesFilterComposer f) f,
  ) {
    final $ProductImagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productImages,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductImagesFilterComposer(
            $db: $db,
            $table: $db.productImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $MediaAssetsOrderingComposer
    extends Composer<_$AppDatabase, MediaAssets> {
  $MediaAssetsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MediaAssetsAnnotationComposer
    extends Composer<_$AppDatabase, MediaAssets> {
  $MediaAssetsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> outfitImagesRefs<T extends Object>(
    Expression<T> Function($OutfitImagesAnnotationComposer a) f,
  ) {
    final $OutfitImagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitImages,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitImagesAnnotationComposer(
            $db: $db,
            $table: $db.outfitImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> productImagesRefs<T extends Object>(
    Expression<T> Function($ProductImagesAnnotationComposer a) f,
  ) {
    final $ProductImagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productImages,
      getReferencedColumn: (t) => t.mediaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductImagesAnnotationComposer(
            $db: $db,
            $table: $db.productImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $MediaAssetsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          MediaAssets,
          MediaAsset,
          $MediaAssetsFilterComposer,
          $MediaAssetsOrderingComposer,
          $MediaAssetsAnnotationComposer,
          $MediaAssetsCreateCompanionBuilder,
          $MediaAssetsUpdateCompanionBuilder,
          (MediaAsset, $MediaAssetsReferences),
          MediaAsset,
          PrefetchHooks Function({
            bool outfitImagesRefs,
            bool productImagesRefs,
          })
        > {
  $MediaAssetsTableManager(_$AppDatabase db, MediaAssets table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MediaAssetsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MediaAssetsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MediaAssetsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<String> mime = const Value.absent(),
                Value<int> byteSize = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaAssetsCompanion(
                id: id,
                relativePath: relativePath,
                mime: mime,
                byteSize: byteSize,
                sha256: sha256,
                width: width,
                height: height,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String relativePath,
                required String mime,
                required int byteSize,
                required String sha256,
                required int width,
                required int height,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MediaAssetsCompanion.insert(
                id: id,
                relativePath: relativePath,
                mime: mime,
                byteSize: byteSize,
                sha256: sha256,
                width: width,
                height: height,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $MediaAssetsReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({outfitImagesRefs = false, productImagesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (outfitImagesRefs) db.outfitImages,
                    if (productImagesRefs) db.productImages,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (outfitImagesRefs)
                        await $_getPrefetchedData<
                          MediaAsset,
                          MediaAssets,
                          OutfitImage
                        >(
                          currentTable: table,
                          referencedTable: $MediaAssetsReferences
                              ._outfitImagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $MediaAssetsReferences(
                                db,
                                table,
                                p0,
                              ).outfitImagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.mediaId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (productImagesRefs)
                        await $_getPrefetchedData<
                          MediaAsset,
                          MediaAssets,
                          ProductImage
                        >(
                          currentTable: table,
                          referencedTable: $MediaAssetsReferences
                              ._productImagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $MediaAssetsReferences(
                                db,
                                table,
                                p0,
                              ).productImagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.mediaId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $MediaAssetsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      MediaAssets,
      MediaAsset,
      $MediaAssetsFilterComposer,
      $MediaAssetsOrderingComposer,
      $MediaAssetsAnnotationComposer,
      $MediaAssetsCreateCompanionBuilder,
      $MediaAssetsUpdateCompanionBuilder,
      (MediaAsset, $MediaAssetsReferences),
      MediaAsset,
      PrefetchHooks Function({bool outfitImagesRefs, bool productImagesRefs})
    >;
typedef $OutfitsCreateCompanionBuilder =
    OutfitsCompanion Function({
      required String id,
      required String title,
      required String searchKey,
      Value<String?> notes,
      Value<String?> sourceUrl,
      Value<bool> favorite,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $OutfitsUpdateCompanionBuilder =
    OutfitsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> searchKey,
      Value<String?> notes,
      Value<String?> sourceUrl,
      Value<bool> favorite,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $OutfitsReferences
    extends BaseReferences<_$AppDatabase, Outfits, Outfit> {
  $OutfitsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<OutfitImages, List<OutfitImage>>
  _outfitImagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outfitImages,
    aliasName: 'outfits__id__outfit_images__outfit_id',
  );

  $OutfitImagesProcessedTableManager get outfitImagesRefs {
    final manager = $OutfitImagesTableManager(
      $_db,
      $_db.outfitImages,
    ).filter((f) => f.outfitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outfitImagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<OutfitSlots, List<OutfitSlot>>
  _outfitSlotsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outfitSlots,
    aliasName: 'outfits__id__outfit_slots__outfit_id',
  );

  $OutfitSlotsProcessedTableManager get outfitSlotsRefs {
    final manager = $OutfitSlotsTableManager(
      $_db,
      $_db.outfitSlots,
    ).filter((f) => f.outfitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outfitSlotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $OutfitsFilterComposer extends Composer<_$AppDatabase, Outfits> {
  $OutfitsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchKey => $composableBuilder(
    column: $table.searchKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> outfitImagesRefs(
    Expression<bool> Function($OutfitImagesFilterComposer f) f,
  ) {
    final $OutfitImagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitImages,
      getReferencedColumn: (t) => t.outfitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitImagesFilterComposer(
            $db: $db,
            $table: $db.outfitImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outfitSlotsRefs(
    Expression<bool> Function($OutfitSlotsFilterComposer f) f,
  ) {
    final $OutfitSlotsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitSlots,
      getReferencedColumn: (t) => t.outfitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitSlotsFilterComposer(
            $db: $db,
            $table: $db.outfitSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $OutfitsOrderingComposer extends Composer<_$AppDatabase, Outfits> {
  $OutfitsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchKey => $composableBuilder(
    column: $table.searchKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $OutfitsAnnotationComposer extends Composer<_$AppDatabase, Outfits> {
  $OutfitsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get searchKey =>
      $composableBuilder(column: $table.searchKey, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> outfitImagesRefs<T extends Object>(
    Expression<T> Function($OutfitImagesAnnotationComposer a) f,
  ) {
    final $OutfitImagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitImages,
      getReferencedColumn: (t) => t.outfitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitImagesAnnotationComposer(
            $db: $db,
            $table: $db.outfitImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outfitSlotsRefs<T extends Object>(
    Expression<T> Function($OutfitSlotsAnnotationComposer a) f,
  ) {
    final $OutfitSlotsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitSlots,
      getReferencedColumn: (t) => t.outfitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitSlotsAnnotationComposer(
            $db: $db,
            $table: $db.outfitSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $OutfitsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Outfits,
          Outfit,
          $OutfitsFilterComposer,
          $OutfitsOrderingComposer,
          $OutfitsAnnotationComposer,
          $OutfitsCreateCompanionBuilder,
          $OutfitsUpdateCompanionBuilder,
          (Outfit, $OutfitsReferences),
          Outfit,
          PrefetchHooks Function({bool outfitImagesRefs, bool outfitSlotsRefs})
        > {
  $OutfitsTableManager(_$AppDatabase db, Outfits table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OutfitsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OutfitsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OutfitsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> searchKey = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitsCompanion(
                id: id,
                title: title,
                searchKey: searchKey,
                notes: notes,
                sourceUrl: sourceUrl,
                favorite: favorite,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String searchKey,
                Value<String?> notes = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OutfitsCompanion.insert(
                id: id,
                title: title,
                searchKey: searchKey,
                notes: notes,
                sourceUrl: sourceUrl,
                favorite: favorite,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable(table), $OutfitsReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({outfitImagesRefs = false, outfitSlotsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (outfitImagesRefs) db.outfitImages,
                    if (outfitSlotsRefs) db.outfitSlots,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (outfitImagesRefs)
                        await $_getPrefetchedData<Outfit, Outfits, OutfitImage>(
                          currentTable: table,
                          referencedTable: $OutfitsReferences
                              ._outfitImagesRefsTable(db),
                          managerFromTypedResult: (p0) => $OutfitsReferences(
                            db,
                            table,
                            p0,
                          ).outfitImagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.outfitId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (outfitSlotsRefs)
                        await $_getPrefetchedData<Outfit, Outfits, OutfitSlot>(
                          currentTable: table,
                          referencedTable: $OutfitsReferences
                              ._outfitSlotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OutfitsReferences(db, table, p0).outfitSlotsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.outfitId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $OutfitsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Outfits,
      Outfit,
      $OutfitsFilterComposer,
      $OutfitsOrderingComposer,
      $OutfitsAnnotationComposer,
      $OutfitsCreateCompanionBuilder,
      $OutfitsUpdateCompanionBuilder,
      (Outfit, $OutfitsReferences),
      Outfit,
      PrefetchHooks Function({bool outfitImagesRefs, bool outfitSlotsRefs})
    >;
typedef $OutfitImagesCreateCompanionBuilder =
    OutfitImagesCompanion Function({
      required String id,
      required String outfitId,
      required String mediaId,
      Value<int> position,
      Value<int> rowid,
    });
typedef $OutfitImagesUpdateCompanionBuilder =
    OutfitImagesCompanion Function({
      Value<String> id,
      Value<String> outfitId,
      Value<String> mediaId,
      Value<int> position,
      Value<int> rowid,
    });

final class $OutfitImagesReferences
    extends BaseReferences<_$AppDatabase, OutfitImages, OutfitImage> {
  $OutfitImagesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Outfits _outfitIdTable(_$AppDatabase db) =>
      db.outfits.createAlias('outfit_images__outfit_id__outfits__id');

  $OutfitsProcessedTableManager get outfitId {
    final $_column = $_itemColumn<String>('outfit_id')!;

    final manager = $OutfitsTableManager(
      $_db,
      $_db.outfits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_outfitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MediaAssets _mediaIdTable(_$AppDatabase db) =>
      db.mediaAssets.createAlias('outfit_images__media_id__media_assets__id');

  $MediaAssetsProcessedTableManager get mediaId {
    final $_column = $_itemColumn<String>('media_id')!;

    final manager = $MediaAssetsTableManager(
      $_db,
      $_db.mediaAssets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $OutfitImagesFilterComposer
    extends Composer<_$AppDatabase, OutfitImages> {
  $OutfitImagesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $OutfitsFilterComposer get outfitId {
    final $OutfitsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitsFilterComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MediaAssetsFilterComposer get mediaId {
    final $MediaAssetsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MediaAssetsFilterComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OutfitImagesOrderingComposer
    extends Composer<_$AppDatabase, OutfitImages> {
  $OutfitImagesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $OutfitsOrderingComposer get outfitId {
    final $OutfitsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitsOrderingComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MediaAssetsOrderingComposer get mediaId {
    final $MediaAssetsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MediaAssetsOrderingComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OutfitImagesAnnotationComposer
    extends Composer<_$AppDatabase, OutfitImages> {
  $OutfitImagesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $OutfitsAnnotationComposer get outfitId {
    final $OutfitsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitsAnnotationComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MediaAssetsAnnotationComposer get mediaId {
    final $MediaAssetsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MediaAssetsAnnotationComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OutfitImagesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          OutfitImages,
          OutfitImage,
          $OutfitImagesFilterComposer,
          $OutfitImagesOrderingComposer,
          $OutfitImagesAnnotationComposer,
          $OutfitImagesCreateCompanionBuilder,
          $OutfitImagesUpdateCompanionBuilder,
          (OutfitImage, $OutfitImagesReferences),
          OutfitImage,
          PrefetchHooks Function({bool outfitId, bool mediaId})
        > {
  $OutfitImagesTableManager(_$AppDatabase db, OutfitImages table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OutfitImagesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OutfitImagesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OutfitImagesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> outfitId = const Value.absent(),
                Value<String> mediaId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitImagesCompanion(
                id: id,
                outfitId: outfitId,
                mediaId: mediaId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String outfitId,
                required String mediaId,
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitImagesCompanion.insert(
                id: id,
                outfitId: outfitId,
                mediaId: mediaId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $OutfitImagesReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({outfitId = false, mediaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (outfitId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.outfitId,
                                referencedTable: $OutfitImagesReferences
                                    ._outfitIdTable(db),
                                referencedColumn: $OutfitImagesReferences
                                    ._outfitIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (mediaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.mediaId,
                                referencedTable: $OutfitImagesReferences
                                    ._mediaIdTable(db),
                                referencedColumn: $OutfitImagesReferences
                                    ._mediaIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $OutfitImagesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      OutfitImages,
      OutfitImage,
      $OutfitImagesFilterComposer,
      $OutfitImagesOrderingComposer,
      $OutfitImagesAnnotationComposer,
      $OutfitImagesCreateCompanionBuilder,
      $OutfitImagesUpdateCompanionBuilder,
      (OutfitImage, $OutfitImagesReferences),
      OutfitImage,
      PrefetchHooks Function({bool outfitId, bool mediaId})
    >;
typedef $ProductsCreateCompanionBuilder =
    ProductsCompanion Function({
      required String id,
      required String title,
      required String searchKey,
      Value<String?> categoryId,
      Value<String> purchaseStatus,
      Value<bool> isArchived,
      Value<int?> referencePriceVnd,
      Value<int?> purchasePriceVnd,
      Value<String?> color,
      Value<String?> sizeLabel,
      Value<String?> brand,
      Value<String?> shopName,
      Value<String?> notes,
      required int createdAt,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $ProductsUpdateCompanionBuilder =
    ProductsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> searchKey,
      Value<String?> categoryId,
      Value<String> purchaseStatus,
      Value<bool> isArchived,
      Value<int?> referencePriceVnd,
      Value<int?> purchasePriceVnd,
      Value<String?> color,
      Value<String?> sizeLabel,
      Value<String?> brand,
      Value<String?> shopName,
      Value<String?> notes,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $ProductsReferences
    extends BaseReferences<_$AppDatabase, Products, Product> {
  $ProductsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Categories _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('products__category_id__categories__id');

  $CategoriesProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $CategoriesTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<ProductImages, List<ProductImage>>
  _productImagesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productImages,
    aliasName: 'products__id__product_images__product_id',
  );

  $ProductImagesProcessedTableManager get productImagesRefs {
    final manager = $ProductImagesTableManager(
      $_db,
      $_db.productImages,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productImagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<ProductLinks, List<ProductLink>>
  _productLinksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productLinks,
    aliasName: 'products__id__product_links__product_id',
  );

  $ProductLinksProcessedTableManager get productLinksRefs {
    final manager = $ProductLinksTableManager(
      $_db,
      $_db.productLinks,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productLinksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<SlotOptions, List<SlotOption>>
  _slotOptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.slotOptions,
    aliasName: 'products__id__slot_options__product_id',
  );

  $SlotOptionsProcessedTableManager get slotOptionsRefs {
    final manager = $SlotOptionsTableManager(
      $_db,
      $_db.slotOptions,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_slotOptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $ProductsFilterComposer extends Composer<_$AppDatabase, Products> {
  $ProductsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchKey => $composableBuilder(
    column: $table.searchKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purchaseStatus => $composableBuilder(
    column: $table.purchaseStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get referencePriceVnd => $composableBuilder(
    column: $table.referencePriceVnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purchasePriceVnd => $composableBuilder(
    column: $table.purchasePriceVnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sizeLabel => $composableBuilder(
    column: $table.sizeLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $CategoriesFilterComposer get categoryId {
    final $CategoriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> productImagesRefs(
    Expression<bool> Function($ProductImagesFilterComposer f) f,
  ) {
    final $ProductImagesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productImages,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductImagesFilterComposer(
            $db: $db,
            $table: $db.productImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> productLinksRefs(
    Expression<bool> Function($ProductLinksFilterComposer f) f,
  ) {
    final $ProductLinksFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productLinks,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductLinksFilterComposer(
            $db: $db,
            $table: $db.productLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> slotOptionsRefs(
    Expression<bool> Function($SlotOptionsFilterComposer f) f,
  ) {
    final $SlotOptionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.slotOptions,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SlotOptionsFilterComposer(
            $db: $db,
            $table: $db.slotOptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ProductsOrderingComposer extends Composer<_$AppDatabase, Products> {
  $ProductsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchKey => $composableBuilder(
    column: $table.searchKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purchaseStatus => $composableBuilder(
    column: $table.purchaseStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get referencePriceVnd => $composableBuilder(
    column: $table.referencePriceVnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purchasePriceVnd => $composableBuilder(
    column: $table.purchasePriceVnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sizeLabel => $composableBuilder(
    column: $table.sizeLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $CategoriesOrderingComposer get categoryId {
    final $CategoriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ProductsAnnotationComposer extends Composer<_$AppDatabase, Products> {
  $ProductsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get searchKey =>
      $composableBuilder(column: $table.searchKey, builder: (column) => column);

  GeneratedColumn<String> get purchaseStatus => $composableBuilder(
    column: $table.purchaseStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get referencePriceVnd => $composableBuilder(
    column: $table.referencePriceVnd,
    builder: (column) => column,
  );

  GeneratedColumn<int> get purchasePriceVnd => $composableBuilder(
    column: $table.purchasePriceVnd,
    builder: (column) => column,
  );

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get sizeLabel =>
      $composableBuilder(column: $table.sizeLabel, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get shopName =>
      $composableBuilder(column: $table.shopName, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $CategoriesAnnotationComposer get categoryId {
    final $CategoriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> productImagesRefs<T extends Object>(
    Expression<T> Function($ProductImagesAnnotationComposer a) f,
  ) {
    final $ProductImagesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productImages,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductImagesAnnotationComposer(
            $db: $db,
            $table: $db.productImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> productLinksRefs<T extends Object>(
    Expression<T> Function($ProductLinksAnnotationComposer a) f,
  ) {
    final $ProductLinksAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productLinks,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductLinksAnnotationComposer(
            $db: $db,
            $table: $db.productLinks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> slotOptionsRefs<T extends Object>(
    Expression<T> Function($SlotOptionsAnnotationComposer a) f,
  ) {
    final $SlotOptionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.slotOptions,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SlotOptionsAnnotationComposer(
            $db: $db,
            $table: $db.slotOptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ProductsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          Products,
          Product,
          $ProductsFilterComposer,
          $ProductsOrderingComposer,
          $ProductsAnnotationComposer,
          $ProductsCreateCompanionBuilder,
          $ProductsUpdateCompanionBuilder,
          (Product, $ProductsReferences),
          Product,
          PrefetchHooks Function({
            bool categoryId,
            bool productImagesRefs,
            bool productLinksRefs,
            bool slotOptionsRefs,
          })
        > {
  $ProductsTableManager(_$AppDatabase db, Products table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ProductsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ProductsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ProductsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> searchKey = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String> purchaseStatus = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int?> referencePriceVnd = const Value.absent(),
                Value<int?> purchasePriceVnd = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<String?> sizeLabel = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> shopName = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                title: title,
                searchKey: searchKey,
                categoryId: categoryId,
                purchaseStatus: purchaseStatus,
                isArchived: isArchived,
                referencePriceVnd: referencePriceVnd,
                purchasePriceVnd: purchasePriceVnd,
                color: color,
                sizeLabel: sizeLabel,
                brand: brand,
                shopName: shopName,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String searchKey,
                Value<String?> categoryId = const Value.absent(),
                Value<String> purchaseStatus = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int?> referencePriceVnd = const Value.absent(),
                Value<int?> purchasePriceVnd = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<String?> sizeLabel = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> shopName = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                title: title,
                searchKey: searchKey,
                categoryId: categoryId,
                purchaseStatus: purchaseStatus,
                isArchived: isArchived,
                referencePriceVnd: referencePriceVnd,
                purchasePriceVnd: purchasePriceVnd,
                color: color,
                sizeLabel: sizeLabel,
                brand: brand,
                shopName: shopName,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (e.readTable(table), $ProductsReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                productImagesRefs = false,
                productLinksRefs = false,
                slotOptionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (productImagesRefs) db.productImages,
                    if (productLinksRefs) db.productLinks,
                    if (slotOptionsRefs) db.slotOptions,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryId,
                                    referencedTable: $ProductsReferences
                                        ._categoryIdTable(db),
                                    referencedColumn: $ProductsReferences
                                        ._categoryIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (productImagesRefs)
                        await $_getPrefetchedData<
                          Product,
                          Products,
                          ProductImage
                        >(
                          currentTable: table,
                          referencedTable: $ProductsReferences
                              ._productImagesRefsTable(db),
                          managerFromTypedResult: (p0) => $ProductsReferences(
                            db,
                            table,
                            p0,
                          ).productImagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (productLinksRefs)
                        await $_getPrefetchedData<
                          Product,
                          Products,
                          ProductLink
                        >(
                          currentTable: table,
                          referencedTable: $ProductsReferences
                              ._productLinksRefsTable(db),
                          managerFromTypedResult: (p0) => $ProductsReferences(
                            db,
                            table,
                            p0,
                          ).productLinksRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (slotOptionsRefs)
                        await $_getPrefetchedData<
                          Product,
                          Products,
                          SlotOption
                        >(
                          currentTable: table,
                          referencedTable: $ProductsReferences
                              ._slotOptionsRefsTable(db),
                          managerFromTypedResult: (p0) => $ProductsReferences(
                            db,
                            table,
                            p0,
                          ).slotOptionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $ProductsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      Products,
      Product,
      $ProductsFilterComposer,
      $ProductsOrderingComposer,
      $ProductsAnnotationComposer,
      $ProductsCreateCompanionBuilder,
      $ProductsUpdateCompanionBuilder,
      (Product, $ProductsReferences),
      Product,
      PrefetchHooks Function({
        bool categoryId,
        bool productImagesRefs,
        bool productLinksRefs,
        bool slotOptionsRefs,
      })
    >;
typedef $ProductImagesCreateCompanionBuilder =
    ProductImagesCompanion Function({
      required String id,
      required String productId,
      required String mediaId,
      Value<int> position,
      Value<int> rowid,
    });
typedef $ProductImagesUpdateCompanionBuilder =
    ProductImagesCompanion Function({
      Value<String> id,
      Value<String> productId,
      Value<String> mediaId,
      Value<int> position,
      Value<int> rowid,
    });

final class $ProductImagesReferences
    extends BaseReferences<_$AppDatabase, ProductImages, ProductImage> {
  $ProductImagesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Products _productIdTable(_$AppDatabase db) =>
      db.products.createAlias('product_images__product_id__products__id');

  $ProductsProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $ProductsTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MediaAssets _mediaIdTable(_$AppDatabase db) =>
      db.mediaAssets.createAlias('product_images__media_id__media_assets__id');

  $MediaAssetsProcessedTableManager get mediaId {
    final $_column = $_itemColumn<String>('media_id')!;

    final manager = $MediaAssetsTableManager(
      $_db,
      $_db.mediaAssets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mediaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $ProductImagesFilterComposer
    extends Composer<_$AppDatabase, ProductImages> {
  $ProductImagesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $ProductsFilterComposer get productId {
    final $ProductsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MediaAssetsFilterComposer get mediaId {
    final $MediaAssetsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MediaAssetsFilterComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ProductImagesOrderingComposer
    extends Composer<_$AppDatabase, ProductImages> {
  $ProductImagesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $ProductsOrderingComposer get productId {
    final $ProductsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MediaAssetsOrderingComposer get mediaId {
    final $MediaAssetsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MediaAssetsOrderingComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ProductImagesAnnotationComposer
    extends Composer<_$AppDatabase, ProductImages> {
  $ProductImagesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $ProductsAnnotationComposer get productId {
    final $ProductsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MediaAssetsAnnotationComposer get mediaId {
    final $MediaAssetsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mediaId,
      referencedTable: $db.mediaAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MediaAssetsAnnotationComposer(
            $db: $db,
            $table: $db.mediaAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ProductImagesTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          ProductImages,
          ProductImage,
          $ProductImagesFilterComposer,
          $ProductImagesOrderingComposer,
          $ProductImagesAnnotationComposer,
          $ProductImagesCreateCompanionBuilder,
          $ProductImagesUpdateCompanionBuilder,
          (ProductImage, $ProductImagesReferences),
          ProductImage,
          PrefetchHooks Function({bool productId, bool mediaId})
        > {
  $ProductImagesTableManager(_$AppDatabase db, ProductImages table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ProductImagesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ProductImagesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ProductImagesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> mediaId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductImagesCompanion(
                id: id,
                productId: productId,
                mediaId: mediaId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productId,
                required String mediaId,
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductImagesCompanion.insert(
                id: id,
                productId: productId,
                mediaId: mediaId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $ProductImagesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productId = false, mediaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.productId,
                                referencedTable: $ProductImagesReferences
                                    ._productIdTable(db),
                                referencedColumn: $ProductImagesReferences
                                    ._productIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (mediaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.mediaId,
                                referencedTable: $ProductImagesReferences
                                    ._mediaIdTable(db),
                                referencedColumn: $ProductImagesReferences
                                    ._mediaIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $ProductImagesProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      ProductImages,
      ProductImage,
      $ProductImagesFilterComposer,
      $ProductImagesOrderingComposer,
      $ProductImagesAnnotationComposer,
      $ProductImagesCreateCompanionBuilder,
      $ProductImagesUpdateCompanionBuilder,
      (ProductImage, $ProductImagesReferences),
      ProductImage,
      PrefetchHooks Function({bool productId, bool mediaId})
    >;
typedef $ProductLinksCreateCompanionBuilder =
    ProductLinksCompanion Function({
      required String id,
      required String productId,
      required String url,
      required String normalizedUrl,
      Value<String?> label,
      Value<String?> shopName,
      Value<bool> isPrimary,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $ProductLinksUpdateCompanionBuilder =
    ProductLinksCompanion Function({
      Value<String> id,
      Value<String> productId,
      Value<String> url,
      Value<String> normalizedUrl,
      Value<String?> label,
      Value<String?> shopName,
      Value<bool> isPrimary,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $ProductLinksReferences
    extends BaseReferences<_$AppDatabase, ProductLinks, ProductLink> {
  $ProductLinksReferences(super.$_db, super.$_table, super.$_typedResult);

  static Products _productIdTable(_$AppDatabase db) =>
      db.products.createAlias('product_links__product_id__products__id');

  $ProductsProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $ProductsTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $ProductLinksFilterComposer
    extends Composer<_$AppDatabase, ProductLinks> {
  $ProductLinksFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedUrl => $composableBuilder(
    column: $table.normalizedUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $ProductsFilterComposer get productId {
    final $ProductsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ProductLinksOrderingComposer
    extends Composer<_$AppDatabase, ProductLinks> {
  $ProductLinksOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedUrl => $composableBuilder(
    column: $table.normalizedUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shopName => $composableBuilder(
    column: $table.shopName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $ProductsOrderingComposer get productId {
    final $ProductsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ProductLinksAnnotationComposer
    extends Composer<_$AppDatabase, ProductLinks> {
  $ProductLinksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get normalizedUrl => $composableBuilder(
    column: $table.normalizedUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get shopName =>
      $composableBuilder(column: $table.shopName, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $ProductsAnnotationComposer get productId {
    final $ProductsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ProductLinksTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          ProductLinks,
          ProductLink,
          $ProductLinksFilterComposer,
          $ProductLinksOrderingComposer,
          $ProductLinksAnnotationComposer,
          $ProductLinksCreateCompanionBuilder,
          $ProductLinksUpdateCompanionBuilder,
          (ProductLink, $ProductLinksReferences),
          ProductLink,
          PrefetchHooks Function({bool productId})
        > {
  $ProductLinksTableManager(_$AppDatabase db, ProductLinks table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ProductLinksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ProductLinksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ProductLinksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> normalizedUrl = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String?> shopName = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductLinksCompanion(
                id: id,
                productId: productId,
                url: url,
                normalizedUrl: normalizedUrl,
                label: label,
                shopName: shopName,
                isPrimary: isPrimary,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productId,
                required String url,
                required String normalizedUrl,
                Value<String?> label = const Value.absent(),
                Value<String?> shopName = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProductLinksCompanion.insert(
                id: id,
                productId: productId,
                url: url,
                normalizedUrl: normalizedUrl,
                label: label,
                shopName: shopName,
                isPrimary: isPrimary,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $ProductLinksReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({productId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.productId,
                                referencedTable: $ProductLinksReferences
                                    ._productIdTable(db),
                                referencedColumn: $ProductLinksReferences
                                    ._productIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $ProductLinksProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      ProductLinks,
      ProductLink,
      $ProductLinksFilterComposer,
      $ProductLinksOrderingComposer,
      $ProductLinksAnnotationComposer,
      $ProductLinksCreateCompanionBuilder,
      $ProductLinksUpdateCompanionBuilder,
      (ProductLink, $ProductLinksReferences),
      ProductLink,
      PrefetchHooks Function({bool productId})
    >;
typedef $OutfitSlotsCreateCompanionBuilder =
    OutfitSlotsCompanion Function({
      required String id,
      required String outfitId,
      required String label,
      Value<String?> categoryId,
      Value<int> position,
      Value<bool> isRequired,
      Value<int> rowid,
    });
typedef $OutfitSlotsUpdateCompanionBuilder =
    OutfitSlotsCompanion Function({
      Value<String> id,
      Value<String> outfitId,
      Value<String> label,
      Value<String?> categoryId,
      Value<int> position,
      Value<bool> isRequired,
      Value<int> rowid,
    });

final class $OutfitSlotsReferences
    extends BaseReferences<_$AppDatabase, OutfitSlots, OutfitSlot> {
  $OutfitSlotsReferences(super.$_db, super.$_table, super.$_typedResult);

  static Outfits _outfitIdTable(_$AppDatabase db) =>
      db.outfits.createAlias('outfit_slots__outfit_id__outfits__id');

  $OutfitsProcessedTableManager get outfitId {
    final $_column = $_itemColumn<String>('outfit_id')!;

    final manager = $OutfitsTableManager(
      $_db,
      $_db.outfits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_outfitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Categories _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('outfit_slots__category_id__categories__id');

  $CategoriesProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $CategoriesTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<SlotOptions, List<SlotOption>>
  _slotOptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.slotOptions,
    aliasName: 'outfit_slots__id__slot_options__slot_id',
  );

  $SlotOptionsProcessedTableManager get slotOptionsRefs {
    final manager = $SlotOptionsTableManager(
      $_db,
      $_db.slotOptions,
    ).filter((f) => f.slotId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_slotOptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $OutfitSlotsFilterComposer extends Composer<_$AppDatabase, OutfitSlots> {
  $OutfitSlotsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnFilters(column),
  );

  $OutfitsFilterComposer get outfitId {
    final $OutfitsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitsFilterComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CategoriesFilterComposer get categoryId {
    final $CategoriesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> slotOptionsRefs(
    Expression<bool> Function($SlotOptionsFilterComposer f) f,
  ) {
    final $SlotOptionsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.slotOptions,
      getReferencedColumn: (t) => t.slotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SlotOptionsFilterComposer(
            $db: $db,
            $table: $db.slotOptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $OutfitSlotsOrderingComposer
    extends Composer<_$AppDatabase, OutfitSlots> {
  $OutfitSlotsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => ColumnOrderings(column),
  );

  $OutfitsOrderingComposer get outfitId {
    final $OutfitsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitsOrderingComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CategoriesOrderingComposer get categoryId {
    final $CategoriesOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $OutfitSlotsAnnotationComposer
    extends Composer<_$AppDatabase, OutfitSlots> {
  $OutfitSlotsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<bool> get isRequired => $composableBuilder(
    column: $table.isRequired,
    builder: (column) => column,
  );

  $OutfitsAnnotationComposer get outfitId {
    final $OutfitsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitsAnnotationComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CategoriesAnnotationComposer get categoryId {
    final $CategoriesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CategoriesAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> slotOptionsRefs<T extends Object>(
    Expression<T> Function($SlotOptionsAnnotationComposer a) f,
  ) {
    final $SlotOptionsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.slotOptions,
      getReferencedColumn: (t) => t.slotId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $SlotOptionsAnnotationComposer(
            $db: $db,
            $table: $db.slotOptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $OutfitSlotsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          OutfitSlots,
          OutfitSlot,
          $OutfitSlotsFilterComposer,
          $OutfitSlotsOrderingComposer,
          $OutfitSlotsAnnotationComposer,
          $OutfitSlotsCreateCompanionBuilder,
          $OutfitSlotsUpdateCompanionBuilder,
          (OutfitSlot, $OutfitSlotsReferences),
          OutfitSlot,
          PrefetchHooks Function({
            bool outfitId,
            bool categoryId,
            bool slotOptionsRefs,
          })
        > {
  $OutfitSlotsTableManager(_$AppDatabase db, OutfitSlots table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OutfitSlotsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OutfitSlotsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OutfitSlotsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> outfitId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<bool> isRequired = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitSlotsCompanion(
                id: id,
                outfitId: outfitId,
                label: label,
                categoryId: categoryId,
                position: position,
                isRequired: isRequired,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String outfitId,
                required String label,
                Value<String?> categoryId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<bool> isRequired = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitSlotsCompanion.insert(
                id: id,
                outfitId: outfitId,
                label: label,
                categoryId: categoryId,
                position: position,
                isRequired: isRequired,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $OutfitSlotsReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                outfitId = false,
                categoryId = false,
                slotOptionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (slotOptionsRefs) db.slotOptions,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (outfitId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.outfitId,
                                    referencedTable: $OutfitSlotsReferences
                                        ._outfitIdTable(db),
                                    referencedColumn: $OutfitSlotsReferences
                                        ._outfitIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (categoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryId,
                                    referencedTable: $OutfitSlotsReferences
                                        ._categoryIdTable(db),
                                    referencedColumn: $OutfitSlotsReferences
                                        ._categoryIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (slotOptionsRefs)
                        await $_getPrefetchedData<
                          OutfitSlot,
                          OutfitSlots,
                          SlotOption
                        >(
                          currentTable: table,
                          referencedTable: $OutfitSlotsReferences
                              ._slotOptionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $OutfitSlotsReferences(
                                db,
                                table,
                                p0,
                              ).slotOptionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.slotId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $OutfitSlotsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      OutfitSlots,
      OutfitSlot,
      $OutfitSlotsFilterComposer,
      $OutfitSlotsOrderingComposer,
      $OutfitSlotsAnnotationComposer,
      $OutfitSlotsCreateCompanionBuilder,
      $OutfitSlotsUpdateCompanionBuilder,
      (OutfitSlot, $OutfitSlotsReferences),
      OutfitSlot,
      PrefetchHooks Function({
        bool outfitId,
        bool categoryId,
        bool slotOptionsRefs,
      })
    >;
typedef $SlotOptionsCreateCompanionBuilder =
    SlotOptionsCompanion Function({
      required String id,
      required String slotId,
      required String productId,
      Value<bool> isPrimary,
      Value<int> position,
      Value<int> rowid,
    });
typedef $SlotOptionsUpdateCompanionBuilder =
    SlotOptionsCompanion Function({
      Value<String> id,
      Value<String> slotId,
      Value<String> productId,
      Value<bool> isPrimary,
      Value<int> position,
      Value<int> rowid,
    });

final class $SlotOptionsReferences
    extends BaseReferences<_$AppDatabase, SlotOptions, SlotOption> {
  $SlotOptionsReferences(super.$_db, super.$_table, super.$_typedResult);

  static OutfitSlots _slotIdTable(_$AppDatabase db) =>
      db.outfitSlots.createAlias('slot_options__slot_id__outfit_slots__id');

  $OutfitSlotsProcessedTableManager get slotId {
    final $_column = $_itemColumn<String>('slot_id')!;

    final manager = $OutfitSlotsTableManager(
      $_db,
      $_db.outfitSlots,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_slotIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Products _productIdTable(_$AppDatabase db) =>
      db.products.createAlias('slot_options__product_id__products__id');

  $ProductsProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $ProductsTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $SlotOptionsFilterComposer extends Composer<_$AppDatabase, SlotOptions> {
  $SlotOptionsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $OutfitSlotsFilterComposer get slotId {
    final $OutfitSlotsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slotId,
      referencedTable: $db.outfitSlots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitSlotsFilterComposer(
            $db: $db,
            $table: $db.outfitSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProductsFilterComposer get productId {
    final $ProductsFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SlotOptionsOrderingComposer
    extends Composer<_$AppDatabase, SlotOptions> {
  $SlotOptionsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $OutfitSlotsOrderingComposer get slotId {
    final $OutfitSlotsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slotId,
      referencedTable: $db.outfitSlots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitSlotsOrderingComposer(
            $db: $db,
            $table: $db.outfitSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProductsOrderingComposer get productId {
    final $ProductsOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SlotOptionsAnnotationComposer
    extends Composer<_$AppDatabase, SlotOptions> {
  $SlotOptionsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $OutfitSlotsAnnotationComposer get slotId {
    final $OutfitSlotsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.slotId,
      referencedTable: $db.outfitSlots,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $OutfitSlotsAnnotationComposer(
            $db: $db,
            $table: $db.outfitSlots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProductsAnnotationComposer get productId {
    final $ProductsAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductsAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $SlotOptionsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          SlotOptions,
          SlotOption,
          $SlotOptionsFilterComposer,
          $SlotOptionsOrderingComposer,
          $SlotOptionsAnnotationComposer,
          $SlotOptionsCreateCompanionBuilder,
          $SlotOptionsUpdateCompanionBuilder,
          (SlotOption, $SlotOptionsReferences),
          SlotOption,
          PrefetchHooks Function({bool slotId, bool productId})
        > {
  $SlotOptionsTableManager(_$AppDatabase db, SlotOptions table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SlotOptionsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SlotOptionsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SlotOptionsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> slotId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SlotOptionsCompanion(
                id: id,
                slotId: slotId,
                productId: productId,
                isPrimary: isPrimary,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String slotId,
                required String productId,
                Value<bool> isPrimary = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SlotOptionsCompanion.insert(
                id: id,
                slotId: slotId,
                productId: productId,
                isPrimary: isPrimary,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $SlotOptionsReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({slotId = false, productId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (slotId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.slotId,
                                referencedTable: $SlotOptionsReferences
                                    ._slotIdTable(db),
                                referencedColumn: $SlotOptionsReferences
                                    ._slotIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (productId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.productId,
                                referencedTable: $SlotOptionsReferences
                                    ._productIdTable(db),
                                referencedColumn: $SlotOptionsReferences
                                    ._productIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $SlotOptionsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      SlotOptions,
      SlotOption,
      $SlotOptionsFilterComposer,
      $SlotOptionsOrderingComposer,
      $SlotOptionsAnnotationComposer,
      $SlotOptionsCreateCompanionBuilder,
      $SlotOptionsUpdateCompanionBuilder,
      (SlotOption, $SlotOptionsReferences),
      SlotOption,
      PrefetchHooks Function({bool slotId, bool productId})
    >;
typedef $AppSettingsCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String valueJson,
      Value<int> rowid,
    });
typedef $AppSettingsUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> valueJson,
      Value<int> rowid,
    });

class $AppSettingsFilterComposer extends Composer<_$AppDatabase, AppSettings> {
  $AppSettingsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $AppSettingsOrderingComposer
    extends Composer<_$AppDatabase, AppSettings> {
  $AppSettingsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AppSettingsAnnotationComposer
    extends Composer<_$AppDatabase, AppSettings> {
  $AppSettingsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);
}

class $AppSettingsTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          AppSettings,
          AppSetting,
          $AppSettingsFilterComposer,
          $AppSettingsOrderingComposer,
          $AppSettingsAnnotationComposer,
          $AppSettingsCreateCompanionBuilder,
          $AppSettingsUpdateCompanionBuilder,
          (AppSetting, BaseReferences<_$AppDatabase, AppSettings, AppSetting>),
          AppSetting,
          PrefetchHooks Function()
        > {
  $AppSettingsTableManager(_$AppDatabase db, AppSettings table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AppSettingsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AppSettingsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AppSettingsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> valueJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                key: key,
                valueJson: valueJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String valueJson,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                valueJson: valueJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AppSettingsProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      AppSettings,
      AppSetting,
      $AppSettingsFilterComposer,
      $AppSettingsOrderingComposer,
      $AppSettingsAnnotationComposer,
      $AppSettingsCreateCompanionBuilder,
      $AppSettingsUpdateCompanionBuilder,
      (AppSetting, BaseReferences<_$AppDatabase, AppSettings, AppSetting>),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $DatasetMetaCreateCompanionBuilder =
    DatasetMetaCompanion Function({
      Value<int> id,
      Value<int> dataRevision,
      Value<int> updatedAt,
    });
typedef $DatasetMetaUpdateCompanionBuilder =
    DatasetMetaCompanion Function({
      Value<int> id,
      Value<int> dataRevision,
      Value<int> updatedAt,
    });

class $DatasetMetaFilterComposer extends Composer<_$AppDatabase, DatasetMeta> {
  $DatasetMetaFilterComposer({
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

  ColumnFilters<int> get dataRevision => $composableBuilder(
    column: $table.dataRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $DatasetMetaOrderingComposer
    extends Composer<_$AppDatabase, DatasetMeta> {
  $DatasetMetaOrderingComposer({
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

  ColumnOrderings<int> get dataRevision => $composableBuilder(
    column: $table.dataRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DatasetMetaAnnotationComposer
    extends Composer<_$AppDatabase, DatasetMeta> {
  $DatasetMetaAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dataRevision => $composableBuilder(
    column: $table.dataRevision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $DatasetMetaTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          DatasetMeta,
          DatasetMetaData,
          $DatasetMetaFilterComposer,
          $DatasetMetaOrderingComposer,
          $DatasetMetaAnnotationComposer,
          $DatasetMetaCreateCompanionBuilder,
          $DatasetMetaUpdateCompanionBuilder,
          (
            DatasetMetaData,
            BaseReferences<_$AppDatabase, DatasetMeta, DatasetMetaData>,
          ),
          DatasetMetaData,
          PrefetchHooks Function()
        > {
  $DatasetMetaTableManager(_$AppDatabase db, DatasetMeta table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DatasetMetaFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DatasetMetaOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DatasetMetaAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dataRevision = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => DatasetMetaCompanion(
                id: id,
                dataRevision: dataRevision,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dataRevision = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => DatasetMetaCompanion.insert(
                id: id,
                dataRevision: dataRevision,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $DatasetMetaProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      DatasetMeta,
      DatasetMetaData,
      $DatasetMetaFilterComposer,
      $DatasetMetaOrderingComposer,
      $DatasetMetaAnnotationComposer,
      $DatasetMetaCreateCompanionBuilder,
      $DatasetMetaUpdateCompanionBuilder,
      (
        DatasetMetaData,
        BaseReferences<_$AppDatabase, DatasetMeta, DatasetMetaData>,
      ),
      DatasetMetaData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $CategoriesTableManager get categories =>
      $CategoriesTableManager(_db, _db.categories);
  $MediaAssetsTableManager get mediaAssets =>
      $MediaAssetsTableManager(_db, _db.mediaAssets);
  $OutfitsTableManager get outfits => $OutfitsTableManager(_db, _db.outfits);
  $OutfitImagesTableManager get outfitImages =>
      $OutfitImagesTableManager(_db, _db.outfitImages);
  $ProductsTableManager get products =>
      $ProductsTableManager(_db, _db.products);
  $ProductImagesTableManager get productImages =>
      $ProductImagesTableManager(_db, _db.productImages);
  $ProductLinksTableManager get productLinks =>
      $ProductLinksTableManager(_db, _db.productLinks);
  $OutfitSlotsTableManager get outfitSlots =>
      $OutfitSlotsTableManager(_db, _db.outfitSlots);
  $SlotOptionsTableManager get slotOptions =>
      $SlotOptionsTableManager(_db, _db.slotOptions);
  $AppSettingsTableManager get appSettings =>
      $AppSettingsTableManager(_db, _db.appSettings);
  $DatasetMetaTableManager get datasetMeta =>
      $DatasetMetaTableManager(_db, _db.datasetMeta);
}
