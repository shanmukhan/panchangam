// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SamvatsarasTable extends Samvatsaras
    with TableInfo<$SamvatsarasTable, Samvatsara> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SamvatsarasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cycleIndexMeta = const VerificationMeta(
    'cycleIndex',
  );
  @override
  late final GeneratedColumn<int> cycleIndex = GeneratedColumn<int>(
    'cycle_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [cycleIndex, nameTe, nameEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'samvatsaras';
  @override
  VerificationContext validateIntegrity(
    Insertable<Samvatsara> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cycle_index')) {
      context.handle(
        _cycleIndexMeta,
        cycleIndex.isAcceptableOrUnknown(data['cycle_index']!, _cycleIndexMeta),
      );
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cycleIndex};
  @override
  Samvatsara map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Samvatsara(
      cycleIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_index'],
      )!,
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
    );
  }

  @override
  $SamvatsarasTable createAlias(String alias) {
    return $SamvatsarasTable(attachedDatabase, alias);
  }
}

class Samvatsara extends DataClass implements Insertable<Samvatsara> {
  final int cycleIndex;
  final String nameTe;
  final String nameEn;
  const Samvatsara({
    required this.cycleIndex,
    required this.nameTe,
    required this.nameEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cycle_index'] = Variable<int>(cycleIndex);
    map['name_te'] = Variable<String>(nameTe);
    map['name_en'] = Variable<String>(nameEn);
    return map;
  }

  SamvatsarasCompanion toCompanion(bool nullToAbsent) {
    return SamvatsarasCompanion(
      cycleIndex: Value(cycleIndex),
      nameTe: Value(nameTe),
      nameEn: Value(nameEn),
    );
  }

  factory Samvatsara.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Samvatsara(
      cycleIndex: serializer.fromJson<int>(json['cycleIndex']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cycleIndex': serializer.toJson<int>(cycleIndex),
      'nameTe': serializer.toJson<String>(nameTe),
      'nameEn': serializer.toJson<String>(nameEn),
    };
  }

  Samvatsara copyWith({int? cycleIndex, String? nameTe, String? nameEn}) =>
      Samvatsara(
        cycleIndex: cycleIndex ?? this.cycleIndex,
        nameTe: nameTe ?? this.nameTe,
        nameEn: nameEn ?? this.nameEn,
      );
  Samvatsara copyWithCompanion(SamvatsarasCompanion data) {
    return Samvatsara(
      cycleIndex: data.cycleIndex.present
          ? data.cycleIndex.value
          : this.cycleIndex,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Samvatsara(')
          ..write('cycleIndex: $cycleIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cycleIndex, nameTe, nameEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Samvatsara &&
          other.cycleIndex == this.cycleIndex &&
          other.nameTe == this.nameTe &&
          other.nameEn == this.nameEn);
}

class SamvatsarasCompanion extends UpdateCompanion<Samvatsara> {
  final Value<int> cycleIndex;
  final Value<String> nameTe;
  final Value<String> nameEn;
  const SamvatsarasCompanion({
    this.cycleIndex = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.nameEn = const Value.absent(),
  });
  SamvatsarasCompanion.insert({
    this.cycleIndex = const Value.absent(),
    required String nameTe,
    required String nameEn,
  }) : nameTe = Value(nameTe),
       nameEn = Value(nameEn);
  static Insertable<Samvatsara> custom({
    Expression<int>? cycleIndex,
    Expression<String>? nameTe,
    Expression<String>? nameEn,
  }) {
    return RawValuesInsertable({
      if (cycleIndex != null) 'cycle_index': cycleIndex,
      if (nameTe != null) 'name_te': nameTe,
      if (nameEn != null) 'name_en': nameEn,
    });
  }

  SamvatsarasCompanion copyWith({
    Value<int>? cycleIndex,
    Value<String>? nameTe,
    Value<String>? nameEn,
  }) {
    return SamvatsarasCompanion(
      cycleIndex: cycleIndex ?? this.cycleIndex,
      nameTe: nameTe ?? this.nameTe,
      nameEn: nameEn ?? this.nameEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cycleIndex.present) {
      map['cycle_index'] = Variable<int>(cycleIndex.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SamvatsarasCompanion(')
          ..write('cycleIndex: $cycleIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn')
          ..write(')'))
        .toString();
  }
}

class $RuthuvusTable extends Ruthuvus
    with TableInfo<$RuthuvusTable, RuthuvusData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RuthuvusTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ruthuvuIndexMeta = const VerificationMeta(
    'ruthuvuIndex',
  );
  @override
  late final GeneratedColumn<int> ruthuvuIndex = GeneratedColumn<int>(
    'ruthuvu_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seasonMeaningEnMeta = const VerificationMeta(
    'seasonMeaningEn',
  );
  @override
  late final GeneratedColumn<String> seasonMeaningEn = GeneratedColumn<String>(
    'season_meaning_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ruthuvuIndex,
    nameTe,
    nameEn,
    seasonMeaningEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ruthuvus';
  @override
  VerificationContext validateIntegrity(
    Insertable<RuthuvusData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ruthuvu_index')) {
      context.handle(
        _ruthuvuIndexMeta,
        ruthuvuIndex.isAcceptableOrUnknown(
          data['ruthuvu_index']!,
          _ruthuvuIndexMeta,
        ),
      );
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('season_meaning_en')) {
      context.handle(
        _seasonMeaningEnMeta,
        seasonMeaningEn.isAcceptableOrUnknown(
          data['season_meaning_en']!,
          _seasonMeaningEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seasonMeaningEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ruthuvuIndex};
  @override
  RuthuvusData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RuthuvusData(
      ruthuvuIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ruthuvu_index'],
      )!,
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      seasonMeaningEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}season_meaning_en'],
      )!,
    );
  }

  @override
  $RuthuvusTable createAlias(String alias) {
    return $RuthuvusTable(attachedDatabase, alias);
  }
}

class RuthuvusData extends DataClass implements Insertable<RuthuvusData> {
  final int ruthuvuIndex;
  final String nameTe;
  final String nameEn;
  final String seasonMeaningEn;
  const RuthuvusData({
    required this.ruthuvuIndex,
    required this.nameTe,
    required this.nameEn,
    required this.seasonMeaningEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ruthuvu_index'] = Variable<int>(ruthuvuIndex);
    map['name_te'] = Variable<String>(nameTe);
    map['name_en'] = Variable<String>(nameEn);
    map['season_meaning_en'] = Variable<String>(seasonMeaningEn);
    return map;
  }

  RuthuvusCompanion toCompanion(bool nullToAbsent) {
    return RuthuvusCompanion(
      ruthuvuIndex: Value(ruthuvuIndex),
      nameTe: Value(nameTe),
      nameEn: Value(nameEn),
      seasonMeaningEn: Value(seasonMeaningEn),
    );
  }

  factory RuthuvusData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RuthuvusData(
      ruthuvuIndex: serializer.fromJson<int>(json['ruthuvuIndex']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      seasonMeaningEn: serializer.fromJson<String>(json['seasonMeaningEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ruthuvuIndex': serializer.toJson<int>(ruthuvuIndex),
      'nameTe': serializer.toJson<String>(nameTe),
      'nameEn': serializer.toJson<String>(nameEn),
      'seasonMeaningEn': serializer.toJson<String>(seasonMeaningEn),
    };
  }

  RuthuvusData copyWith({
    int? ruthuvuIndex,
    String? nameTe,
    String? nameEn,
    String? seasonMeaningEn,
  }) => RuthuvusData(
    ruthuvuIndex: ruthuvuIndex ?? this.ruthuvuIndex,
    nameTe: nameTe ?? this.nameTe,
    nameEn: nameEn ?? this.nameEn,
    seasonMeaningEn: seasonMeaningEn ?? this.seasonMeaningEn,
  );
  RuthuvusData copyWithCompanion(RuthuvusCompanion data) {
    return RuthuvusData(
      ruthuvuIndex: data.ruthuvuIndex.present
          ? data.ruthuvuIndex.value
          : this.ruthuvuIndex,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      seasonMeaningEn: data.seasonMeaningEn.present
          ? data.seasonMeaningEn.value
          : this.seasonMeaningEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RuthuvusData(')
          ..write('ruthuvuIndex: $ruthuvuIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('seasonMeaningEn: $seasonMeaningEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(ruthuvuIndex, nameTe, nameEn, seasonMeaningEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RuthuvusData &&
          other.ruthuvuIndex == this.ruthuvuIndex &&
          other.nameTe == this.nameTe &&
          other.nameEn == this.nameEn &&
          other.seasonMeaningEn == this.seasonMeaningEn);
}

class RuthuvusCompanion extends UpdateCompanion<RuthuvusData> {
  final Value<int> ruthuvuIndex;
  final Value<String> nameTe;
  final Value<String> nameEn;
  final Value<String> seasonMeaningEn;
  const RuthuvusCompanion({
    this.ruthuvuIndex = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.seasonMeaningEn = const Value.absent(),
  });
  RuthuvusCompanion.insert({
    this.ruthuvuIndex = const Value.absent(),
    required String nameTe,
    required String nameEn,
    required String seasonMeaningEn,
  }) : nameTe = Value(nameTe),
       nameEn = Value(nameEn),
       seasonMeaningEn = Value(seasonMeaningEn);
  static Insertable<RuthuvusData> custom({
    Expression<int>? ruthuvuIndex,
    Expression<String>? nameTe,
    Expression<String>? nameEn,
    Expression<String>? seasonMeaningEn,
  }) {
    return RawValuesInsertable({
      if (ruthuvuIndex != null) 'ruthuvu_index': ruthuvuIndex,
      if (nameTe != null) 'name_te': nameTe,
      if (nameEn != null) 'name_en': nameEn,
      if (seasonMeaningEn != null) 'season_meaning_en': seasonMeaningEn,
    });
  }

  RuthuvusCompanion copyWith({
    Value<int>? ruthuvuIndex,
    Value<String>? nameTe,
    Value<String>? nameEn,
    Value<String>? seasonMeaningEn,
  }) {
    return RuthuvusCompanion(
      ruthuvuIndex: ruthuvuIndex ?? this.ruthuvuIndex,
      nameTe: nameTe ?? this.nameTe,
      nameEn: nameEn ?? this.nameEn,
      seasonMeaningEn: seasonMeaningEn ?? this.seasonMeaningEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ruthuvuIndex.present) {
      map['ruthuvu_index'] = Variable<int>(ruthuvuIndex.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (seasonMeaningEn.present) {
      map['season_meaning_en'] = Variable<String>(seasonMeaningEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RuthuvusCompanion(')
          ..write('ruthuvuIndex: $ruthuvuIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('seasonMeaningEn: $seasonMeaningEn')
          ..write(')'))
        .toString();
  }
}

class $AyanasTable extends Ayanas with TableInfo<$AyanasTable, Ayana> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyanasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ayanaIndexMeta = const VerificationMeta(
    'ayanaIndex',
  );
  @override
  late final GeneratedColumn<int> ayanaIndex = GeneratedColumn<int>(
    'ayana_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [ayanaIndex, nameTe, nameEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayanas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ayana> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ayana_index')) {
      context.handle(
        _ayanaIndexMeta,
        ayanaIndex.isAcceptableOrUnknown(data['ayana_index']!, _ayanaIndexMeta),
      );
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ayanaIndex};
  @override
  Ayana map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ayana(
      ayanaIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayana_index'],
      )!,
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
    );
  }

  @override
  $AyanasTable createAlias(String alias) {
    return $AyanasTable(attachedDatabase, alias);
  }
}

class Ayana extends DataClass implements Insertable<Ayana> {
  final int ayanaIndex;
  final String nameTe;
  final String nameEn;
  const Ayana({
    required this.ayanaIndex,
    required this.nameTe,
    required this.nameEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ayana_index'] = Variable<int>(ayanaIndex);
    map['name_te'] = Variable<String>(nameTe);
    map['name_en'] = Variable<String>(nameEn);
    return map;
  }

  AyanasCompanion toCompanion(bool nullToAbsent) {
    return AyanasCompanion(
      ayanaIndex: Value(ayanaIndex),
      nameTe: Value(nameTe),
      nameEn: Value(nameEn),
    );
  }

  factory Ayana.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ayana(
      ayanaIndex: serializer.fromJson<int>(json['ayanaIndex']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ayanaIndex': serializer.toJson<int>(ayanaIndex),
      'nameTe': serializer.toJson<String>(nameTe),
      'nameEn': serializer.toJson<String>(nameEn),
    };
  }

  Ayana copyWith({int? ayanaIndex, String? nameTe, String? nameEn}) => Ayana(
    ayanaIndex: ayanaIndex ?? this.ayanaIndex,
    nameTe: nameTe ?? this.nameTe,
    nameEn: nameEn ?? this.nameEn,
  );
  Ayana copyWithCompanion(AyanasCompanion data) {
    return Ayana(
      ayanaIndex: data.ayanaIndex.present
          ? data.ayanaIndex.value
          : this.ayanaIndex,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ayana(')
          ..write('ayanaIndex: $ayanaIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ayanaIndex, nameTe, nameEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ayana &&
          other.ayanaIndex == this.ayanaIndex &&
          other.nameTe == this.nameTe &&
          other.nameEn == this.nameEn);
}

class AyanasCompanion extends UpdateCompanion<Ayana> {
  final Value<int> ayanaIndex;
  final Value<String> nameTe;
  final Value<String> nameEn;
  const AyanasCompanion({
    this.ayanaIndex = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.nameEn = const Value.absent(),
  });
  AyanasCompanion.insert({
    this.ayanaIndex = const Value.absent(),
    required String nameTe,
    required String nameEn,
  }) : nameTe = Value(nameTe),
       nameEn = Value(nameEn);
  static Insertable<Ayana> custom({
    Expression<int>? ayanaIndex,
    Expression<String>? nameTe,
    Expression<String>? nameEn,
  }) {
    return RawValuesInsertable({
      if (ayanaIndex != null) 'ayana_index': ayanaIndex,
      if (nameTe != null) 'name_te': nameTe,
      if (nameEn != null) 'name_en': nameEn,
    });
  }

  AyanasCompanion copyWith({
    Value<int>? ayanaIndex,
    Value<String>? nameTe,
    Value<String>? nameEn,
  }) {
    return AyanasCompanion(
      ayanaIndex: ayanaIndex ?? this.ayanaIndex,
      nameTe: nameTe ?? this.nameTe,
      nameEn: nameEn ?? this.nameEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ayanaIndex.present) {
      map['ayana_index'] = Variable<int>(ayanaIndex.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyanasCompanion(')
          ..write('ayanaIndex: $ayanaIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn')
          ..write(')'))
        .toString();
  }
}

class $TeluguMonthsTable extends TeluguMonths
    with TableInfo<$TeluguMonthsTable, TeluguMonth> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TeluguMonthsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthIndexMeta = const VerificationMeta(
    'monthIndex',
  );
  @override
  late final GeneratedColumn<int> monthIndex = GeneratedColumn<int>(
    'month_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _ruthuvuIndexMeta = const VerificationMeta(
    'ruthuvuIndex',
  );
  @override
  late final GeneratedColumn<int> ruthuvuIndex = GeneratedColumn<int>(
    'ruthuvu_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ruthuvus (ruthuvu_index)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    monthIndex,
    nameTe,
    nameEn,
    ruthuvuIndex,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'telugu_months';
  @override
  VerificationContext validateIntegrity(
    Insertable<TeluguMonth> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('month_index')) {
      context.handle(
        _monthIndexMeta,
        monthIndex.isAcceptableOrUnknown(data['month_index']!, _monthIndexMeta),
      );
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('ruthuvu_index')) {
      context.handle(
        _ruthuvuIndexMeta,
        ruthuvuIndex.isAcceptableOrUnknown(
          data['ruthuvu_index']!,
          _ruthuvuIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ruthuvuIndexMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {monthIndex};
  @override
  TeluguMonth map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TeluguMonth(
      monthIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_index'],
      )!,
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      ruthuvuIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ruthuvu_index'],
      )!,
    );
  }

  @override
  $TeluguMonthsTable createAlias(String alias) {
    return $TeluguMonthsTable(attachedDatabase, alias);
  }
}

class TeluguMonth extends DataClass implements Insertable<TeluguMonth> {
  final int monthIndex;
  final String nameTe;
  final String nameEn;
  final int ruthuvuIndex;
  const TeluguMonth({
    required this.monthIndex,
    required this.nameTe,
    required this.nameEn,
    required this.ruthuvuIndex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['month_index'] = Variable<int>(monthIndex);
    map['name_te'] = Variable<String>(nameTe);
    map['name_en'] = Variable<String>(nameEn);
    map['ruthuvu_index'] = Variable<int>(ruthuvuIndex);
    return map;
  }

  TeluguMonthsCompanion toCompanion(bool nullToAbsent) {
    return TeluguMonthsCompanion(
      monthIndex: Value(monthIndex),
      nameTe: Value(nameTe),
      nameEn: Value(nameEn),
      ruthuvuIndex: Value(ruthuvuIndex),
    );
  }

  factory TeluguMonth.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TeluguMonth(
      monthIndex: serializer.fromJson<int>(json['monthIndex']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      ruthuvuIndex: serializer.fromJson<int>(json['ruthuvuIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'monthIndex': serializer.toJson<int>(monthIndex),
      'nameTe': serializer.toJson<String>(nameTe),
      'nameEn': serializer.toJson<String>(nameEn),
      'ruthuvuIndex': serializer.toJson<int>(ruthuvuIndex),
    };
  }

  TeluguMonth copyWith({
    int? monthIndex,
    String? nameTe,
    String? nameEn,
    int? ruthuvuIndex,
  }) => TeluguMonth(
    monthIndex: monthIndex ?? this.monthIndex,
    nameTe: nameTe ?? this.nameTe,
    nameEn: nameEn ?? this.nameEn,
    ruthuvuIndex: ruthuvuIndex ?? this.ruthuvuIndex,
  );
  TeluguMonth copyWithCompanion(TeluguMonthsCompanion data) {
    return TeluguMonth(
      monthIndex: data.monthIndex.present
          ? data.monthIndex.value
          : this.monthIndex,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      ruthuvuIndex: data.ruthuvuIndex.present
          ? data.ruthuvuIndex.value
          : this.ruthuvuIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TeluguMonth(')
          ..write('monthIndex: $monthIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('ruthuvuIndex: $ruthuvuIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(monthIndex, nameTe, nameEn, ruthuvuIndex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TeluguMonth &&
          other.monthIndex == this.monthIndex &&
          other.nameTe == this.nameTe &&
          other.nameEn == this.nameEn &&
          other.ruthuvuIndex == this.ruthuvuIndex);
}

class TeluguMonthsCompanion extends UpdateCompanion<TeluguMonth> {
  final Value<int> monthIndex;
  final Value<String> nameTe;
  final Value<String> nameEn;
  final Value<int> ruthuvuIndex;
  const TeluguMonthsCompanion({
    this.monthIndex = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.ruthuvuIndex = const Value.absent(),
  });
  TeluguMonthsCompanion.insert({
    this.monthIndex = const Value.absent(),
    required String nameTe,
    required String nameEn,
    required int ruthuvuIndex,
  }) : nameTe = Value(nameTe),
       nameEn = Value(nameEn),
       ruthuvuIndex = Value(ruthuvuIndex);
  static Insertable<TeluguMonth> custom({
    Expression<int>? monthIndex,
    Expression<String>? nameTe,
    Expression<String>? nameEn,
    Expression<int>? ruthuvuIndex,
  }) {
    return RawValuesInsertable({
      if (monthIndex != null) 'month_index': monthIndex,
      if (nameTe != null) 'name_te': nameTe,
      if (nameEn != null) 'name_en': nameEn,
      if (ruthuvuIndex != null) 'ruthuvu_index': ruthuvuIndex,
    });
  }

  TeluguMonthsCompanion copyWith({
    Value<int>? monthIndex,
    Value<String>? nameTe,
    Value<String>? nameEn,
    Value<int>? ruthuvuIndex,
  }) {
    return TeluguMonthsCompanion(
      monthIndex: monthIndex ?? this.monthIndex,
      nameTe: nameTe ?? this.nameTe,
      nameEn: nameEn ?? this.nameEn,
      ruthuvuIndex: ruthuvuIndex ?? this.ruthuvuIndex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (monthIndex.present) {
      map['month_index'] = Variable<int>(monthIndex.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (ruthuvuIndex.present) {
      map['ruthuvu_index'] = Variable<int>(ruthuvuIndex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TeluguMonthsCompanion(')
          ..write('monthIndex: $monthIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('ruthuvuIndex: $ruthuvuIndex')
          ..write(')'))
        .toString();
  }
}

class $TithisTable extends Tithis with TableInfo<$TithisTable, Tithi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TithisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tithiIndexMeta = const VerificationMeta(
    'tithiIndex',
  );
  @override
  late final GeneratedColumn<int> tithiIndex = GeneratedColumn<int>(
    'tithi_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pakshaMeta = const VerificationMeta('paksha');
  @override
  late final GeneratedColumn<String> paksha = GeneratedColumn<String>(
    'paksha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pakshaDayMeta = const VerificationMeta(
    'pakshaDay',
  );
  @override
  late final GeneratedColumn<int> pakshaDay = GeneratedColumn<int>(
    'paksha_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _abbrevTeMeta = const VerificationMeta(
    'abbrevTe',
  );
  @override
  late final GeneratedColumn<String> abbrevTe = GeneratedColumn<String>(
    'abbrev_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tithiClassMeta = const VerificationMeta(
    'tithiClass',
  );
  @override
  late final GeneratedColumn<String> tithiClass = GeneratedColumn<String>(
    'tithi_class',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    tithiIndex,
    paksha,
    pakshaDay,
    nameTe,
    nameEn,
    abbrevTe,
    tithiClass,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tithis';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tithi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tithi_index')) {
      context.handle(
        _tithiIndexMeta,
        tithiIndex.isAcceptableOrUnknown(data['tithi_index']!, _tithiIndexMeta),
      );
    }
    if (data.containsKey('paksha')) {
      context.handle(
        _pakshaMeta,
        paksha.isAcceptableOrUnknown(data['paksha']!, _pakshaMeta),
      );
    } else if (isInserting) {
      context.missing(_pakshaMeta);
    }
    if (data.containsKey('paksha_day')) {
      context.handle(
        _pakshaDayMeta,
        pakshaDay.isAcceptableOrUnknown(data['paksha_day']!, _pakshaDayMeta),
      );
    } else if (isInserting) {
      context.missing(_pakshaDayMeta);
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('abbrev_te')) {
      context.handle(
        _abbrevTeMeta,
        abbrevTe.isAcceptableOrUnknown(data['abbrev_te']!, _abbrevTeMeta),
      );
    } else if (isInserting) {
      context.missing(_abbrevTeMeta);
    }
    if (data.containsKey('tithi_class')) {
      context.handle(
        _tithiClassMeta,
        tithiClass.isAcceptableOrUnknown(data['tithi_class']!, _tithiClassMeta),
      );
    } else if (isInserting) {
      context.missing(_tithiClassMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tithiIndex};
  @override
  Tithi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tithi(
      tithiIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tithi_index'],
      )!,
      paksha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paksha'],
      )!,
      pakshaDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paksha_day'],
      )!,
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      abbrevTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}abbrev_te'],
      )!,
      tithiClass: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tithi_class'],
      )!,
    );
  }

  @override
  $TithisTable createAlias(String alias) {
    return $TithisTable(attachedDatabase, alias);
  }
}

class Tithi extends DataClass implements Insertable<Tithi> {
  final int tithiIndex;
  final String paksha;
  final int pakshaDay;
  final String nameTe;
  final String nameEn;
  final String abbrevTe;
  final String tithiClass;
  const Tithi({
    required this.tithiIndex,
    required this.paksha,
    required this.pakshaDay,
    required this.nameTe,
    required this.nameEn,
    required this.abbrevTe,
    required this.tithiClass,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tithi_index'] = Variable<int>(tithiIndex);
    map['paksha'] = Variable<String>(paksha);
    map['paksha_day'] = Variable<int>(pakshaDay);
    map['name_te'] = Variable<String>(nameTe);
    map['name_en'] = Variable<String>(nameEn);
    map['abbrev_te'] = Variable<String>(abbrevTe);
    map['tithi_class'] = Variable<String>(tithiClass);
    return map;
  }

  TithisCompanion toCompanion(bool nullToAbsent) {
    return TithisCompanion(
      tithiIndex: Value(tithiIndex),
      paksha: Value(paksha),
      pakshaDay: Value(pakshaDay),
      nameTe: Value(nameTe),
      nameEn: Value(nameEn),
      abbrevTe: Value(abbrevTe),
      tithiClass: Value(tithiClass),
    );
  }

  factory Tithi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tithi(
      tithiIndex: serializer.fromJson<int>(json['tithiIndex']),
      paksha: serializer.fromJson<String>(json['paksha']),
      pakshaDay: serializer.fromJson<int>(json['pakshaDay']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      abbrevTe: serializer.fromJson<String>(json['abbrevTe']),
      tithiClass: serializer.fromJson<String>(json['tithiClass']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tithiIndex': serializer.toJson<int>(tithiIndex),
      'paksha': serializer.toJson<String>(paksha),
      'pakshaDay': serializer.toJson<int>(pakshaDay),
      'nameTe': serializer.toJson<String>(nameTe),
      'nameEn': serializer.toJson<String>(nameEn),
      'abbrevTe': serializer.toJson<String>(abbrevTe),
      'tithiClass': serializer.toJson<String>(tithiClass),
    };
  }

  Tithi copyWith({
    int? tithiIndex,
    String? paksha,
    int? pakshaDay,
    String? nameTe,
    String? nameEn,
    String? abbrevTe,
    String? tithiClass,
  }) => Tithi(
    tithiIndex: tithiIndex ?? this.tithiIndex,
    paksha: paksha ?? this.paksha,
    pakshaDay: pakshaDay ?? this.pakshaDay,
    nameTe: nameTe ?? this.nameTe,
    nameEn: nameEn ?? this.nameEn,
    abbrevTe: abbrevTe ?? this.abbrevTe,
    tithiClass: tithiClass ?? this.tithiClass,
  );
  Tithi copyWithCompanion(TithisCompanion data) {
    return Tithi(
      tithiIndex: data.tithiIndex.present
          ? data.tithiIndex.value
          : this.tithiIndex,
      paksha: data.paksha.present ? data.paksha.value : this.paksha,
      pakshaDay: data.pakshaDay.present ? data.pakshaDay.value : this.pakshaDay,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      abbrevTe: data.abbrevTe.present ? data.abbrevTe.value : this.abbrevTe,
      tithiClass: data.tithiClass.present
          ? data.tithiClass.value
          : this.tithiClass,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tithi(')
          ..write('tithiIndex: $tithiIndex, ')
          ..write('paksha: $paksha, ')
          ..write('pakshaDay: $pakshaDay, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('abbrevTe: $abbrevTe, ')
          ..write('tithiClass: $tithiClass')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    tithiIndex,
    paksha,
    pakshaDay,
    nameTe,
    nameEn,
    abbrevTe,
    tithiClass,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tithi &&
          other.tithiIndex == this.tithiIndex &&
          other.paksha == this.paksha &&
          other.pakshaDay == this.pakshaDay &&
          other.nameTe == this.nameTe &&
          other.nameEn == this.nameEn &&
          other.abbrevTe == this.abbrevTe &&
          other.tithiClass == this.tithiClass);
}

class TithisCompanion extends UpdateCompanion<Tithi> {
  final Value<int> tithiIndex;
  final Value<String> paksha;
  final Value<int> pakshaDay;
  final Value<String> nameTe;
  final Value<String> nameEn;
  final Value<String> abbrevTe;
  final Value<String> tithiClass;
  const TithisCompanion({
    this.tithiIndex = const Value.absent(),
    this.paksha = const Value.absent(),
    this.pakshaDay = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.abbrevTe = const Value.absent(),
    this.tithiClass = const Value.absent(),
  });
  TithisCompanion.insert({
    this.tithiIndex = const Value.absent(),
    required String paksha,
    required int pakshaDay,
    required String nameTe,
    required String nameEn,
    required String abbrevTe,
    required String tithiClass,
  }) : paksha = Value(paksha),
       pakshaDay = Value(pakshaDay),
       nameTe = Value(nameTe),
       nameEn = Value(nameEn),
       abbrevTe = Value(abbrevTe),
       tithiClass = Value(tithiClass);
  static Insertable<Tithi> custom({
    Expression<int>? tithiIndex,
    Expression<String>? paksha,
    Expression<int>? pakshaDay,
    Expression<String>? nameTe,
    Expression<String>? nameEn,
    Expression<String>? abbrevTe,
    Expression<String>? tithiClass,
  }) {
    return RawValuesInsertable({
      if (tithiIndex != null) 'tithi_index': tithiIndex,
      if (paksha != null) 'paksha': paksha,
      if (pakshaDay != null) 'paksha_day': pakshaDay,
      if (nameTe != null) 'name_te': nameTe,
      if (nameEn != null) 'name_en': nameEn,
      if (abbrevTe != null) 'abbrev_te': abbrevTe,
      if (tithiClass != null) 'tithi_class': tithiClass,
    });
  }

  TithisCompanion copyWith({
    Value<int>? tithiIndex,
    Value<String>? paksha,
    Value<int>? pakshaDay,
    Value<String>? nameTe,
    Value<String>? nameEn,
    Value<String>? abbrevTe,
    Value<String>? tithiClass,
  }) {
    return TithisCompanion(
      tithiIndex: tithiIndex ?? this.tithiIndex,
      paksha: paksha ?? this.paksha,
      pakshaDay: pakshaDay ?? this.pakshaDay,
      nameTe: nameTe ?? this.nameTe,
      nameEn: nameEn ?? this.nameEn,
      abbrevTe: abbrevTe ?? this.abbrevTe,
      tithiClass: tithiClass ?? this.tithiClass,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tithiIndex.present) {
      map['tithi_index'] = Variable<int>(tithiIndex.value);
    }
    if (paksha.present) {
      map['paksha'] = Variable<String>(paksha.value);
    }
    if (pakshaDay.present) {
      map['paksha_day'] = Variable<int>(pakshaDay.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (abbrevTe.present) {
      map['abbrev_te'] = Variable<String>(abbrevTe.value);
    }
    if (tithiClass.present) {
      map['tithi_class'] = Variable<String>(tithiClass.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TithisCompanion(')
          ..write('tithiIndex: $tithiIndex, ')
          ..write('paksha: $paksha, ')
          ..write('pakshaDay: $pakshaDay, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('abbrevTe: $abbrevTe, ')
          ..write('tithiClass: $tithiClass')
          ..write(')'))
        .toString();
  }
}

class $NakshatrasTable extends Nakshatras
    with TableInfo<$NakshatrasTable, Nakshatra> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NakshatrasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nakshatraIndexMeta = const VerificationMeta(
    'nakshatraIndex',
  );
  @override
  late final GeneratedColumn<int> nakshatraIndex = GeneratedColumn<int>(
    'nakshatra_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _startDegMeta = const VerificationMeta(
    'startDeg',
  );
  @override
  late final GeneratedColumn<double> startDeg = GeneratedColumn<double>(
    'start_deg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDegMeta = const VerificationMeta('endDeg');
  @override
  late final GeneratedColumn<double> endDeg = GeneratedColumn<double>(
    'end_deg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _varjyamOffsetGhatisMeta =
      const VerificationMeta('varjyamOffsetGhatis');
  @override
  late final GeneratedColumn<double> varjyamOffsetGhatis =
      GeneratedColumn<double>(
        'varjyam_offset_ghatis',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _varjyamSecondaryOffsetGhatisMeta =
      const VerificationMeta('varjyamSecondaryOffsetGhatis');
  @override
  late final GeneratedColumn<double> varjyamSecondaryOffsetGhatis =
      GeneratedColumn<double>(
        'varjyam_secondary_offset_ghatis',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _amritaOffsetGhatisMeta =
      const VerificationMeta('amritaOffsetGhatis');
  @override
  late final GeneratedColumn<double> amritaOffsetGhatis =
      GeneratedColumn<double>(
        'amrita_offset_ghatis',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    nakshatraIndex,
    nameTe,
    nameEn,
    startDeg,
    endDeg,
    varjyamOffsetGhatis,
    varjyamSecondaryOffsetGhatis,
    amritaOffsetGhatis,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nakshatras';
  @override
  VerificationContext validateIntegrity(
    Insertable<Nakshatra> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('nakshatra_index')) {
      context.handle(
        _nakshatraIndexMeta,
        nakshatraIndex.isAcceptableOrUnknown(
          data['nakshatra_index']!,
          _nakshatraIndexMeta,
        ),
      );
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('start_deg')) {
      context.handle(
        _startDegMeta,
        startDeg.isAcceptableOrUnknown(data['start_deg']!, _startDegMeta),
      );
    } else if (isInserting) {
      context.missing(_startDegMeta);
    }
    if (data.containsKey('end_deg')) {
      context.handle(
        _endDegMeta,
        endDeg.isAcceptableOrUnknown(data['end_deg']!, _endDegMeta),
      );
    } else if (isInserting) {
      context.missing(_endDegMeta);
    }
    if (data.containsKey('varjyam_offset_ghatis')) {
      context.handle(
        _varjyamOffsetGhatisMeta,
        varjyamOffsetGhatis.isAcceptableOrUnknown(
          data['varjyam_offset_ghatis']!,
          _varjyamOffsetGhatisMeta,
        ),
      );
    }
    if (data.containsKey('varjyam_secondary_offset_ghatis')) {
      context.handle(
        _varjyamSecondaryOffsetGhatisMeta,
        varjyamSecondaryOffsetGhatis.isAcceptableOrUnknown(
          data['varjyam_secondary_offset_ghatis']!,
          _varjyamSecondaryOffsetGhatisMeta,
        ),
      );
    }
    if (data.containsKey('amrita_offset_ghatis')) {
      context.handle(
        _amritaOffsetGhatisMeta,
        amritaOffsetGhatis.isAcceptableOrUnknown(
          data['amrita_offset_ghatis']!,
          _amritaOffsetGhatisMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nakshatraIndex};
  @override
  Nakshatra map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Nakshatra(
      nakshatraIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nakshatra_index'],
      )!,
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      startDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_deg'],
      )!,
      endDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_deg'],
      )!,
      varjyamOffsetGhatis: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}varjyam_offset_ghatis'],
      ),
      varjyamSecondaryOffsetGhatis: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}varjyam_secondary_offset_ghatis'],
      ),
      amritaOffsetGhatis: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amrita_offset_ghatis'],
      ),
    );
  }

  @override
  $NakshatrasTable createAlias(String alias) {
    return $NakshatrasTable(attachedDatabase, alias);
  }
}

class Nakshatra extends DataClass implements Insertable<Nakshatra> {
  final int nakshatraIndex;
  final String nameTe;
  final String nameEn;
  final double startDeg;
  final double endDeg;
  final double? varjyamOffsetGhatis;
  final double? varjyamSecondaryOffsetGhatis;
  final double? amritaOffsetGhatis;
  const Nakshatra({
    required this.nakshatraIndex,
    required this.nameTe,
    required this.nameEn,
    required this.startDeg,
    required this.endDeg,
    this.varjyamOffsetGhatis,
    this.varjyamSecondaryOffsetGhatis,
    this.amritaOffsetGhatis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['nakshatra_index'] = Variable<int>(nakshatraIndex);
    map['name_te'] = Variable<String>(nameTe);
    map['name_en'] = Variable<String>(nameEn);
    map['start_deg'] = Variable<double>(startDeg);
    map['end_deg'] = Variable<double>(endDeg);
    if (!nullToAbsent || varjyamOffsetGhatis != null) {
      map['varjyam_offset_ghatis'] = Variable<double>(varjyamOffsetGhatis);
    }
    if (!nullToAbsent || varjyamSecondaryOffsetGhatis != null) {
      map['varjyam_secondary_offset_ghatis'] = Variable<double>(
        varjyamSecondaryOffsetGhatis,
      );
    }
    if (!nullToAbsent || amritaOffsetGhatis != null) {
      map['amrita_offset_ghatis'] = Variable<double>(amritaOffsetGhatis);
    }
    return map;
  }

  NakshatrasCompanion toCompanion(bool nullToAbsent) {
    return NakshatrasCompanion(
      nakshatraIndex: Value(nakshatraIndex),
      nameTe: Value(nameTe),
      nameEn: Value(nameEn),
      startDeg: Value(startDeg),
      endDeg: Value(endDeg),
      varjyamOffsetGhatis: varjyamOffsetGhatis == null && nullToAbsent
          ? const Value.absent()
          : Value(varjyamOffsetGhatis),
      varjyamSecondaryOffsetGhatis:
          varjyamSecondaryOffsetGhatis == null && nullToAbsent
          ? const Value.absent()
          : Value(varjyamSecondaryOffsetGhatis),
      amritaOffsetGhatis: amritaOffsetGhatis == null && nullToAbsent
          ? const Value.absent()
          : Value(amritaOffsetGhatis),
    );
  }

  factory Nakshatra.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Nakshatra(
      nakshatraIndex: serializer.fromJson<int>(json['nakshatraIndex']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      startDeg: serializer.fromJson<double>(json['startDeg']),
      endDeg: serializer.fromJson<double>(json['endDeg']),
      varjyamOffsetGhatis: serializer.fromJson<double?>(
        json['varjyamOffsetGhatis'],
      ),
      varjyamSecondaryOffsetGhatis: serializer.fromJson<double?>(
        json['varjyamSecondaryOffsetGhatis'],
      ),
      amritaOffsetGhatis: serializer.fromJson<double?>(
        json['amritaOffsetGhatis'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nakshatraIndex': serializer.toJson<int>(nakshatraIndex),
      'nameTe': serializer.toJson<String>(nameTe),
      'nameEn': serializer.toJson<String>(nameEn),
      'startDeg': serializer.toJson<double>(startDeg),
      'endDeg': serializer.toJson<double>(endDeg),
      'varjyamOffsetGhatis': serializer.toJson<double?>(varjyamOffsetGhatis),
      'varjyamSecondaryOffsetGhatis': serializer.toJson<double?>(
        varjyamSecondaryOffsetGhatis,
      ),
      'amritaOffsetGhatis': serializer.toJson<double?>(amritaOffsetGhatis),
    };
  }

  Nakshatra copyWith({
    int? nakshatraIndex,
    String? nameTe,
    String? nameEn,
    double? startDeg,
    double? endDeg,
    Value<double?> varjyamOffsetGhatis = const Value.absent(),
    Value<double?> varjyamSecondaryOffsetGhatis = const Value.absent(),
    Value<double?> amritaOffsetGhatis = const Value.absent(),
  }) => Nakshatra(
    nakshatraIndex: nakshatraIndex ?? this.nakshatraIndex,
    nameTe: nameTe ?? this.nameTe,
    nameEn: nameEn ?? this.nameEn,
    startDeg: startDeg ?? this.startDeg,
    endDeg: endDeg ?? this.endDeg,
    varjyamOffsetGhatis: varjyamOffsetGhatis.present
        ? varjyamOffsetGhatis.value
        : this.varjyamOffsetGhatis,
    varjyamSecondaryOffsetGhatis: varjyamSecondaryOffsetGhatis.present
        ? varjyamSecondaryOffsetGhatis.value
        : this.varjyamSecondaryOffsetGhatis,
    amritaOffsetGhatis: amritaOffsetGhatis.present
        ? amritaOffsetGhatis.value
        : this.amritaOffsetGhatis,
  );
  Nakshatra copyWithCompanion(NakshatrasCompanion data) {
    return Nakshatra(
      nakshatraIndex: data.nakshatraIndex.present
          ? data.nakshatraIndex.value
          : this.nakshatraIndex,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      startDeg: data.startDeg.present ? data.startDeg.value : this.startDeg,
      endDeg: data.endDeg.present ? data.endDeg.value : this.endDeg,
      varjyamOffsetGhatis: data.varjyamOffsetGhatis.present
          ? data.varjyamOffsetGhatis.value
          : this.varjyamOffsetGhatis,
      varjyamSecondaryOffsetGhatis: data.varjyamSecondaryOffsetGhatis.present
          ? data.varjyamSecondaryOffsetGhatis.value
          : this.varjyamSecondaryOffsetGhatis,
      amritaOffsetGhatis: data.amritaOffsetGhatis.present
          ? data.amritaOffsetGhatis.value
          : this.amritaOffsetGhatis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Nakshatra(')
          ..write('nakshatraIndex: $nakshatraIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('startDeg: $startDeg, ')
          ..write('endDeg: $endDeg, ')
          ..write('varjyamOffsetGhatis: $varjyamOffsetGhatis, ')
          ..write(
            'varjyamSecondaryOffsetGhatis: $varjyamSecondaryOffsetGhatis, ',
          )
          ..write('amritaOffsetGhatis: $amritaOffsetGhatis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    nakshatraIndex,
    nameTe,
    nameEn,
    startDeg,
    endDeg,
    varjyamOffsetGhatis,
    varjyamSecondaryOffsetGhatis,
    amritaOffsetGhatis,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Nakshatra &&
          other.nakshatraIndex == this.nakshatraIndex &&
          other.nameTe == this.nameTe &&
          other.nameEn == this.nameEn &&
          other.startDeg == this.startDeg &&
          other.endDeg == this.endDeg &&
          other.varjyamOffsetGhatis == this.varjyamOffsetGhatis &&
          other.varjyamSecondaryOffsetGhatis ==
              this.varjyamSecondaryOffsetGhatis &&
          other.amritaOffsetGhatis == this.amritaOffsetGhatis);
}

class NakshatrasCompanion extends UpdateCompanion<Nakshatra> {
  final Value<int> nakshatraIndex;
  final Value<String> nameTe;
  final Value<String> nameEn;
  final Value<double> startDeg;
  final Value<double> endDeg;
  final Value<double?> varjyamOffsetGhatis;
  final Value<double?> varjyamSecondaryOffsetGhatis;
  final Value<double?> amritaOffsetGhatis;
  const NakshatrasCompanion({
    this.nakshatraIndex = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.startDeg = const Value.absent(),
    this.endDeg = const Value.absent(),
    this.varjyamOffsetGhatis = const Value.absent(),
    this.varjyamSecondaryOffsetGhatis = const Value.absent(),
    this.amritaOffsetGhatis = const Value.absent(),
  });
  NakshatrasCompanion.insert({
    this.nakshatraIndex = const Value.absent(),
    required String nameTe,
    required String nameEn,
    required double startDeg,
    required double endDeg,
    this.varjyamOffsetGhatis = const Value.absent(),
    this.varjyamSecondaryOffsetGhatis = const Value.absent(),
    this.amritaOffsetGhatis = const Value.absent(),
  }) : nameTe = Value(nameTe),
       nameEn = Value(nameEn),
       startDeg = Value(startDeg),
       endDeg = Value(endDeg);
  static Insertable<Nakshatra> custom({
    Expression<int>? nakshatraIndex,
    Expression<String>? nameTe,
    Expression<String>? nameEn,
    Expression<double>? startDeg,
    Expression<double>? endDeg,
    Expression<double>? varjyamOffsetGhatis,
    Expression<double>? varjyamSecondaryOffsetGhatis,
    Expression<double>? amritaOffsetGhatis,
  }) {
    return RawValuesInsertable({
      if (nakshatraIndex != null) 'nakshatra_index': nakshatraIndex,
      if (nameTe != null) 'name_te': nameTe,
      if (nameEn != null) 'name_en': nameEn,
      if (startDeg != null) 'start_deg': startDeg,
      if (endDeg != null) 'end_deg': endDeg,
      if (varjyamOffsetGhatis != null)
        'varjyam_offset_ghatis': varjyamOffsetGhatis,
      if (varjyamSecondaryOffsetGhatis != null)
        'varjyam_secondary_offset_ghatis': varjyamSecondaryOffsetGhatis,
      if (amritaOffsetGhatis != null)
        'amrita_offset_ghatis': amritaOffsetGhatis,
    });
  }

  NakshatrasCompanion copyWith({
    Value<int>? nakshatraIndex,
    Value<String>? nameTe,
    Value<String>? nameEn,
    Value<double>? startDeg,
    Value<double>? endDeg,
    Value<double?>? varjyamOffsetGhatis,
    Value<double?>? varjyamSecondaryOffsetGhatis,
    Value<double?>? amritaOffsetGhatis,
  }) {
    return NakshatrasCompanion(
      nakshatraIndex: nakshatraIndex ?? this.nakshatraIndex,
      nameTe: nameTe ?? this.nameTe,
      nameEn: nameEn ?? this.nameEn,
      startDeg: startDeg ?? this.startDeg,
      endDeg: endDeg ?? this.endDeg,
      varjyamOffsetGhatis: varjyamOffsetGhatis ?? this.varjyamOffsetGhatis,
      varjyamSecondaryOffsetGhatis:
          varjyamSecondaryOffsetGhatis ?? this.varjyamSecondaryOffsetGhatis,
      amritaOffsetGhatis: amritaOffsetGhatis ?? this.amritaOffsetGhatis,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nakshatraIndex.present) {
      map['nakshatra_index'] = Variable<int>(nakshatraIndex.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (startDeg.present) {
      map['start_deg'] = Variable<double>(startDeg.value);
    }
    if (endDeg.present) {
      map['end_deg'] = Variable<double>(endDeg.value);
    }
    if (varjyamOffsetGhatis.present) {
      map['varjyam_offset_ghatis'] = Variable<double>(
        varjyamOffsetGhatis.value,
      );
    }
    if (varjyamSecondaryOffsetGhatis.present) {
      map['varjyam_secondary_offset_ghatis'] = Variable<double>(
        varjyamSecondaryOffsetGhatis.value,
      );
    }
    if (amritaOffsetGhatis.present) {
      map['amrita_offset_ghatis'] = Variable<double>(amritaOffsetGhatis.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NakshatrasCompanion(')
          ..write('nakshatraIndex: $nakshatraIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('startDeg: $startDeg, ')
          ..write('endDeg: $endDeg, ')
          ..write('varjyamOffsetGhatis: $varjyamOffsetGhatis, ')
          ..write(
            'varjyamSecondaryOffsetGhatis: $varjyamSecondaryOffsetGhatis, ',
          )
          ..write('amritaOffsetGhatis: $amritaOffsetGhatis')
          ..write(')'))
        .toString();
  }
}

class $YogasTable extends Yogas with TableInfo<$YogasTable, Yoga> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $YogasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _yogaIndexMeta = const VerificationMeta(
    'yogaIndex',
  );
  @override
  late final GeneratedColumn<int> yogaIndex = GeneratedColumn<int>(
    'yoga_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _auspiciousnessMeta = const VerificationMeta(
    'auspiciousness',
  );
  @override
  late final GeneratedColumn<String> auspiciousness = GeneratedColumn<String>(
    'auspiciousness',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    yogaIndex,
    nameTe,
    nameEn,
    auspiciousness,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'yogas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Yoga> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('yoga_index')) {
      context.handle(
        _yogaIndexMeta,
        yogaIndex.isAcceptableOrUnknown(data['yoga_index']!, _yogaIndexMeta),
      );
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('auspiciousness')) {
      context.handle(
        _auspiciousnessMeta,
        auspiciousness.isAcceptableOrUnknown(
          data['auspiciousness']!,
          _auspiciousnessMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_auspiciousnessMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {yogaIndex};
  @override
  Yoga map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Yoga(
      yogaIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}yoga_index'],
      )!,
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      auspiciousness: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auspiciousness'],
      )!,
    );
  }

  @override
  $YogasTable createAlias(String alias) {
    return $YogasTable(attachedDatabase, alias);
  }
}

class Yoga extends DataClass implements Insertable<Yoga> {
  final int yogaIndex;
  final String nameTe;
  final String nameEn;
  final String auspiciousness;
  const Yoga({
    required this.yogaIndex,
    required this.nameTe,
    required this.nameEn,
    required this.auspiciousness,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['yoga_index'] = Variable<int>(yogaIndex);
    map['name_te'] = Variable<String>(nameTe);
    map['name_en'] = Variable<String>(nameEn);
    map['auspiciousness'] = Variable<String>(auspiciousness);
    return map;
  }

  YogasCompanion toCompanion(bool nullToAbsent) {
    return YogasCompanion(
      yogaIndex: Value(yogaIndex),
      nameTe: Value(nameTe),
      nameEn: Value(nameEn),
      auspiciousness: Value(auspiciousness),
    );
  }

  factory Yoga.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Yoga(
      yogaIndex: serializer.fromJson<int>(json['yogaIndex']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      auspiciousness: serializer.fromJson<String>(json['auspiciousness']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'yogaIndex': serializer.toJson<int>(yogaIndex),
      'nameTe': serializer.toJson<String>(nameTe),
      'nameEn': serializer.toJson<String>(nameEn),
      'auspiciousness': serializer.toJson<String>(auspiciousness),
    };
  }

  Yoga copyWith({
    int? yogaIndex,
    String? nameTe,
    String? nameEn,
    String? auspiciousness,
  }) => Yoga(
    yogaIndex: yogaIndex ?? this.yogaIndex,
    nameTe: nameTe ?? this.nameTe,
    nameEn: nameEn ?? this.nameEn,
    auspiciousness: auspiciousness ?? this.auspiciousness,
  );
  Yoga copyWithCompanion(YogasCompanion data) {
    return Yoga(
      yogaIndex: data.yogaIndex.present ? data.yogaIndex.value : this.yogaIndex,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      auspiciousness: data.auspiciousness.present
          ? data.auspiciousness.value
          : this.auspiciousness,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Yoga(')
          ..write('yogaIndex: $yogaIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('auspiciousness: $auspiciousness')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(yogaIndex, nameTe, nameEn, auspiciousness);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Yoga &&
          other.yogaIndex == this.yogaIndex &&
          other.nameTe == this.nameTe &&
          other.nameEn == this.nameEn &&
          other.auspiciousness == this.auspiciousness);
}

class YogasCompanion extends UpdateCompanion<Yoga> {
  final Value<int> yogaIndex;
  final Value<String> nameTe;
  final Value<String> nameEn;
  final Value<String> auspiciousness;
  const YogasCompanion({
    this.yogaIndex = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.auspiciousness = const Value.absent(),
  });
  YogasCompanion.insert({
    this.yogaIndex = const Value.absent(),
    required String nameTe,
    required String nameEn,
    required String auspiciousness,
  }) : nameTe = Value(nameTe),
       nameEn = Value(nameEn),
       auspiciousness = Value(auspiciousness);
  static Insertable<Yoga> custom({
    Expression<int>? yogaIndex,
    Expression<String>? nameTe,
    Expression<String>? nameEn,
    Expression<String>? auspiciousness,
  }) {
    return RawValuesInsertable({
      if (yogaIndex != null) 'yoga_index': yogaIndex,
      if (nameTe != null) 'name_te': nameTe,
      if (nameEn != null) 'name_en': nameEn,
      if (auspiciousness != null) 'auspiciousness': auspiciousness,
    });
  }

  YogasCompanion copyWith({
    Value<int>? yogaIndex,
    Value<String>? nameTe,
    Value<String>? nameEn,
    Value<String>? auspiciousness,
  }) {
    return YogasCompanion(
      yogaIndex: yogaIndex ?? this.yogaIndex,
      nameTe: nameTe ?? this.nameTe,
      nameEn: nameEn ?? this.nameEn,
      auspiciousness: auspiciousness ?? this.auspiciousness,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (yogaIndex.present) {
      map['yoga_index'] = Variable<int>(yogaIndex.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (auspiciousness.present) {
      map['auspiciousness'] = Variable<String>(auspiciousness.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('YogasCompanion(')
          ..write('yogaIndex: $yogaIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('auspiciousness: $auspiciousness')
          ..write(')'))
        .toString();
  }
}

class $KaranasTable extends Karanas with TableInfo<$KaranasTable, Karana> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KaranasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _karanaIndexMeta = const VerificationMeta(
    'karanaIndex',
  );
  @override
  late final GeneratedColumn<int> karanaIndex = GeneratedColumn<int>(
    'karana_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _karanaKindMeta = const VerificationMeta(
    'karanaKind',
  );
  @override
  late final GeneratedColumn<String> karanaKind = GeneratedColumn<String>(
    'karana_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _charaCycleOrderMeta = const VerificationMeta(
    'charaCycleOrder',
  );
  @override
  late final GeneratedColumn<int> charaCycleOrder = GeneratedColumn<int>(
    'chara_cycle_order',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    karanaIndex,
    karanaKind,
    charaCycleOrder,
    nameTe,
    nameEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'karanas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Karana> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('karana_index')) {
      context.handle(
        _karanaIndexMeta,
        karanaIndex.isAcceptableOrUnknown(
          data['karana_index']!,
          _karanaIndexMeta,
        ),
      );
    }
    if (data.containsKey('karana_kind')) {
      context.handle(
        _karanaKindMeta,
        karanaKind.isAcceptableOrUnknown(data['karana_kind']!, _karanaKindMeta),
      );
    } else if (isInserting) {
      context.missing(_karanaKindMeta);
    }
    if (data.containsKey('chara_cycle_order')) {
      context.handle(
        _charaCycleOrderMeta,
        charaCycleOrder.isAcceptableOrUnknown(
          data['chara_cycle_order']!,
          _charaCycleOrderMeta,
        ),
      );
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {karanaIndex};
  @override
  Karana map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Karana(
      karanaIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}karana_index'],
      )!,
      karanaKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}karana_kind'],
      )!,
      charaCycleOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chara_cycle_order'],
      ),
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
    );
  }

  @override
  $KaranasTable createAlias(String alias) {
    return $KaranasTable(attachedDatabase, alias);
  }
}

class Karana extends DataClass implements Insertable<Karana> {
  final int karanaIndex;
  final String karanaKind;
  final int? charaCycleOrder;
  final String nameTe;
  final String nameEn;
  const Karana({
    required this.karanaIndex,
    required this.karanaKind,
    this.charaCycleOrder,
    required this.nameTe,
    required this.nameEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['karana_index'] = Variable<int>(karanaIndex);
    map['karana_kind'] = Variable<String>(karanaKind);
    if (!nullToAbsent || charaCycleOrder != null) {
      map['chara_cycle_order'] = Variable<int>(charaCycleOrder);
    }
    map['name_te'] = Variable<String>(nameTe);
    map['name_en'] = Variable<String>(nameEn);
    return map;
  }

  KaranasCompanion toCompanion(bool nullToAbsent) {
    return KaranasCompanion(
      karanaIndex: Value(karanaIndex),
      karanaKind: Value(karanaKind),
      charaCycleOrder: charaCycleOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(charaCycleOrder),
      nameTe: Value(nameTe),
      nameEn: Value(nameEn),
    );
  }

  factory Karana.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Karana(
      karanaIndex: serializer.fromJson<int>(json['karanaIndex']),
      karanaKind: serializer.fromJson<String>(json['karanaKind']),
      charaCycleOrder: serializer.fromJson<int?>(json['charaCycleOrder']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'karanaIndex': serializer.toJson<int>(karanaIndex),
      'karanaKind': serializer.toJson<String>(karanaKind),
      'charaCycleOrder': serializer.toJson<int?>(charaCycleOrder),
      'nameTe': serializer.toJson<String>(nameTe),
      'nameEn': serializer.toJson<String>(nameEn),
    };
  }

  Karana copyWith({
    int? karanaIndex,
    String? karanaKind,
    Value<int?> charaCycleOrder = const Value.absent(),
    String? nameTe,
    String? nameEn,
  }) => Karana(
    karanaIndex: karanaIndex ?? this.karanaIndex,
    karanaKind: karanaKind ?? this.karanaKind,
    charaCycleOrder: charaCycleOrder.present
        ? charaCycleOrder.value
        : this.charaCycleOrder,
    nameTe: nameTe ?? this.nameTe,
    nameEn: nameEn ?? this.nameEn,
  );
  Karana copyWithCompanion(KaranasCompanion data) {
    return Karana(
      karanaIndex: data.karanaIndex.present
          ? data.karanaIndex.value
          : this.karanaIndex,
      karanaKind: data.karanaKind.present
          ? data.karanaKind.value
          : this.karanaKind,
      charaCycleOrder: data.charaCycleOrder.present
          ? data.charaCycleOrder.value
          : this.charaCycleOrder,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Karana(')
          ..write('karanaIndex: $karanaIndex, ')
          ..write('karanaKind: $karanaKind, ')
          ..write('charaCycleOrder: $charaCycleOrder, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(karanaIndex, karanaKind, charaCycleOrder, nameTe, nameEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Karana &&
          other.karanaIndex == this.karanaIndex &&
          other.karanaKind == this.karanaKind &&
          other.charaCycleOrder == this.charaCycleOrder &&
          other.nameTe == this.nameTe &&
          other.nameEn == this.nameEn);
}

class KaranasCompanion extends UpdateCompanion<Karana> {
  final Value<int> karanaIndex;
  final Value<String> karanaKind;
  final Value<int?> charaCycleOrder;
  final Value<String> nameTe;
  final Value<String> nameEn;
  const KaranasCompanion({
    this.karanaIndex = const Value.absent(),
    this.karanaKind = const Value.absent(),
    this.charaCycleOrder = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.nameEn = const Value.absent(),
  });
  KaranasCompanion.insert({
    this.karanaIndex = const Value.absent(),
    required String karanaKind,
    this.charaCycleOrder = const Value.absent(),
    required String nameTe,
    required String nameEn,
  }) : karanaKind = Value(karanaKind),
       nameTe = Value(nameTe),
       nameEn = Value(nameEn);
  static Insertable<Karana> custom({
    Expression<int>? karanaIndex,
    Expression<String>? karanaKind,
    Expression<int>? charaCycleOrder,
    Expression<String>? nameTe,
    Expression<String>? nameEn,
  }) {
    return RawValuesInsertable({
      if (karanaIndex != null) 'karana_index': karanaIndex,
      if (karanaKind != null) 'karana_kind': karanaKind,
      if (charaCycleOrder != null) 'chara_cycle_order': charaCycleOrder,
      if (nameTe != null) 'name_te': nameTe,
      if (nameEn != null) 'name_en': nameEn,
    });
  }

  KaranasCompanion copyWith({
    Value<int>? karanaIndex,
    Value<String>? karanaKind,
    Value<int?>? charaCycleOrder,
    Value<String>? nameTe,
    Value<String>? nameEn,
  }) {
    return KaranasCompanion(
      karanaIndex: karanaIndex ?? this.karanaIndex,
      karanaKind: karanaKind ?? this.karanaKind,
      charaCycleOrder: charaCycleOrder ?? this.charaCycleOrder,
      nameTe: nameTe ?? this.nameTe,
      nameEn: nameEn ?? this.nameEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (karanaIndex.present) {
      map['karana_index'] = Variable<int>(karanaIndex.value);
    }
    if (karanaKind.present) {
      map['karana_kind'] = Variable<String>(karanaKind.value);
    }
    if (charaCycleOrder.present) {
      map['chara_cycle_order'] = Variable<int>(charaCycleOrder.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KaranasCompanion(')
          ..write('karanaIndex: $karanaIndex, ')
          ..write('karanaKind: $karanaKind, ')
          ..write('charaCycleOrder: $charaCycleOrder, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn')
          ..write(')'))
        .toString();
  }
}

class $VaaramsTable extends Vaarams with TableInfo<$VaaramsTable, Vaaram> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaaramsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weekdayIsoMeta = const VerificationMeta(
    'weekdayIso',
  );
  @override
  late final GeneratedColumn<int> weekdayIso = GeneratedColumn<int>(
    'weekday_iso',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sanskritNameTeMeta = const VerificationMeta(
    'sanskritNameTe',
  );
  @override
  late final GeneratedColumn<String> sanskritNameTe = GeneratedColumn<String>(
    'sanskrit_name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _abbrevTeMeta = const VerificationMeta(
    'abbrevTe',
  );
  @override
  late final GeneratedColumn<String> abbrevTe = GeneratedColumn<String>(
    'abbrev_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rahuOctantMeta = const VerificationMeta(
    'rahuOctant',
  );
  @override
  late final GeneratedColumn<int> rahuOctant = GeneratedColumn<int>(
    'rahu_octant',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yamaOctantMeta = const VerificationMeta(
    'yamaOctant',
  );
  @override
  late final GeneratedColumn<int> yamaOctant = GeneratedColumn<int>(
    'yama_octant',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gulikaOctantMeta = const VerificationMeta(
    'gulikaOctant',
  );
  @override
  late final GeneratedColumn<int> gulikaOctant = GeneratedColumn<int>(
    'gulika_octant',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durmuhurthamSlotsJsonMeta =
      const VerificationMeta('durmuhurthamSlotsJson');
  @override
  late final GeneratedColumn<String> durmuhurthamSlotsJson =
      GeneratedColumn<String>(
        'durmuhurtham_slots_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    weekdayIso,
    nameTe,
    sanskritNameTe,
    nameEn,
    abbrevTe,
    rahuOctant,
    yamaOctant,
    gulikaOctant,
    durmuhurthamSlotsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vaarams';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vaaram> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('weekday_iso')) {
      context.handle(
        _weekdayIsoMeta,
        weekdayIso.isAcceptableOrUnknown(data['weekday_iso']!, _weekdayIsoMeta),
      );
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('sanskrit_name_te')) {
      context.handle(
        _sanskritNameTeMeta,
        sanskritNameTe.isAcceptableOrUnknown(
          data['sanskrit_name_te']!,
          _sanskritNameTeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sanskritNameTeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('abbrev_te')) {
      context.handle(
        _abbrevTeMeta,
        abbrevTe.isAcceptableOrUnknown(data['abbrev_te']!, _abbrevTeMeta),
      );
    } else if (isInserting) {
      context.missing(_abbrevTeMeta);
    }
    if (data.containsKey('rahu_octant')) {
      context.handle(
        _rahuOctantMeta,
        rahuOctant.isAcceptableOrUnknown(data['rahu_octant']!, _rahuOctantMeta),
      );
    } else if (isInserting) {
      context.missing(_rahuOctantMeta);
    }
    if (data.containsKey('yama_octant')) {
      context.handle(
        _yamaOctantMeta,
        yamaOctant.isAcceptableOrUnknown(data['yama_octant']!, _yamaOctantMeta),
      );
    } else if (isInserting) {
      context.missing(_yamaOctantMeta);
    }
    if (data.containsKey('gulika_octant')) {
      context.handle(
        _gulikaOctantMeta,
        gulikaOctant.isAcceptableOrUnknown(
          data['gulika_octant']!,
          _gulikaOctantMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gulikaOctantMeta);
    }
    if (data.containsKey('durmuhurtham_slots_json')) {
      context.handle(
        _durmuhurthamSlotsJsonMeta,
        durmuhurthamSlotsJson.isAcceptableOrUnknown(
          data['durmuhurtham_slots_json']!,
          _durmuhurthamSlotsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {weekdayIso};
  @override
  Vaaram map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vaaram(
      weekdayIso: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday_iso'],
      )!,
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      sanskritNameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sanskrit_name_te'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      abbrevTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}abbrev_te'],
      )!,
      rahuOctant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rahu_octant'],
      )!,
      yamaOctant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}yama_octant'],
      )!,
      gulikaOctant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gulika_octant'],
      )!,
      durmuhurthamSlotsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}durmuhurtham_slots_json'],
      ),
    );
  }

  @override
  $VaaramsTable createAlias(String alias) {
    return $VaaramsTable(attachedDatabase, alias);
  }
}

class Vaaram extends DataClass implements Insertable<Vaaram> {
  final int weekdayIso;
  final String nameTe;
  final String sanskritNameTe;
  final String nameEn;
  final String abbrevTe;
  final int rahuOctant;
  final int yamaOctant;
  final int gulikaOctant;
  final String? durmuhurthamSlotsJson;
  const Vaaram({
    required this.weekdayIso,
    required this.nameTe,
    required this.sanskritNameTe,
    required this.nameEn,
    required this.abbrevTe,
    required this.rahuOctant,
    required this.yamaOctant,
    required this.gulikaOctant,
    this.durmuhurthamSlotsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['weekday_iso'] = Variable<int>(weekdayIso);
    map['name_te'] = Variable<String>(nameTe);
    map['sanskrit_name_te'] = Variable<String>(sanskritNameTe);
    map['name_en'] = Variable<String>(nameEn);
    map['abbrev_te'] = Variable<String>(abbrevTe);
    map['rahu_octant'] = Variable<int>(rahuOctant);
    map['yama_octant'] = Variable<int>(yamaOctant);
    map['gulika_octant'] = Variable<int>(gulikaOctant);
    if (!nullToAbsent || durmuhurthamSlotsJson != null) {
      map['durmuhurtham_slots_json'] = Variable<String>(durmuhurthamSlotsJson);
    }
    return map;
  }

  VaaramsCompanion toCompanion(bool nullToAbsent) {
    return VaaramsCompanion(
      weekdayIso: Value(weekdayIso),
      nameTe: Value(nameTe),
      sanskritNameTe: Value(sanskritNameTe),
      nameEn: Value(nameEn),
      abbrevTe: Value(abbrevTe),
      rahuOctant: Value(rahuOctant),
      yamaOctant: Value(yamaOctant),
      gulikaOctant: Value(gulikaOctant),
      durmuhurthamSlotsJson: durmuhurthamSlotsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(durmuhurthamSlotsJson),
    );
  }

  factory Vaaram.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vaaram(
      weekdayIso: serializer.fromJson<int>(json['weekdayIso']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      sanskritNameTe: serializer.fromJson<String>(json['sanskritNameTe']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      abbrevTe: serializer.fromJson<String>(json['abbrevTe']),
      rahuOctant: serializer.fromJson<int>(json['rahuOctant']),
      yamaOctant: serializer.fromJson<int>(json['yamaOctant']),
      gulikaOctant: serializer.fromJson<int>(json['gulikaOctant']),
      durmuhurthamSlotsJson: serializer.fromJson<String?>(
        json['durmuhurthamSlotsJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'weekdayIso': serializer.toJson<int>(weekdayIso),
      'nameTe': serializer.toJson<String>(nameTe),
      'sanskritNameTe': serializer.toJson<String>(sanskritNameTe),
      'nameEn': serializer.toJson<String>(nameEn),
      'abbrevTe': serializer.toJson<String>(abbrevTe),
      'rahuOctant': serializer.toJson<int>(rahuOctant),
      'yamaOctant': serializer.toJson<int>(yamaOctant),
      'gulikaOctant': serializer.toJson<int>(gulikaOctant),
      'durmuhurthamSlotsJson': serializer.toJson<String?>(
        durmuhurthamSlotsJson,
      ),
    };
  }

  Vaaram copyWith({
    int? weekdayIso,
    String? nameTe,
    String? sanskritNameTe,
    String? nameEn,
    String? abbrevTe,
    int? rahuOctant,
    int? yamaOctant,
    int? gulikaOctant,
    Value<String?> durmuhurthamSlotsJson = const Value.absent(),
  }) => Vaaram(
    weekdayIso: weekdayIso ?? this.weekdayIso,
    nameTe: nameTe ?? this.nameTe,
    sanskritNameTe: sanskritNameTe ?? this.sanskritNameTe,
    nameEn: nameEn ?? this.nameEn,
    abbrevTe: abbrevTe ?? this.abbrevTe,
    rahuOctant: rahuOctant ?? this.rahuOctant,
    yamaOctant: yamaOctant ?? this.yamaOctant,
    gulikaOctant: gulikaOctant ?? this.gulikaOctant,
    durmuhurthamSlotsJson: durmuhurthamSlotsJson.present
        ? durmuhurthamSlotsJson.value
        : this.durmuhurthamSlotsJson,
  );
  Vaaram copyWithCompanion(VaaramsCompanion data) {
    return Vaaram(
      weekdayIso: data.weekdayIso.present
          ? data.weekdayIso.value
          : this.weekdayIso,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      sanskritNameTe: data.sanskritNameTe.present
          ? data.sanskritNameTe.value
          : this.sanskritNameTe,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      abbrevTe: data.abbrevTe.present ? data.abbrevTe.value : this.abbrevTe,
      rahuOctant: data.rahuOctant.present
          ? data.rahuOctant.value
          : this.rahuOctant,
      yamaOctant: data.yamaOctant.present
          ? data.yamaOctant.value
          : this.yamaOctant,
      gulikaOctant: data.gulikaOctant.present
          ? data.gulikaOctant.value
          : this.gulikaOctant,
      durmuhurthamSlotsJson: data.durmuhurthamSlotsJson.present
          ? data.durmuhurthamSlotsJson.value
          : this.durmuhurthamSlotsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vaaram(')
          ..write('weekdayIso: $weekdayIso, ')
          ..write('nameTe: $nameTe, ')
          ..write('sanskritNameTe: $sanskritNameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('abbrevTe: $abbrevTe, ')
          ..write('rahuOctant: $rahuOctant, ')
          ..write('yamaOctant: $yamaOctant, ')
          ..write('gulikaOctant: $gulikaOctant, ')
          ..write('durmuhurthamSlotsJson: $durmuhurthamSlotsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    weekdayIso,
    nameTe,
    sanskritNameTe,
    nameEn,
    abbrevTe,
    rahuOctant,
    yamaOctant,
    gulikaOctant,
    durmuhurthamSlotsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vaaram &&
          other.weekdayIso == this.weekdayIso &&
          other.nameTe == this.nameTe &&
          other.sanskritNameTe == this.sanskritNameTe &&
          other.nameEn == this.nameEn &&
          other.abbrevTe == this.abbrevTe &&
          other.rahuOctant == this.rahuOctant &&
          other.yamaOctant == this.yamaOctant &&
          other.gulikaOctant == this.gulikaOctant &&
          other.durmuhurthamSlotsJson == this.durmuhurthamSlotsJson);
}

class VaaramsCompanion extends UpdateCompanion<Vaaram> {
  final Value<int> weekdayIso;
  final Value<String> nameTe;
  final Value<String> sanskritNameTe;
  final Value<String> nameEn;
  final Value<String> abbrevTe;
  final Value<int> rahuOctant;
  final Value<int> yamaOctant;
  final Value<int> gulikaOctant;
  final Value<String?> durmuhurthamSlotsJson;
  const VaaramsCompanion({
    this.weekdayIso = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.sanskritNameTe = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.abbrevTe = const Value.absent(),
    this.rahuOctant = const Value.absent(),
    this.yamaOctant = const Value.absent(),
    this.gulikaOctant = const Value.absent(),
    this.durmuhurthamSlotsJson = const Value.absent(),
  });
  VaaramsCompanion.insert({
    this.weekdayIso = const Value.absent(),
    required String nameTe,
    required String sanskritNameTe,
    required String nameEn,
    required String abbrevTe,
    required int rahuOctant,
    required int yamaOctant,
    required int gulikaOctant,
    this.durmuhurthamSlotsJson = const Value.absent(),
  }) : nameTe = Value(nameTe),
       sanskritNameTe = Value(sanskritNameTe),
       nameEn = Value(nameEn),
       abbrevTe = Value(abbrevTe),
       rahuOctant = Value(rahuOctant),
       yamaOctant = Value(yamaOctant),
       gulikaOctant = Value(gulikaOctant);
  static Insertable<Vaaram> custom({
    Expression<int>? weekdayIso,
    Expression<String>? nameTe,
    Expression<String>? sanskritNameTe,
    Expression<String>? nameEn,
    Expression<String>? abbrevTe,
    Expression<int>? rahuOctant,
    Expression<int>? yamaOctant,
    Expression<int>? gulikaOctant,
    Expression<String>? durmuhurthamSlotsJson,
  }) {
    return RawValuesInsertable({
      if (weekdayIso != null) 'weekday_iso': weekdayIso,
      if (nameTe != null) 'name_te': nameTe,
      if (sanskritNameTe != null) 'sanskrit_name_te': sanskritNameTe,
      if (nameEn != null) 'name_en': nameEn,
      if (abbrevTe != null) 'abbrev_te': abbrevTe,
      if (rahuOctant != null) 'rahu_octant': rahuOctant,
      if (yamaOctant != null) 'yama_octant': yamaOctant,
      if (gulikaOctant != null) 'gulika_octant': gulikaOctant,
      if (durmuhurthamSlotsJson != null)
        'durmuhurtham_slots_json': durmuhurthamSlotsJson,
    });
  }

  VaaramsCompanion copyWith({
    Value<int>? weekdayIso,
    Value<String>? nameTe,
    Value<String>? sanskritNameTe,
    Value<String>? nameEn,
    Value<String>? abbrevTe,
    Value<int>? rahuOctant,
    Value<int>? yamaOctant,
    Value<int>? gulikaOctant,
    Value<String?>? durmuhurthamSlotsJson,
  }) {
    return VaaramsCompanion(
      weekdayIso: weekdayIso ?? this.weekdayIso,
      nameTe: nameTe ?? this.nameTe,
      sanskritNameTe: sanskritNameTe ?? this.sanskritNameTe,
      nameEn: nameEn ?? this.nameEn,
      abbrevTe: abbrevTe ?? this.abbrevTe,
      rahuOctant: rahuOctant ?? this.rahuOctant,
      yamaOctant: yamaOctant ?? this.yamaOctant,
      gulikaOctant: gulikaOctant ?? this.gulikaOctant,
      durmuhurthamSlotsJson:
          durmuhurthamSlotsJson ?? this.durmuhurthamSlotsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (weekdayIso.present) {
      map['weekday_iso'] = Variable<int>(weekdayIso.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (sanskritNameTe.present) {
      map['sanskrit_name_te'] = Variable<String>(sanskritNameTe.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (abbrevTe.present) {
      map['abbrev_te'] = Variable<String>(abbrevTe.value);
    }
    if (rahuOctant.present) {
      map['rahu_octant'] = Variable<int>(rahuOctant.value);
    }
    if (yamaOctant.present) {
      map['yama_octant'] = Variable<int>(yamaOctant.value);
    }
    if (gulikaOctant.present) {
      map['gulika_octant'] = Variable<int>(gulikaOctant.value);
    }
    if (durmuhurthamSlotsJson.present) {
      map['durmuhurtham_slots_json'] = Variable<String>(
        durmuhurthamSlotsJson.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VaaramsCompanion(')
          ..write('weekdayIso: $weekdayIso, ')
          ..write('nameTe: $nameTe, ')
          ..write('sanskritNameTe: $sanskritNameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('abbrevTe: $abbrevTe, ')
          ..write('rahuOctant: $rahuOctant, ')
          ..write('yamaOctant: $yamaOctant, ')
          ..write('gulikaOctant: $gulikaOctant, ')
          ..write('durmuhurthamSlotsJson: $durmuhurthamSlotsJson')
          ..write(')'))
        .toString();
  }
}

class $RashisTable extends Rashis with TableInfo<$RashisTable, Rashi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RashisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rashiIndexMeta = const VerificationMeta(
    'rashiIndex',
  );
  @override
  late final GeneratedColumn<int> rashiIndex = GeneratedColumn<int>(
    'rashi_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _sankramanaNameTeMeta = const VerificationMeta(
    'sankramanaNameTe',
  );
  @override
  late final GeneratedColumn<String> sankramanaNameTe = GeneratedColumn<String>(
    'sankramana_name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sankramanaNameEnMeta = const VerificationMeta(
    'sankramanaNameEn',
  );
  @override
  late final GeneratedColumn<String> sankramanaNameEn = GeneratedColumn<String>(
    'sankramana_name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDegMeta = const VerificationMeta(
    'startDeg',
  );
  @override
  late final GeneratedColumn<double> startDeg = GeneratedColumn<double>(
    'start_deg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDegMeta = const VerificationMeta('endDeg');
  @override
  late final GeneratedColumn<double> endDeg = GeneratedColumn<double>(
    'end_deg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    rashiIndex,
    nameTe,
    nameEn,
    sankramanaNameTe,
    sankramanaNameEn,
    startDeg,
    endDeg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rashis';
  @override
  VerificationContext validateIntegrity(
    Insertable<Rashi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('rashi_index')) {
      context.handle(
        _rashiIndexMeta,
        rashiIndex.isAcceptableOrUnknown(data['rashi_index']!, _rashiIndexMeta),
      );
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('sankramana_name_te')) {
      context.handle(
        _sankramanaNameTeMeta,
        sankramanaNameTe.isAcceptableOrUnknown(
          data['sankramana_name_te']!,
          _sankramanaNameTeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sankramanaNameTeMeta);
    }
    if (data.containsKey('sankramana_name_en')) {
      context.handle(
        _sankramanaNameEnMeta,
        sankramanaNameEn.isAcceptableOrUnknown(
          data['sankramana_name_en']!,
          _sankramanaNameEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sankramanaNameEnMeta);
    }
    if (data.containsKey('start_deg')) {
      context.handle(
        _startDegMeta,
        startDeg.isAcceptableOrUnknown(data['start_deg']!, _startDegMeta),
      );
    } else if (isInserting) {
      context.missing(_startDegMeta);
    }
    if (data.containsKey('end_deg')) {
      context.handle(
        _endDegMeta,
        endDeg.isAcceptableOrUnknown(data['end_deg']!, _endDegMeta),
      );
    } else if (isInserting) {
      context.missing(_endDegMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rashiIndex};
  @override
  Rashi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Rashi(
      rashiIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rashi_index'],
      )!,
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      sankramanaNameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sankramana_name_te'],
      )!,
      sankramanaNameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sankramana_name_en'],
      )!,
      startDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_deg'],
      )!,
      endDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}end_deg'],
      )!,
    );
  }

  @override
  $RashisTable createAlias(String alias) {
    return $RashisTable(attachedDatabase, alias);
  }
}

class Rashi extends DataClass implements Insertable<Rashi> {
  final int rashiIndex;
  final String nameTe;
  final String nameEn;
  final String sankramanaNameTe;
  final String sankramanaNameEn;
  final double startDeg;
  final double endDeg;
  const Rashi({
    required this.rashiIndex,
    required this.nameTe,
    required this.nameEn,
    required this.sankramanaNameTe,
    required this.sankramanaNameEn,
    required this.startDeg,
    required this.endDeg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['rashi_index'] = Variable<int>(rashiIndex);
    map['name_te'] = Variable<String>(nameTe);
    map['name_en'] = Variable<String>(nameEn);
    map['sankramana_name_te'] = Variable<String>(sankramanaNameTe);
    map['sankramana_name_en'] = Variable<String>(sankramanaNameEn);
    map['start_deg'] = Variable<double>(startDeg);
    map['end_deg'] = Variable<double>(endDeg);
    return map;
  }

  RashisCompanion toCompanion(bool nullToAbsent) {
    return RashisCompanion(
      rashiIndex: Value(rashiIndex),
      nameTe: Value(nameTe),
      nameEn: Value(nameEn),
      sankramanaNameTe: Value(sankramanaNameTe),
      sankramanaNameEn: Value(sankramanaNameEn),
      startDeg: Value(startDeg),
      endDeg: Value(endDeg),
    );
  }

  factory Rashi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Rashi(
      rashiIndex: serializer.fromJson<int>(json['rashiIndex']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      sankramanaNameTe: serializer.fromJson<String>(json['sankramanaNameTe']),
      sankramanaNameEn: serializer.fromJson<String>(json['sankramanaNameEn']),
      startDeg: serializer.fromJson<double>(json['startDeg']),
      endDeg: serializer.fromJson<double>(json['endDeg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rashiIndex': serializer.toJson<int>(rashiIndex),
      'nameTe': serializer.toJson<String>(nameTe),
      'nameEn': serializer.toJson<String>(nameEn),
      'sankramanaNameTe': serializer.toJson<String>(sankramanaNameTe),
      'sankramanaNameEn': serializer.toJson<String>(sankramanaNameEn),
      'startDeg': serializer.toJson<double>(startDeg),
      'endDeg': serializer.toJson<double>(endDeg),
    };
  }

  Rashi copyWith({
    int? rashiIndex,
    String? nameTe,
    String? nameEn,
    String? sankramanaNameTe,
    String? sankramanaNameEn,
    double? startDeg,
    double? endDeg,
  }) => Rashi(
    rashiIndex: rashiIndex ?? this.rashiIndex,
    nameTe: nameTe ?? this.nameTe,
    nameEn: nameEn ?? this.nameEn,
    sankramanaNameTe: sankramanaNameTe ?? this.sankramanaNameTe,
    sankramanaNameEn: sankramanaNameEn ?? this.sankramanaNameEn,
    startDeg: startDeg ?? this.startDeg,
    endDeg: endDeg ?? this.endDeg,
  );
  Rashi copyWithCompanion(RashisCompanion data) {
    return Rashi(
      rashiIndex: data.rashiIndex.present
          ? data.rashiIndex.value
          : this.rashiIndex,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      sankramanaNameTe: data.sankramanaNameTe.present
          ? data.sankramanaNameTe.value
          : this.sankramanaNameTe,
      sankramanaNameEn: data.sankramanaNameEn.present
          ? data.sankramanaNameEn.value
          : this.sankramanaNameEn,
      startDeg: data.startDeg.present ? data.startDeg.value : this.startDeg,
      endDeg: data.endDeg.present ? data.endDeg.value : this.endDeg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Rashi(')
          ..write('rashiIndex: $rashiIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('sankramanaNameTe: $sankramanaNameTe, ')
          ..write('sankramanaNameEn: $sankramanaNameEn, ')
          ..write('startDeg: $startDeg, ')
          ..write('endDeg: $endDeg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    rashiIndex,
    nameTe,
    nameEn,
    sankramanaNameTe,
    sankramanaNameEn,
    startDeg,
    endDeg,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Rashi &&
          other.rashiIndex == this.rashiIndex &&
          other.nameTe == this.nameTe &&
          other.nameEn == this.nameEn &&
          other.sankramanaNameTe == this.sankramanaNameTe &&
          other.sankramanaNameEn == this.sankramanaNameEn &&
          other.startDeg == this.startDeg &&
          other.endDeg == this.endDeg);
}

class RashisCompanion extends UpdateCompanion<Rashi> {
  final Value<int> rashiIndex;
  final Value<String> nameTe;
  final Value<String> nameEn;
  final Value<String> sankramanaNameTe;
  final Value<String> sankramanaNameEn;
  final Value<double> startDeg;
  final Value<double> endDeg;
  const RashisCompanion({
    this.rashiIndex = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.sankramanaNameTe = const Value.absent(),
    this.sankramanaNameEn = const Value.absent(),
    this.startDeg = const Value.absent(),
    this.endDeg = const Value.absent(),
  });
  RashisCompanion.insert({
    this.rashiIndex = const Value.absent(),
    required String nameTe,
    required String nameEn,
    required String sankramanaNameTe,
    required String sankramanaNameEn,
    required double startDeg,
    required double endDeg,
  }) : nameTe = Value(nameTe),
       nameEn = Value(nameEn),
       sankramanaNameTe = Value(sankramanaNameTe),
       sankramanaNameEn = Value(sankramanaNameEn),
       startDeg = Value(startDeg),
       endDeg = Value(endDeg);
  static Insertable<Rashi> custom({
    Expression<int>? rashiIndex,
    Expression<String>? nameTe,
    Expression<String>? nameEn,
    Expression<String>? sankramanaNameTe,
    Expression<String>? sankramanaNameEn,
    Expression<double>? startDeg,
    Expression<double>? endDeg,
  }) {
    return RawValuesInsertable({
      if (rashiIndex != null) 'rashi_index': rashiIndex,
      if (nameTe != null) 'name_te': nameTe,
      if (nameEn != null) 'name_en': nameEn,
      if (sankramanaNameTe != null) 'sankramana_name_te': sankramanaNameTe,
      if (sankramanaNameEn != null) 'sankramana_name_en': sankramanaNameEn,
      if (startDeg != null) 'start_deg': startDeg,
      if (endDeg != null) 'end_deg': endDeg,
    });
  }

  RashisCompanion copyWith({
    Value<int>? rashiIndex,
    Value<String>? nameTe,
    Value<String>? nameEn,
    Value<String>? sankramanaNameTe,
    Value<String>? sankramanaNameEn,
    Value<double>? startDeg,
    Value<double>? endDeg,
  }) {
    return RashisCompanion(
      rashiIndex: rashiIndex ?? this.rashiIndex,
      nameTe: nameTe ?? this.nameTe,
      nameEn: nameEn ?? this.nameEn,
      sankramanaNameTe: sankramanaNameTe ?? this.sankramanaNameTe,
      sankramanaNameEn: sankramanaNameEn ?? this.sankramanaNameEn,
      startDeg: startDeg ?? this.startDeg,
      endDeg: endDeg ?? this.endDeg,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rashiIndex.present) {
      map['rashi_index'] = Variable<int>(rashiIndex.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (sankramanaNameTe.present) {
      map['sankramana_name_te'] = Variable<String>(sankramanaNameTe.value);
    }
    if (sankramanaNameEn.present) {
      map['sankramana_name_en'] = Variable<String>(sankramanaNameEn.value);
    }
    if (startDeg.present) {
      map['start_deg'] = Variable<double>(startDeg.value);
    }
    if (endDeg.present) {
      map['end_deg'] = Variable<double>(endDeg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RashisCompanion(')
          ..write('rashiIndex: $rashiIndex, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('sankramanaNameTe: $sankramanaNameTe, ')
          ..write('sankramanaNameEn: $sankramanaNameEn, ')
          ..write('startDeg: $startDeg, ')
          ..write('endDeg: $endDeg')
          ..write(')'))
        .toString();
  }
}

class $FestivalDefinitionsTable extends FestivalDefinitions
    with TableInfo<$FestivalDefinitionsTable, FestivalDefinition> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FestivalDefinitionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _festivalCodeMeta = const VerificationMeta(
    'festivalCode',
  );
  @override
  late final GeneratedColumn<String> festivalCode = GeneratedColumn<String>(
    'festival_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shortDescTeMeta = const VerificationMeta(
    'shortDescTe',
  );
  @override
  late final GeneratedColumn<String> shortDescTe = GeneratedColumn<String>(
    'short_desc_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shortDescEnMeta = const VerificationMeta(
    'shortDescEn',
  );
  @override
  late final GeneratedColumn<String> shortDescEn = GeneratedColumn<String>(
    'short_desc_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regionalApplicabilityMeta =
      const VerificationMeta('regionalApplicability');
  @override
  late final GeneratedColumn<String> regionalApplicability =
      GeneratedColumn<String>(
        'regional_applicability',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _isMajorMeta = const VerificationMeta(
    'isMajor',
  );
  @override
  late final GeneratedColumn<bool> isMajor = GeneratedColumn<bool>(
    'is_major',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_major" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    festivalCode,
    nameTe,
    nameEn,
    shortDescTe,
    shortDescEn,
    category,
    regionalApplicability,
    isMajor,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'festival_definitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<FestivalDefinition> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('festival_code')) {
      context.handle(
        _festivalCodeMeta,
        festivalCode.isAcceptableOrUnknown(
          data['festival_code']!,
          _festivalCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_festivalCodeMeta);
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('short_desc_te')) {
      context.handle(
        _shortDescTeMeta,
        shortDescTe.isAcceptableOrUnknown(
          data['short_desc_te']!,
          _shortDescTeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shortDescTeMeta);
    }
    if (data.containsKey('short_desc_en')) {
      context.handle(
        _shortDescEnMeta,
        shortDescEn.isAcceptableOrUnknown(
          data['short_desc_en']!,
          _shortDescEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shortDescEnMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('regional_applicability')) {
      context.handle(
        _regionalApplicabilityMeta,
        regionalApplicability.isAcceptableOrUnknown(
          data['regional_applicability']!,
          _regionalApplicabilityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_regionalApplicabilityMeta);
    }
    if (data.containsKey('is_major')) {
      context.handle(
        _isMajorMeta,
        isMajor.isAcceptableOrUnknown(data['is_major']!, _isMajorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {festivalCode};
  @override
  FestivalDefinition map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FestivalDefinition(
      festivalCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}festival_code'],
      )!,
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      shortDescTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_desc_te'],
      )!,
      shortDescEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_desc_en'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      regionalApplicability: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}regional_applicability'],
      )!,
      isMajor: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_major'],
      )!,
    );
  }

  @override
  $FestivalDefinitionsTable createAlias(String alias) {
    return $FestivalDefinitionsTable(attachedDatabase, alias);
  }
}

class FestivalDefinition extends DataClass
    implements Insertable<FestivalDefinition> {
  final String festivalCode;
  final String nameTe;
  final String nameEn;
  final String shortDescTe;
  final String shortDescEn;
  final String category;
  final String regionalApplicability;
  final bool isMajor;
  const FestivalDefinition({
    required this.festivalCode,
    required this.nameTe,
    required this.nameEn,
    required this.shortDescTe,
    required this.shortDescEn,
    required this.category,
    required this.regionalApplicability,
    required this.isMajor,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['festival_code'] = Variable<String>(festivalCode);
    map['name_te'] = Variable<String>(nameTe);
    map['name_en'] = Variable<String>(nameEn);
    map['short_desc_te'] = Variable<String>(shortDescTe);
    map['short_desc_en'] = Variable<String>(shortDescEn);
    map['category'] = Variable<String>(category);
    map['regional_applicability'] = Variable<String>(regionalApplicability);
    map['is_major'] = Variable<bool>(isMajor);
    return map;
  }

  FestivalDefinitionsCompanion toCompanion(bool nullToAbsent) {
    return FestivalDefinitionsCompanion(
      festivalCode: Value(festivalCode),
      nameTe: Value(nameTe),
      nameEn: Value(nameEn),
      shortDescTe: Value(shortDescTe),
      shortDescEn: Value(shortDescEn),
      category: Value(category),
      regionalApplicability: Value(regionalApplicability),
      isMajor: Value(isMajor),
    );
  }

  factory FestivalDefinition.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FestivalDefinition(
      festivalCode: serializer.fromJson<String>(json['festivalCode']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      shortDescTe: serializer.fromJson<String>(json['shortDescTe']),
      shortDescEn: serializer.fromJson<String>(json['shortDescEn']),
      category: serializer.fromJson<String>(json['category']),
      regionalApplicability: serializer.fromJson<String>(
        json['regionalApplicability'],
      ),
      isMajor: serializer.fromJson<bool>(json['isMajor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'festivalCode': serializer.toJson<String>(festivalCode),
      'nameTe': serializer.toJson<String>(nameTe),
      'nameEn': serializer.toJson<String>(nameEn),
      'shortDescTe': serializer.toJson<String>(shortDescTe),
      'shortDescEn': serializer.toJson<String>(shortDescEn),
      'category': serializer.toJson<String>(category),
      'regionalApplicability': serializer.toJson<String>(regionalApplicability),
      'isMajor': serializer.toJson<bool>(isMajor),
    };
  }

  FestivalDefinition copyWith({
    String? festivalCode,
    String? nameTe,
    String? nameEn,
    String? shortDescTe,
    String? shortDescEn,
    String? category,
    String? regionalApplicability,
    bool? isMajor,
  }) => FestivalDefinition(
    festivalCode: festivalCode ?? this.festivalCode,
    nameTe: nameTe ?? this.nameTe,
    nameEn: nameEn ?? this.nameEn,
    shortDescTe: shortDescTe ?? this.shortDescTe,
    shortDescEn: shortDescEn ?? this.shortDescEn,
    category: category ?? this.category,
    regionalApplicability: regionalApplicability ?? this.regionalApplicability,
    isMajor: isMajor ?? this.isMajor,
  );
  FestivalDefinition copyWithCompanion(FestivalDefinitionsCompanion data) {
    return FestivalDefinition(
      festivalCode: data.festivalCode.present
          ? data.festivalCode.value
          : this.festivalCode,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      shortDescTe: data.shortDescTe.present
          ? data.shortDescTe.value
          : this.shortDescTe,
      shortDescEn: data.shortDescEn.present
          ? data.shortDescEn.value
          : this.shortDescEn,
      category: data.category.present ? data.category.value : this.category,
      regionalApplicability: data.regionalApplicability.present
          ? data.regionalApplicability.value
          : this.regionalApplicability,
      isMajor: data.isMajor.present ? data.isMajor.value : this.isMajor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FestivalDefinition(')
          ..write('festivalCode: $festivalCode, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('shortDescTe: $shortDescTe, ')
          ..write('shortDescEn: $shortDescEn, ')
          ..write('category: $category, ')
          ..write('regionalApplicability: $regionalApplicability, ')
          ..write('isMajor: $isMajor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    festivalCode,
    nameTe,
    nameEn,
    shortDescTe,
    shortDescEn,
    category,
    regionalApplicability,
    isMajor,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FestivalDefinition &&
          other.festivalCode == this.festivalCode &&
          other.nameTe == this.nameTe &&
          other.nameEn == this.nameEn &&
          other.shortDescTe == this.shortDescTe &&
          other.shortDescEn == this.shortDescEn &&
          other.category == this.category &&
          other.regionalApplicability == this.regionalApplicability &&
          other.isMajor == this.isMajor);
}

class FestivalDefinitionsCompanion extends UpdateCompanion<FestivalDefinition> {
  final Value<String> festivalCode;
  final Value<String> nameTe;
  final Value<String> nameEn;
  final Value<String> shortDescTe;
  final Value<String> shortDescEn;
  final Value<String> category;
  final Value<String> regionalApplicability;
  final Value<bool> isMajor;
  final Value<int> rowid;
  const FestivalDefinitionsCompanion({
    this.festivalCode = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.shortDescTe = const Value.absent(),
    this.shortDescEn = const Value.absent(),
    this.category = const Value.absent(),
    this.regionalApplicability = const Value.absent(),
    this.isMajor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FestivalDefinitionsCompanion.insert({
    required String festivalCode,
    required String nameTe,
    required String nameEn,
    required String shortDescTe,
    required String shortDescEn,
    required String category,
    required String regionalApplicability,
    this.isMajor = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : festivalCode = Value(festivalCode),
       nameTe = Value(nameTe),
       nameEn = Value(nameEn),
       shortDescTe = Value(shortDescTe),
       shortDescEn = Value(shortDescEn),
       category = Value(category),
       regionalApplicability = Value(regionalApplicability);
  static Insertable<FestivalDefinition> custom({
    Expression<String>? festivalCode,
    Expression<String>? nameTe,
    Expression<String>? nameEn,
    Expression<String>? shortDescTe,
    Expression<String>? shortDescEn,
    Expression<String>? category,
    Expression<String>? regionalApplicability,
    Expression<bool>? isMajor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (festivalCode != null) 'festival_code': festivalCode,
      if (nameTe != null) 'name_te': nameTe,
      if (nameEn != null) 'name_en': nameEn,
      if (shortDescTe != null) 'short_desc_te': shortDescTe,
      if (shortDescEn != null) 'short_desc_en': shortDescEn,
      if (category != null) 'category': category,
      if (regionalApplicability != null)
        'regional_applicability': regionalApplicability,
      if (isMajor != null) 'is_major': isMajor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FestivalDefinitionsCompanion copyWith({
    Value<String>? festivalCode,
    Value<String>? nameTe,
    Value<String>? nameEn,
    Value<String>? shortDescTe,
    Value<String>? shortDescEn,
    Value<String>? category,
    Value<String>? regionalApplicability,
    Value<bool>? isMajor,
    Value<int>? rowid,
  }) {
    return FestivalDefinitionsCompanion(
      festivalCode: festivalCode ?? this.festivalCode,
      nameTe: nameTe ?? this.nameTe,
      nameEn: nameEn ?? this.nameEn,
      shortDescTe: shortDescTe ?? this.shortDescTe,
      shortDescEn: shortDescEn ?? this.shortDescEn,
      category: category ?? this.category,
      regionalApplicability:
          regionalApplicability ?? this.regionalApplicability,
      isMajor: isMajor ?? this.isMajor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (festivalCode.present) {
      map['festival_code'] = Variable<String>(festivalCode.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (shortDescTe.present) {
      map['short_desc_te'] = Variable<String>(shortDescTe.value);
    }
    if (shortDescEn.present) {
      map['short_desc_en'] = Variable<String>(shortDescEn.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (regionalApplicability.present) {
      map['regional_applicability'] = Variable<String>(
        regionalApplicability.value,
      );
    }
    if (isMajor.present) {
      map['is_major'] = Variable<bool>(isMajor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FestivalDefinitionsCompanion(')
          ..write('festivalCode: $festivalCode, ')
          ..write('nameTe: $nameTe, ')
          ..write('nameEn: $nameEn, ')
          ..write('shortDescTe: $shortDescTe, ')
          ..write('shortDescEn: $shortDescEn, ')
          ..write('category: $category, ')
          ..write('regionalApplicability: $regionalApplicability, ')
          ..write('isMajor: $isMajor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FestivalCalculationRulesTable extends FestivalCalculationRules
    with TableInfo<$FestivalCalculationRulesTable, FestivalCalculationRule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FestivalCalculationRulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ruleIdMeta = const VerificationMeta('ruleId');
  @override
  late final GeneratedColumn<int> ruleId = GeneratedColumn<int>(
    'rule_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _festivalCodeMeta = const VerificationMeta(
    'festivalCode',
  );
  @override
  late final GeneratedColumn<String> festivalCode = GeneratedColumn<String>(
    'festival_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES festival_definitions (festival_code)',
    ),
  );
  static const VerificationMeta _calendarConventionMeta =
      const VerificationMeta('calendarConvention');
  @override
  late final GeneratedColumn<String> calendarConvention =
      GeneratedColumn<String>(
        'calendar_convention',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('AMANTA'),
      );
  static const VerificationMeta _festivalTraditionMeta = const VerificationMeta(
    'festivalTradition',
  );
  @override
  late final GeneratedColumn<String> festivalTradition =
      GeneratedColumn<String>(
        'festival_tradition',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('ALL'),
      );
  static const VerificationMeta _ruleTypeMeta = const VerificationMeta(
    'ruleType',
  );
  @override
  late final GeneratedColumn<String> ruleType = GeneratedColumn<String>(
    'rule_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMonthIndexMeta = const VerificationMeta(
    'targetMonthIndex',
  );
  @override
  late final GeneratedColumn<int> targetMonthIndex = GeneratedColumn<int>(
    'target_month_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetTithiIndexMeta = const VerificationMeta(
    'targetTithiIndex',
  );
  @override
  late final GeneratedColumn<int> targetTithiIndex = GeneratedColumn<int>(
    'target_tithi_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kalaVyaptiMeta = const VerificationMeta(
    'kalaVyapti',
  );
  @override
  late final GeneratedColumn<String> kalaVyapti = GeneratedColumn<String>(
    'kala_vyapti',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _adhikaMasamPolicyMeta = const VerificationMeta(
    'adhikaMasamPolicy',
  );
  @override
  late final GeneratedColumn<String> adhikaMasamPolicy =
      GeneratedColumn<String>(
        'adhika_masam_policy',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('NIJA_ONLY'),
      );
  static const VerificationMeta _extraParamsJsonMeta = const VerificationMeta(
    'extraParamsJson',
  );
  @override
  late final GeneratedColumn<String> extraParamsJson = GeneratedColumn<String>(
    'extra_params_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    ruleId,
    festivalCode,
    calendarConvention,
    festivalTradition,
    ruleType,
    targetMonthIndex,
    targetTithiIndex,
    kalaVyapti,
    adhikaMasamPolicy,
    extraParamsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'festival_calculation_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<FestivalCalculationRule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('rule_id')) {
      context.handle(
        _ruleIdMeta,
        ruleId.isAcceptableOrUnknown(data['rule_id']!, _ruleIdMeta),
      );
    }
    if (data.containsKey('festival_code')) {
      context.handle(
        _festivalCodeMeta,
        festivalCode.isAcceptableOrUnknown(
          data['festival_code']!,
          _festivalCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_festivalCodeMeta);
    }
    if (data.containsKey('calendar_convention')) {
      context.handle(
        _calendarConventionMeta,
        calendarConvention.isAcceptableOrUnknown(
          data['calendar_convention']!,
          _calendarConventionMeta,
        ),
      );
    }
    if (data.containsKey('festival_tradition')) {
      context.handle(
        _festivalTraditionMeta,
        festivalTradition.isAcceptableOrUnknown(
          data['festival_tradition']!,
          _festivalTraditionMeta,
        ),
      );
    }
    if (data.containsKey('rule_type')) {
      context.handle(
        _ruleTypeMeta,
        ruleType.isAcceptableOrUnknown(data['rule_type']!, _ruleTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleTypeMeta);
    }
    if (data.containsKey('target_month_index')) {
      context.handle(
        _targetMonthIndexMeta,
        targetMonthIndex.isAcceptableOrUnknown(
          data['target_month_index']!,
          _targetMonthIndexMeta,
        ),
      );
    }
    if (data.containsKey('target_tithi_index')) {
      context.handle(
        _targetTithiIndexMeta,
        targetTithiIndex.isAcceptableOrUnknown(
          data['target_tithi_index']!,
          _targetTithiIndexMeta,
        ),
      );
    }
    if (data.containsKey('kala_vyapti')) {
      context.handle(
        _kalaVyaptiMeta,
        kalaVyapti.isAcceptableOrUnknown(data['kala_vyapti']!, _kalaVyaptiMeta),
      );
    }
    if (data.containsKey('adhika_masam_policy')) {
      context.handle(
        _adhikaMasamPolicyMeta,
        adhikaMasamPolicy.isAcceptableOrUnknown(
          data['adhika_masam_policy']!,
          _adhikaMasamPolicyMeta,
        ),
      );
    }
    if (data.containsKey('extra_params_json')) {
      context.handle(
        _extraParamsJsonMeta,
        extraParamsJson.isAcceptableOrUnknown(
          data['extra_params_json']!,
          _extraParamsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ruleId};
  @override
  FestivalCalculationRule map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FestivalCalculationRule(
      ruleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rule_id'],
      )!,
      festivalCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}festival_code'],
      )!,
      calendarConvention: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_convention'],
      )!,
      festivalTradition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}festival_tradition'],
      )!,
      ruleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_type'],
      )!,
      targetMonthIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_month_index'],
      ),
      targetTithiIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_tithi_index'],
      ),
      kalaVyapti: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kala_vyapti'],
      ),
      adhikaMasamPolicy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}adhika_masam_policy'],
      )!,
      extraParamsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extra_params_json'],
      ),
    );
  }

  @override
  $FestivalCalculationRulesTable createAlias(String alias) {
    return $FestivalCalculationRulesTable(attachedDatabase, alias);
  }
}

class FestivalCalculationRule extends DataClass
    implements Insertable<FestivalCalculationRule> {
  final int ruleId;
  final String festivalCode;
  final String calendarConvention;
  final String festivalTradition;
  final String ruleType;
  final int? targetMonthIndex;
  final int? targetTithiIndex;
  final String? kalaVyapti;
  final String adhikaMasamPolicy;
  final String? extraParamsJson;
  const FestivalCalculationRule({
    required this.ruleId,
    required this.festivalCode,
    required this.calendarConvention,
    required this.festivalTradition,
    required this.ruleType,
    this.targetMonthIndex,
    this.targetTithiIndex,
    this.kalaVyapti,
    required this.adhikaMasamPolicy,
    this.extraParamsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['rule_id'] = Variable<int>(ruleId);
    map['festival_code'] = Variable<String>(festivalCode);
    map['calendar_convention'] = Variable<String>(calendarConvention);
    map['festival_tradition'] = Variable<String>(festivalTradition);
    map['rule_type'] = Variable<String>(ruleType);
    if (!nullToAbsent || targetMonthIndex != null) {
      map['target_month_index'] = Variable<int>(targetMonthIndex);
    }
    if (!nullToAbsent || targetTithiIndex != null) {
      map['target_tithi_index'] = Variable<int>(targetTithiIndex);
    }
    if (!nullToAbsent || kalaVyapti != null) {
      map['kala_vyapti'] = Variable<String>(kalaVyapti);
    }
    map['adhika_masam_policy'] = Variable<String>(adhikaMasamPolicy);
    if (!nullToAbsent || extraParamsJson != null) {
      map['extra_params_json'] = Variable<String>(extraParamsJson);
    }
    return map;
  }

  FestivalCalculationRulesCompanion toCompanion(bool nullToAbsent) {
    return FestivalCalculationRulesCompanion(
      ruleId: Value(ruleId),
      festivalCode: Value(festivalCode),
      calendarConvention: Value(calendarConvention),
      festivalTradition: Value(festivalTradition),
      ruleType: Value(ruleType),
      targetMonthIndex: targetMonthIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(targetMonthIndex),
      targetTithiIndex: targetTithiIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(targetTithiIndex),
      kalaVyapti: kalaVyapti == null && nullToAbsent
          ? const Value.absent()
          : Value(kalaVyapti),
      adhikaMasamPolicy: Value(adhikaMasamPolicy),
      extraParamsJson: extraParamsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(extraParamsJson),
    );
  }

  factory FestivalCalculationRule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FestivalCalculationRule(
      ruleId: serializer.fromJson<int>(json['ruleId']),
      festivalCode: serializer.fromJson<String>(json['festivalCode']),
      calendarConvention: serializer.fromJson<String>(
        json['calendarConvention'],
      ),
      festivalTradition: serializer.fromJson<String>(json['festivalTradition']),
      ruleType: serializer.fromJson<String>(json['ruleType']),
      targetMonthIndex: serializer.fromJson<int?>(json['targetMonthIndex']),
      targetTithiIndex: serializer.fromJson<int?>(json['targetTithiIndex']),
      kalaVyapti: serializer.fromJson<String?>(json['kalaVyapti']),
      adhikaMasamPolicy: serializer.fromJson<String>(json['adhikaMasamPolicy']),
      extraParamsJson: serializer.fromJson<String?>(json['extraParamsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ruleId': serializer.toJson<int>(ruleId),
      'festivalCode': serializer.toJson<String>(festivalCode),
      'calendarConvention': serializer.toJson<String>(calendarConvention),
      'festivalTradition': serializer.toJson<String>(festivalTradition),
      'ruleType': serializer.toJson<String>(ruleType),
      'targetMonthIndex': serializer.toJson<int?>(targetMonthIndex),
      'targetTithiIndex': serializer.toJson<int?>(targetTithiIndex),
      'kalaVyapti': serializer.toJson<String?>(kalaVyapti),
      'adhikaMasamPolicy': serializer.toJson<String>(adhikaMasamPolicy),
      'extraParamsJson': serializer.toJson<String?>(extraParamsJson),
    };
  }

  FestivalCalculationRule copyWith({
    int? ruleId,
    String? festivalCode,
    String? calendarConvention,
    String? festivalTradition,
    String? ruleType,
    Value<int?> targetMonthIndex = const Value.absent(),
    Value<int?> targetTithiIndex = const Value.absent(),
    Value<String?> kalaVyapti = const Value.absent(),
    String? adhikaMasamPolicy,
    Value<String?> extraParamsJson = const Value.absent(),
  }) => FestivalCalculationRule(
    ruleId: ruleId ?? this.ruleId,
    festivalCode: festivalCode ?? this.festivalCode,
    calendarConvention: calendarConvention ?? this.calendarConvention,
    festivalTradition: festivalTradition ?? this.festivalTradition,
    ruleType: ruleType ?? this.ruleType,
    targetMonthIndex: targetMonthIndex.present
        ? targetMonthIndex.value
        : this.targetMonthIndex,
    targetTithiIndex: targetTithiIndex.present
        ? targetTithiIndex.value
        : this.targetTithiIndex,
    kalaVyapti: kalaVyapti.present ? kalaVyapti.value : this.kalaVyapti,
    adhikaMasamPolicy: adhikaMasamPolicy ?? this.adhikaMasamPolicy,
    extraParamsJson: extraParamsJson.present
        ? extraParamsJson.value
        : this.extraParamsJson,
  );
  FestivalCalculationRule copyWithCompanion(
    FestivalCalculationRulesCompanion data,
  ) {
    return FestivalCalculationRule(
      ruleId: data.ruleId.present ? data.ruleId.value : this.ruleId,
      festivalCode: data.festivalCode.present
          ? data.festivalCode.value
          : this.festivalCode,
      calendarConvention: data.calendarConvention.present
          ? data.calendarConvention.value
          : this.calendarConvention,
      festivalTradition: data.festivalTradition.present
          ? data.festivalTradition.value
          : this.festivalTradition,
      ruleType: data.ruleType.present ? data.ruleType.value : this.ruleType,
      targetMonthIndex: data.targetMonthIndex.present
          ? data.targetMonthIndex.value
          : this.targetMonthIndex,
      targetTithiIndex: data.targetTithiIndex.present
          ? data.targetTithiIndex.value
          : this.targetTithiIndex,
      kalaVyapti: data.kalaVyapti.present
          ? data.kalaVyapti.value
          : this.kalaVyapti,
      adhikaMasamPolicy: data.adhikaMasamPolicy.present
          ? data.adhikaMasamPolicy.value
          : this.adhikaMasamPolicy,
      extraParamsJson: data.extraParamsJson.present
          ? data.extraParamsJson.value
          : this.extraParamsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FestivalCalculationRule(')
          ..write('ruleId: $ruleId, ')
          ..write('festivalCode: $festivalCode, ')
          ..write('calendarConvention: $calendarConvention, ')
          ..write('festivalTradition: $festivalTradition, ')
          ..write('ruleType: $ruleType, ')
          ..write('targetMonthIndex: $targetMonthIndex, ')
          ..write('targetTithiIndex: $targetTithiIndex, ')
          ..write('kalaVyapti: $kalaVyapti, ')
          ..write('adhikaMasamPolicy: $adhikaMasamPolicy, ')
          ..write('extraParamsJson: $extraParamsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ruleId,
    festivalCode,
    calendarConvention,
    festivalTradition,
    ruleType,
    targetMonthIndex,
    targetTithiIndex,
    kalaVyapti,
    adhikaMasamPolicy,
    extraParamsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FestivalCalculationRule &&
          other.ruleId == this.ruleId &&
          other.festivalCode == this.festivalCode &&
          other.calendarConvention == this.calendarConvention &&
          other.festivalTradition == this.festivalTradition &&
          other.ruleType == this.ruleType &&
          other.targetMonthIndex == this.targetMonthIndex &&
          other.targetTithiIndex == this.targetTithiIndex &&
          other.kalaVyapti == this.kalaVyapti &&
          other.adhikaMasamPolicy == this.adhikaMasamPolicy &&
          other.extraParamsJson == this.extraParamsJson);
}

class FestivalCalculationRulesCompanion
    extends UpdateCompanion<FestivalCalculationRule> {
  final Value<int> ruleId;
  final Value<String> festivalCode;
  final Value<String> calendarConvention;
  final Value<String> festivalTradition;
  final Value<String> ruleType;
  final Value<int?> targetMonthIndex;
  final Value<int?> targetTithiIndex;
  final Value<String?> kalaVyapti;
  final Value<String> adhikaMasamPolicy;
  final Value<String?> extraParamsJson;
  const FestivalCalculationRulesCompanion({
    this.ruleId = const Value.absent(),
    this.festivalCode = const Value.absent(),
    this.calendarConvention = const Value.absent(),
    this.festivalTradition = const Value.absent(),
    this.ruleType = const Value.absent(),
    this.targetMonthIndex = const Value.absent(),
    this.targetTithiIndex = const Value.absent(),
    this.kalaVyapti = const Value.absent(),
    this.adhikaMasamPolicy = const Value.absent(),
    this.extraParamsJson = const Value.absent(),
  });
  FestivalCalculationRulesCompanion.insert({
    this.ruleId = const Value.absent(),
    required String festivalCode,
    this.calendarConvention = const Value.absent(),
    this.festivalTradition = const Value.absent(),
    required String ruleType,
    this.targetMonthIndex = const Value.absent(),
    this.targetTithiIndex = const Value.absent(),
    this.kalaVyapti = const Value.absent(),
    this.adhikaMasamPolicy = const Value.absent(),
    this.extraParamsJson = const Value.absent(),
  }) : festivalCode = Value(festivalCode),
       ruleType = Value(ruleType);
  static Insertable<FestivalCalculationRule> custom({
    Expression<int>? ruleId,
    Expression<String>? festivalCode,
    Expression<String>? calendarConvention,
    Expression<String>? festivalTradition,
    Expression<String>? ruleType,
    Expression<int>? targetMonthIndex,
    Expression<int>? targetTithiIndex,
    Expression<String>? kalaVyapti,
    Expression<String>? adhikaMasamPolicy,
    Expression<String>? extraParamsJson,
  }) {
    return RawValuesInsertable({
      if (ruleId != null) 'rule_id': ruleId,
      if (festivalCode != null) 'festival_code': festivalCode,
      if (calendarConvention != null) 'calendar_convention': calendarConvention,
      if (festivalTradition != null) 'festival_tradition': festivalTradition,
      if (ruleType != null) 'rule_type': ruleType,
      if (targetMonthIndex != null) 'target_month_index': targetMonthIndex,
      if (targetTithiIndex != null) 'target_tithi_index': targetTithiIndex,
      if (kalaVyapti != null) 'kala_vyapti': kalaVyapti,
      if (adhikaMasamPolicy != null) 'adhika_masam_policy': adhikaMasamPolicy,
      if (extraParamsJson != null) 'extra_params_json': extraParamsJson,
    });
  }

  FestivalCalculationRulesCompanion copyWith({
    Value<int>? ruleId,
    Value<String>? festivalCode,
    Value<String>? calendarConvention,
    Value<String>? festivalTradition,
    Value<String>? ruleType,
    Value<int?>? targetMonthIndex,
    Value<int?>? targetTithiIndex,
    Value<String?>? kalaVyapti,
    Value<String>? adhikaMasamPolicy,
    Value<String?>? extraParamsJson,
  }) {
    return FestivalCalculationRulesCompanion(
      ruleId: ruleId ?? this.ruleId,
      festivalCode: festivalCode ?? this.festivalCode,
      calendarConvention: calendarConvention ?? this.calendarConvention,
      festivalTradition: festivalTradition ?? this.festivalTradition,
      ruleType: ruleType ?? this.ruleType,
      targetMonthIndex: targetMonthIndex ?? this.targetMonthIndex,
      targetTithiIndex: targetTithiIndex ?? this.targetTithiIndex,
      kalaVyapti: kalaVyapti ?? this.kalaVyapti,
      adhikaMasamPolicy: adhikaMasamPolicy ?? this.adhikaMasamPolicy,
      extraParamsJson: extraParamsJson ?? this.extraParamsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ruleId.present) {
      map['rule_id'] = Variable<int>(ruleId.value);
    }
    if (festivalCode.present) {
      map['festival_code'] = Variable<String>(festivalCode.value);
    }
    if (calendarConvention.present) {
      map['calendar_convention'] = Variable<String>(calendarConvention.value);
    }
    if (festivalTradition.present) {
      map['festival_tradition'] = Variable<String>(festivalTradition.value);
    }
    if (ruleType.present) {
      map['rule_type'] = Variable<String>(ruleType.value);
    }
    if (targetMonthIndex.present) {
      map['target_month_index'] = Variable<int>(targetMonthIndex.value);
    }
    if (targetTithiIndex.present) {
      map['target_tithi_index'] = Variable<int>(targetTithiIndex.value);
    }
    if (kalaVyapti.present) {
      map['kala_vyapti'] = Variable<String>(kalaVyapti.value);
    }
    if (adhikaMasamPolicy.present) {
      map['adhika_masam_policy'] = Variable<String>(adhikaMasamPolicy.value);
    }
    if (extraParamsJson.present) {
      map['extra_params_json'] = Variable<String>(extraParamsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FestivalCalculationRulesCompanion(')
          ..write('ruleId: $ruleId, ')
          ..write('festivalCode: $festivalCode, ')
          ..write('calendarConvention: $calendarConvention, ')
          ..write('festivalTradition: $festivalTradition, ')
          ..write('ruleType: $ruleType, ')
          ..write('targetMonthIndex: $targetMonthIndex, ')
          ..write('targetTithiIndex: $targetTithiIndex, ')
          ..write('kalaVyapti: $kalaVyapti, ')
          ..write('adhikaMasamPolicy: $adhikaMasamPolicy, ')
          ..write('extraParamsJson: $extraParamsJson')
          ..write(')'))
        .toString();
  }
}

class $LocationsTable extends Locations
    with TableInfo<$LocationsTable, Location> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<int> locationId = GeneratedColumn<int>(
    'location_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cityNameEnMeta = const VerificationMeta(
    'cityNameEn',
  );
  @override
  late final GeneratedColumn<String> cityNameEn = GeneratedColumn<String>(
    'city_name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cityNameTeMeta = const VerificationMeta(
    'cityNameTe',
  );
  @override
  late final GeneratedColumn<String> cityNameTe = GeneratedColumn<String>(
    'city_name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateRegionEnMeta = const VerificationMeta(
    'stateRegionEn',
  );
  @override
  late final GeneratedColumn<String> stateRegionEn = GeneratedColumn<String>(
    'state_region_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateRegionTeMeta = const VerificationMeta(
    'stateRegionTe',
  );
  @override
  late final GeneratedColumn<String> stateRegionTe = GeneratedColumn<String>(
    'state_region_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryCodeMeta = const VerificationMeta(
    'countryCode',
  );
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
    'country_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elevationMMeta = const VerificationMeta(
    'elevationM',
  );
  @override
  late final GeneratedColumn<double> elevationM = GeneratedColumn<double>(
    'elevation_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _timezoneIdMeta = const VerificationMeta(
    'timezoneId',
  );
  @override
  late final GeneratedColumn<String> timezoneId = GeneratedColumn<String>(
    'timezone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isBuiltinMeta = const VerificationMeta(
    'isBuiltin',
  );
  @override
  late final GeneratedColumn<bool> isBuiltin = GeneratedColumn<bool>(
    'is_builtin',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_builtin" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtUtcMsMeta = const VerificationMeta(
    'createdAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdAtUtcMs = GeneratedColumn<int>(
    'created_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    locationId,
    cityNameEn,
    cityNameTe,
    stateRegionEn,
    stateRegionTe,
    countryCode,
    latitude,
    longitude,
    elevationM,
    timezoneId,
    isBuiltin,
    isFavorite,
    createdAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Location> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    }
    if (data.containsKey('city_name_en')) {
      context.handle(
        _cityNameEnMeta,
        cityNameEn.isAcceptableOrUnknown(
          data['city_name_en']!,
          _cityNameEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cityNameEnMeta);
    }
    if (data.containsKey('city_name_te')) {
      context.handle(
        _cityNameTeMeta,
        cityNameTe.isAcceptableOrUnknown(
          data['city_name_te']!,
          _cityNameTeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cityNameTeMeta);
    }
    if (data.containsKey('state_region_en')) {
      context.handle(
        _stateRegionEnMeta,
        stateRegionEn.isAcceptableOrUnknown(
          data['state_region_en']!,
          _stateRegionEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stateRegionEnMeta);
    }
    if (data.containsKey('state_region_te')) {
      context.handle(
        _stateRegionTeMeta,
        stateRegionTe.isAcceptableOrUnknown(
          data['state_region_te']!,
          _stateRegionTeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stateRegionTeMeta);
    }
    if (data.containsKey('country_code')) {
      context.handle(
        _countryCodeMeta,
        countryCode.isAcceptableOrUnknown(
          data['country_code']!,
          _countryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_countryCodeMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('elevation_m')) {
      context.handle(
        _elevationMMeta,
        elevationM.isAcceptableOrUnknown(data['elevation_m']!, _elevationMMeta),
      );
    }
    if (data.containsKey('timezone_id')) {
      context.handle(
        _timezoneIdMeta,
        timezoneId.isAcceptableOrUnknown(data['timezone_id']!, _timezoneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneIdMeta);
    }
    if (data.containsKey('is_builtin')) {
      context.handle(
        _isBuiltinMeta,
        isBuiltin.isAcceptableOrUnknown(data['is_builtin']!, _isBuiltinMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('created_at_utc_ms')) {
      context.handle(
        _createdAtUtcMsMeta,
        createdAtUtcMs.isAcceptableOrUnknown(
          data['created_at_utc_ms']!,
          _createdAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {locationId};
  @override
  Location map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Location(
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}location_id'],
      )!,
      cityNameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city_name_en'],
      )!,
      cityNameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city_name_te'],
      )!,
      stateRegionEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_region_en'],
      )!,
      stateRegionTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_region_te'],
      )!,
      countryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_code'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      elevationM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevation_m'],
      )!,
      timezoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone_id'],
      )!,
      isBuiltin: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_builtin'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      createdAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc_ms'],
      )!,
    );
  }

  @override
  $LocationsTable createAlias(String alias) {
    return $LocationsTable(attachedDatabase, alias);
  }
}

class Location extends DataClass implements Insertable<Location> {
  final int locationId;
  final String cityNameEn;
  final String cityNameTe;
  final String stateRegionEn;
  final String stateRegionTe;
  final String countryCode;
  final double latitude;
  final double longitude;
  final double elevationM;
  final String timezoneId;
  final bool isBuiltin;
  final bool isFavorite;
  final int createdAtUtcMs;
  const Location({
    required this.locationId,
    required this.cityNameEn,
    required this.cityNameTe,
    required this.stateRegionEn,
    required this.stateRegionTe,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.elevationM,
    required this.timezoneId,
    required this.isBuiltin,
    required this.isFavorite,
    required this.createdAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['location_id'] = Variable<int>(locationId);
    map['city_name_en'] = Variable<String>(cityNameEn);
    map['city_name_te'] = Variable<String>(cityNameTe);
    map['state_region_en'] = Variable<String>(stateRegionEn);
    map['state_region_te'] = Variable<String>(stateRegionTe);
    map['country_code'] = Variable<String>(countryCode);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['elevation_m'] = Variable<double>(elevationM);
    map['timezone_id'] = Variable<String>(timezoneId);
    map['is_builtin'] = Variable<bool>(isBuiltin);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs);
    return map;
  }

  LocationsCompanion toCompanion(bool nullToAbsent) {
    return LocationsCompanion(
      locationId: Value(locationId),
      cityNameEn: Value(cityNameEn),
      cityNameTe: Value(cityNameTe),
      stateRegionEn: Value(stateRegionEn),
      stateRegionTe: Value(stateRegionTe),
      countryCode: Value(countryCode),
      latitude: Value(latitude),
      longitude: Value(longitude),
      elevationM: Value(elevationM),
      timezoneId: Value(timezoneId),
      isBuiltin: Value(isBuiltin),
      isFavorite: Value(isFavorite),
      createdAtUtcMs: Value(createdAtUtcMs),
    );
  }

  factory Location.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Location(
      locationId: serializer.fromJson<int>(json['locationId']),
      cityNameEn: serializer.fromJson<String>(json['cityNameEn']),
      cityNameTe: serializer.fromJson<String>(json['cityNameTe']),
      stateRegionEn: serializer.fromJson<String>(json['stateRegionEn']),
      stateRegionTe: serializer.fromJson<String>(json['stateRegionTe']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      elevationM: serializer.fromJson<double>(json['elevationM']),
      timezoneId: serializer.fromJson<String>(json['timezoneId']),
      isBuiltin: serializer.fromJson<bool>(json['isBuiltin']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      createdAtUtcMs: serializer.fromJson<int>(json['createdAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'locationId': serializer.toJson<int>(locationId),
      'cityNameEn': serializer.toJson<String>(cityNameEn),
      'cityNameTe': serializer.toJson<String>(cityNameTe),
      'stateRegionEn': serializer.toJson<String>(stateRegionEn),
      'stateRegionTe': serializer.toJson<String>(stateRegionTe),
      'countryCode': serializer.toJson<String>(countryCode),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'elevationM': serializer.toJson<double>(elevationM),
      'timezoneId': serializer.toJson<String>(timezoneId),
      'isBuiltin': serializer.toJson<bool>(isBuiltin),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'createdAtUtcMs': serializer.toJson<int>(createdAtUtcMs),
    };
  }

  Location copyWith({
    int? locationId,
    String? cityNameEn,
    String? cityNameTe,
    String? stateRegionEn,
    String? stateRegionTe,
    String? countryCode,
    double? latitude,
    double? longitude,
    double? elevationM,
    String? timezoneId,
    bool? isBuiltin,
    bool? isFavorite,
    int? createdAtUtcMs,
  }) => Location(
    locationId: locationId ?? this.locationId,
    cityNameEn: cityNameEn ?? this.cityNameEn,
    cityNameTe: cityNameTe ?? this.cityNameTe,
    stateRegionEn: stateRegionEn ?? this.stateRegionEn,
    stateRegionTe: stateRegionTe ?? this.stateRegionTe,
    countryCode: countryCode ?? this.countryCode,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    elevationM: elevationM ?? this.elevationM,
    timezoneId: timezoneId ?? this.timezoneId,
    isBuiltin: isBuiltin ?? this.isBuiltin,
    isFavorite: isFavorite ?? this.isFavorite,
    createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
  );
  Location copyWithCompanion(LocationsCompanion data) {
    return Location(
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      cityNameEn: data.cityNameEn.present
          ? data.cityNameEn.value
          : this.cityNameEn,
      cityNameTe: data.cityNameTe.present
          ? data.cityNameTe.value
          : this.cityNameTe,
      stateRegionEn: data.stateRegionEn.present
          ? data.stateRegionEn.value
          : this.stateRegionEn,
      stateRegionTe: data.stateRegionTe.present
          ? data.stateRegionTe.value
          : this.stateRegionTe,
      countryCode: data.countryCode.present
          ? data.countryCode.value
          : this.countryCode,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      elevationM: data.elevationM.present
          ? data.elevationM.value
          : this.elevationM,
      timezoneId: data.timezoneId.present
          ? data.timezoneId.value
          : this.timezoneId,
      isBuiltin: data.isBuiltin.present ? data.isBuiltin.value : this.isBuiltin,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      createdAtUtcMs: data.createdAtUtcMs.present
          ? data.createdAtUtcMs.value
          : this.createdAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Location(')
          ..write('locationId: $locationId, ')
          ..write('cityNameEn: $cityNameEn, ')
          ..write('cityNameTe: $cityNameTe, ')
          ..write('stateRegionEn: $stateRegionEn, ')
          ..write('stateRegionTe: $stateRegionTe, ')
          ..write('countryCode: $countryCode, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('elevationM: $elevationM, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('isBuiltin: $isBuiltin, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    locationId,
    cityNameEn,
    cityNameTe,
    stateRegionEn,
    stateRegionTe,
    countryCode,
    latitude,
    longitude,
    elevationM,
    timezoneId,
    isBuiltin,
    isFavorite,
    createdAtUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Location &&
          other.locationId == this.locationId &&
          other.cityNameEn == this.cityNameEn &&
          other.cityNameTe == this.cityNameTe &&
          other.stateRegionEn == this.stateRegionEn &&
          other.stateRegionTe == this.stateRegionTe &&
          other.countryCode == this.countryCode &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.elevationM == this.elevationM &&
          other.timezoneId == this.timezoneId &&
          other.isBuiltin == this.isBuiltin &&
          other.isFavorite == this.isFavorite &&
          other.createdAtUtcMs == this.createdAtUtcMs);
}

class LocationsCompanion extends UpdateCompanion<Location> {
  final Value<int> locationId;
  final Value<String> cityNameEn;
  final Value<String> cityNameTe;
  final Value<String> stateRegionEn;
  final Value<String> stateRegionTe;
  final Value<String> countryCode;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> elevationM;
  final Value<String> timezoneId;
  final Value<bool> isBuiltin;
  final Value<bool> isFavorite;
  final Value<int> createdAtUtcMs;
  const LocationsCompanion({
    this.locationId = const Value.absent(),
    this.cityNameEn = const Value.absent(),
    this.cityNameTe = const Value.absent(),
    this.stateRegionEn = const Value.absent(),
    this.stateRegionTe = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.elevationM = const Value.absent(),
    this.timezoneId = const Value.absent(),
    this.isBuiltin = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.createdAtUtcMs = const Value.absent(),
  });
  LocationsCompanion.insert({
    this.locationId = const Value.absent(),
    required String cityNameEn,
    required String cityNameTe,
    required String stateRegionEn,
    required String stateRegionTe,
    required String countryCode,
    required double latitude,
    required double longitude,
    this.elevationM = const Value.absent(),
    required String timezoneId,
    this.isBuiltin = const Value.absent(),
    this.isFavorite = const Value.absent(),
    required int createdAtUtcMs,
  }) : cityNameEn = Value(cityNameEn),
       cityNameTe = Value(cityNameTe),
       stateRegionEn = Value(stateRegionEn),
       stateRegionTe = Value(stateRegionTe),
       countryCode = Value(countryCode),
       latitude = Value(latitude),
       longitude = Value(longitude),
       timezoneId = Value(timezoneId),
       createdAtUtcMs = Value(createdAtUtcMs);
  static Insertable<Location> custom({
    Expression<int>? locationId,
    Expression<String>? cityNameEn,
    Expression<String>? cityNameTe,
    Expression<String>? stateRegionEn,
    Expression<String>? stateRegionTe,
    Expression<String>? countryCode,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? elevationM,
    Expression<String>? timezoneId,
    Expression<bool>? isBuiltin,
    Expression<bool>? isFavorite,
    Expression<int>? createdAtUtcMs,
  }) {
    return RawValuesInsertable({
      if (locationId != null) 'location_id': locationId,
      if (cityNameEn != null) 'city_name_en': cityNameEn,
      if (cityNameTe != null) 'city_name_te': cityNameTe,
      if (stateRegionEn != null) 'state_region_en': stateRegionEn,
      if (stateRegionTe != null) 'state_region_te': stateRegionTe,
      if (countryCode != null) 'country_code': countryCode,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (elevationM != null) 'elevation_m': elevationM,
      if (timezoneId != null) 'timezone_id': timezoneId,
      if (isBuiltin != null) 'is_builtin': isBuiltin,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (createdAtUtcMs != null) 'created_at_utc_ms': createdAtUtcMs,
    });
  }

  LocationsCompanion copyWith({
    Value<int>? locationId,
    Value<String>? cityNameEn,
    Value<String>? cityNameTe,
    Value<String>? stateRegionEn,
    Value<String>? stateRegionTe,
    Value<String>? countryCode,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double>? elevationM,
    Value<String>? timezoneId,
    Value<bool>? isBuiltin,
    Value<bool>? isFavorite,
    Value<int>? createdAtUtcMs,
  }) {
    return LocationsCompanion(
      locationId: locationId ?? this.locationId,
      cityNameEn: cityNameEn ?? this.cityNameEn,
      cityNameTe: cityNameTe ?? this.cityNameTe,
      stateRegionEn: stateRegionEn ?? this.stateRegionEn,
      stateRegionTe: stateRegionTe ?? this.stateRegionTe,
      countryCode: countryCode ?? this.countryCode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      elevationM: elevationM ?? this.elevationM,
      timezoneId: timezoneId ?? this.timezoneId,
      isBuiltin: isBuiltin ?? this.isBuiltin,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (locationId.present) {
      map['location_id'] = Variable<int>(locationId.value);
    }
    if (cityNameEn.present) {
      map['city_name_en'] = Variable<String>(cityNameEn.value);
    }
    if (cityNameTe.present) {
      map['city_name_te'] = Variable<String>(cityNameTe.value);
    }
    if (stateRegionEn.present) {
      map['state_region_en'] = Variable<String>(stateRegionEn.value);
    }
    if (stateRegionTe.present) {
      map['state_region_te'] = Variable<String>(stateRegionTe.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (elevationM.present) {
      map['elevation_m'] = Variable<double>(elevationM.value);
    }
    if (timezoneId.present) {
      map['timezone_id'] = Variable<String>(timezoneId.value);
    }
    if (isBuiltin.present) {
      map['is_builtin'] = Variable<bool>(isBuiltin.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (createdAtUtcMs.present) {
      map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocationsCompanion(')
          ..write('locationId: $locationId, ')
          ..write('cityNameEn: $cityNameEn, ')
          ..write('cityNameTe: $cityNameTe, ')
          ..write('stateRegionEn: $stateRegionEn, ')
          ..write('stateRegionTe: $stateRegionTe, ')
          ..write('countryCode: $countryCode, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('elevationM: $elevationM, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('isBuiltin: $isBuiltin, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }
}

class $CalculationProfilesTable extends CalculationProfiles
    with TableInfo<$CalculationProfilesTable, CalculationProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalculationProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _profileKeyMeta = const VerificationMeta(
    'profileKey',
  );
  @override
  late final GeneratedColumn<String> profileKey = GeneratedColumn<String>(
    'profile_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _engineIdMeta = const VerificationMeta(
    'engineId',
  );
  @override
  late final GeneratedColumn<String> engineId = GeneratedColumn<String>(
    'engine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineVersionMeta = const VerificationMeta(
    'engineVersion',
  );
  @override
  late final GeneratedColumn<String> engineVersion = GeneratedColumn<String>(
    'engine_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayanamsaSpecIdMeta = const VerificationMeta(
    'ayanamsaSpecId',
  );
  @override
  late final GeneratedColumn<String> ayanamsaSpecId = GeneratedColumn<String>(
    'ayanamsa_spec_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sunriseConventionMeta = const VerificationMeta(
    'sunriseConvention',
  );
  @override
  late final GeneratedColumn<String> sunriseConvention =
      GeneratedColumn<String>(
        'sunrise_convention',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _observerElevationMUsedMeta =
      const VerificationMeta('observerElevationMUsed');
  @override
  late final GeneratedColumn<double> observerElevationMUsed =
      GeneratedColumn<double>(
        'observer_elevation_m_used',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _dayLabelPolicyMeta = const VerificationMeta(
    'dayLabelPolicy',
  );
  @override
  late final GeneratedColumn<String> dayLabelPolicy = GeneratedColumn<String>(
    'day_label_policy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthNamingMeta = const VerificationMeta(
    'monthNaming',
  );
  @override
  late final GeneratedColumn<String> monthNaming = GeneratedColumn<String>(
    'month_naming',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _samvatsaraSchemeMeta = const VerificationMeta(
    'samvatsaraScheme',
  );
  @override
  late final GeneratedColumn<String> samvatsaraScheme = GeneratedColumn<String>(
    'samvatsara_scheme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayanaSchemeMeta = const VerificationMeta(
    'ayanaScheme',
  );
  @override
  late final GeneratedColumn<String> ayanaScheme = GeneratedColumn<String>(
    'ayana_scheme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ruthuvuSchemeMeta = const VerificationMeta(
    'ruthuvuScheme',
  );
  @override
  late final GeneratedColumn<String> ruthuvuScheme = GeneratedColumn<String>(
    'ruthuvu_scheme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _festivalTraditionMeta = const VerificationMeta(
    'festivalTradition',
  );
  @override
  late final GeneratedColumn<String> festivalTradition =
      GeneratedColumn<String>(
        'festival_tradition',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<int> locationId = GeneratedColumn<int>(
    'location_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES locations (location_id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneIdMeta = const VerificationMeta(
    'timezoneId',
  );
  @override
  late final GeneratedColumn<String> timezoneId = GeneratedColumn<String>(
    'timezone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tzdataVersionMeta = const VerificationMeta(
    'tzdataVersion',
  );
  @override
  late final GeneratedColumn<String> tzdataVersion = GeneratedColumn<String>(
    'tzdata_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMsMeta = const VerificationMeta(
    'createdAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> createdAtUtcMs = GeneratedColumn<int>(
    'created_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    profileKey,
    engineId,
    engineVersion,
    ayanamsaSpecId,
    sunriseConvention,
    observerElevationMUsed,
    dayLabelPolicy,
    monthNaming,
    samvatsaraScheme,
    ayanaScheme,
    ruthuvuScheme,
    festivalTradition,
    locationId,
    latitude,
    longitude,
    timezoneId,
    tzdataVersion,
    createdAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calculation_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalculationProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    }
    if (data.containsKey('profile_key')) {
      context.handle(
        _profileKeyMeta,
        profileKey.isAcceptableOrUnknown(data['profile_key']!, _profileKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_profileKeyMeta);
    }
    if (data.containsKey('engine_id')) {
      context.handle(
        _engineIdMeta,
        engineId.isAcceptableOrUnknown(data['engine_id']!, _engineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_engineIdMeta);
    }
    if (data.containsKey('engine_version')) {
      context.handle(
        _engineVersionMeta,
        engineVersion.isAcceptableOrUnknown(
          data['engine_version']!,
          _engineVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_engineVersionMeta);
    }
    if (data.containsKey('ayanamsa_spec_id')) {
      context.handle(
        _ayanamsaSpecIdMeta,
        ayanamsaSpecId.isAcceptableOrUnknown(
          data['ayanamsa_spec_id']!,
          _ayanamsaSpecIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ayanamsaSpecIdMeta);
    }
    if (data.containsKey('sunrise_convention')) {
      context.handle(
        _sunriseConventionMeta,
        sunriseConvention.isAcceptableOrUnknown(
          data['sunrise_convention']!,
          _sunriseConventionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sunriseConventionMeta);
    }
    if (data.containsKey('observer_elevation_m_used')) {
      context.handle(
        _observerElevationMUsedMeta,
        observerElevationMUsed.isAcceptableOrUnknown(
          data['observer_elevation_m_used']!,
          _observerElevationMUsedMeta,
        ),
      );
    }
    if (data.containsKey('day_label_policy')) {
      context.handle(
        _dayLabelPolicyMeta,
        dayLabelPolicy.isAcceptableOrUnknown(
          data['day_label_policy']!,
          _dayLabelPolicyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dayLabelPolicyMeta);
    }
    if (data.containsKey('month_naming')) {
      context.handle(
        _monthNamingMeta,
        monthNaming.isAcceptableOrUnknown(
          data['month_naming']!,
          _monthNamingMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthNamingMeta);
    }
    if (data.containsKey('samvatsara_scheme')) {
      context.handle(
        _samvatsaraSchemeMeta,
        samvatsaraScheme.isAcceptableOrUnknown(
          data['samvatsara_scheme']!,
          _samvatsaraSchemeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_samvatsaraSchemeMeta);
    }
    if (data.containsKey('ayana_scheme')) {
      context.handle(
        _ayanaSchemeMeta,
        ayanaScheme.isAcceptableOrUnknown(
          data['ayana_scheme']!,
          _ayanaSchemeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ayanaSchemeMeta);
    }
    if (data.containsKey('ruthuvu_scheme')) {
      context.handle(
        _ruthuvuSchemeMeta,
        ruthuvuScheme.isAcceptableOrUnknown(
          data['ruthuvu_scheme']!,
          _ruthuvuSchemeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ruthuvuSchemeMeta);
    }
    if (data.containsKey('festival_tradition')) {
      context.handle(
        _festivalTraditionMeta,
        festivalTradition.isAcceptableOrUnknown(
          data['festival_tradition']!,
          _festivalTraditionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_festivalTraditionMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('timezone_id')) {
      context.handle(
        _timezoneIdMeta,
        timezoneId.isAcceptableOrUnknown(data['timezone_id']!, _timezoneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneIdMeta);
    }
    if (data.containsKey('tzdata_version')) {
      context.handle(
        _tzdataVersionMeta,
        tzdataVersion.isAcceptableOrUnknown(
          data['tzdata_version']!,
          _tzdataVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tzdataVersionMeta);
    }
    if (data.containsKey('created_at_utc_ms')) {
      context.handle(
        _createdAtUtcMsMeta,
        createdAtUtcMs.isAcceptableOrUnknown(
          data['created_at_utc_ms']!,
          _createdAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId};
  @override
  CalculationProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalculationProfile(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      profileKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_key'],
      )!,
      engineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine_id'],
      )!,
      engineVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine_version'],
      )!,
      ayanamsaSpecId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ayanamsa_spec_id'],
      )!,
      sunriseConvention: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sunrise_convention'],
      )!,
      observerElevationMUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}observer_elevation_m_used'],
      )!,
      dayLabelPolicy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_label_policy'],
      )!,
      monthNaming: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_naming'],
      )!,
      samvatsaraScheme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}samvatsara_scheme'],
      )!,
      ayanaScheme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ayana_scheme'],
      )!,
      ruthuvuScheme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruthuvu_scheme'],
      )!,
      festivalTradition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}festival_tradition'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}location_id'],
      ),
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      timezoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone_id'],
      )!,
      tzdataVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tzdata_version'],
      )!,
      createdAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc_ms'],
      )!,
    );
  }

  @override
  $CalculationProfilesTable createAlias(String alias) {
    return $CalculationProfilesTable(attachedDatabase, alias);
  }
}

class CalculationProfile extends DataClass
    implements Insertable<CalculationProfile> {
  final int profileId;
  final String profileKey;
  final String engineId;
  final String engineVersion;
  final String ayanamsaSpecId;
  final String sunriseConvention;
  final double observerElevationMUsed;
  final String dayLabelPolicy;
  final String monthNaming;
  final String samvatsaraScheme;
  final String ayanaScheme;
  final String ruthuvuScheme;
  final String festivalTradition;
  final int? locationId;
  final double latitude;
  final double longitude;
  final String timezoneId;
  final String tzdataVersion;
  final int createdAtUtcMs;
  const CalculationProfile({
    required this.profileId,
    required this.profileKey,
    required this.engineId,
    required this.engineVersion,
    required this.ayanamsaSpecId,
    required this.sunriseConvention,
    required this.observerElevationMUsed,
    required this.dayLabelPolicy,
    required this.monthNaming,
    required this.samvatsaraScheme,
    required this.ayanaScheme,
    required this.ruthuvuScheme,
    required this.festivalTradition,
    this.locationId,
    required this.latitude,
    required this.longitude,
    required this.timezoneId,
    required this.tzdataVersion,
    required this.createdAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['profile_key'] = Variable<String>(profileKey);
    map['engine_id'] = Variable<String>(engineId);
    map['engine_version'] = Variable<String>(engineVersion);
    map['ayanamsa_spec_id'] = Variable<String>(ayanamsaSpecId);
    map['sunrise_convention'] = Variable<String>(sunriseConvention);
    map['observer_elevation_m_used'] = Variable<double>(observerElevationMUsed);
    map['day_label_policy'] = Variable<String>(dayLabelPolicy);
    map['month_naming'] = Variable<String>(monthNaming);
    map['samvatsara_scheme'] = Variable<String>(samvatsaraScheme);
    map['ayana_scheme'] = Variable<String>(ayanaScheme);
    map['ruthuvu_scheme'] = Variable<String>(ruthuvuScheme);
    map['festival_tradition'] = Variable<String>(festivalTradition);
    if (!nullToAbsent || locationId != null) {
      map['location_id'] = Variable<int>(locationId);
    }
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['timezone_id'] = Variable<String>(timezoneId);
    map['tzdata_version'] = Variable<String>(tzdataVersion);
    map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs);
    return map;
  }

  CalculationProfilesCompanion toCompanion(bool nullToAbsent) {
    return CalculationProfilesCompanion(
      profileId: Value(profileId),
      profileKey: Value(profileKey),
      engineId: Value(engineId),
      engineVersion: Value(engineVersion),
      ayanamsaSpecId: Value(ayanamsaSpecId),
      sunriseConvention: Value(sunriseConvention),
      observerElevationMUsed: Value(observerElevationMUsed),
      dayLabelPolicy: Value(dayLabelPolicy),
      monthNaming: Value(monthNaming),
      samvatsaraScheme: Value(samvatsaraScheme),
      ayanaScheme: Value(ayanaScheme),
      ruthuvuScheme: Value(ruthuvuScheme),
      festivalTradition: Value(festivalTradition),
      locationId: locationId == null && nullToAbsent
          ? const Value.absent()
          : Value(locationId),
      latitude: Value(latitude),
      longitude: Value(longitude),
      timezoneId: Value(timezoneId),
      tzdataVersion: Value(tzdataVersion),
      createdAtUtcMs: Value(createdAtUtcMs),
    );
  }

  factory CalculationProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalculationProfile(
      profileId: serializer.fromJson<int>(json['profileId']),
      profileKey: serializer.fromJson<String>(json['profileKey']),
      engineId: serializer.fromJson<String>(json['engineId']),
      engineVersion: serializer.fromJson<String>(json['engineVersion']),
      ayanamsaSpecId: serializer.fromJson<String>(json['ayanamsaSpecId']),
      sunriseConvention: serializer.fromJson<String>(json['sunriseConvention']),
      observerElevationMUsed: serializer.fromJson<double>(
        json['observerElevationMUsed'],
      ),
      dayLabelPolicy: serializer.fromJson<String>(json['dayLabelPolicy']),
      monthNaming: serializer.fromJson<String>(json['monthNaming']),
      samvatsaraScheme: serializer.fromJson<String>(json['samvatsaraScheme']),
      ayanaScheme: serializer.fromJson<String>(json['ayanaScheme']),
      ruthuvuScheme: serializer.fromJson<String>(json['ruthuvuScheme']),
      festivalTradition: serializer.fromJson<String>(json['festivalTradition']),
      locationId: serializer.fromJson<int?>(json['locationId']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      timezoneId: serializer.fromJson<String>(json['timezoneId']),
      tzdataVersion: serializer.fromJson<String>(json['tzdataVersion']),
      createdAtUtcMs: serializer.fromJson<int>(json['createdAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'profileKey': serializer.toJson<String>(profileKey),
      'engineId': serializer.toJson<String>(engineId),
      'engineVersion': serializer.toJson<String>(engineVersion),
      'ayanamsaSpecId': serializer.toJson<String>(ayanamsaSpecId),
      'sunriseConvention': serializer.toJson<String>(sunriseConvention),
      'observerElevationMUsed': serializer.toJson<double>(
        observerElevationMUsed,
      ),
      'dayLabelPolicy': serializer.toJson<String>(dayLabelPolicy),
      'monthNaming': serializer.toJson<String>(monthNaming),
      'samvatsaraScheme': serializer.toJson<String>(samvatsaraScheme),
      'ayanaScheme': serializer.toJson<String>(ayanaScheme),
      'ruthuvuScheme': serializer.toJson<String>(ruthuvuScheme),
      'festivalTradition': serializer.toJson<String>(festivalTradition),
      'locationId': serializer.toJson<int?>(locationId),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'timezoneId': serializer.toJson<String>(timezoneId),
      'tzdataVersion': serializer.toJson<String>(tzdataVersion),
      'createdAtUtcMs': serializer.toJson<int>(createdAtUtcMs),
    };
  }

  CalculationProfile copyWith({
    int? profileId,
    String? profileKey,
    String? engineId,
    String? engineVersion,
    String? ayanamsaSpecId,
    String? sunriseConvention,
    double? observerElevationMUsed,
    String? dayLabelPolicy,
    String? monthNaming,
    String? samvatsaraScheme,
    String? ayanaScheme,
    String? ruthuvuScheme,
    String? festivalTradition,
    Value<int?> locationId = const Value.absent(),
    double? latitude,
    double? longitude,
    String? timezoneId,
    String? tzdataVersion,
    int? createdAtUtcMs,
  }) => CalculationProfile(
    profileId: profileId ?? this.profileId,
    profileKey: profileKey ?? this.profileKey,
    engineId: engineId ?? this.engineId,
    engineVersion: engineVersion ?? this.engineVersion,
    ayanamsaSpecId: ayanamsaSpecId ?? this.ayanamsaSpecId,
    sunriseConvention: sunriseConvention ?? this.sunriseConvention,
    observerElevationMUsed:
        observerElevationMUsed ?? this.observerElevationMUsed,
    dayLabelPolicy: dayLabelPolicy ?? this.dayLabelPolicy,
    monthNaming: monthNaming ?? this.monthNaming,
    samvatsaraScheme: samvatsaraScheme ?? this.samvatsaraScheme,
    ayanaScheme: ayanaScheme ?? this.ayanaScheme,
    ruthuvuScheme: ruthuvuScheme ?? this.ruthuvuScheme,
    festivalTradition: festivalTradition ?? this.festivalTradition,
    locationId: locationId.present ? locationId.value : this.locationId,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    timezoneId: timezoneId ?? this.timezoneId,
    tzdataVersion: tzdataVersion ?? this.tzdataVersion,
    createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
  );
  CalculationProfile copyWithCompanion(CalculationProfilesCompanion data) {
    return CalculationProfile(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      profileKey: data.profileKey.present
          ? data.profileKey.value
          : this.profileKey,
      engineId: data.engineId.present ? data.engineId.value : this.engineId,
      engineVersion: data.engineVersion.present
          ? data.engineVersion.value
          : this.engineVersion,
      ayanamsaSpecId: data.ayanamsaSpecId.present
          ? data.ayanamsaSpecId.value
          : this.ayanamsaSpecId,
      sunriseConvention: data.sunriseConvention.present
          ? data.sunriseConvention.value
          : this.sunriseConvention,
      observerElevationMUsed: data.observerElevationMUsed.present
          ? data.observerElevationMUsed.value
          : this.observerElevationMUsed,
      dayLabelPolicy: data.dayLabelPolicy.present
          ? data.dayLabelPolicy.value
          : this.dayLabelPolicy,
      monthNaming: data.monthNaming.present
          ? data.monthNaming.value
          : this.monthNaming,
      samvatsaraScheme: data.samvatsaraScheme.present
          ? data.samvatsaraScheme.value
          : this.samvatsaraScheme,
      ayanaScheme: data.ayanaScheme.present
          ? data.ayanaScheme.value
          : this.ayanaScheme,
      ruthuvuScheme: data.ruthuvuScheme.present
          ? data.ruthuvuScheme.value
          : this.ruthuvuScheme,
      festivalTradition: data.festivalTradition.present
          ? data.festivalTradition.value
          : this.festivalTradition,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      timezoneId: data.timezoneId.present
          ? data.timezoneId.value
          : this.timezoneId,
      tzdataVersion: data.tzdataVersion.present
          ? data.tzdataVersion.value
          : this.tzdataVersion,
      createdAtUtcMs: data.createdAtUtcMs.present
          ? data.createdAtUtcMs.value
          : this.createdAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalculationProfile(')
          ..write('profileId: $profileId, ')
          ..write('profileKey: $profileKey, ')
          ..write('engineId: $engineId, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('ayanamsaSpecId: $ayanamsaSpecId, ')
          ..write('sunriseConvention: $sunriseConvention, ')
          ..write('observerElevationMUsed: $observerElevationMUsed, ')
          ..write('dayLabelPolicy: $dayLabelPolicy, ')
          ..write('monthNaming: $monthNaming, ')
          ..write('samvatsaraScheme: $samvatsaraScheme, ')
          ..write('ayanaScheme: $ayanaScheme, ')
          ..write('ruthuvuScheme: $ruthuvuScheme, ')
          ..write('festivalTradition: $festivalTradition, ')
          ..write('locationId: $locationId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('tzdataVersion: $tzdataVersion, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    profileId,
    profileKey,
    engineId,
    engineVersion,
    ayanamsaSpecId,
    sunriseConvention,
    observerElevationMUsed,
    dayLabelPolicy,
    monthNaming,
    samvatsaraScheme,
    ayanaScheme,
    ruthuvuScheme,
    festivalTradition,
    locationId,
    latitude,
    longitude,
    timezoneId,
    tzdataVersion,
    createdAtUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalculationProfile &&
          other.profileId == this.profileId &&
          other.profileKey == this.profileKey &&
          other.engineId == this.engineId &&
          other.engineVersion == this.engineVersion &&
          other.ayanamsaSpecId == this.ayanamsaSpecId &&
          other.sunriseConvention == this.sunriseConvention &&
          other.observerElevationMUsed == this.observerElevationMUsed &&
          other.dayLabelPolicy == this.dayLabelPolicy &&
          other.monthNaming == this.monthNaming &&
          other.samvatsaraScheme == this.samvatsaraScheme &&
          other.ayanaScheme == this.ayanaScheme &&
          other.ruthuvuScheme == this.ruthuvuScheme &&
          other.festivalTradition == this.festivalTradition &&
          other.locationId == this.locationId &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.timezoneId == this.timezoneId &&
          other.tzdataVersion == this.tzdataVersion &&
          other.createdAtUtcMs == this.createdAtUtcMs);
}

class CalculationProfilesCompanion extends UpdateCompanion<CalculationProfile> {
  final Value<int> profileId;
  final Value<String> profileKey;
  final Value<String> engineId;
  final Value<String> engineVersion;
  final Value<String> ayanamsaSpecId;
  final Value<String> sunriseConvention;
  final Value<double> observerElevationMUsed;
  final Value<String> dayLabelPolicy;
  final Value<String> monthNaming;
  final Value<String> samvatsaraScheme;
  final Value<String> ayanaScheme;
  final Value<String> ruthuvuScheme;
  final Value<String> festivalTradition;
  final Value<int?> locationId;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String> timezoneId;
  final Value<String> tzdataVersion;
  final Value<int> createdAtUtcMs;
  const CalculationProfilesCompanion({
    this.profileId = const Value.absent(),
    this.profileKey = const Value.absent(),
    this.engineId = const Value.absent(),
    this.engineVersion = const Value.absent(),
    this.ayanamsaSpecId = const Value.absent(),
    this.sunriseConvention = const Value.absent(),
    this.observerElevationMUsed = const Value.absent(),
    this.dayLabelPolicy = const Value.absent(),
    this.monthNaming = const Value.absent(),
    this.samvatsaraScheme = const Value.absent(),
    this.ayanaScheme = const Value.absent(),
    this.ruthuvuScheme = const Value.absent(),
    this.festivalTradition = const Value.absent(),
    this.locationId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.timezoneId = const Value.absent(),
    this.tzdataVersion = const Value.absent(),
    this.createdAtUtcMs = const Value.absent(),
  });
  CalculationProfilesCompanion.insert({
    this.profileId = const Value.absent(),
    required String profileKey,
    required String engineId,
    required String engineVersion,
    required String ayanamsaSpecId,
    required String sunriseConvention,
    this.observerElevationMUsed = const Value.absent(),
    required String dayLabelPolicy,
    required String monthNaming,
    required String samvatsaraScheme,
    required String ayanaScheme,
    required String ruthuvuScheme,
    required String festivalTradition,
    this.locationId = const Value.absent(),
    required double latitude,
    required double longitude,
    required String timezoneId,
    required String tzdataVersion,
    required int createdAtUtcMs,
  }) : profileKey = Value(profileKey),
       engineId = Value(engineId),
       engineVersion = Value(engineVersion),
       ayanamsaSpecId = Value(ayanamsaSpecId),
       sunriseConvention = Value(sunriseConvention),
       dayLabelPolicy = Value(dayLabelPolicy),
       monthNaming = Value(monthNaming),
       samvatsaraScheme = Value(samvatsaraScheme),
       ayanaScheme = Value(ayanaScheme),
       ruthuvuScheme = Value(ruthuvuScheme),
       festivalTradition = Value(festivalTradition),
       latitude = Value(latitude),
       longitude = Value(longitude),
       timezoneId = Value(timezoneId),
       tzdataVersion = Value(tzdataVersion),
       createdAtUtcMs = Value(createdAtUtcMs);
  static Insertable<CalculationProfile> custom({
    Expression<int>? profileId,
    Expression<String>? profileKey,
    Expression<String>? engineId,
    Expression<String>? engineVersion,
    Expression<String>? ayanamsaSpecId,
    Expression<String>? sunriseConvention,
    Expression<double>? observerElevationMUsed,
    Expression<String>? dayLabelPolicy,
    Expression<String>? monthNaming,
    Expression<String>? samvatsaraScheme,
    Expression<String>? ayanaScheme,
    Expression<String>? ruthuvuScheme,
    Expression<String>? festivalTradition,
    Expression<int>? locationId,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? timezoneId,
    Expression<String>? tzdataVersion,
    Expression<int>? createdAtUtcMs,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (profileKey != null) 'profile_key': profileKey,
      if (engineId != null) 'engine_id': engineId,
      if (engineVersion != null) 'engine_version': engineVersion,
      if (ayanamsaSpecId != null) 'ayanamsa_spec_id': ayanamsaSpecId,
      if (sunriseConvention != null) 'sunrise_convention': sunriseConvention,
      if (observerElevationMUsed != null)
        'observer_elevation_m_used': observerElevationMUsed,
      if (dayLabelPolicy != null) 'day_label_policy': dayLabelPolicy,
      if (monthNaming != null) 'month_naming': monthNaming,
      if (samvatsaraScheme != null) 'samvatsara_scheme': samvatsaraScheme,
      if (ayanaScheme != null) 'ayana_scheme': ayanaScheme,
      if (ruthuvuScheme != null) 'ruthuvu_scheme': ruthuvuScheme,
      if (festivalTradition != null) 'festival_tradition': festivalTradition,
      if (locationId != null) 'location_id': locationId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (timezoneId != null) 'timezone_id': timezoneId,
      if (tzdataVersion != null) 'tzdata_version': tzdataVersion,
      if (createdAtUtcMs != null) 'created_at_utc_ms': createdAtUtcMs,
    });
  }

  CalculationProfilesCompanion copyWith({
    Value<int>? profileId,
    Value<String>? profileKey,
    Value<String>? engineId,
    Value<String>? engineVersion,
    Value<String>? ayanamsaSpecId,
    Value<String>? sunriseConvention,
    Value<double>? observerElevationMUsed,
    Value<String>? dayLabelPolicy,
    Value<String>? monthNaming,
    Value<String>? samvatsaraScheme,
    Value<String>? ayanaScheme,
    Value<String>? ruthuvuScheme,
    Value<String>? festivalTradition,
    Value<int?>? locationId,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<String>? timezoneId,
    Value<String>? tzdataVersion,
    Value<int>? createdAtUtcMs,
  }) {
    return CalculationProfilesCompanion(
      profileId: profileId ?? this.profileId,
      profileKey: profileKey ?? this.profileKey,
      engineId: engineId ?? this.engineId,
      engineVersion: engineVersion ?? this.engineVersion,
      ayanamsaSpecId: ayanamsaSpecId ?? this.ayanamsaSpecId,
      sunriseConvention: sunriseConvention ?? this.sunriseConvention,
      observerElevationMUsed:
          observerElevationMUsed ?? this.observerElevationMUsed,
      dayLabelPolicy: dayLabelPolicy ?? this.dayLabelPolicy,
      monthNaming: monthNaming ?? this.monthNaming,
      samvatsaraScheme: samvatsaraScheme ?? this.samvatsaraScheme,
      ayanaScheme: ayanaScheme ?? this.ayanaScheme,
      ruthuvuScheme: ruthuvuScheme ?? this.ruthuvuScheme,
      festivalTradition: festivalTradition ?? this.festivalTradition,
      locationId: locationId ?? this.locationId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      timezoneId: timezoneId ?? this.timezoneId,
      tzdataVersion: tzdataVersion ?? this.tzdataVersion,
      createdAtUtcMs: createdAtUtcMs ?? this.createdAtUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (profileKey.present) {
      map['profile_key'] = Variable<String>(profileKey.value);
    }
    if (engineId.present) {
      map['engine_id'] = Variable<String>(engineId.value);
    }
    if (engineVersion.present) {
      map['engine_version'] = Variable<String>(engineVersion.value);
    }
    if (ayanamsaSpecId.present) {
      map['ayanamsa_spec_id'] = Variable<String>(ayanamsaSpecId.value);
    }
    if (sunriseConvention.present) {
      map['sunrise_convention'] = Variable<String>(sunriseConvention.value);
    }
    if (observerElevationMUsed.present) {
      map['observer_elevation_m_used'] = Variable<double>(
        observerElevationMUsed.value,
      );
    }
    if (dayLabelPolicy.present) {
      map['day_label_policy'] = Variable<String>(dayLabelPolicy.value);
    }
    if (monthNaming.present) {
      map['month_naming'] = Variable<String>(monthNaming.value);
    }
    if (samvatsaraScheme.present) {
      map['samvatsara_scheme'] = Variable<String>(samvatsaraScheme.value);
    }
    if (ayanaScheme.present) {
      map['ayana_scheme'] = Variable<String>(ayanaScheme.value);
    }
    if (ruthuvuScheme.present) {
      map['ruthuvu_scheme'] = Variable<String>(ruthuvuScheme.value);
    }
    if (festivalTradition.present) {
      map['festival_tradition'] = Variable<String>(festivalTradition.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<int>(locationId.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (timezoneId.present) {
      map['timezone_id'] = Variable<String>(timezoneId.value);
    }
    if (tzdataVersion.present) {
      map['tzdata_version'] = Variable<String>(tzdataVersion.value);
    }
    if (createdAtUtcMs.present) {
      map['created_at_utc_ms'] = Variable<int>(createdAtUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalculationProfilesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('profileKey: $profileKey, ')
          ..write('engineId: $engineId, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('ayanamsaSpecId: $ayanamsaSpecId, ')
          ..write('sunriseConvention: $sunriseConvention, ')
          ..write('observerElevationMUsed: $observerElevationMUsed, ')
          ..write('dayLabelPolicy: $dayLabelPolicy, ')
          ..write('monthNaming: $monthNaming, ')
          ..write('samvatsaraScheme: $samvatsaraScheme, ')
          ..write('ayanaScheme: $ayanaScheme, ')
          ..write('ruthuvuScheme: $ruthuvuScheme, ')
          ..write('festivalTradition: $festivalTradition, ')
          ..write('locationId: $locationId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('timezoneId: $timezoneId, ')
          ..write('tzdataVersion: $tzdataVersion, ')
          ..write('createdAtUtcMs: $createdAtUtcMs')
          ..write(')'))
        .toString();
  }
}

class $FestivalOccurrencesTable extends FestivalOccurrences
    with TableInfo<$FestivalOccurrencesTable, FestivalOccurrence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FestivalOccurrencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  @override
  late final GeneratedColumn<int> occurrenceId = GeneratedColumn<int>(
    'occurrence_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _festivalCodeMeta = const VerificationMeta(
    'festivalCode',
  );
  @override
  late final GeneratedColumn<String> festivalCode = GeneratedColumn<String>(
    'festival_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES calculation_profiles (profile_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _gregorianYearMeta = const VerificationMeta(
    'gregorianYear',
  );
  @override
  late final GeneratedColumn<int> gregorianYear = GeneratedColumn<int>(
    'gregorian_year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observanceDateMeta = const VerificationMeta(
    'observanceDate',
  );
  @override
  late final GeneratedColumn<String> observanceDate = GeneratedColumn<String>(
    'observance_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pujaStartUtcMsMeta = const VerificationMeta(
    'pujaStartUtcMs',
  );
  @override
  late final GeneratedColumn<int> pujaStartUtcMs = GeneratedColumn<int>(
    'puja_start_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pujaEndUtcMsMeta = const VerificationMeta(
    'pujaEndUtcMs',
  );
  @override
  late final GeneratedColumn<int> pujaEndUtcMs = GeneratedColumn<int>(
    'puja_end_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isBorderlineMeta = const VerificationMeta(
    'isBorderline',
  );
  @override
  late final GeneratedColumn<bool> isBorderline = GeneratedColumn<bool>(
    'is_borderline',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_borderline" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nirnayaExplanationMeta =
      const VerificationMeta('nirnayaExplanation');
  @override
  late final GeneratedColumn<String> nirnayaExplanation =
      GeneratedColumn<String>(
        'nirnaya_explanation',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _computedAtUtcMsMeta = const VerificationMeta(
    'computedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> computedAtUtcMs = GeneratedColumn<int>(
    'computed_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    occurrenceId,
    festivalCode,
    profileId,
    gregorianYear,
    observanceDate,
    pujaStartUtcMs,
    pujaEndUtcMs,
    isBorderline,
    nirnayaExplanation,
    computedAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'festival_occurrences';
  @override
  VerificationContext validateIntegrity(
    Insertable<FestivalOccurrence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    }
    if (data.containsKey('festival_code')) {
      context.handle(
        _festivalCodeMeta,
        festivalCode.isAcceptableOrUnknown(
          data['festival_code']!,
          _festivalCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_festivalCodeMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('gregorian_year')) {
      context.handle(
        _gregorianYearMeta,
        gregorianYear.isAcceptableOrUnknown(
          data['gregorian_year']!,
          _gregorianYearMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gregorianYearMeta);
    }
    if (data.containsKey('observance_date')) {
      context.handle(
        _observanceDateMeta,
        observanceDate.isAcceptableOrUnknown(
          data['observance_date']!,
          _observanceDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_observanceDateMeta);
    }
    if (data.containsKey('puja_start_utc_ms')) {
      context.handle(
        _pujaStartUtcMsMeta,
        pujaStartUtcMs.isAcceptableOrUnknown(
          data['puja_start_utc_ms']!,
          _pujaStartUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('puja_end_utc_ms')) {
      context.handle(
        _pujaEndUtcMsMeta,
        pujaEndUtcMs.isAcceptableOrUnknown(
          data['puja_end_utc_ms']!,
          _pujaEndUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('is_borderline')) {
      context.handle(
        _isBorderlineMeta,
        isBorderline.isAcceptableOrUnknown(
          data['is_borderline']!,
          _isBorderlineMeta,
        ),
      );
    }
    if (data.containsKey('nirnaya_explanation')) {
      context.handle(
        _nirnayaExplanationMeta,
        nirnayaExplanation.isAcceptableOrUnknown(
          data['nirnaya_explanation']!,
          _nirnayaExplanationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nirnayaExplanationMeta);
    }
    if (data.containsKey('computed_at_utc_ms')) {
      context.handle(
        _computedAtUtcMsMeta,
        computedAtUtcMs.isAcceptableOrUnknown(
          data['computed_at_utc_ms']!,
          _computedAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_computedAtUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {occurrenceId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {festivalCode, profileId, observanceDate},
  ];
  @override
  FestivalOccurrence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FestivalOccurrence(
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurrence_id'],
      )!,
      festivalCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}festival_code'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      gregorianYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gregorian_year'],
      )!,
      observanceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observance_date'],
      )!,
      pujaStartUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}puja_start_utc_ms'],
      ),
      pujaEndUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}puja_end_utc_ms'],
      ),
      isBorderline: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_borderline'],
      )!,
      nirnayaExplanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nirnaya_explanation'],
      )!,
      computedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}computed_at_utc_ms'],
      )!,
    );
  }

  @override
  $FestivalOccurrencesTable createAlias(String alias) {
    return $FestivalOccurrencesTable(attachedDatabase, alias);
  }
}

class FestivalOccurrence extends DataClass
    implements Insertable<FestivalOccurrence> {
  final int occurrenceId;
  final String festivalCode;
  final int profileId;
  final int gregorianYear;
  final String observanceDate;
  final int? pujaStartUtcMs;
  final int? pujaEndUtcMs;
  final bool isBorderline;
  final String nirnayaExplanation;
  final int computedAtUtcMs;
  const FestivalOccurrence({
    required this.occurrenceId,
    required this.festivalCode,
    required this.profileId,
    required this.gregorianYear,
    required this.observanceDate,
    this.pujaStartUtcMs,
    this.pujaEndUtcMs,
    required this.isBorderline,
    required this.nirnayaExplanation,
    required this.computedAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['occurrence_id'] = Variable<int>(occurrenceId);
    map['festival_code'] = Variable<String>(festivalCode);
    map['profile_id'] = Variable<int>(profileId);
    map['gregorian_year'] = Variable<int>(gregorianYear);
    map['observance_date'] = Variable<String>(observanceDate);
    if (!nullToAbsent || pujaStartUtcMs != null) {
      map['puja_start_utc_ms'] = Variable<int>(pujaStartUtcMs);
    }
    if (!nullToAbsent || pujaEndUtcMs != null) {
      map['puja_end_utc_ms'] = Variable<int>(pujaEndUtcMs);
    }
    map['is_borderline'] = Variable<bool>(isBorderline);
    map['nirnaya_explanation'] = Variable<String>(nirnayaExplanation);
    map['computed_at_utc_ms'] = Variable<int>(computedAtUtcMs);
    return map;
  }

  FestivalOccurrencesCompanion toCompanion(bool nullToAbsent) {
    return FestivalOccurrencesCompanion(
      occurrenceId: Value(occurrenceId),
      festivalCode: Value(festivalCode),
      profileId: Value(profileId),
      gregorianYear: Value(gregorianYear),
      observanceDate: Value(observanceDate),
      pujaStartUtcMs: pujaStartUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pujaStartUtcMs),
      pujaEndUtcMs: pujaEndUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(pujaEndUtcMs),
      isBorderline: Value(isBorderline),
      nirnayaExplanation: Value(nirnayaExplanation),
      computedAtUtcMs: Value(computedAtUtcMs),
    );
  }

  factory FestivalOccurrence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FestivalOccurrence(
      occurrenceId: serializer.fromJson<int>(json['occurrenceId']),
      festivalCode: serializer.fromJson<String>(json['festivalCode']),
      profileId: serializer.fromJson<int>(json['profileId']),
      gregorianYear: serializer.fromJson<int>(json['gregorianYear']),
      observanceDate: serializer.fromJson<String>(json['observanceDate']),
      pujaStartUtcMs: serializer.fromJson<int?>(json['pujaStartUtcMs']),
      pujaEndUtcMs: serializer.fromJson<int?>(json['pujaEndUtcMs']),
      isBorderline: serializer.fromJson<bool>(json['isBorderline']),
      nirnayaExplanation: serializer.fromJson<String>(
        json['nirnayaExplanation'],
      ),
      computedAtUtcMs: serializer.fromJson<int>(json['computedAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'occurrenceId': serializer.toJson<int>(occurrenceId),
      'festivalCode': serializer.toJson<String>(festivalCode),
      'profileId': serializer.toJson<int>(profileId),
      'gregorianYear': serializer.toJson<int>(gregorianYear),
      'observanceDate': serializer.toJson<String>(observanceDate),
      'pujaStartUtcMs': serializer.toJson<int?>(pujaStartUtcMs),
      'pujaEndUtcMs': serializer.toJson<int?>(pujaEndUtcMs),
      'isBorderline': serializer.toJson<bool>(isBorderline),
      'nirnayaExplanation': serializer.toJson<String>(nirnayaExplanation),
      'computedAtUtcMs': serializer.toJson<int>(computedAtUtcMs),
    };
  }

  FestivalOccurrence copyWith({
    int? occurrenceId,
    String? festivalCode,
    int? profileId,
    int? gregorianYear,
    String? observanceDate,
    Value<int?> pujaStartUtcMs = const Value.absent(),
    Value<int?> pujaEndUtcMs = const Value.absent(),
    bool? isBorderline,
    String? nirnayaExplanation,
    int? computedAtUtcMs,
  }) => FestivalOccurrence(
    occurrenceId: occurrenceId ?? this.occurrenceId,
    festivalCode: festivalCode ?? this.festivalCode,
    profileId: profileId ?? this.profileId,
    gregorianYear: gregorianYear ?? this.gregorianYear,
    observanceDate: observanceDate ?? this.observanceDate,
    pujaStartUtcMs: pujaStartUtcMs.present
        ? pujaStartUtcMs.value
        : this.pujaStartUtcMs,
    pujaEndUtcMs: pujaEndUtcMs.present ? pujaEndUtcMs.value : this.pujaEndUtcMs,
    isBorderline: isBorderline ?? this.isBorderline,
    nirnayaExplanation: nirnayaExplanation ?? this.nirnayaExplanation,
    computedAtUtcMs: computedAtUtcMs ?? this.computedAtUtcMs,
  );
  FestivalOccurrence copyWithCompanion(FestivalOccurrencesCompanion data) {
    return FestivalOccurrence(
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      festivalCode: data.festivalCode.present
          ? data.festivalCode.value
          : this.festivalCode,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      gregorianYear: data.gregorianYear.present
          ? data.gregorianYear.value
          : this.gregorianYear,
      observanceDate: data.observanceDate.present
          ? data.observanceDate.value
          : this.observanceDate,
      pujaStartUtcMs: data.pujaStartUtcMs.present
          ? data.pujaStartUtcMs.value
          : this.pujaStartUtcMs,
      pujaEndUtcMs: data.pujaEndUtcMs.present
          ? data.pujaEndUtcMs.value
          : this.pujaEndUtcMs,
      isBorderline: data.isBorderline.present
          ? data.isBorderline.value
          : this.isBorderline,
      nirnayaExplanation: data.nirnayaExplanation.present
          ? data.nirnayaExplanation.value
          : this.nirnayaExplanation,
      computedAtUtcMs: data.computedAtUtcMs.present
          ? data.computedAtUtcMs.value
          : this.computedAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FestivalOccurrence(')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('festivalCode: $festivalCode, ')
          ..write('profileId: $profileId, ')
          ..write('gregorianYear: $gregorianYear, ')
          ..write('observanceDate: $observanceDate, ')
          ..write('pujaStartUtcMs: $pujaStartUtcMs, ')
          ..write('pujaEndUtcMs: $pujaEndUtcMs, ')
          ..write('isBorderline: $isBorderline, ')
          ..write('nirnayaExplanation: $nirnayaExplanation, ')
          ..write('computedAtUtcMs: $computedAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    occurrenceId,
    festivalCode,
    profileId,
    gregorianYear,
    observanceDate,
    pujaStartUtcMs,
    pujaEndUtcMs,
    isBorderline,
    nirnayaExplanation,
    computedAtUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FestivalOccurrence &&
          other.occurrenceId == this.occurrenceId &&
          other.festivalCode == this.festivalCode &&
          other.profileId == this.profileId &&
          other.gregorianYear == this.gregorianYear &&
          other.observanceDate == this.observanceDate &&
          other.pujaStartUtcMs == this.pujaStartUtcMs &&
          other.pujaEndUtcMs == this.pujaEndUtcMs &&
          other.isBorderline == this.isBorderline &&
          other.nirnayaExplanation == this.nirnayaExplanation &&
          other.computedAtUtcMs == this.computedAtUtcMs);
}

class FestivalOccurrencesCompanion extends UpdateCompanion<FestivalOccurrence> {
  final Value<int> occurrenceId;
  final Value<String> festivalCode;
  final Value<int> profileId;
  final Value<int> gregorianYear;
  final Value<String> observanceDate;
  final Value<int?> pujaStartUtcMs;
  final Value<int?> pujaEndUtcMs;
  final Value<bool> isBorderline;
  final Value<String> nirnayaExplanation;
  final Value<int> computedAtUtcMs;
  const FestivalOccurrencesCompanion({
    this.occurrenceId = const Value.absent(),
    this.festivalCode = const Value.absent(),
    this.profileId = const Value.absent(),
    this.gregorianYear = const Value.absent(),
    this.observanceDate = const Value.absent(),
    this.pujaStartUtcMs = const Value.absent(),
    this.pujaEndUtcMs = const Value.absent(),
    this.isBorderline = const Value.absent(),
    this.nirnayaExplanation = const Value.absent(),
    this.computedAtUtcMs = const Value.absent(),
  });
  FestivalOccurrencesCompanion.insert({
    this.occurrenceId = const Value.absent(),
    required String festivalCode,
    required int profileId,
    required int gregorianYear,
    required String observanceDate,
    this.pujaStartUtcMs = const Value.absent(),
    this.pujaEndUtcMs = const Value.absent(),
    this.isBorderline = const Value.absent(),
    required String nirnayaExplanation,
    required int computedAtUtcMs,
  }) : festivalCode = Value(festivalCode),
       profileId = Value(profileId),
       gregorianYear = Value(gregorianYear),
       observanceDate = Value(observanceDate),
       nirnayaExplanation = Value(nirnayaExplanation),
       computedAtUtcMs = Value(computedAtUtcMs);
  static Insertable<FestivalOccurrence> custom({
    Expression<int>? occurrenceId,
    Expression<String>? festivalCode,
    Expression<int>? profileId,
    Expression<int>? gregorianYear,
    Expression<String>? observanceDate,
    Expression<int>? pujaStartUtcMs,
    Expression<int>? pujaEndUtcMs,
    Expression<bool>? isBorderline,
    Expression<String>? nirnayaExplanation,
    Expression<int>? computedAtUtcMs,
  }) {
    return RawValuesInsertable({
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (festivalCode != null) 'festival_code': festivalCode,
      if (profileId != null) 'profile_id': profileId,
      if (gregorianYear != null) 'gregorian_year': gregorianYear,
      if (observanceDate != null) 'observance_date': observanceDate,
      if (pujaStartUtcMs != null) 'puja_start_utc_ms': pujaStartUtcMs,
      if (pujaEndUtcMs != null) 'puja_end_utc_ms': pujaEndUtcMs,
      if (isBorderline != null) 'is_borderline': isBorderline,
      if (nirnayaExplanation != null) 'nirnaya_explanation': nirnayaExplanation,
      if (computedAtUtcMs != null) 'computed_at_utc_ms': computedAtUtcMs,
    });
  }

  FestivalOccurrencesCompanion copyWith({
    Value<int>? occurrenceId,
    Value<String>? festivalCode,
    Value<int>? profileId,
    Value<int>? gregorianYear,
    Value<String>? observanceDate,
    Value<int?>? pujaStartUtcMs,
    Value<int?>? pujaEndUtcMs,
    Value<bool>? isBorderline,
    Value<String>? nirnayaExplanation,
    Value<int>? computedAtUtcMs,
  }) {
    return FestivalOccurrencesCompanion(
      occurrenceId: occurrenceId ?? this.occurrenceId,
      festivalCode: festivalCode ?? this.festivalCode,
      profileId: profileId ?? this.profileId,
      gregorianYear: gregorianYear ?? this.gregorianYear,
      observanceDate: observanceDate ?? this.observanceDate,
      pujaStartUtcMs: pujaStartUtcMs ?? this.pujaStartUtcMs,
      pujaEndUtcMs: pujaEndUtcMs ?? this.pujaEndUtcMs,
      isBorderline: isBorderline ?? this.isBorderline,
      nirnayaExplanation: nirnayaExplanation ?? this.nirnayaExplanation,
      computedAtUtcMs: computedAtUtcMs ?? this.computedAtUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<int>(occurrenceId.value);
    }
    if (festivalCode.present) {
      map['festival_code'] = Variable<String>(festivalCode.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (gregorianYear.present) {
      map['gregorian_year'] = Variable<int>(gregorianYear.value);
    }
    if (observanceDate.present) {
      map['observance_date'] = Variable<String>(observanceDate.value);
    }
    if (pujaStartUtcMs.present) {
      map['puja_start_utc_ms'] = Variable<int>(pujaStartUtcMs.value);
    }
    if (pujaEndUtcMs.present) {
      map['puja_end_utc_ms'] = Variable<int>(pujaEndUtcMs.value);
    }
    if (isBorderline.present) {
      map['is_borderline'] = Variable<bool>(isBorderline.value);
    }
    if (nirnayaExplanation.present) {
      map['nirnaya_explanation'] = Variable<String>(nirnayaExplanation.value);
    }
    if (computedAtUtcMs.present) {
      map['computed_at_utc_ms'] = Variable<int>(computedAtUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FestivalOccurrencesCompanion(')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('festivalCode: $festivalCode, ')
          ..write('profileId: $profileId, ')
          ..write('gregorianYear: $gregorianYear, ')
          ..write('observanceDate: $observanceDate, ')
          ..write('pujaStartUtcMs: $pujaStartUtcMs, ')
          ..write('pujaEndUtcMs: $pujaEndUtcMs, ')
          ..write('isBorderline: $isBorderline, ')
          ..write('nirnayaExplanation: $nirnayaExplanation, ')
          ..write('computedAtUtcMs: $computedAtUtcMs')
          ..write(')'))
        .toString();
  }
}

class $NationalHolidaysTable extends NationalHolidays
    with TableInfo<$NationalHolidaysTable, NationalHoliday> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NationalHolidaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _holidayIdMeta = const VerificationMeta(
    'holidayId',
  );
  @override
  late final GeneratedColumn<int> holidayId = GeneratedColumn<int>(
    'holiday_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _holidayDateMeta = const VerificationMeta(
    'holidayDate',
  );
  @override
  late final GeneratedColumn<String> holidayDate = GeneratedColumn<String>(
    'holiday_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notificationYearMeta = const VerificationMeta(
    'notificationYear',
  );
  @override
  late final GeneratedColumn<int> notificationYear = GeneratedColumn<int>(
    'notification_year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regionScopeMeta = const VerificationMeta(
    'regionScope',
  );
  @override
  late final GeneratedColumn<String> regionScope = GeneratedColumn<String>(
    'region_scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notificationSourceMeta =
      const VerificationMeta('notificationSource');
  @override
  late final GeneratedColumn<String> notificationSource =
      GeneratedColumn<String>(
        'notification_source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _isMoonSightingDependentMeta =
      const VerificationMeta('isMoonSightingDependent');
  @override
  late final GeneratedColumn<bool> isMoonSightingDependent =
      GeneratedColumn<bool>(
        'is_moon_sighting_dependent',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_moon_sighting_dependent" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceRetrievedUtcMsMeta =
      const VerificationMeta('sourceRetrievedUtcMs');
  @override
  late final GeneratedColumn<int> sourceRetrievedUtcMs = GeneratedColumn<int>(
    'source_retrieved_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verificationStatusMeta =
      const VerificationMeta('verificationStatus');
  @override
  late final GeneratedColumn<String> verificationStatus =
      GeneratedColumn<String>(
        'verification_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('UNVERIFIED'),
      );
  static const VerificationMeta _lastUpdatedUtcMsMeta = const VerificationMeta(
    'lastUpdatedUtcMs',
  );
  @override
  late final GeneratedColumn<int> lastUpdatedUtcMs = GeneratedColumn<int>(
    'last_updated_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    holidayId,
    holidayDate,
    notificationYear,
    nameEn,
    nameTe,
    category,
    regionScope,
    notificationSource,
    isMoonSightingDependent,
    sourceUrl,
    sourceRetrievedUtcMs,
    verificationStatus,
    lastUpdatedUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'national_holidays';
  @override
  VerificationContext validateIntegrity(
    Insertable<NationalHoliday> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('holiday_id')) {
      context.handle(
        _holidayIdMeta,
        holidayId.isAcceptableOrUnknown(data['holiday_id']!, _holidayIdMeta),
      );
    }
    if (data.containsKey('holiday_date')) {
      context.handle(
        _holidayDateMeta,
        holidayDate.isAcceptableOrUnknown(
          data['holiday_date']!,
          _holidayDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_holidayDateMeta);
    }
    if (data.containsKey('notification_year')) {
      context.handle(
        _notificationYearMeta,
        notificationYear.isAcceptableOrUnknown(
          data['notification_year']!,
          _notificationYearMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notificationYearMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('region_scope')) {
      context.handle(
        _regionScopeMeta,
        regionScope.isAcceptableOrUnknown(
          data['region_scope']!,
          _regionScopeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_regionScopeMeta);
    }
    if (data.containsKey('notification_source')) {
      context.handle(
        _notificationSourceMeta,
        notificationSource.isAcceptableOrUnknown(
          data['notification_source']!,
          _notificationSourceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notificationSourceMeta);
    }
    if (data.containsKey('is_moon_sighting_dependent')) {
      context.handle(
        _isMoonSightingDependentMeta,
        isMoonSightingDependent.isAcceptableOrUnknown(
          data['is_moon_sighting_dependent']!,
          _isMoonSightingDependentMeta,
        ),
      );
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('source_retrieved_utc_ms')) {
      context.handle(
        _sourceRetrievedUtcMsMeta,
        sourceRetrievedUtcMs.isAcceptableOrUnknown(
          data['source_retrieved_utc_ms']!,
          _sourceRetrievedUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('verification_status')) {
      context.handle(
        _verificationStatusMeta,
        verificationStatus.isAcceptableOrUnknown(
          data['verification_status']!,
          _verificationStatusMeta,
        ),
      );
    }
    if (data.containsKey('last_updated_utc_ms')) {
      context.handle(
        _lastUpdatedUtcMsMeta,
        lastUpdatedUtcMs.isAcceptableOrUnknown(
          data['last_updated_utc_ms']!,
          _lastUpdatedUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUpdatedUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {holidayId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {holidayDate, category, regionScope, nameEn},
  ];
  @override
  NationalHoliday map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NationalHoliday(
      holidayId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}holiday_id'],
      )!,
      holidayDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}holiday_date'],
      )!,
      notificationYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_year'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      regionScope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region_scope'],
      )!,
      notificationSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notification_source'],
      )!,
      isMoonSightingDependent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_moon_sighting_dependent'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      sourceRetrievedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_retrieved_utc_ms'],
      ),
      verificationStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification_status'],
      )!,
      lastUpdatedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_updated_utc_ms'],
      )!,
    );
  }

  @override
  $NationalHolidaysTable createAlias(String alias) {
    return $NationalHolidaysTable(attachedDatabase, alias);
  }
}

class NationalHoliday extends DataClass implements Insertable<NationalHoliday> {
  final int holidayId;
  final String holidayDate;
  final int notificationYear;
  final String nameEn;
  final String nameTe;
  final String category;
  final String regionScope;
  final String notificationSource;
  final bool isMoonSightingDependent;
  final String? sourceUrl;
  final int? sourceRetrievedUtcMs;
  final String verificationStatus;
  final int lastUpdatedUtcMs;
  const NationalHoliday({
    required this.holidayId,
    required this.holidayDate,
    required this.notificationYear,
    required this.nameEn,
    required this.nameTe,
    required this.category,
    required this.regionScope,
    required this.notificationSource,
    required this.isMoonSightingDependent,
    this.sourceUrl,
    this.sourceRetrievedUtcMs,
    required this.verificationStatus,
    required this.lastUpdatedUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['holiday_id'] = Variable<int>(holidayId);
    map['holiday_date'] = Variable<String>(holidayDate);
    map['notification_year'] = Variable<int>(notificationYear);
    map['name_en'] = Variable<String>(nameEn);
    map['name_te'] = Variable<String>(nameTe);
    map['category'] = Variable<String>(category);
    map['region_scope'] = Variable<String>(regionScope);
    map['notification_source'] = Variable<String>(notificationSource);
    map['is_moon_sighting_dependent'] = Variable<bool>(isMoonSightingDependent);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || sourceRetrievedUtcMs != null) {
      map['source_retrieved_utc_ms'] = Variable<int>(sourceRetrievedUtcMs);
    }
    map['verification_status'] = Variable<String>(verificationStatus);
    map['last_updated_utc_ms'] = Variable<int>(lastUpdatedUtcMs);
    return map;
  }

  NationalHolidaysCompanion toCompanion(bool nullToAbsent) {
    return NationalHolidaysCompanion(
      holidayId: Value(holidayId),
      holidayDate: Value(holidayDate),
      notificationYear: Value(notificationYear),
      nameEn: Value(nameEn),
      nameTe: Value(nameTe),
      category: Value(category),
      regionScope: Value(regionScope),
      notificationSource: Value(notificationSource),
      isMoonSightingDependent: Value(isMoonSightingDependent),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      sourceRetrievedUtcMs: sourceRetrievedUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRetrievedUtcMs),
      verificationStatus: Value(verificationStatus),
      lastUpdatedUtcMs: Value(lastUpdatedUtcMs),
    );
  }

  factory NationalHoliday.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NationalHoliday(
      holidayId: serializer.fromJson<int>(json['holidayId']),
      holidayDate: serializer.fromJson<String>(json['holidayDate']),
      notificationYear: serializer.fromJson<int>(json['notificationYear']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      category: serializer.fromJson<String>(json['category']),
      regionScope: serializer.fromJson<String>(json['regionScope']),
      notificationSource: serializer.fromJson<String>(
        json['notificationSource'],
      ),
      isMoonSightingDependent: serializer.fromJson<bool>(
        json['isMoonSightingDependent'],
      ),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      sourceRetrievedUtcMs: serializer.fromJson<int?>(
        json['sourceRetrievedUtcMs'],
      ),
      verificationStatus: serializer.fromJson<String>(
        json['verificationStatus'],
      ),
      lastUpdatedUtcMs: serializer.fromJson<int>(json['lastUpdatedUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'holidayId': serializer.toJson<int>(holidayId),
      'holidayDate': serializer.toJson<String>(holidayDate),
      'notificationYear': serializer.toJson<int>(notificationYear),
      'nameEn': serializer.toJson<String>(nameEn),
      'nameTe': serializer.toJson<String>(nameTe),
      'category': serializer.toJson<String>(category),
      'regionScope': serializer.toJson<String>(regionScope),
      'notificationSource': serializer.toJson<String>(notificationSource),
      'isMoonSightingDependent': serializer.toJson<bool>(
        isMoonSightingDependent,
      ),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'sourceRetrievedUtcMs': serializer.toJson<int?>(sourceRetrievedUtcMs),
      'verificationStatus': serializer.toJson<String>(verificationStatus),
      'lastUpdatedUtcMs': serializer.toJson<int>(lastUpdatedUtcMs),
    };
  }

  NationalHoliday copyWith({
    int? holidayId,
    String? holidayDate,
    int? notificationYear,
    String? nameEn,
    String? nameTe,
    String? category,
    String? regionScope,
    String? notificationSource,
    bool? isMoonSightingDependent,
    Value<String?> sourceUrl = const Value.absent(),
    Value<int?> sourceRetrievedUtcMs = const Value.absent(),
    String? verificationStatus,
    int? lastUpdatedUtcMs,
  }) => NationalHoliday(
    holidayId: holidayId ?? this.holidayId,
    holidayDate: holidayDate ?? this.holidayDate,
    notificationYear: notificationYear ?? this.notificationYear,
    nameEn: nameEn ?? this.nameEn,
    nameTe: nameTe ?? this.nameTe,
    category: category ?? this.category,
    regionScope: regionScope ?? this.regionScope,
    notificationSource: notificationSource ?? this.notificationSource,
    isMoonSightingDependent:
        isMoonSightingDependent ?? this.isMoonSightingDependent,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    sourceRetrievedUtcMs: sourceRetrievedUtcMs.present
        ? sourceRetrievedUtcMs.value
        : this.sourceRetrievedUtcMs,
    verificationStatus: verificationStatus ?? this.verificationStatus,
    lastUpdatedUtcMs: lastUpdatedUtcMs ?? this.lastUpdatedUtcMs,
  );
  NationalHoliday copyWithCompanion(NationalHolidaysCompanion data) {
    return NationalHoliday(
      holidayId: data.holidayId.present ? data.holidayId.value : this.holidayId,
      holidayDate: data.holidayDate.present
          ? data.holidayDate.value
          : this.holidayDate,
      notificationYear: data.notificationYear.present
          ? data.notificationYear.value
          : this.notificationYear,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      category: data.category.present ? data.category.value : this.category,
      regionScope: data.regionScope.present
          ? data.regionScope.value
          : this.regionScope,
      notificationSource: data.notificationSource.present
          ? data.notificationSource.value
          : this.notificationSource,
      isMoonSightingDependent: data.isMoonSightingDependent.present
          ? data.isMoonSightingDependent.value
          : this.isMoonSightingDependent,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      sourceRetrievedUtcMs: data.sourceRetrievedUtcMs.present
          ? data.sourceRetrievedUtcMs.value
          : this.sourceRetrievedUtcMs,
      verificationStatus: data.verificationStatus.present
          ? data.verificationStatus.value
          : this.verificationStatus,
      lastUpdatedUtcMs: data.lastUpdatedUtcMs.present
          ? data.lastUpdatedUtcMs.value
          : this.lastUpdatedUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NationalHoliday(')
          ..write('holidayId: $holidayId, ')
          ..write('holidayDate: $holidayDate, ')
          ..write('notificationYear: $notificationYear, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameTe: $nameTe, ')
          ..write('category: $category, ')
          ..write('regionScope: $regionScope, ')
          ..write('notificationSource: $notificationSource, ')
          ..write('isMoonSightingDependent: $isMoonSightingDependent, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceRetrievedUtcMs: $sourceRetrievedUtcMs, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('lastUpdatedUtcMs: $lastUpdatedUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    holidayId,
    holidayDate,
    notificationYear,
    nameEn,
    nameTe,
    category,
    regionScope,
    notificationSource,
    isMoonSightingDependent,
    sourceUrl,
    sourceRetrievedUtcMs,
    verificationStatus,
    lastUpdatedUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NationalHoliday &&
          other.holidayId == this.holidayId &&
          other.holidayDate == this.holidayDate &&
          other.notificationYear == this.notificationYear &&
          other.nameEn == this.nameEn &&
          other.nameTe == this.nameTe &&
          other.category == this.category &&
          other.regionScope == this.regionScope &&
          other.notificationSource == this.notificationSource &&
          other.isMoonSightingDependent == this.isMoonSightingDependent &&
          other.sourceUrl == this.sourceUrl &&
          other.sourceRetrievedUtcMs == this.sourceRetrievedUtcMs &&
          other.verificationStatus == this.verificationStatus &&
          other.lastUpdatedUtcMs == this.lastUpdatedUtcMs);
}

class NationalHolidaysCompanion extends UpdateCompanion<NationalHoliday> {
  final Value<int> holidayId;
  final Value<String> holidayDate;
  final Value<int> notificationYear;
  final Value<String> nameEn;
  final Value<String> nameTe;
  final Value<String> category;
  final Value<String> regionScope;
  final Value<String> notificationSource;
  final Value<bool> isMoonSightingDependent;
  final Value<String?> sourceUrl;
  final Value<int?> sourceRetrievedUtcMs;
  final Value<String> verificationStatus;
  final Value<int> lastUpdatedUtcMs;
  const NationalHolidaysCompanion({
    this.holidayId = const Value.absent(),
    this.holidayDate = const Value.absent(),
    this.notificationYear = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.category = const Value.absent(),
    this.regionScope = const Value.absent(),
    this.notificationSource = const Value.absent(),
    this.isMoonSightingDependent = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.sourceRetrievedUtcMs = const Value.absent(),
    this.verificationStatus = const Value.absent(),
    this.lastUpdatedUtcMs = const Value.absent(),
  });
  NationalHolidaysCompanion.insert({
    this.holidayId = const Value.absent(),
    required String holidayDate,
    required int notificationYear,
    required String nameEn,
    required String nameTe,
    required String category,
    required String regionScope,
    required String notificationSource,
    this.isMoonSightingDependent = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.sourceRetrievedUtcMs = const Value.absent(),
    this.verificationStatus = const Value.absent(),
    required int lastUpdatedUtcMs,
  }) : holidayDate = Value(holidayDate),
       notificationYear = Value(notificationYear),
       nameEn = Value(nameEn),
       nameTe = Value(nameTe),
       category = Value(category),
       regionScope = Value(regionScope),
       notificationSource = Value(notificationSource),
       lastUpdatedUtcMs = Value(lastUpdatedUtcMs);
  static Insertable<NationalHoliday> custom({
    Expression<int>? holidayId,
    Expression<String>? holidayDate,
    Expression<int>? notificationYear,
    Expression<String>? nameEn,
    Expression<String>? nameTe,
    Expression<String>? category,
    Expression<String>? regionScope,
    Expression<String>? notificationSource,
    Expression<bool>? isMoonSightingDependent,
    Expression<String>? sourceUrl,
    Expression<int>? sourceRetrievedUtcMs,
    Expression<String>? verificationStatus,
    Expression<int>? lastUpdatedUtcMs,
  }) {
    return RawValuesInsertable({
      if (holidayId != null) 'holiday_id': holidayId,
      if (holidayDate != null) 'holiday_date': holidayDate,
      if (notificationYear != null) 'notification_year': notificationYear,
      if (nameEn != null) 'name_en': nameEn,
      if (nameTe != null) 'name_te': nameTe,
      if (category != null) 'category': category,
      if (regionScope != null) 'region_scope': regionScope,
      if (notificationSource != null) 'notification_source': notificationSource,
      if (isMoonSightingDependent != null)
        'is_moon_sighting_dependent': isMoonSightingDependent,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (sourceRetrievedUtcMs != null)
        'source_retrieved_utc_ms': sourceRetrievedUtcMs,
      if (verificationStatus != null) 'verification_status': verificationStatus,
      if (lastUpdatedUtcMs != null) 'last_updated_utc_ms': lastUpdatedUtcMs,
    });
  }

  NationalHolidaysCompanion copyWith({
    Value<int>? holidayId,
    Value<String>? holidayDate,
    Value<int>? notificationYear,
    Value<String>? nameEn,
    Value<String>? nameTe,
    Value<String>? category,
    Value<String>? regionScope,
    Value<String>? notificationSource,
    Value<bool>? isMoonSightingDependent,
    Value<String?>? sourceUrl,
    Value<int?>? sourceRetrievedUtcMs,
    Value<String>? verificationStatus,
    Value<int>? lastUpdatedUtcMs,
  }) {
    return NationalHolidaysCompanion(
      holidayId: holidayId ?? this.holidayId,
      holidayDate: holidayDate ?? this.holidayDate,
      notificationYear: notificationYear ?? this.notificationYear,
      nameEn: nameEn ?? this.nameEn,
      nameTe: nameTe ?? this.nameTe,
      category: category ?? this.category,
      regionScope: regionScope ?? this.regionScope,
      notificationSource: notificationSource ?? this.notificationSource,
      isMoonSightingDependent:
          isMoonSightingDependent ?? this.isMoonSightingDependent,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceRetrievedUtcMs: sourceRetrievedUtcMs ?? this.sourceRetrievedUtcMs,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      lastUpdatedUtcMs: lastUpdatedUtcMs ?? this.lastUpdatedUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (holidayId.present) {
      map['holiday_id'] = Variable<int>(holidayId.value);
    }
    if (holidayDate.present) {
      map['holiday_date'] = Variable<String>(holidayDate.value);
    }
    if (notificationYear.present) {
      map['notification_year'] = Variable<int>(notificationYear.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (regionScope.present) {
      map['region_scope'] = Variable<String>(regionScope.value);
    }
    if (notificationSource.present) {
      map['notification_source'] = Variable<String>(notificationSource.value);
    }
    if (isMoonSightingDependent.present) {
      map['is_moon_sighting_dependent'] = Variable<bool>(
        isMoonSightingDependent.value,
      );
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (sourceRetrievedUtcMs.present) {
      map['source_retrieved_utc_ms'] = Variable<int>(
        sourceRetrievedUtcMs.value,
      );
    }
    if (verificationStatus.present) {
      map['verification_status'] = Variable<String>(verificationStatus.value);
    }
    if (lastUpdatedUtcMs.present) {
      map['last_updated_utc_ms'] = Variable<int>(lastUpdatedUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NationalHolidaysCompanion(')
          ..write('holidayId: $holidayId, ')
          ..write('holidayDate: $holidayDate, ')
          ..write('notificationYear: $notificationYear, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameTe: $nameTe, ')
          ..write('category: $category, ')
          ..write('regionScope: $regionScope, ')
          ..write('notificationSource: $notificationSource, ')
          ..write('isMoonSightingDependent: $isMoonSightingDependent, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceRetrievedUtcMs: $sourceRetrievedUtcMs, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('lastUpdatedUtcMs: $lastUpdatedUtcMs')
          ..write(')'))
        .toString();
  }
}

class $StateHolidaysTable extends StateHolidays
    with TableInfo<$StateHolidaysTable, StateHoliday> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StateHolidaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _holidayIdMeta = const VerificationMeta(
    'holidayId',
  );
  @override
  late final GeneratedColumn<int> holidayId = GeneratedColumn<int>(
    'holiday_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _holidayDateMeta = const VerificationMeta(
    'holidayDate',
  );
  @override
  late final GeneratedColumn<String> holidayDate = GeneratedColumn<String>(
    'holiday_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notificationYearMeta = const VerificationMeta(
    'notificationYear',
  );
  @override
  late final GeneratedColumn<int> notificationYear = GeneratedColumn<int>(
    'notification_year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateCodeMeta = const VerificationMeta(
    'stateCode',
  );
  @override
  late final GeneratedColumn<String> stateCode = GeneratedColumn<String>(
    'state_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateNameMeta = const VerificationMeta(
    'stateName',
  );
  @override
  late final GeneratedColumn<String> stateName = GeneratedColumn<String>(
    'state_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameTeMeta = const VerificationMeta('nameTe');
  @override
  late final GeneratedColumn<String> nameTe = GeneratedColumn<String>(
    'name_te',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notificationSourceMeta =
      const VerificationMeta('notificationSource');
  @override
  late final GeneratedColumn<String> notificationSource =
      GeneratedColumn<String>(
        'notification_source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _isMoonSightingDependentMeta =
      const VerificationMeta('isMoonSightingDependent');
  @override
  late final GeneratedColumn<bool> isMoonSightingDependent =
      GeneratedColumn<bool>(
        'is_moon_sighting_dependent',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_moon_sighting_dependent" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceRetrievedUtcMsMeta =
      const VerificationMeta('sourceRetrievedUtcMs');
  @override
  late final GeneratedColumn<int> sourceRetrievedUtcMs = GeneratedColumn<int>(
    'source_retrieved_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verificationStatusMeta =
      const VerificationMeta('verificationStatus');
  @override
  late final GeneratedColumn<String> verificationStatus =
      GeneratedColumn<String>(
        'verification_status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('UNVERIFIED'),
      );
  static const VerificationMeta _lastUpdatedUtcMsMeta = const VerificationMeta(
    'lastUpdatedUtcMs',
  );
  @override
  late final GeneratedColumn<int> lastUpdatedUtcMs = GeneratedColumn<int>(
    'last_updated_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    holidayId,
    holidayDate,
    notificationYear,
    stateCode,
    stateName,
    nameEn,
    nameTe,
    category,
    notificationSource,
    isMoonSightingDependent,
    sourceUrl,
    sourceRetrievedUtcMs,
    verificationStatus,
    lastUpdatedUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'state_holidays';
  @override
  VerificationContext validateIntegrity(
    Insertable<StateHoliday> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('holiday_id')) {
      context.handle(
        _holidayIdMeta,
        holidayId.isAcceptableOrUnknown(data['holiday_id']!, _holidayIdMeta),
      );
    }
    if (data.containsKey('holiday_date')) {
      context.handle(
        _holidayDateMeta,
        holidayDate.isAcceptableOrUnknown(
          data['holiday_date']!,
          _holidayDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_holidayDateMeta);
    }
    if (data.containsKey('notification_year')) {
      context.handle(
        _notificationYearMeta,
        notificationYear.isAcceptableOrUnknown(
          data['notification_year']!,
          _notificationYearMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notificationYearMeta);
    }
    if (data.containsKey('state_code')) {
      context.handle(
        _stateCodeMeta,
        stateCode.isAcceptableOrUnknown(data['state_code']!, _stateCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_stateCodeMeta);
    }
    if (data.containsKey('state_name')) {
      context.handle(
        _stateNameMeta,
        stateName.isAcceptableOrUnknown(data['state_name']!, _stateNameMeta),
      );
    } else if (isInserting) {
      context.missing(_stateNameMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_te')) {
      context.handle(
        _nameTeMeta,
        nameTe.isAcceptableOrUnknown(data['name_te']!, _nameTeMeta),
      );
    } else if (isInserting) {
      context.missing(_nameTeMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('notification_source')) {
      context.handle(
        _notificationSourceMeta,
        notificationSource.isAcceptableOrUnknown(
          data['notification_source']!,
          _notificationSourceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notificationSourceMeta);
    }
    if (data.containsKey('is_moon_sighting_dependent')) {
      context.handle(
        _isMoonSightingDependentMeta,
        isMoonSightingDependent.isAcceptableOrUnknown(
          data['is_moon_sighting_dependent']!,
          _isMoonSightingDependentMeta,
        ),
      );
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('source_retrieved_utc_ms')) {
      context.handle(
        _sourceRetrievedUtcMsMeta,
        sourceRetrievedUtcMs.isAcceptableOrUnknown(
          data['source_retrieved_utc_ms']!,
          _sourceRetrievedUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('verification_status')) {
      context.handle(
        _verificationStatusMeta,
        verificationStatus.isAcceptableOrUnknown(
          data['verification_status']!,
          _verificationStatusMeta,
        ),
      );
    }
    if (data.containsKey('last_updated_utc_ms')) {
      context.handle(
        _lastUpdatedUtcMsMeta,
        lastUpdatedUtcMs.isAcceptableOrUnknown(
          data['last_updated_utc_ms']!,
          _lastUpdatedUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastUpdatedUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {holidayId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {holidayDate, stateCode, category, nameEn},
  ];
  @override
  StateHoliday map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StateHoliday(
      holidayId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}holiday_id'],
      )!,
      holidayDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}holiday_date'],
      )!,
      notificationYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_year'],
      )!,
      stateCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_code'],
      )!,
      stateName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_name'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameTe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_te'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      notificationSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notification_source'],
      )!,
      isMoonSightingDependent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_moon_sighting_dependent'],
      )!,
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      sourceRetrievedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_retrieved_utc_ms'],
      ),
      verificationStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification_status'],
      )!,
      lastUpdatedUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_updated_utc_ms'],
      )!,
    );
  }

  @override
  $StateHolidaysTable createAlias(String alias) {
    return $StateHolidaysTable(attachedDatabase, alias);
  }
}

class StateHoliday extends DataClass implements Insertable<StateHoliday> {
  final int holidayId;
  final String holidayDate;
  final int notificationYear;
  final String stateCode;
  final String stateName;
  final String nameEn;
  final String nameTe;
  final String category;
  final String notificationSource;
  final bool isMoonSightingDependent;
  final String? sourceUrl;
  final int? sourceRetrievedUtcMs;
  final String verificationStatus;
  final int lastUpdatedUtcMs;
  const StateHoliday({
    required this.holidayId,
    required this.holidayDate,
    required this.notificationYear,
    required this.stateCode,
    required this.stateName,
    required this.nameEn,
    required this.nameTe,
    required this.category,
    required this.notificationSource,
    required this.isMoonSightingDependent,
    this.sourceUrl,
    this.sourceRetrievedUtcMs,
    required this.verificationStatus,
    required this.lastUpdatedUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['holiday_id'] = Variable<int>(holidayId);
    map['holiday_date'] = Variable<String>(holidayDate);
    map['notification_year'] = Variable<int>(notificationYear);
    map['state_code'] = Variable<String>(stateCode);
    map['state_name'] = Variable<String>(stateName);
    map['name_en'] = Variable<String>(nameEn);
    map['name_te'] = Variable<String>(nameTe);
    map['category'] = Variable<String>(category);
    map['notification_source'] = Variable<String>(notificationSource);
    map['is_moon_sighting_dependent'] = Variable<bool>(isMoonSightingDependent);
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    if (!nullToAbsent || sourceRetrievedUtcMs != null) {
      map['source_retrieved_utc_ms'] = Variable<int>(sourceRetrievedUtcMs);
    }
    map['verification_status'] = Variable<String>(verificationStatus);
    map['last_updated_utc_ms'] = Variable<int>(lastUpdatedUtcMs);
    return map;
  }

  StateHolidaysCompanion toCompanion(bool nullToAbsent) {
    return StateHolidaysCompanion(
      holidayId: Value(holidayId),
      holidayDate: Value(holidayDate),
      notificationYear: Value(notificationYear),
      stateCode: Value(stateCode),
      stateName: Value(stateName),
      nameEn: Value(nameEn),
      nameTe: Value(nameTe),
      category: Value(category),
      notificationSource: Value(notificationSource),
      isMoonSightingDependent: Value(isMoonSightingDependent),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      sourceRetrievedUtcMs: sourceRetrievedUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRetrievedUtcMs),
      verificationStatus: Value(verificationStatus),
      lastUpdatedUtcMs: Value(lastUpdatedUtcMs),
    );
  }

  factory StateHoliday.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StateHoliday(
      holidayId: serializer.fromJson<int>(json['holidayId']),
      holidayDate: serializer.fromJson<String>(json['holidayDate']),
      notificationYear: serializer.fromJson<int>(json['notificationYear']),
      stateCode: serializer.fromJson<String>(json['stateCode']),
      stateName: serializer.fromJson<String>(json['stateName']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      nameTe: serializer.fromJson<String>(json['nameTe']),
      category: serializer.fromJson<String>(json['category']),
      notificationSource: serializer.fromJson<String>(
        json['notificationSource'],
      ),
      isMoonSightingDependent: serializer.fromJson<bool>(
        json['isMoonSightingDependent'],
      ),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      sourceRetrievedUtcMs: serializer.fromJson<int?>(
        json['sourceRetrievedUtcMs'],
      ),
      verificationStatus: serializer.fromJson<String>(
        json['verificationStatus'],
      ),
      lastUpdatedUtcMs: serializer.fromJson<int>(json['lastUpdatedUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'holidayId': serializer.toJson<int>(holidayId),
      'holidayDate': serializer.toJson<String>(holidayDate),
      'notificationYear': serializer.toJson<int>(notificationYear),
      'stateCode': serializer.toJson<String>(stateCode),
      'stateName': serializer.toJson<String>(stateName),
      'nameEn': serializer.toJson<String>(nameEn),
      'nameTe': serializer.toJson<String>(nameTe),
      'category': serializer.toJson<String>(category),
      'notificationSource': serializer.toJson<String>(notificationSource),
      'isMoonSightingDependent': serializer.toJson<bool>(
        isMoonSightingDependent,
      ),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'sourceRetrievedUtcMs': serializer.toJson<int?>(sourceRetrievedUtcMs),
      'verificationStatus': serializer.toJson<String>(verificationStatus),
      'lastUpdatedUtcMs': serializer.toJson<int>(lastUpdatedUtcMs),
    };
  }

  StateHoliday copyWith({
    int? holidayId,
    String? holidayDate,
    int? notificationYear,
    String? stateCode,
    String? stateName,
    String? nameEn,
    String? nameTe,
    String? category,
    String? notificationSource,
    bool? isMoonSightingDependent,
    Value<String?> sourceUrl = const Value.absent(),
    Value<int?> sourceRetrievedUtcMs = const Value.absent(),
    String? verificationStatus,
    int? lastUpdatedUtcMs,
  }) => StateHoliday(
    holidayId: holidayId ?? this.holidayId,
    holidayDate: holidayDate ?? this.holidayDate,
    notificationYear: notificationYear ?? this.notificationYear,
    stateCode: stateCode ?? this.stateCode,
    stateName: stateName ?? this.stateName,
    nameEn: nameEn ?? this.nameEn,
    nameTe: nameTe ?? this.nameTe,
    category: category ?? this.category,
    notificationSource: notificationSource ?? this.notificationSource,
    isMoonSightingDependent:
        isMoonSightingDependent ?? this.isMoonSightingDependent,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    sourceRetrievedUtcMs: sourceRetrievedUtcMs.present
        ? sourceRetrievedUtcMs.value
        : this.sourceRetrievedUtcMs,
    verificationStatus: verificationStatus ?? this.verificationStatus,
    lastUpdatedUtcMs: lastUpdatedUtcMs ?? this.lastUpdatedUtcMs,
  );
  StateHoliday copyWithCompanion(StateHolidaysCompanion data) {
    return StateHoliday(
      holidayId: data.holidayId.present ? data.holidayId.value : this.holidayId,
      holidayDate: data.holidayDate.present
          ? data.holidayDate.value
          : this.holidayDate,
      notificationYear: data.notificationYear.present
          ? data.notificationYear.value
          : this.notificationYear,
      stateCode: data.stateCode.present ? data.stateCode.value : this.stateCode,
      stateName: data.stateName.present ? data.stateName.value : this.stateName,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameTe: data.nameTe.present ? data.nameTe.value : this.nameTe,
      category: data.category.present ? data.category.value : this.category,
      notificationSource: data.notificationSource.present
          ? data.notificationSource.value
          : this.notificationSource,
      isMoonSightingDependent: data.isMoonSightingDependent.present
          ? data.isMoonSightingDependent.value
          : this.isMoonSightingDependent,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      sourceRetrievedUtcMs: data.sourceRetrievedUtcMs.present
          ? data.sourceRetrievedUtcMs.value
          : this.sourceRetrievedUtcMs,
      verificationStatus: data.verificationStatus.present
          ? data.verificationStatus.value
          : this.verificationStatus,
      lastUpdatedUtcMs: data.lastUpdatedUtcMs.present
          ? data.lastUpdatedUtcMs.value
          : this.lastUpdatedUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StateHoliday(')
          ..write('holidayId: $holidayId, ')
          ..write('holidayDate: $holidayDate, ')
          ..write('notificationYear: $notificationYear, ')
          ..write('stateCode: $stateCode, ')
          ..write('stateName: $stateName, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameTe: $nameTe, ')
          ..write('category: $category, ')
          ..write('notificationSource: $notificationSource, ')
          ..write('isMoonSightingDependent: $isMoonSightingDependent, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceRetrievedUtcMs: $sourceRetrievedUtcMs, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('lastUpdatedUtcMs: $lastUpdatedUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    holidayId,
    holidayDate,
    notificationYear,
    stateCode,
    stateName,
    nameEn,
    nameTe,
    category,
    notificationSource,
    isMoonSightingDependent,
    sourceUrl,
    sourceRetrievedUtcMs,
    verificationStatus,
    lastUpdatedUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StateHoliday &&
          other.holidayId == this.holidayId &&
          other.holidayDate == this.holidayDate &&
          other.notificationYear == this.notificationYear &&
          other.stateCode == this.stateCode &&
          other.stateName == this.stateName &&
          other.nameEn == this.nameEn &&
          other.nameTe == this.nameTe &&
          other.category == this.category &&
          other.notificationSource == this.notificationSource &&
          other.isMoonSightingDependent == this.isMoonSightingDependent &&
          other.sourceUrl == this.sourceUrl &&
          other.sourceRetrievedUtcMs == this.sourceRetrievedUtcMs &&
          other.verificationStatus == this.verificationStatus &&
          other.lastUpdatedUtcMs == this.lastUpdatedUtcMs);
}

class StateHolidaysCompanion extends UpdateCompanion<StateHoliday> {
  final Value<int> holidayId;
  final Value<String> holidayDate;
  final Value<int> notificationYear;
  final Value<String> stateCode;
  final Value<String> stateName;
  final Value<String> nameEn;
  final Value<String> nameTe;
  final Value<String> category;
  final Value<String> notificationSource;
  final Value<bool> isMoonSightingDependent;
  final Value<String?> sourceUrl;
  final Value<int?> sourceRetrievedUtcMs;
  final Value<String> verificationStatus;
  final Value<int> lastUpdatedUtcMs;
  const StateHolidaysCompanion({
    this.holidayId = const Value.absent(),
    this.holidayDate = const Value.absent(),
    this.notificationYear = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.stateName = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameTe = const Value.absent(),
    this.category = const Value.absent(),
    this.notificationSource = const Value.absent(),
    this.isMoonSightingDependent = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.sourceRetrievedUtcMs = const Value.absent(),
    this.verificationStatus = const Value.absent(),
    this.lastUpdatedUtcMs = const Value.absent(),
  });
  StateHolidaysCompanion.insert({
    this.holidayId = const Value.absent(),
    required String holidayDate,
    required int notificationYear,
    required String stateCode,
    required String stateName,
    required String nameEn,
    required String nameTe,
    required String category,
    required String notificationSource,
    this.isMoonSightingDependent = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.sourceRetrievedUtcMs = const Value.absent(),
    this.verificationStatus = const Value.absent(),
    required int lastUpdatedUtcMs,
  }) : holidayDate = Value(holidayDate),
       notificationYear = Value(notificationYear),
       stateCode = Value(stateCode),
       stateName = Value(stateName),
       nameEn = Value(nameEn),
       nameTe = Value(nameTe),
       category = Value(category),
       notificationSource = Value(notificationSource),
       lastUpdatedUtcMs = Value(lastUpdatedUtcMs);
  static Insertable<StateHoliday> custom({
    Expression<int>? holidayId,
    Expression<String>? holidayDate,
    Expression<int>? notificationYear,
    Expression<String>? stateCode,
    Expression<String>? stateName,
    Expression<String>? nameEn,
    Expression<String>? nameTe,
    Expression<String>? category,
    Expression<String>? notificationSource,
    Expression<bool>? isMoonSightingDependent,
    Expression<String>? sourceUrl,
    Expression<int>? sourceRetrievedUtcMs,
    Expression<String>? verificationStatus,
    Expression<int>? lastUpdatedUtcMs,
  }) {
    return RawValuesInsertable({
      if (holidayId != null) 'holiday_id': holidayId,
      if (holidayDate != null) 'holiday_date': holidayDate,
      if (notificationYear != null) 'notification_year': notificationYear,
      if (stateCode != null) 'state_code': stateCode,
      if (stateName != null) 'state_name': stateName,
      if (nameEn != null) 'name_en': nameEn,
      if (nameTe != null) 'name_te': nameTe,
      if (category != null) 'category': category,
      if (notificationSource != null) 'notification_source': notificationSource,
      if (isMoonSightingDependent != null)
        'is_moon_sighting_dependent': isMoonSightingDependent,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (sourceRetrievedUtcMs != null)
        'source_retrieved_utc_ms': sourceRetrievedUtcMs,
      if (verificationStatus != null) 'verification_status': verificationStatus,
      if (lastUpdatedUtcMs != null) 'last_updated_utc_ms': lastUpdatedUtcMs,
    });
  }

  StateHolidaysCompanion copyWith({
    Value<int>? holidayId,
    Value<String>? holidayDate,
    Value<int>? notificationYear,
    Value<String>? stateCode,
    Value<String>? stateName,
    Value<String>? nameEn,
    Value<String>? nameTe,
    Value<String>? category,
    Value<String>? notificationSource,
    Value<bool>? isMoonSightingDependent,
    Value<String?>? sourceUrl,
    Value<int?>? sourceRetrievedUtcMs,
    Value<String>? verificationStatus,
    Value<int>? lastUpdatedUtcMs,
  }) {
    return StateHolidaysCompanion(
      holidayId: holidayId ?? this.holidayId,
      holidayDate: holidayDate ?? this.holidayDate,
      notificationYear: notificationYear ?? this.notificationYear,
      stateCode: stateCode ?? this.stateCode,
      stateName: stateName ?? this.stateName,
      nameEn: nameEn ?? this.nameEn,
      nameTe: nameTe ?? this.nameTe,
      category: category ?? this.category,
      notificationSource: notificationSource ?? this.notificationSource,
      isMoonSightingDependent:
          isMoonSightingDependent ?? this.isMoonSightingDependent,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceRetrievedUtcMs: sourceRetrievedUtcMs ?? this.sourceRetrievedUtcMs,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      lastUpdatedUtcMs: lastUpdatedUtcMs ?? this.lastUpdatedUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (holidayId.present) {
      map['holiday_id'] = Variable<int>(holidayId.value);
    }
    if (holidayDate.present) {
      map['holiday_date'] = Variable<String>(holidayDate.value);
    }
    if (notificationYear.present) {
      map['notification_year'] = Variable<int>(notificationYear.value);
    }
    if (stateCode.present) {
      map['state_code'] = Variable<String>(stateCode.value);
    }
    if (stateName.present) {
      map['state_name'] = Variable<String>(stateName.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameTe.present) {
      map['name_te'] = Variable<String>(nameTe.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (notificationSource.present) {
      map['notification_source'] = Variable<String>(notificationSource.value);
    }
    if (isMoonSightingDependent.present) {
      map['is_moon_sighting_dependent'] = Variable<bool>(
        isMoonSightingDependent.value,
      );
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (sourceRetrievedUtcMs.present) {
      map['source_retrieved_utc_ms'] = Variable<int>(
        sourceRetrievedUtcMs.value,
      );
    }
    if (verificationStatus.present) {
      map['verification_status'] = Variable<String>(verificationStatus.value);
    }
    if (lastUpdatedUtcMs.present) {
      map['last_updated_utc_ms'] = Variable<int>(lastUpdatedUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StateHolidaysCompanion(')
          ..write('holidayId: $holidayId, ')
          ..write('holidayDate: $holidayDate, ')
          ..write('notificationYear: $notificationYear, ')
          ..write('stateCode: $stateCode, ')
          ..write('stateName: $stateName, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameTe: $nameTe, ')
          ..write('category: $category, ')
          ..write('notificationSource: $notificationSource, ')
          ..write('isMoonSightingDependent: $isMoonSightingDependent, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('sourceRetrievedUtcMs: $sourceRetrievedUtcMs, ')
          ..write('verificationStatus: $verificationStatus, ')
          ..write('lastUpdatedUtcMs: $lastUpdatedUtcMs')
          ..write(')'))
        .toString();
  }
}

class $UserPreferencesTable extends UserPreferences
    with TableInfo<$UserPreferencesTable, UserPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _singletonIdMeta = const VerificationMeta(
    'singletonId',
  );
  @override
  late final GeneratedColumn<int> singletonId = GeneratedColumn<int>(
    'singleton_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _languageModeMeta = const VerificationMeta(
    'languageMode',
  );
  @override
  late final GeneratedColumn<String> languageMode = GeneratedColumn<String>(
    'language_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('BOTH'),
  );
  static const VerificationMeta _activeLocationIdMeta = const VerificationMeta(
    'activeLocationId',
  );
  @override
  late final GeneratedColumn<int> activeLocationId = GeneratedColumn<int>(
    'active_location_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES locations (location_id)',
    ),
  );
  static const VerificationMeta _selectedStateCodeMeta = const VerificationMeta(
    'selectedStateCode',
  );
  @override
  late final GeneratedColumn<String> selectedStateCode =
      GeneratedColumn<String>(
        'selected_state_code',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('BOTH'),
      );
  static const VerificationMeta _calculationTraditionMeta =
      const VerificationMeta('calculationTradition');
  @override
  late final GeneratedColumn<String> calculationTradition =
      GeneratedColumn<String>(
        'calculation_tradition',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('DRIK_GANITA'),
      );
  static const VerificationMeta _ayanamsaSpecIdMeta = const VerificationMeta(
    'ayanamsaSpecId',
  );
  @override
  late final GeneratedColumn<String> ayanamsaSpecId = GeneratedColumn<String>(
    'ayanamsa_spec_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('LAHIRI_TRUE@1'),
  );
  static const VerificationMeta _sunriseConventionMeta = const VerificationMeta(
    'sunriseConvention',
  );
  @override
  late final GeneratedColumn<String> sunriseConvention =
      GeneratedColumn<String>(
        'sunrise_convention',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('UPPER_LIMB_STD'),
      );
  static const VerificationMeta _observerElevationDipEnabledMeta =
      const VerificationMeta('observerElevationDipEnabled');
  @override
  late final GeneratedColumn<bool> observerElevationDipEnabled =
      GeneratedColumn<bool>(
        'observer_elevation_dip_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("observer_elevation_dip_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _dayLabelPolicyMeta = const VerificationMeta(
    'dayLabelPolicy',
  );
  @override
  late final GeneratedColumn<String> dayLabelPolicy = GeneratedColumn<String>(
    'day_label_policy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('UDAYA'),
  );
  static const VerificationMeta _monthNamingMeta = const VerificationMeta(
    'monthNaming',
  );
  @override
  late final GeneratedColumn<String> monthNaming = GeneratedColumn<String>(
    'month_naming',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('AMANTA'),
  );
  static const VerificationMeta _samvatsaraSchemeMeta = const VerificationMeta(
    'samvatsaraScheme',
  );
  @override
  late final GeneratedColumn<String> samvatsaraScheme = GeneratedColumn<String>(
    'samvatsara_scheme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ARITHMETIC_SHAKA'),
  );
  static const VerificationMeta _ayanaSchemeMeta = const VerificationMeta(
    'ayanaScheme',
  );
  @override
  late final GeneratedColumn<String> ayanaScheme = GeneratedColumn<String>(
    'ayana_scheme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('NIRAYANA_SANKRAMANA'),
  );
  static const VerificationMeta _ruthuvuSchemeMeta = const VerificationMeta(
    'ruthuvuScheme',
  );
  @override
  late final GeneratedColumn<String> ruthuvuScheme = GeneratedColumn<String>(
    'ruthuvu_scheme',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('LUNAR_TELUGU'),
  );
  static const VerificationMeta _festivalTraditionMeta = const VerificationMeta(
    'festivalTradition',
  );
  @override
  late final GeneratedColumn<String> festivalTradition =
      GeneratedColumn<String>(
        'festival_tradition',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('SMARTA'),
      );
  static const VerificationMeta _sankrantiRulePackMeta = const VerificationMeta(
    'sankrantiRulePack',
  );
  @override
  late final GeneratedColumn<String> sankrantiRulePack =
      GeneratedColumn<String>(
        'sankranti_rule_pack',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('TELUGU_PUNYA_KALA@1'),
      );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('SYSTEM'),
  );
  static const VerificationMeta _use24hFormatMeta = const VerificationMeta(
    'use24hFormat',
  );
  @override
  late final GeneratedColumn<bool> use24hFormat = GeneratedColumn<bool>(
    'use24h_format',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("use24h_format" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtUtcMsMeta = const VerificationMeta(
    'updatedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtcMs = GeneratedColumn<int>(
    'updated_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    singletonId,
    languageMode,
    activeLocationId,
    selectedStateCode,
    calculationTradition,
    ayanamsaSpecId,
    sunriseConvention,
    observerElevationDipEnabled,
    dayLabelPolicy,
    monthNaming,
    samvatsaraScheme,
    ayanaScheme,
    ruthuvuScheme,
    festivalTradition,
    sankrantiRulePack,
    themeMode,
    use24hFormat,
    notificationsEnabled,
    updatedAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserPreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('singleton_id')) {
      context.handle(
        _singletonIdMeta,
        singletonId.isAcceptableOrUnknown(
          data['singleton_id']!,
          _singletonIdMeta,
        ),
      );
    }
    if (data.containsKey('language_mode')) {
      context.handle(
        _languageModeMeta,
        languageMode.isAcceptableOrUnknown(
          data['language_mode']!,
          _languageModeMeta,
        ),
      );
    }
    if (data.containsKey('active_location_id')) {
      context.handle(
        _activeLocationIdMeta,
        activeLocationId.isAcceptableOrUnknown(
          data['active_location_id']!,
          _activeLocationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activeLocationIdMeta);
    }
    if (data.containsKey('selected_state_code')) {
      context.handle(
        _selectedStateCodeMeta,
        selectedStateCode.isAcceptableOrUnknown(
          data['selected_state_code']!,
          _selectedStateCodeMeta,
        ),
      );
    }
    if (data.containsKey('calculation_tradition')) {
      context.handle(
        _calculationTraditionMeta,
        calculationTradition.isAcceptableOrUnknown(
          data['calculation_tradition']!,
          _calculationTraditionMeta,
        ),
      );
    }
    if (data.containsKey('ayanamsa_spec_id')) {
      context.handle(
        _ayanamsaSpecIdMeta,
        ayanamsaSpecId.isAcceptableOrUnknown(
          data['ayanamsa_spec_id']!,
          _ayanamsaSpecIdMeta,
        ),
      );
    }
    if (data.containsKey('sunrise_convention')) {
      context.handle(
        _sunriseConventionMeta,
        sunriseConvention.isAcceptableOrUnknown(
          data['sunrise_convention']!,
          _sunriseConventionMeta,
        ),
      );
    }
    if (data.containsKey('observer_elevation_dip_enabled')) {
      context.handle(
        _observerElevationDipEnabledMeta,
        observerElevationDipEnabled.isAcceptableOrUnknown(
          data['observer_elevation_dip_enabled']!,
          _observerElevationDipEnabledMeta,
        ),
      );
    }
    if (data.containsKey('day_label_policy')) {
      context.handle(
        _dayLabelPolicyMeta,
        dayLabelPolicy.isAcceptableOrUnknown(
          data['day_label_policy']!,
          _dayLabelPolicyMeta,
        ),
      );
    }
    if (data.containsKey('month_naming')) {
      context.handle(
        _monthNamingMeta,
        monthNaming.isAcceptableOrUnknown(
          data['month_naming']!,
          _monthNamingMeta,
        ),
      );
    }
    if (data.containsKey('samvatsara_scheme')) {
      context.handle(
        _samvatsaraSchemeMeta,
        samvatsaraScheme.isAcceptableOrUnknown(
          data['samvatsara_scheme']!,
          _samvatsaraSchemeMeta,
        ),
      );
    }
    if (data.containsKey('ayana_scheme')) {
      context.handle(
        _ayanaSchemeMeta,
        ayanaScheme.isAcceptableOrUnknown(
          data['ayana_scheme']!,
          _ayanaSchemeMeta,
        ),
      );
    }
    if (data.containsKey('ruthuvu_scheme')) {
      context.handle(
        _ruthuvuSchemeMeta,
        ruthuvuScheme.isAcceptableOrUnknown(
          data['ruthuvu_scheme']!,
          _ruthuvuSchemeMeta,
        ),
      );
    }
    if (data.containsKey('festival_tradition')) {
      context.handle(
        _festivalTraditionMeta,
        festivalTradition.isAcceptableOrUnknown(
          data['festival_tradition']!,
          _festivalTraditionMeta,
        ),
      );
    }
    if (data.containsKey('sankranti_rule_pack')) {
      context.handle(
        _sankrantiRulePackMeta,
        sankrantiRulePack.isAcceptableOrUnknown(
          data['sankranti_rule_pack']!,
          _sankrantiRulePackMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('use24h_format')) {
      context.handle(
        _use24hFormatMeta,
        use24hFormat.isAcceptableOrUnknown(
          data['use24h_format']!,
          _use24hFormatMeta,
        ),
      );
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_utc_ms')) {
      context.handle(
        _updatedAtUtcMsMeta,
        updatedAtUtcMs.isAcceptableOrUnknown(
          data['updated_at_utc_ms']!,
          _updatedAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {singletonId};
  @override
  UserPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPreference(
      singletonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}singleton_id'],
      )!,
      languageMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_mode'],
      )!,
      activeLocationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_location_id'],
      )!,
      selectedStateCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_state_code'],
      )!,
      calculationTradition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calculation_tradition'],
      )!,
      ayanamsaSpecId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ayanamsa_spec_id'],
      )!,
      sunriseConvention: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sunrise_convention'],
      )!,
      observerElevationDipEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}observer_elevation_dip_enabled'],
      )!,
      dayLabelPolicy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day_label_policy'],
      )!,
      monthNaming: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_naming'],
      )!,
      samvatsaraScheme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}samvatsara_scheme'],
      )!,
      ayanaScheme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ayana_scheme'],
      )!,
      ruthuvuScheme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruthuvu_scheme'],
      )!,
      festivalTradition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}festival_tradition'],
      )!,
      sankrantiRulePack: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sankranti_rule_pack'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      use24hFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}use24h_format'],
      )!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
      updatedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc_ms'],
      )!,
    );
  }

  @override
  $UserPreferencesTable createAlias(String alias) {
    return $UserPreferencesTable(attachedDatabase, alias);
  }
}

class UserPreference extends DataClass implements Insertable<UserPreference> {
  final int singletonId;
  final String languageMode;
  final int activeLocationId;
  final String selectedStateCode;
  final String calculationTradition;
  final String ayanamsaSpecId;
  final String sunriseConvention;
  final bool observerElevationDipEnabled;
  final String dayLabelPolicy;
  final String monthNaming;
  final String samvatsaraScheme;
  final String ayanaScheme;
  final String ruthuvuScheme;
  final String festivalTradition;
  final String sankrantiRulePack;
  final String themeMode;
  final bool use24hFormat;
  final bool notificationsEnabled;
  final int updatedAtUtcMs;
  const UserPreference({
    required this.singletonId,
    required this.languageMode,
    required this.activeLocationId,
    required this.selectedStateCode,
    required this.calculationTradition,
    required this.ayanamsaSpecId,
    required this.sunriseConvention,
    required this.observerElevationDipEnabled,
    required this.dayLabelPolicy,
    required this.monthNaming,
    required this.samvatsaraScheme,
    required this.ayanaScheme,
    required this.ruthuvuScheme,
    required this.festivalTradition,
    required this.sankrantiRulePack,
    required this.themeMode,
    required this.use24hFormat,
    required this.notificationsEnabled,
    required this.updatedAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['singleton_id'] = Variable<int>(singletonId);
    map['language_mode'] = Variable<String>(languageMode);
    map['active_location_id'] = Variable<int>(activeLocationId);
    map['selected_state_code'] = Variable<String>(selectedStateCode);
    map['calculation_tradition'] = Variable<String>(calculationTradition);
    map['ayanamsa_spec_id'] = Variable<String>(ayanamsaSpecId);
    map['sunrise_convention'] = Variable<String>(sunriseConvention);
    map['observer_elevation_dip_enabled'] = Variable<bool>(
      observerElevationDipEnabled,
    );
    map['day_label_policy'] = Variable<String>(dayLabelPolicy);
    map['month_naming'] = Variable<String>(monthNaming);
    map['samvatsara_scheme'] = Variable<String>(samvatsaraScheme);
    map['ayana_scheme'] = Variable<String>(ayanaScheme);
    map['ruthuvu_scheme'] = Variable<String>(ruthuvuScheme);
    map['festival_tradition'] = Variable<String>(festivalTradition);
    map['sankranti_rule_pack'] = Variable<String>(sankrantiRulePack);
    map['theme_mode'] = Variable<String>(themeMode);
    map['use24h_format'] = Variable<bool>(use24hFormat);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['updated_at_utc_ms'] = Variable<int>(updatedAtUtcMs);
    return map;
  }

  UserPreferencesCompanion toCompanion(bool nullToAbsent) {
    return UserPreferencesCompanion(
      singletonId: Value(singletonId),
      languageMode: Value(languageMode),
      activeLocationId: Value(activeLocationId),
      selectedStateCode: Value(selectedStateCode),
      calculationTradition: Value(calculationTradition),
      ayanamsaSpecId: Value(ayanamsaSpecId),
      sunriseConvention: Value(sunriseConvention),
      observerElevationDipEnabled: Value(observerElevationDipEnabled),
      dayLabelPolicy: Value(dayLabelPolicy),
      monthNaming: Value(monthNaming),
      samvatsaraScheme: Value(samvatsaraScheme),
      ayanaScheme: Value(ayanaScheme),
      ruthuvuScheme: Value(ruthuvuScheme),
      festivalTradition: Value(festivalTradition),
      sankrantiRulePack: Value(sankrantiRulePack),
      themeMode: Value(themeMode),
      use24hFormat: Value(use24hFormat),
      notificationsEnabled: Value(notificationsEnabled),
      updatedAtUtcMs: Value(updatedAtUtcMs),
    );
  }

  factory UserPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPreference(
      singletonId: serializer.fromJson<int>(json['singletonId']),
      languageMode: serializer.fromJson<String>(json['languageMode']),
      activeLocationId: serializer.fromJson<int>(json['activeLocationId']),
      selectedStateCode: serializer.fromJson<String>(json['selectedStateCode']),
      calculationTradition: serializer.fromJson<String>(
        json['calculationTradition'],
      ),
      ayanamsaSpecId: serializer.fromJson<String>(json['ayanamsaSpecId']),
      sunriseConvention: serializer.fromJson<String>(json['sunriseConvention']),
      observerElevationDipEnabled: serializer.fromJson<bool>(
        json['observerElevationDipEnabled'],
      ),
      dayLabelPolicy: serializer.fromJson<String>(json['dayLabelPolicy']),
      monthNaming: serializer.fromJson<String>(json['monthNaming']),
      samvatsaraScheme: serializer.fromJson<String>(json['samvatsaraScheme']),
      ayanaScheme: serializer.fromJson<String>(json['ayanaScheme']),
      ruthuvuScheme: serializer.fromJson<String>(json['ruthuvuScheme']),
      festivalTradition: serializer.fromJson<String>(json['festivalTradition']),
      sankrantiRulePack: serializer.fromJson<String>(json['sankrantiRulePack']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      use24hFormat: serializer.fromJson<bool>(json['use24hFormat']),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
      updatedAtUtcMs: serializer.fromJson<int>(json['updatedAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'singletonId': serializer.toJson<int>(singletonId),
      'languageMode': serializer.toJson<String>(languageMode),
      'activeLocationId': serializer.toJson<int>(activeLocationId),
      'selectedStateCode': serializer.toJson<String>(selectedStateCode),
      'calculationTradition': serializer.toJson<String>(calculationTradition),
      'ayanamsaSpecId': serializer.toJson<String>(ayanamsaSpecId),
      'sunriseConvention': serializer.toJson<String>(sunriseConvention),
      'observerElevationDipEnabled': serializer.toJson<bool>(
        observerElevationDipEnabled,
      ),
      'dayLabelPolicy': serializer.toJson<String>(dayLabelPolicy),
      'monthNaming': serializer.toJson<String>(monthNaming),
      'samvatsaraScheme': serializer.toJson<String>(samvatsaraScheme),
      'ayanaScheme': serializer.toJson<String>(ayanaScheme),
      'ruthuvuScheme': serializer.toJson<String>(ruthuvuScheme),
      'festivalTradition': serializer.toJson<String>(festivalTradition),
      'sankrantiRulePack': serializer.toJson<String>(sankrantiRulePack),
      'themeMode': serializer.toJson<String>(themeMode),
      'use24hFormat': serializer.toJson<bool>(use24hFormat),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'updatedAtUtcMs': serializer.toJson<int>(updatedAtUtcMs),
    };
  }

  UserPreference copyWith({
    int? singletonId,
    String? languageMode,
    int? activeLocationId,
    String? selectedStateCode,
    String? calculationTradition,
    String? ayanamsaSpecId,
    String? sunriseConvention,
    bool? observerElevationDipEnabled,
    String? dayLabelPolicy,
    String? monthNaming,
    String? samvatsaraScheme,
    String? ayanaScheme,
    String? ruthuvuScheme,
    String? festivalTradition,
    String? sankrantiRulePack,
    String? themeMode,
    bool? use24hFormat,
    bool? notificationsEnabled,
    int? updatedAtUtcMs,
  }) => UserPreference(
    singletonId: singletonId ?? this.singletonId,
    languageMode: languageMode ?? this.languageMode,
    activeLocationId: activeLocationId ?? this.activeLocationId,
    selectedStateCode: selectedStateCode ?? this.selectedStateCode,
    calculationTradition: calculationTradition ?? this.calculationTradition,
    ayanamsaSpecId: ayanamsaSpecId ?? this.ayanamsaSpecId,
    sunriseConvention: sunriseConvention ?? this.sunriseConvention,
    observerElevationDipEnabled:
        observerElevationDipEnabled ?? this.observerElevationDipEnabled,
    dayLabelPolicy: dayLabelPolicy ?? this.dayLabelPolicy,
    monthNaming: monthNaming ?? this.monthNaming,
    samvatsaraScheme: samvatsaraScheme ?? this.samvatsaraScheme,
    ayanaScheme: ayanaScheme ?? this.ayanaScheme,
    ruthuvuScheme: ruthuvuScheme ?? this.ruthuvuScheme,
    festivalTradition: festivalTradition ?? this.festivalTradition,
    sankrantiRulePack: sankrantiRulePack ?? this.sankrantiRulePack,
    themeMode: themeMode ?? this.themeMode,
    use24hFormat: use24hFormat ?? this.use24hFormat,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    updatedAtUtcMs: updatedAtUtcMs ?? this.updatedAtUtcMs,
  );
  UserPreference copyWithCompanion(UserPreferencesCompanion data) {
    return UserPreference(
      singletonId: data.singletonId.present
          ? data.singletonId.value
          : this.singletonId,
      languageMode: data.languageMode.present
          ? data.languageMode.value
          : this.languageMode,
      activeLocationId: data.activeLocationId.present
          ? data.activeLocationId.value
          : this.activeLocationId,
      selectedStateCode: data.selectedStateCode.present
          ? data.selectedStateCode.value
          : this.selectedStateCode,
      calculationTradition: data.calculationTradition.present
          ? data.calculationTradition.value
          : this.calculationTradition,
      ayanamsaSpecId: data.ayanamsaSpecId.present
          ? data.ayanamsaSpecId.value
          : this.ayanamsaSpecId,
      sunriseConvention: data.sunriseConvention.present
          ? data.sunriseConvention.value
          : this.sunriseConvention,
      observerElevationDipEnabled: data.observerElevationDipEnabled.present
          ? data.observerElevationDipEnabled.value
          : this.observerElevationDipEnabled,
      dayLabelPolicy: data.dayLabelPolicy.present
          ? data.dayLabelPolicy.value
          : this.dayLabelPolicy,
      monthNaming: data.monthNaming.present
          ? data.monthNaming.value
          : this.monthNaming,
      samvatsaraScheme: data.samvatsaraScheme.present
          ? data.samvatsaraScheme.value
          : this.samvatsaraScheme,
      ayanaScheme: data.ayanaScheme.present
          ? data.ayanaScheme.value
          : this.ayanaScheme,
      ruthuvuScheme: data.ruthuvuScheme.present
          ? data.ruthuvuScheme.value
          : this.ruthuvuScheme,
      festivalTradition: data.festivalTradition.present
          ? data.festivalTradition.value
          : this.festivalTradition,
      sankrantiRulePack: data.sankrantiRulePack.present
          ? data.sankrantiRulePack.value
          : this.sankrantiRulePack,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      use24hFormat: data.use24hFormat.present
          ? data.use24hFormat.value
          : this.use24hFormat,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      updatedAtUtcMs: data.updatedAtUtcMs.present
          ? data.updatedAtUtcMs.value
          : this.updatedAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPreference(')
          ..write('singletonId: $singletonId, ')
          ..write('languageMode: $languageMode, ')
          ..write('activeLocationId: $activeLocationId, ')
          ..write('selectedStateCode: $selectedStateCode, ')
          ..write('calculationTradition: $calculationTradition, ')
          ..write('ayanamsaSpecId: $ayanamsaSpecId, ')
          ..write('sunriseConvention: $sunriseConvention, ')
          ..write('observerElevationDipEnabled: $observerElevationDipEnabled, ')
          ..write('dayLabelPolicy: $dayLabelPolicy, ')
          ..write('monthNaming: $monthNaming, ')
          ..write('samvatsaraScheme: $samvatsaraScheme, ')
          ..write('ayanaScheme: $ayanaScheme, ')
          ..write('ruthuvuScheme: $ruthuvuScheme, ')
          ..write('festivalTradition: $festivalTradition, ')
          ..write('sankrantiRulePack: $sankrantiRulePack, ')
          ..write('themeMode: $themeMode, ')
          ..write('use24hFormat: $use24hFormat, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('updatedAtUtcMs: $updatedAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    singletonId,
    languageMode,
    activeLocationId,
    selectedStateCode,
    calculationTradition,
    ayanamsaSpecId,
    sunriseConvention,
    observerElevationDipEnabled,
    dayLabelPolicy,
    monthNaming,
    samvatsaraScheme,
    ayanaScheme,
    ruthuvuScheme,
    festivalTradition,
    sankrantiRulePack,
    themeMode,
    use24hFormat,
    notificationsEnabled,
    updatedAtUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreference &&
          other.singletonId == this.singletonId &&
          other.languageMode == this.languageMode &&
          other.activeLocationId == this.activeLocationId &&
          other.selectedStateCode == this.selectedStateCode &&
          other.calculationTradition == this.calculationTradition &&
          other.ayanamsaSpecId == this.ayanamsaSpecId &&
          other.sunriseConvention == this.sunriseConvention &&
          other.observerElevationDipEnabled ==
              this.observerElevationDipEnabled &&
          other.dayLabelPolicy == this.dayLabelPolicy &&
          other.monthNaming == this.monthNaming &&
          other.samvatsaraScheme == this.samvatsaraScheme &&
          other.ayanaScheme == this.ayanaScheme &&
          other.ruthuvuScheme == this.ruthuvuScheme &&
          other.festivalTradition == this.festivalTradition &&
          other.sankrantiRulePack == this.sankrantiRulePack &&
          other.themeMode == this.themeMode &&
          other.use24hFormat == this.use24hFormat &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.updatedAtUtcMs == this.updatedAtUtcMs);
}

class UserPreferencesCompanion extends UpdateCompanion<UserPreference> {
  final Value<int> singletonId;
  final Value<String> languageMode;
  final Value<int> activeLocationId;
  final Value<String> selectedStateCode;
  final Value<String> calculationTradition;
  final Value<String> ayanamsaSpecId;
  final Value<String> sunriseConvention;
  final Value<bool> observerElevationDipEnabled;
  final Value<String> dayLabelPolicy;
  final Value<String> monthNaming;
  final Value<String> samvatsaraScheme;
  final Value<String> ayanaScheme;
  final Value<String> ruthuvuScheme;
  final Value<String> festivalTradition;
  final Value<String> sankrantiRulePack;
  final Value<String> themeMode;
  final Value<bool> use24hFormat;
  final Value<bool> notificationsEnabled;
  final Value<int> updatedAtUtcMs;
  const UserPreferencesCompanion({
    this.singletonId = const Value.absent(),
    this.languageMode = const Value.absent(),
    this.activeLocationId = const Value.absent(),
    this.selectedStateCode = const Value.absent(),
    this.calculationTradition = const Value.absent(),
    this.ayanamsaSpecId = const Value.absent(),
    this.sunriseConvention = const Value.absent(),
    this.observerElevationDipEnabled = const Value.absent(),
    this.dayLabelPolicy = const Value.absent(),
    this.monthNaming = const Value.absent(),
    this.samvatsaraScheme = const Value.absent(),
    this.ayanaScheme = const Value.absent(),
    this.ruthuvuScheme = const Value.absent(),
    this.festivalTradition = const Value.absent(),
    this.sankrantiRulePack = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.use24hFormat = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.updatedAtUtcMs = const Value.absent(),
  });
  UserPreferencesCompanion.insert({
    this.singletonId = const Value.absent(),
    this.languageMode = const Value.absent(),
    required int activeLocationId,
    this.selectedStateCode = const Value.absent(),
    this.calculationTradition = const Value.absent(),
    this.ayanamsaSpecId = const Value.absent(),
    this.sunriseConvention = const Value.absent(),
    this.observerElevationDipEnabled = const Value.absent(),
    this.dayLabelPolicy = const Value.absent(),
    this.monthNaming = const Value.absent(),
    this.samvatsaraScheme = const Value.absent(),
    this.ayanaScheme = const Value.absent(),
    this.ruthuvuScheme = const Value.absent(),
    this.festivalTradition = const Value.absent(),
    this.sankrantiRulePack = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.use24hFormat = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    required int updatedAtUtcMs,
  }) : activeLocationId = Value(activeLocationId),
       updatedAtUtcMs = Value(updatedAtUtcMs);
  static Insertable<UserPreference> custom({
    Expression<int>? singletonId,
    Expression<String>? languageMode,
    Expression<int>? activeLocationId,
    Expression<String>? selectedStateCode,
    Expression<String>? calculationTradition,
    Expression<String>? ayanamsaSpecId,
    Expression<String>? sunriseConvention,
    Expression<bool>? observerElevationDipEnabled,
    Expression<String>? dayLabelPolicy,
    Expression<String>? monthNaming,
    Expression<String>? samvatsaraScheme,
    Expression<String>? ayanaScheme,
    Expression<String>? ruthuvuScheme,
    Expression<String>? festivalTradition,
    Expression<String>? sankrantiRulePack,
    Expression<String>? themeMode,
    Expression<bool>? use24hFormat,
    Expression<bool>? notificationsEnabled,
    Expression<int>? updatedAtUtcMs,
  }) {
    return RawValuesInsertable({
      if (singletonId != null) 'singleton_id': singletonId,
      if (languageMode != null) 'language_mode': languageMode,
      if (activeLocationId != null) 'active_location_id': activeLocationId,
      if (selectedStateCode != null) 'selected_state_code': selectedStateCode,
      if (calculationTradition != null)
        'calculation_tradition': calculationTradition,
      if (ayanamsaSpecId != null) 'ayanamsa_spec_id': ayanamsaSpecId,
      if (sunriseConvention != null) 'sunrise_convention': sunriseConvention,
      if (observerElevationDipEnabled != null)
        'observer_elevation_dip_enabled': observerElevationDipEnabled,
      if (dayLabelPolicy != null) 'day_label_policy': dayLabelPolicy,
      if (monthNaming != null) 'month_naming': monthNaming,
      if (samvatsaraScheme != null) 'samvatsara_scheme': samvatsaraScheme,
      if (ayanaScheme != null) 'ayana_scheme': ayanaScheme,
      if (ruthuvuScheme != null) 'ruthuvu_scheme': ruthuvuScheme,
      if (festivalTradition != null) 'festival_tradition': festivalTradition,
      if (sankrantiRulePack != null) 'sankranti_rule_pack': sankrantiRulePack,
      if (themeMode != null) 'theme_mode': themeMode,
      if (use24hFormat != null) 'use24h_format': use24hFormat,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (updatedAtUtcMs != null) 'updated_at_utc_ms': updatedAtUtcMs,
    });
  }

  UserPreferencesCompanion copyWith({
    Value<int>? singletonId,
    Value<String>? languageMode,
    Value<int>? activeLocationId,
    Value<String>? selectedStateCode,
    Value<String>? calculationTradition,
    Value<String>? ayanamsaSpecId,
    Value<String>? sunriseConvention,
    Value<bool>? observerElevationDipEnabled,
    Value<String>? dayLabelPolicy,
    Value<String>? monthNaming,
    Value<String>? samvatsaraScheme,
    Value<String>? ayanaScheme,
    Value<String>? ruthuvuScheme,
    Value<String>? festivalTradition,
    Value<String>? sankrantiRulePack,
    Value<String>? themeMode,
    Value<bool>? use24hFormat,
    Value<bool>? notificationsEnabled,
    Value<int>? updatedAtUtcMs,
  }) {
    return UserPreferencesCompanion(
      singletonId: singletonId ?? this.singletonId,
      languageMode: languageMode ?? this.languageMode,
      activeLocationId: activeLocationId ?? this.activeLocationId,
      selectedStateCode: selectedStateCode ?? this.selectedStateCode,
      calculationTradition: calculationTradition ?? this.calculationTradition,
      ayanamsaSpecId: ayanamsaSpecId ?? this.ayanamsaSpecId,
      sunriseConvention: sunriseConvention ?? this.sunriseConvention,
      observerElevationDipEnabled:
          observerElevationDipEnabled ?? this.observerElevationDipEnabled,
      dayLabelPolicy: dayLabelPolicy ?? this.dayLabelPolicy,
      monthNaming: monthNaming ?? this.monthNaming,
      samvatsaraScheme: samvatsaraScheme ?? this.samvatsaraScheme,
      ayanaScheme: ayanaScheme ?? this.ayanaScheme,
      ruthuvuScheme: ruthuvuScheme ?? this.ruthuvuScheme,
      festivalTradition: festivalTradition ?? this.festivalTradition,
      sankrantiRulePack: sankrantiRulePack ?? this.sankrantiRulePack,
      themeMode: themeMode ?? this.themeMode,
      use24hFormat: use24hFormat ?? this.use24hFormat,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      updatedAtUtcMs: updatedAtUtcMs ?? this.updatedAtUtcMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (singletonId.present) {
      map['singleton_id'] = Variable<int>(singletonId.value);
    }
    if (languageMode.present) {
      map['language_mode'] = Variable<String>(languageMode.value);
    }
    if (activeLocationId.present) {
      map['active_location_id'] = Variable<int>(activeLocationId.value);
    }
    if (selectedStateCode.present) {
      map['selected_state_code'] = Variable<String>(selectedStateCode.value);
    }
    if (calculationTradition.present) {
      map['calculation_tradition'] = Variable<String>(
        calculationTradition.value,
      );
    }
    if (ayanamsaSpecId.present) {
      map['ayanamsa_spec_id'] = Variable<String>(ayanamsaSpecId.value);
    }
    if (sunriseConvention.present) {
      map['sunrise_convention'] = Variable<String>(sunriseConvention.value);
    }
    if (observerElevationDipEnabled.present) {
      map['observer_elevation_dip_enabled'] = Variable<bool>(
        observerElevationDipEnabled.value,
      );
    }
    if (dayLabelPolicy.present) {
      map['day_label_policy'] = Variable<String>(dayLabelPolicy.value);
    }
    if (monthNaming.present) {
      map['month_naming'] = Variable<String>(monthNaming.value);
    }
    if (samvatsaraScheme.present) {
      map['samvatsara_scheme'] = Variable<String>(samvatsaraScheme.value);
    }
    if (ayanaScheme.present) {
      map['ayana_scheme'] = Variable<String>(ayanaScheme.value);
    }
    if (ruthuvuScheme.present) {
      map['ruthuvu_scheme'] = Variable<String>(ruthuvuScheme.value);
    }
    if (festivalTradition.present) {
      map['festival_tradition'] = Variable<String>(festivalTradition.value);
    }
    if (sankrantiRulePack.present) {
      map['sankranti_rule_pack'] = Variable<String>(sankrantiRulePack.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (use24hFormat.present) {
      map['use24h_format'] = Variable<bool>(use24hFormat.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (updatedAtUtcMs.present) {
      map['updated_at_utc_ms'] = Variable<int>(updatedAtUtcMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesCompanion(')
          ..write('singletonId: $singletonId, ')
          ..write('languageMode: $languageMode, ')
          ..write('activeLocationId: $activeLocationId, ')
          ..write('selectedStateCode: $selectedStateCode, ')
          ..write('calculationTradition: $calculationTradition, ')
          ..write('ayanamsaSpecId: $ayanamsaSpecId, ')
          ..write('sunriseConvention: $sunriseConvention, ')
          ..write('observerElevationDipEnabled: $observerElevationDipEnabled, ')
          ..write('dayLabelPolicy: $dayLabelPolicy, ')
          ..write('monthNaming: $monthNaming, ')
          ..write('samvatsaraScheme: $samvatsaraScheme, ')
          ..write('ayanaScheme: $ayanaScheme, ')
          ..write('ruthuvuScheme: $ruthuvuScheme, ')
          ..write('festivalTradition: $festivalTradition, ')
          ..write('sankrantiRulePack: $sankrantiRulePack, ')
          ..write('themeMode: $themeMode, ')
          ..write('use24hFormat: $use24hFormat, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('updatedAtUtcMs: $updatedAtUtcMs')
          ..write(')'))
        .toString();
  }
}

class $AstroEventCacheTable extends AstroEventCache
    with TableInfo<$AstroEventCacheTable, AstroEventCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AstroEventCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _engineVersionMeta = const VerificationMeta(
    'engineVersion',
  );
  @override
  late final GeneratedColumn<String> engineVersion = GeneratedColumn<String>(
    'engine_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayanamsaSpecIdMeta = const VerificationMeta(
    'ayanamsaSpecId',
  );
  @override
  late final GeneratedColumn<String> ayanamsaSpecId = GeneratedColumn<String>(
    'ayanamsa_spec_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('NONE'),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcMsMeta = const VerificationMeta('utcMs');
  @override
  late final GeneratedColumn<int> utcMs = GeneratedColumn<int>(
    'utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    engineVersion,
    ayanamsaSpecId,
    kind,
    utcMs,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'astro_event_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<AstroEventCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('engine_version')) {
      context.handle(
        _engineVersionMeta,
        engineVersion.isAcceptableOrUnknown(
          data['engine_version']!,
          _engineVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_engineVersionMeta);
    }
    if (data.containsKey('ayanamsa_spec_id')) {
      context.handle(
        _ayanamsaSpecIdMeta,
        ayanamsaSpecId.isAcceptableOrUnknown(
          data['ayanamsa_spec_id']!,
          _ayanamsaSpecIdMeta,
        ),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('utc_ms')) {
      context.handle(
        _utcMsMeta,
        utcMs.isAcceptableOrUnknown(data['utc_ms']!, _utcMsMeta),
      );
    } else if (isInserting) {
      context.missing(_utcMsMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    engineVersion,
    ayanamsaSpecId,
    kind,
    utcMs,
  };
  @override
  AstroEventCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AstroEventCacheData(
      engineVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine_version'],
      )!,
      ayanamsaSpecId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ayanamsa_spec_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      utcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_ms'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $AstroEventCacheTable createAlias(String alias) {
    return $AstroEventCacheTable(attachedDatabase, alias);
  }
}

class AstroEventCacheData extends DataClass
    implements Insertable<AstroEventCacheData> {
  final String engineVersion;
  final String ayanamsaSpecId;
  final String kind;
  final int utcMs;
  final String payloadJson;
  const AstroEventCacheData({
    required this.engineVersion,
    required this.ayanamsaSpecId,
    required this.kind,
    required this.utcMs,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['engine_version'] = Variable<String>(engineVersion);
    map['ayanamsa_spec_id'] = Variable<String>(ayanamsaSpecId);
    map['kind'] = Variable<String>(kind);
    map['utc_ms'] = Variable<int>(utcMs);
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  AstroEventCacheCompanion toCompanion(bool nullToAbsent) {
    return AstroEventCacheCompanion(
      engineVersion: Value(engineVersion),
      ayanamsaSpecId: Value(ayanamsaSpecId),
      kind: Value(kind),
      utcMs: Value(utcMs),
      payloadJson: Value(payloadJson),
    );
  }

  factory AstroEventCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AstroEventCacheData(
      engineVersion: serializer.fromJson<String>(json['engineVersion']),
      ayanamsaSpecId: serializer.fromJson<String>(json['ayanamsaSpecId']),
      kind: serializer.fromJson<String>(json['kind']),
      utcMs: serializer.fromJson<int>(json['utcMs']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'engineVersion': serializer.toJson<String>(engineVersion),
      'ayanamsaSpecId': serializer.toJson<String>(ayanamsaSpecId),
      'kind': serializer.toJson<String>(kind),
      'utcMs': serializer.toJson<int>(utcMs),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  AstroEventCacheData copyWith({
    String? engineVersion,
    String? ayanamsaSpecId,
    String? kind,
    int? utcMs,
    String? payloadJson,
  }) => AstroEventCacheData(
    engineVersion: engineVersion ?? this.engineVersion,
    ayanamsaSpecId: ayanamsaSpecId ?? this.ayanamsaSpecId,
    kind: kind ?? this.kind,
    utcMs: utcMs ?? this.utcMs,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  AstroEventCacheData copyWithCompanion(AstroEventCacheCompanion data) {
    return AstroEventCacheData(
      engineVersion: data.engineVersion.present
          ? data.engineVersion.value
          : this.engineVersion,
      ayanamsaSpecId: data.ayanamsaSpecId.present
          ? data.ayanamsaSpecId.value
          : this.ayanamsaSpecId,
      kind: data.kind.present ? data.kind.value : this.kind,
      utcMs: data.utcMs.present ? data.utcMs.value : this.utcMs,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AstroEventCacheData(')
          ..write('engineVersion: $engineVersion, ')
          ..write('ayanamsaSpecId: $ayanamsaSpecId, ')
          ..write('kind: $kind, ')
          ..write('utcMs: $utcMs, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(engineVersion, ayanamsaSpecId, kind, utcMs, payloadJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AstroEventCacheData &&
          other.engineVersion == this.engineVersion &&
          other.ayanamsaSpecId == this.ayanamsaSpecId &&
          other.kind == this.kind &&
          other.utcMs == this.utcMs &&
          other.payloadJson == this.payloadJson);
}

class AstroEventCacheCompanion extends UpdateCompanion<AstroEventCacheData> {
  final Value<String> engineVersion;
  final Value<String> ayanamsaSpecId;
  final Value<String> kind;
  final Value<int> utcMs;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const AstroEventCacheCompanion({
    this.engineVersion = const Value.absent(),
    this.ayanamsaSpecId = const Value.absent(),
    this.kind = const Value.absent(),
    this.utcMs = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AstroEventCacheCompanion.insert({
    required String engineVersion,
    this.ayanamsaSpecId = const Value.absent(),
    required String kind,
    required int utcMs,
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : engineVersion = Value(engineVersion),
       kind = Value(kind),
       utcMs = Value(utcMs),
       payloadJson = Value(payloadJson);
  static Insertable<AstroEventCacheData> custom({
    Expression<String>? engineVersion,
    Expression<String>? ayanamsaSpecId,
    Expression<String>? kind,
    Expression<int>? utcMs,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (engineVersion != null) 'engine_version': engineVersion,
      if (ayanamsaSpecId != null) 'ayanamsa_spec_id': ayanamsaSpecId,
      if (kind != null) 'kind': kind,
      if (utcMs != null) 'utc_ms': utcMs,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AstroEventCacheCompanion copyWith({
    Value<String>? engineVersion,
    Value<String>? ayanamsaSpecId,
    Value<String>? kind,
    Value<int>? utcMs,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return AstroEventCacheCompanion(
      engineVersion: engineVersion ?? this.engineVersion,
      ayanamsaSpecId: ayanamsaSpecId ?? this.ayanamsaSpecId,
      kind: kind ?? this.kind,
      utcMs: utcMs ?? this.utcMs,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (engineVersion.present) {
      map['engine_version'] = Variable<String>(engineVersion.value);
    }
    if (ayanamsaSpecId.present) {
      map['ayanamsa_spec_id'] = Variable<String>(ayanamsaSpecId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (utcMs.present) {
      map['utc_ms'] = Variable<int>(utcMs.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AstroEventCacheCompanion(')
          ..write('engineVersion: $engineVersion, ')
          ..write('ayanamsaSpecId: $ayanamsaSpecId, ')
          ..write('kind: $kind, ')
          ..write('utcMs: $utcMs, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DayCacheTable extends DayCache
    with TableInfo<$DayCacheTable, DayCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES calculation_profiles (profile_id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _gregorianDateMeta = const VerificationMeta(
    'gregorianDate',
  );
  @override
  late final GeneratedColumn<String> gregorianDate = GeneratedColumn<String>(
    'gregorian_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _epochDayMeta = const VerificationMeta(
    'epochDay',
  );
  @override
  late final GeneratedColumn<int> epochDay = GeneratedColumn<int>(
    'epoch_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _samvatsaraIndexMeta = const VerificationMeta(
    'samvatsaraIndex',
  );
  @override
  late final GeneratedColumn<int> samvatsaraIndex = GeneratedColumn<int>(
    'samvatsara_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _teluguMonthIndexMeta = const VerificationMeta(
    'teluguMonthIndex',
  );
  @override
  late final GeneratedColumn<int> teluguMonthIndex = GeneratedColumn<int>(
    'telugu_month_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondaryTeluguMonthIndexMeta =
      const VerificationMeta('secondaryTeluguMonthIndex');
  @override
  late final GeneratedColumn<int> secondaryTeluguMonthIndex =
      GeneratedColumn<int>(
        'secondary_telugu_month_index',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isAdhikaMasamMeta = const VerificationMeta(
    'isAdhikaMasam',
  );
  @override
  late final GeneratedColumn<bool> isAdhikaMasam = GeneratedColumn<bool>(
    'is_adhika_masam',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_adhika_masam" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isKshayaMasamMeta = const VerificationMeta(
    'isKshayaMasam',
  );
  @override
  late final GeneratedColumn<bool> isKshayaMasam = GeneratedColumn<bool>(
    'is_kshaya_masam',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_kshaya_masam" IN (0, 1))',
    ),
  );
  static const VerificationMeta _udayaTithiIndexMeta = const VerificationMeta(
    'udayaTithiIndex',
  );
  @override
  late final GeneratedColumn<int> udayaTithiIndex = GeneratedColumn<int>(
    'udaya_tithi_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _udayaNakshatraIndexMeta =
      const VerificationMeta('udayaNakshatraIndex');
  @override
  late final GeneratedColumn<int> udayaNakshatraIndex = GeneratedColumn<int>(
    'udaya_nakshatra_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPournamiMeta = const VerificationMeta(
    'isPournami',
  );
  @override
  late final GeneratedColumn<bool> isPournami = GeneratedColumn<bool>(
    'is_pournami',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pournami" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isAmavasyaMeta = const VerificationMeta(
    'isAmavasya',
  );
  @override
  late final GeneratedColumn<bool> isAmavasya = GeneratedColumn<bool>(
    'is_amavasya',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_amavasya" IN (0, 1))',
    ),
  );
  static const VerificationMeta _sankramanaRashiIndexMeta =
      const VerificationMeta('sankramanaRashiIndex');
  @override
  late final GeneratedColumn<int> sankramanaRashiIndex = GeneratedColumn<int>(
    'sankramana_rashi_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sunriseUtcMsMeta = const VerificationMeta(
    'sunriseUtcMs',
  );
  @override
  late final GeneratedColumn<int> sunriseUtcMs = GeneratedColumn<int>(
    'sunrise_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sunsetUtcMsMeta = const VerificationMeta(
    'sunsetUtcMs',
  );
  @override
  late final GeneratedColumn<int> sunsetUtcMs = GeneratedColumn<int>(
    'sunset_utc_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _borderlineFlagsMeta = const VerificationMeta(
    'borderlineFlags',
  );
  @override
  late final GeneratedColumn<int> borderlineFlags = GeneratedColumn<int>(
    'borderline_flags',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deltaTUncertaintySMeta =
      const VerificationMeta('deltaTUncertaintyS');
  @override
  late final GeneratedColumn<double> deltaTUncertaintyS =
      GeneratedColumn<double>(
        'delta_t_uncertainty_s',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.1),
      );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _calculatedAtUtcMsMeta = const VerificationMeta(
    'calculatedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> calculatedAtUtcMs = GeneratedColumn<int>(
    'calculated_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    gregorianDate,
    epochDay,
    samvatsaraIndex,
    teluguMonthIndex,
    secondaryTeluguMonthIndex,
    isAdhikaMasam,
    isKshayaMasam,
    udayaTithiIndex,
    udayaNakshatraIndex,
    isPournami,
    isAmavasya,
    sankramanaRashiIndex,
    sunriseUtcMs,
    sunsetUtcMs,
    borderlineFlags,
    deltaTUncertaintyS,
    payloadJson,
    calculatedAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('gregorian_date')) {
      context.handle(
        _gregorianDateMeta,
        gregorianDate.isAcceptableOrUnknown(
          data['gregorian_date']!,
          _gregorianDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gregorianDateMeta);
    }
    if (data.containsKey('epoch_day')) {
      context.handle(
        _epochDayMeta,
        epochDay.isAcceptableOrUnknown(data['epoch_day']!, _epochDayMeta),
      );
    } else if (isInserting) {
      context.missing(_epochDayMeta);
    }
    if (data.containsKey('samvatsara_index')) {
      context.handle(
        _samvatsaraIndexMeta,
        samvatsaraIndex.isAcceptableOrUnknown(
          data['samvatsara_index']!,
          _samvatsaraIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_samvatsaraIndexMeta);
    }
    if (data.containsKey('telugu_month_index')) {
      context.handle(
        _teluguMonthIndexMeta,
        teluguMonthIndex.isAcceptableOrUnknown(
          data['telugu_month_index']!,
          _teluguMonthIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_teluguMonthIndexMeta);
    }
    if (data.containsKey('secondary_telugu_month_index')) {
      context.handle(
        _secondaryTeluguMonthIndexMeta,
        secondaryTeluguMonthIndex.isAcceptableOrUnknown(
          data['secondary_telugu_month_index']!,
          _secondaryTeluguMonthIndexMeta,
        ),
      );
    }
    if (data.containsKey('is_adhika_masam')) {
      context.handle(
        _isAdhikaMasamMeta,
        isAdhikaMasam.isAcceptableOrUnknown(
          data['is_adhika_masam']!,
          _isAdhikaMasamMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isAdhikaMasamMeta);
    }
    if (data.containsKey('is_kshaya_masam')) {
      context.handle(
        _isKshayaMasamMeta,
        isKshayaMasam.isAcceptableOrUnknown(
          data['is_kshaya_masam']!,
          _isKshayaMasamMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isKshayaMasamMeta);
    }
    if (data.containsKey('udaya_tithi_index')) {
      context.handle(
        _udayaTithiIndexMeta,
        udayaTithiIndex.isAcceptableOrUnknown(
          data['udaya_tithi_index']!,
          _udayaTithiIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_udayaTithiIndexMeta);
    }
    if (data.containsKey('udaya_nakshatra_index')) {
      context.handle(
        _udayaNakshatraIndexMeta,
        udayaNakshatraIndex.isAcceptableOrUnknown(
          data['udaya_nakshatra_index']!,
          _udayaNakshatraIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_udayaNakshatraIndexMeta);
    }
    if (data.containsKey('is_pournami')) {
      context.handle(
        _isPournamiMeta,
        isPournami.isAcceptableOrUnknown(data['is_pournami']!, _isPournamiMeta),
      );
    } else if (isInserting) {
      context.missing(_isPournamiMeta);
    }
    if (data.containsKey('is_amavasya')) {
      context.handle(
        _isAmavasyaMeta,
        isAmavasya.isAcceptableOrUnknown(data['is_amavasya']!, _isAmavasyaMeta),
      );
    } else if (isInserting) {
      context.missing(_isAmavasyaMeta);
    }
    if (data.containsKey('sankramana_rashi_index')) {
      context.handle(
        _sankramanaRashiIndexMeta,
        sankramanaRashiIndex.isAcceptableOrUnknown(
          data['sankramana_rashi_index']!,
          _sankramanaRashiIndexMeta,
        ),
      );
    }
    if (data.containsKey('sunrise_utc_ms')) {
      context.handle(
        _sunriseUtcMsMeta,
        sunriseUtcMs.isAcceptableOrUnknown(
          data['sunrise_utc_ms']!,
          _sunriseUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('sunset_utc_ms')) {
      context.handle(
        _sunsetUtcMsMeta,
        sunsetUtcMs.isAcceptableOrUnknown(
          data['sunset_utc_ms']!,
          _sunsetUtcMsMeta,
        ),
      );
    }
    if (data.containsKey('borderline_flags')) {
      context.handle(
        _borderlineFlagsMeta,
        borderlineFlags.isAcceptableOrUnknown(
          data['borderline_flags']!,
          _borderlineFlagsMeta,
        ),
      );
    }
    if (data.containsKey('delta_t_uncertainty_s')) {
      context.handle(
        _deltaTUncertaintySMeta,
        deltaTUncertaintyS.isAcceptableOrUnknown(
          data['delta_t_uncertainty_s']!,
          _deltaTUncertaintySMeta,
        ),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('calculated_at_utc_ms')) {
      context.handle(
        _calculatedAtUtcMsMeta,
        calculatedAtUtcMs.isAcceptableOrUnknown(
          data['calculated_at_utc_ms']!,
          _calculatedAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_calculatedAtUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, gregorianDate};
  @override
  DayCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayCacheData(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      gregorianDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gregorian_date'],
      )!,
      epochDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}epoch_day'],
      )!,
      samvatsaraIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}samvatsara_index'],
      )!,
      teluguMonthIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}telugu_month_index'],
      )!,
      secondaryTeluguMonthIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}secondary_telugu_month_index'],
      ),
      isAdhikaMasam: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_adhika_masam'],
      )!,
      isKshayaMasam: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_kshaya_masam'],
      )!,
      udayaTithiIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}udaya_tithi_index'],
      )!,
      udayaNakshatraIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}udaya_nakshatra_index'],
      )!,
      isPournami: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pournami'],
      )!,
      isAmavasya: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_amavasya'],
      )!,
      sankramanaRashiIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sankramana_rashi_index'],
      ),
      sunriseUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sunrise_utc_ms'],
      ),
      sunsetUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sunset_utc_ms'],
      ),
      borderlineFlags: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}borderline_flags'],
      )!,
      deltaTUncertaintyS: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}delta_t_uncertainty_s'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      calculatedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calculated_at_utc_ms'],
      )!,
    );
  }

  @override
  $DayCacheTable createAlias(String alias) {
    return $DayCacheTable(attachedDatabase, alias);
  }
}

class DayCacheData extends DataClass implements Insertable<DayCacheData> {
  final int profileId;
  final String gregorianDate;
  final int epochDay;
  final int samvatsaraIndex;
  final int teluguMonthIndex;
  final int? secondaryTeluguMonthIndex;
  final bool isAdhikaMasam;
  final bool isKshayaMasam;
  final int udayaTithiIndex;
  final int udayaNakshatraIndex;
  final bool isPournami;
  final bool isAmavasya;
  final int? sankramanaRashiIndex;
  final int? sunriseUtcMs;
  final int? sunsetUtcMs;
  final int borderlineFlags;
  final double deltaTUncertaintyS;
  final String payloadJson;
  final int calculatedAtUtcMs;
  const DayCacheData({
    required this.profileId,
    required this.gregorianDate,
    required this.epochDay,
    required this.samvatsaraIndex,
    required this.teluguMonthIndex,
    this.secondaryTeluguMonthIndex,
    required this.isAdhikaMasam,
    required this.isKshayaMasam,
    required this.udayaTithiIndex,
    required this.udayaNakshatraIndex,
    required this.isPournami,
    required this.isAmavasya,
    this.sankramanaRashiIndex,
    this.sunriseUtcMs,
    this.sunsetUtcMs,
    required this.borderlineFlags,
    required this.deltaTUncertaintyS,
    required this.payloadJson,
    required this.calculatedAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['gregorian_date'] = Variable<String>(gregorianDate);
    map['epoch_day'] = Variable<int>(epochDay);
    map['samvatsara_index'] = Variable<int>(samvatsaraIndex);
    map['telugu_month_index'] = Variable<int>(teluguMonthIndex);
    if (!nullToAbsent || secondaryTeluguMonthIndex != null) {
      map['secondary_telugu_month_index'] = Variable<int>(
        secondaryTeluguMonthIndex,
      );
    }
    map['is_adhika_masam'] = Variable<bool>(isAdhikaMasam);
    map['is_kshaya_masam'] = Variable<bool>(isKshayaMasam);
    map['udaya_tithi_index'] = Variable<int>(udayaTithiIndex);
    map['udaya_nakshatra_index'] = Variable<int>(udayaNakshatraIndex);
    map['is_pournami'] = Variable<bool>(isPournami);
    map['is_amavasya'] = Variable<bool>(isAmavasya);
    if (!nullToAbsent || sankramanaRashiIndex != null) {
      map['sankramana_rashi_index'] = Variable<int>(sankramanaRashiIndex);
    }
    if (!nullToAbsent || sunriseUtcMs != null) {
      map['sunrise_utc_ms'] = Variable<int>(sunriseUtcMs);
    }
    if (!nullToAbsent || sunsetUtcMs != null) {
      map['sunset_utc_ms'] = Variable<int>(sunsetUtcMs);
    }
    map['borderline_flags'] = Variable<int>(borderlineFlags);
    map['delta_t_uncertainty_s'] = Variable<double>(deltaTUncertaintyS);
    map['payload_json'] = Variable<String>(payloadJson);
    map['calculated_at_utc_ms'] = Variable<int>(calculatedAtUtcMs);
    return map;
  }

  DayCacheCompanion toCompanion(bool nullToAbsent) {
    return DayCacheCompanion(
      profileId: Value(profileId),
      gregorianDate: Value(gregorianDate),
      epochDay: Value(epochDay),
      samvatsaraIndex: Value(samvatsaraIndex),
      teluguMonthIndex: Value(teluguMonthIndex),
      secondaryTeluguMonthIndex:
          secondaryTeluguMonthIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(secondaryTeluguMonthIndex),
      isAdhikaMasam: Value(isAdhikaMasam),
      isKshayaMasam: Value(isKshayaMasam),
      udayaTithiIndex: Value(udayaTithiIndex),
      udayaNakshatraIndex: Value(udayaNakshatraIndex),
      isPournami: Value(isPournami),
      isAmavasya: Value(isAmavasya),
      sankramanaRashiIndex: sankramanaRashiIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(sankramanaRashiIndex),
      sunriseUtcMs: sunriseUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(sunriseUtcMs),
      sunsetUtcMs: sunsetUtcMs == null && nullToAbsent
          ? const Value.absent()
          : Value(sunsetUtcMs),
      borderlineFlags: Value(borderlineFlags),
      deltaTUncertaintyS: Value(deltaTUncertaintyS),
      payloadJson: Value(payloadJson),
      calculatedAtUtcMs: Value(calculatedAtUtcMs),
    );
  }

  factory DayCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayCacheData(
      profileId: serializer.fromJson<int>(json['profileId']),
      gregorianDate: serializer.fromJson<String>(json['gregorianDate']),
      epochDay: serializer.fromJson<int>(json['epochDay']),
      samvatsaraIndex: serializer.fromJson<int>(json['samvatsaraIndex']),
      teluguMonthIndex: serializer.fromJson<int>(json['teluguMonthIndex']),
      secondaryTeluguMonthIndex: serializer.fromJson<int?>(
        json['secondaryTeluguMonthIndex'],
      ),
      isAdhikaMasam: serializer.fromJson<bool>(json['isAdhikaMasam']),
      isKshayaMasam: serializer.fromJson<bool>(json['isKshayaMasam']),
      udayaTithiIndex: serializer.fromJson<int>(json['udayaTithiIndex']),
      udayaNakshatraIndex: serializer.fromJson<int>(
        json['udayaNakshatraIndex'],
      ),
      isPournami: serializer.fromJson<bool>(json['isPournami']),
      isAmavasya: serializer.fromJson<bool>(json['isAmavasya']),
      sankramanaRashiIndex: serializer.fromJson<int?>(
        json['sankramanaRashiIndex'],
      ),
      sunriseUtcMs: serializer.fromJson<int?>(json['sunriseUtcMs']),
      sunsetUtcMs: serializer.fromJson<int?>(json['sunsetUtcMs']),
      borderlineFlags: serializer.fromJson<int>(json['borderlineFlags']),
      deltaTUncertaintyS: serializer.fromJson<double>(
        json['deltaTUncertaintyS'],
      ),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      calculatedAtUtcMs: serializer.fromJson<int>(json['calculatedAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'gregorianDate': serializer.toJson<String>(gregorianDate),
      'epochDay': serializer.toJson<int>(epochDay),
      'samvatsaraIndex': serializer.toJson<int>(samvatsaraIndex),
      'teluguMonthIndex': serializer.toJson<int>(teluguMonthIndex),
      'secondaryTeluguMonthIndex': serializer.toJson<int?>(
        secondaryTeluguMonthIndex,
      ),
      'isAdhikaMasam': serializer.toJson<bool>(isAdhikaMasam),
      'isKshayaMasam': serializer.toJson<bool>(isKshayaMasam),
      'udayaTithiIndex': serializer.toJson<int>(udayaTithiIndex),
      'udayaNakshatraIndex': serializer.toJson<int>(udayaNakshatraIndex),
      'isPournami': serializer.toJson<bool>(isPournami),
      'isAmavasya': serializer.toJson<bool>(isAmavasya),
      'sankramanaRashiIndex': serializer.toJson<int?>(sankramanaRashiIndex),
      'sunriseUtcMs': serializer.toJson<int?>(sunriseUtcMs),
      'sunsetUtcMs': serializer.toJson<int?>(sunsetUtcMs),
      'borderlineFlags': serializer.toJson<int>(borderlineFlags),
      'deltaTUncertaintyS': serializer.toJson<double>(deltaTUncertaintyS),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'calculatedAtUtcMs': serializer.toJson<int>(calculatedAtUtcMs),
    };
  }

  DayCacheData copyWith({
    int? profileId,
    String? gregorianDate,
    int? epochDay,
    int? samvatsaraIndex,
    int? teluguMonthIndex,
    Value<int?> secondaryTeluguMonthIndex = const Value.absent(),
    bool? isAdhikaMasam,
    bool? isKshayaMasam,
    int? udayaTithiIndex,
    int? udayaNakshatraIndex,
    bool? isPournami,
    bool? isAmavasya,
    Value<int?> sankramanaRashiIndex = const Value.absent(),
    Value<int?> sunriseUtcMs = const Value.absent(),
    Value<int?> sunsetUtcMs = const Value.absent(),
    int? borderlineFlags,
    double? deltaTUncertaintyS,
    String? payloadJson,
    int? calculatedAtUtcMs,
  }) => DayCacheData(
    profileId: profileId ?? this.profileId,
    gregorianDate: gregorianDate ?? this.gregorianDate,
    epochDay: epochDay ?? this.epochDay,
    samvatsaraIndex: samvatsaraIndex ?? this.samvatsaraIndex,
    teluguMonthIndex: teluguMonthIndex ?? this.teluguMonthIndex,
    secondaryTeluguMonthIndex: secondaryTeluguMonthIndex.present
        ? secondaryTeluguMonthIndex.value
        : this.secondaryTeluguMonthIndex,
    isAdhikaMasam: isAdhikaMasam ?? this.isAdhikaMasam,
    isKshayaMasam: isKshayaMasam ?? this.isKshayaMasam,
    udayaTithiIndex: udayaTithiIndex ?? this.udayaTithiIndex,
    udayaNakshatraIndex: udayaNakshatraIndex ?? this.udayaNakshatraIndex,
    isPournami: isPournami ?? this.isPournami,
    isAmavasya: isAmavasya ?? this.isAmavasya,
    sankramanaRashiIndex: sankramanaRashiIndex.present
        ? sankramanaRashiIndex.value
        : this.sankramanaRashiIndex,
    sunriseUtcMs: sunriseUtcMs.present ? sunriseUtcMs.value : this.sunriseUtcMs,
    sunsetUtcMs: sunsetUtcMs.present ? sunsetUtcMs.value : this.sunsetUtcMs,
    borderlineFlags: borderlineFlags ?? this.borderlineFlags,
    deltaTUncertaintyS: deltaTUncertaintyS ?? this.deltaTUncertaintyS,
    payloadJson: payloadJson ?? this.payloadJson,
    calculatedAtUtcMs: calculatedAtUtcMs ?? this.calculatedAtUtcMs,
  );
  DayCacheData copyWithCompanion(DayCacheCompanion data) {
    return DayCacheData(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      gregorianDate: data.gregorianDate.present
          ? data.gregorianDate.value
          : this.gregorianDate,
      epochDay: data.epochDay.present ? data.epochDay.value : this.epochDay,
      samvatsaraIndex: data.samvatsaraIndex.present
          ? data.samvatsaraIndex.value
          : this.samvatsaraIndex,
      teluguMonthIndex: data.teluguMonthIndex.present
          ? data.teluguMonthIndex.value
          : this.teluguMonthIndex,
      secondaryTeluguMonthIndex: data.secondaryTeluguMonthIndex.present
          ? data.secondaryTeluguMonthIndex.value
          : this.secondaryTeluguMonthIndex,
      isAdhikaMasam: data.isAdhikaMasam.present
          ? data.isAdhikaMasam.value
          : this.isAdhikaMasam,
      isKshayaMasam: data.isKshayaMasam.present
          ? data.isKshayaMasam.value
          : this.isKshayaMasam,
      udayaTithiIndex: data.udayaTithiIndex.present
          ? data.udayaTithiIndex.value
          : this.udayaTithiIndex,
      udayaNakshatraIndex: data.udayaNakshatraIndex.present
          ? data.udayaNakshatraIndex.value
          : this.udayaNakshatraIndex,
      isPournami: data.isPournami.present
          ? data.isPournami.value
          : this.isPournami,
      isAmavasya: data.isAmavasya.present
          ? data.isAmavasya.value
          : this.isAmavasya,
      sankramanaRashiIndex: data.sankramanaRashiIndex.present
          ? data.sankramanaRashiIndex.value
          : this.sankramanaRashiIndex,
      sunriseUtcMs: data.sunriseUtcMs.present
          ? data.sunriseUtcMs.value
          : this.sunriseUtcMs,
      sunsetUtcMs: data.sunsetUtcMs.present
          ? data.sunsetUtcMs.value
          : this.sunsetUtcMs,
      borderlineFlags: data.borderlineFlags.present
          ? data.borderlineFlags.value
          : this.borderlineFlags,
      deltaTUncertaintyS: data.deltaTUncertaintyS.present
          ? data.deltaTUncertaintyS.value
          : this.deltaTUncertaintyS,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      calculatedAtUtcMs: data.calculatedAtUtcMs.present
          ? data.calculatedAtUtcMs.value
          : this.calculatedAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayCacheData(')
          ..write('profileId: $profileId, ')
          ..write('gregorianDate: $gregorianDate, ')
          ..write('epochDay: $epochDay, ')
          ..write('samvatsaraIndex: $samvatsaraIndex, ')
          ..write('teluguMonthIndex: $teluguMonthIndex, ')
          ..write('secondaryTeluguMonthIndex: $secondaryTeluguMonthIndex, ')
          ..write('isAdhikaMasam: $isAdhikaMasam, ')
          ..write('isKshayaMasam: $isKshayaMasam, ')
          ..write('udayaTithiIndex: $udayaTithiIndex, ')
          ..write('udayaNakshatraIndex: $udayaNakshatraIndex, ')
          ..write('isPournami: $isPournami, ')
          ..write('isAmavasya: $isAmavasya, ')
          ..write('sankramanaRashiIndex: $sankramanaRashiIndex, ')
          ..write('sunriseUtcMs: $sunriseUtcMs, ')
          ..write('sunsetUtcMs: $sunsetUtcMs, ')
          ..write('borderlineFlags: $borderlineFlags, ')
          ..write('deltaTUncertaintyS: $deltaTUncertaintyS, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('calculatedAtUtcMs: $calculatedAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    profileId,
    gregorianDate,
    epochDay,
    samvatsaraIndex,
    teluguMonthIndex,
    secondaryTeluguMonthIndex,
    isAdhikaMasam,
    isKshayaMasam,
    udayaTithiIndex,
    udayaNakshatraIndex,
    isPournami,
    isAmavasya,
    sankramanaRashiIndex,
    sunriseUtcMs,
    sunsetUtcMs,
    borderlineFlags,
    deltaTUncertaintyS,
    payloadJson,
    calculatedAtUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayCacheData &&
          other.profileId == this.profileId &&
          other.gregorianDate == this.gregorianDate &&
          other.epochDay == this.epochDay &&
          other.samvatsaraIndex == this.samvatsaraIndex &&
          other.teluguMonthIndex == this.teluguMonthIndex &&
          other.secondaryTeluguMonthIndex == this.secondaryTeluguMonthIndex &&
          other.isAdhikaMasam == this.isAdhikaMasam &&
          other.isKshayaMasam == this.isKshayaMasam &&
          other.udayaTithiIndex == this.udayaTithiIndex &&
          other.udayaNakshatraIndex == this.udayaNakshatraIndex &&
          other.isPournami == this.isPournami &&
          other.isAmavasya == this.isAmavasya &&
          other.sankramanaRashiIndex == this.sankramanaRashiIndex &&
          other.sunriseUtcMs == this.sunriseUtcMs &&
          other.sunsetUtcMs == this.sunsetUtcMs &&
          other.borderlineFlags == this.borderlineFlags &&
          other.deltaTUncertaintyS == this.deltaTUncertaintyS &&
          other.payloadJson == this.payloadJson &&
          other.calculatedAtUtcMs == this.calculatedAtUtcMs);
}

class DayCacheCompanion extends UpdateCompanion<DayCacheData> {
  final Value<int> profileId;
  final Value<String> gregorianDate;
  final Value<int> epochDay;
  final Value<int> samvatsaraIndex;
  final Value<int> teluguMonthIndex;
  final Value<int?> secondaryTeluguMonthIndex;
  final Value<bool> isAdhikaMasam;
  final Value<bool> isKshayaMasam;
  final Value<int> udayaTithiIndex;
  final Value<int> udayaNakshatraIndex;
  final Value<bool> isPournami;
  final Value<bool> isAmavasya;
  final Value<int?> sankramanaRashiIndex;
  final Value<int?> sunriseUtcMs;
  final Value<int?> sunsetUtcMs;
  final Value<int> borderlineFlags;
  final Value<double> deltaTUncertaintyS;
  final Value<String> payloadJson;
  final Value<int> calculatedAtUtcMs;
  final Value<int> rowid;
  const DayCacheCompanion({
    this.profileId = const Value.absent(),
    this.gregorianDate = const Value.absent(),
    this.epochDay = const Value.absent(),
    this.samvatsaraIndex = const Value.absent(),
    this.teluguMonthIndex = const Value.absent(),
    this.secondaryTeluguMonthIndex = const Value.absent(),
    this.isAdhikaMasam = const Value.absent(),
    this.isKshayaMasam = const Value.absent(),
    this.udayaTithiIndex = const Value.absent(),
    this.udayaNakshatraIndex = const Value.absent(),
    this.isPournami = const Value.absent(),
    this.isAmavasya = const Value.absent(),
    this.sankramanaRashiIndex = const Value.absent(),
    this.sunriseUtcMs = const Value.absent(),
    this.sunsetUtcMs = const Value.absent(),
    this.borderlineFlags = const Value.absent(),
    this.deltaTUncertaintyS = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.calculatedAtUtcMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayCacheCompanion.insert({
    required int profileId,
    required String gregorianDate,
    required int epochDay,
    required int samvatsaraIndex,
    required int teluguMonthIndex,
    this.secondaryTeluguMonthIndex = const Value.absent(),
    required bool isAdhikaMasam,
    required bool isKshayaMasam,
    required int udayaTithiIndex,
    required int udayaNakshatraIndex,
    required bool isPournami,
    required bool isAmavasya,
    this.sankramanaRashiIndex = const Value.absent(),
    this.sunriseUtcMs = const Value.absent(),
    this.sunsetUtcMs = const Value.absent(),
    this.borderlineFlags = const Value.absent(),
    this.deltaTUncertaintyS = const Value.absent(),
    required String payloadJson,
    required int calculatedAtUtcMs,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       gregorianDate = Value(gregorianDate),
       epochDay = Value(epochDay),
       samvatsaraIndex = Value(samvatsaraIndex),
       teluguMonthIndex = Value(teluguMonthIndex),
       isAdhikaMasam = Value(isAdhikaMasam),
       isKshayaMasam = Value(isKshayaMasam),
       udayaTithiIndex = Value(udayaTithiIndex),
       udayaNakshatraIndex = Value(udayaNakshatraIndex),
       isPournami = Value(isPournami),
       isAmavasya = Value(isAmavasya),
       payloadJson = Value(payloadJson),
       calculatedAtUtcMs = Value(calculatedAtUtcMs);
  static Insertable<DayCacheData> custom({
    Expression<int>? profileId,
    Expression<String>? gregorianDate,
    Expression<int>? epochDay,
    Expression<int>? samvatsaraIndex,
    Expression<int>? teluguMonthIndex,
    Expression<int>? secondaryTeluguMonthIndex,
    Expression<bool>? isAdhikaMasam,
    Expression<bool>? isKshayaMasam,
    Expression<int>? udayaTithiIndex,
    Expression<int>? udayaNakshatraIndex,
    Expression<bool>? isPournami,
    Expression<bool>? isAmavasya,
    Expression<int>? sankramanaRashiIndex,
    Expression<int>? sunriseUtcMs,
    Expression<int>? sunsetUtcMs,
    Expression<int>? borderlineFlags,
    Expression<double>? deltaTUncertaintyS,
    Expression<String>? payloadJson,
    Expression<int>? calculatedAtUtcMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (gregorianDate != null) 'gregorian_date': gregorianDate,
      if (epochDay != null) 'epoch_day': epochDay,
      if (samvatsaraIndex != null) 'samvatsara_index': samvatsaraIndex,
      if (teluguMonthIndex != null) 'telugu_month_index': teluguMonthIndex,
      if (secondaryTeluguMonthIndex != null)
        'secondary_telugu_month_index': secondaryTeluguMonthIndex,
      if (isAdhikaMasam != null) 'is_adhika_masam': isAdhikaMasam,
      if (isKshayaMasam != null) 'is_kshaya_masam': isKshayaMasam,
      if (udayaTithiIndex != null) 'udaya_tithi_index': udayaTithiIndex,
      if (udayaNakshatraIndex != null)
        'udaya_nakshatra_index': udayaNakshatraIndex,
      if (isPournami != null) 'is_pournami': isPournami,
      if (isAmavasya != null) 'is_amavasya': isAmavasya,
      if (sankramanaRashiIndex != null)
        'sankramana_rashi_index': sankramanaRashiIndex,
      if (sunriseUtcMs != null) 'sunrise_utc_ms': sunriseUtcMs,
      if (sunsetUtcMs != null) 'sunset_utc_ms': sunsetUtcMs,
      if (borderlineFlags != null) 'borderline_flags': borderlineFlags,
      if (deltaTUncertaintyS != null)
        'delta_t_uncertainty_s': deltaTUncertaintyS,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (calculatedAtUtcMs != null) 'calculated_at_utc_ms': calculatedAtUtcMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayCacheCompanion copyWith({
    Value<int>? profileId,
    Value<String>? gregorianDate,
    Value<int>? epochDay,
    Value<int>? samvatsaraIndex,
    Value<int>? teluguMonthIndex,
    Value<int?>? secondaryTeluguMonthIndex,
    Value<bool>? isAdhikaMasam,
    Value<bool>? isKshayaMasam,
    Value<int>? udayaTithiIndex,
    Value<int>? udayaNakshatraIndex,
    Value<bool>? isPournami,
    Value<bool>? isAmavasya,
    Value<int?>? sankramanaRashiIndex,
    Value<int?>? sunriseUtcMs,
    Value<int?>? sunsetUtcMs,
    Value<int>? borderlineFlags,
    Value<double>? deltaTUncertaintyS,
    Value<String>? payloadJson,
    Value<int>? calculatedAtUtcMs,
    Value<int>? rowid,
  }) {
    return DayCacheCompanion(
      profileId: profileId ?? this.profileId,
      gregorianDate: gregorianDate ?? this.gregorianDate,
      epochDay: epochDay ?? this.epochDay,
      samvatsaraIndex: samvatsaraIndex ?? this.samvatsaraIndex,
      teluguMonthIndex: teluguMonthIndex ?? this.teluguMonthIndex,
      secondaryTeluguMonthIndex:
          secondaryTeluguMonthIndex ?? this.secondaryTeluguMonthIndex,
      isAdhikaMasam: isAdhikaMasam ?? this.isAdhikaMasam,
      isKshayaMasam: isKshayaMasam ?? this.isKshayaMasam,
      udayaTithiIndex: udayaTithiIndex ?? this.udayaTithiIndex,
      udayaNakshatraIndex: udayaNakshatraIndex ?? this.udayaNakshatraIndex,
      isPournami: isPournami ?? this.isPournami,
      isAmavasya: isAmavasya ?? this.isAmavasya,
      sankramanaRashiIndex: sankramanaRashiIndex ?? this.sankramanaRashiIndex,
      sunriseUtcMs: sunriseUtcMs ?? this.sunriseUtcMs,
      sunsetUtcMs: sunsetUtcMs ?? this.sunsetUtcMs,
      borderlineFlags: borderlineFlags ?? this.borderlineFlags,
      deltaTUncertaintyS: deltaTUncertaintyS ?? this.deltaTUncertaintyS,
      payloadJson: payloadJson ?? this.payloadJson,
      calculatedAtUtcMs: calculatedAtUtcMs ?? this.calculatedAtUtcMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (gregorianDate.present) {
      map['gregorian_date'] = Variable<String>(gregorianDate.value);
    }
    if (epochDay.present) {
      map['epoch_day'] = Variable<int>(epochDay.value);
    }
    if (samvatsaraIndex.present) {
      map['samvatsara_index'] = Variable<int>(samvatsaraIndex.value);
    }
    if (teluguMonthIndex.present) {
      map['telugu_month_index'] = Variable<int>(teluguMonthIndex.value);
    }
    if (secondaryTeluguMonthIndex.present) {
      map['secondary_telugu_month_index'] = Variable<int>(
        secondaryTeluguMonthIndex.value,
      );
    }
    if (isAdhikaMasam.present) {
      map['is_adhika_masam'] = Variable<bool>(isAdhikaMasam.value);
    }
    if (isKshayaMasam.present) {
      map['is_kshaya_masam'] = Variable<bool>(isKshayaMasam.value);
    }
    if (udayaTithiIndex.present) {
      map['udaya_tithi_index'] = Variable<int>(udayaTithiIndex.value);
    }
    if (udayaNakshatraIndex.present) {
      map['udaya_nakshatra_index'] = Variable<int>(udayaNakshatraIndex.value);
    }
    if (isPournami.present) {
      map['is_pournami'] = Variable<bool>(isPournami.value);
    }
    if (isAmavasya.present) {
      map['is_amavasya'] = Variable<bool>(isAmavasya.value);
    }
    if (sankramanaRashiIndex.present) {
      map['sankramana_rashi_index'] = Variable<int>(sankramanaRashiIndex.value);
    }
    if (sunriseUtcMs.present) {
      map['sunrise_utc_ms'] = Variable<int>(sunriseUtcMs.value);
    }
    if (sunsetUtcMs.present) {
      map['sunset_utc_ms'] = Variable<int>(sunsetUtcMs.value);
    }
    if (borderlineFlags.present) {
      map['borderline_flags'] = Variable<int>(borderlineFlags.value);
    }
    if (deltaTUncertaintyS.present) {
      map['delta_t_uncertainty_s'] = Variable<double>(deltaTUncertaintyS.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (calculatedAtUtcMs.present) {
      map['calculated_at_utc_ms'] = Variable<int>(calculatedAtUtcMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayCacheCompanion(')
          ..write('profileId: $profileId, ')
          ..write('gregorianDate: $gregorianDate, ')
          ..write('epochDay: $epochDay, ')
          ..write('samvatsaraIndex: $samvatsaraIndex, ')
          ..write('teluguMonthIndex: $teluguMonthIndex, ')
          ..write('secondaryTeluguMonthIndex: $secondaryTeluguMonthIndex, ')
          ..write('isAdhikaMasam: $isAdhikaMasam, ')
          ..write('isKshayaMasam: $isKshayaMasam, ')
          ..write('udayaTithiIndex: $udayaTithiIndex, ')
          ..write('udayaNakshatraIndex: $udayaNakshatraIndex, ')
          ..write('isPournami: $isPournami, ')
          ..write('isAmavasya: $isAmavasya, ')
          ..write('sankramanaRashiIndex: $sankramanaRashiIndex, ')
          ..write('sunriseUtcMs: $sunriseUtcMs, ')
          ..write('sunsetUtcMs: $sunsetUtcMs, ')
          ..write('borderlineFlags: $borderlineFlags, ')
          ..write('deltaTUncertaintyS: $deltaTUncertaintyS, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('calculatedAtUtcMs: $calculatedAtUtcMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DatasetVersionsTable extends DatasetVersions
    with TableInfo<$DatasetVersionsTable, DatasetVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DatasetVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _datasetIdMeta = const VerificationMeta(
    'datasetId',
  );
  @override
  late final GeneratedColumn<String> datasetId = GeneratedColumn<String>(
    'dataset_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<String> schemaVersion = GeneratedColumn<String>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentVersionMeta = const VerificationMeta(
    'contentVersion',
  );
  @override
  late final GeneratedColumn<String> contentVersion = GeneratedColumn<String>(
    'content_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256HexMeta = const VerificationMeta(
    'sha256Hex',
  );
  @override
  late final GeneratedColumn<String> sha256Hex = GeneratedColumn<String>(
    'sha256_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signatureHexMeta = const VerificationMeta(
    'signatureHex',
  );
  @override
  late final GeneratedColumn<String> signatureHex = GeneratedColumn<String>(
    'signature_hex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appliedAtUtcMsMeta = const VerificationMeta(
    'appliedAtUtcMs',
  );
  @override
  late final GeneratedColumn<int> appliedAtUtcMs = GeneratedColumn<int>(
    'applied_at_utc_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    datasetId,
    schemaVersion,
    contentVersion,
    sha256Hex,
    signatureHex,
    appliedAtUtcMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dataset_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<DatasetVersion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dataset_id')) {
      context.handle(
        _datasetIdMeta,
        datasetId.isAcceptableOrUnknown(data['dataset_id']!, _datasetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_datasetIdMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schemaVersionMeta);
    }
    if (data.containsKey('content_version')) {
      context.handle(
        _contentVersionMeta,
        contentVersion.isAcceptableOrUnknown(
          data['content_version']!,
          _contentVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentVersionMeta);
    }
    if (data.containsKey('sha256_hex')) {
      context.handle(
        _sha256HexMeta,
        sha256Hex.isAcceptableOrUnknown(data['sha256_hex']!, _sha256HexMeta),
      );
    } else if (isInserting) {
      context.missing(_sha256HexMeta);
    }
    if (data.containsKey('signature_hex')) {
      context.handle(
        _signatureHexMeta,
        signatureHex.isAcceptableOrUnknown(
          data['signature_hex']!,
          _signatureHexMeta,
        ),
      );
    }
    if (data.containsKey('applied_at_utc_ms')) {
      context.handle(
        _appliedAtUtcMsMeta,
        appliedAtUtcMs.isAcceptableOrUnknown(
          data['applied_at_utc_ms']!,
          _appliedAtUtcMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_appliedAtUtcMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {datasetId};
  @override
  DatasetVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DatasetVersion(
      datasetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dataset_id'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schema_version'],
      )!,
      contentVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_version'],
      )!,
      sha256Hex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256_hex'],
      )!,
      signatureHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signature_hex'],
      ),
      appliedAtUtcMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}applied_at_utc_ms'],
      )!,
    );
  }

  @override
  $DatasetVersionsTable createAlias(String alias) {
    return $DatasetVersionsTable(attachedDatabase, alias);
  }
}

class DatasetVersion extends DataClass implements Insertable<DatasetVersion> {
  final String datasetId;
  final String schemaVersion;
  final String contentVersion;
  final String sha256Hex;
  final String? signatureHex;
  final int appliedAtUtcMs;
  const DatasetVersion({
    required this.datasetId,
    required this.schemaVersion,
    required this.contentVersion,
    required this.sha256Hex,
    this.signatureHex,
    required this.appliedAtUtcMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dataset_id'] = Variable<String>(datasetId);
    map['schema_version'] = Variable<String>(schemaVersion);
    map['content_version'] = Variable<String>(contentVersion);
    map['sha256_hex'] = Variable<String>(sha256Hex);
    if (!nullToAbsent || signatureHex != null) {
      map['signature_hex'] = Variable<String>(signatureHex);
    }
    map['applied_at_utc_ms'] = Variable<int>(appliedAtUtcMs);
    return map;
  }

  DatasetVersionsCompanion toCompanion(bool nullToAbsent) {
    return DatasetVersionsCompanion(
      datasetId: Value(datasetId),
      schemaVersion: Value(schemaVersion),
      contentVersion: Value(contentVersion),
      sha256Hex: Value(sha256Hex),
      signatureHex: signatureHex == null && nullToAbsent
          ? const Value.absent()
          : Value(signatureHex),
      appliedAtUtcMs: Value(appliedAtUtcMs),
    );
  }

  factory DatasetVersion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DatasetVersion(
      datasetId: serializer.fromJson<String>(json['datasetId']),
      schemaVersion: serializer.fromJson<String>(json['schemaVersion']),
      contentVersion: serializer.fromJson<String>(json['contentVersion']),
      sha256Hex: serializer.fromJson<String>(json['sha256Hex']),
      signatureHex: serializer.fromJson<String?>(json['signatureHex']),
      appliedAtUtcMs: serializer.fromJson<int>(json['appliedAtUtcMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'datasetId': serializer.toJson<String>(datasetId),
      'schemaVersion': serializer.toJson<String>(schemaVersion),
      'contentVersion': serializer.toJson<String>(contentVersion),
      'sha256Hex': serializer.toJson<String>(sha256Hex),
      'signatureHex': serializer.toJson<String?>(signatureHex),
      'appliedAtUtcMs': serializer.toJson<int>(appliedAtUtcMs),
    };
  }

  DatasetVersion copyWith({
    String? datasetId,
    String? schemaVersion,
    String? contentVersion,
    String? sha256Hex,
    Value<String?> signatureHex = const Value.absent(),
    int? appliedAtUtcMs,
  }) => DatasetVersion(
    datasetId: datasetId ?? this.datasetId,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    contentVersion: contentVersion ?? this.contentVersion,
    sha256Hex: sha256Hex ?? this.sha256Hex,
    signatureHex: signatureHex.present ? signatureHex.value : this.signatureHex,
    appliedAtUtcMs: appliedAtUtcMs ?? this.appliedAtUtcMs,
  );
  DatasetVersion copyWithCompanion(DatasetVersionsCompanion data) {
    return DatasetVersion(
      datasetId: data.datasetId.present ? data.datasetId.value : this.datasetId,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      contentVersion: data.contentVersion.present
          ? data.contentVersion.value
          : this.contentVersion,
      sha256Hex: data.sha256Hex.present ? data.sha256Hex.value : this.sha256Hex,
      signatureHex: data.signatureHex.present
          ? data.signatureHex.value
          : this.signatureHex,
      appliedAtUtcMs: data.appliedAtUtcMs.present
          ? data.appliedAtUtcMs.value
          : this.appliedAtUtcMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DatasetVersion(')
          ..write('datasetId: $datasetId, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('contentVersion: $contentVersion, ')
          ..write('sha256Hex: $sha256Hex, ')
          ..write('signatureHex: $signatureHex, ')
          ..write('appliedAtUtcMs: $appliedAtUtcMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    datasetId,
    schemaVersion,
    contentVersion,
    sha256Hex,
    signatureHex,
    appliedAtUtcMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DatasetVersion &&
          other.datasetId == this.datasetId &&
          other.schemaVersion == this.schemaVersion &&
          other.contentVersion == this.contentVersion &&
          other.sha256Hex == this.sha256Hex &&
          other.signatureHex == this.signatureHex &&
          other.appliedAtUtcMs == this.appliedAtUtcMs);
}

class DatasetVersionsCompanion extends UpdateCompanion<DatasetVersion> {
  final Value<String> datasetId;
  final Value<String> schemaVersion;
  final Value<String> contentVersion;
  final Value<String> sha256Hex;
  final Value<String?> signatureHex;
  final Value<int> appliedAtUtcMs;
  final Value<int> rowid;
  const DatasetVersionsCompanion({
    this.datasetId = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.contentVersion = const Value.absent(),
    this.sha256Hex = const Value.absent(),
    this.signatureHex = const Value.absent(),
    this.appliedAtUtcMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DatasetVersionsCompanion.insert({
    required String datasetId,
    required String schemaVersion,
    required String contentVersion,
    required String sha256Hex,
    this.signatureHex = const Value.absent(),
    required int appliedAtUtcMs,
    this.rowid = const Value.absent(),
  }) : datasetId = Value(datasetId),
       schemaVersion = Value(schemaVersion),
       contentVersion = Value(contentVersion),
       sha256Hex = Value(sha256Hex),
       appliedAtUtcMs = Value(appliedAtUtcMs);
  static Insertable<DatasetVersion> custom({
    Expression<String>? datasetId,
    Expression<String>? schemaVersion,
    Expression<String>? contentVersion,
    Expression<String>? sha256Hex,
    Expression<String>? signatureHex,
    Expression<int>? appliedAtUtcMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (datasetId != null) 'dataset_id': datasetId,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (contentVersion != null) 'content_version': contentVersion,
      if (sha256Hex != null) 'sha256_hex': sha256Hex,
      if (signatureHex != null) 'signature_hex': signatureHex,
      if (appliedAtUtcMs != null) 'applied_at_utc_ms': appliedAtUtcMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DatasetVersionsCompanion copyWith({
    Value<String>? datasetId,
    Value<String>? schemaVersion,
    Value<String>? contentVersion,
    Value<String>? sha256Hex,
    Value<String?>? signatureHex,
    Value<int>? appliedAtUtcMs,
    Value<int>? rowid,
  }) {
    return DatasetVersionsCompanion(
      datasetId: datasetId ?? this.datasetId,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      contentVersion: contentVersion ?? this.contentVersion,
      sha256Hex: sha256Hex ?? this.sha256Hex,
      signatureHex: signatureHex ?? this.signatureHex,
      appliedAtUtcMs: appliedAtUtcMs ?? this.appliedAtUtcMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (datasetId.present) {
      map['dataset_id'] = Variable<String>(datasetId.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<String>(schemaVersion.value);
    }
    if (contentVersion.present) {
      map['content_version'] = Variable<String>(contentVersion.value);
    }
    if (sha256Hex.present) {
      map['sha256_hex'] = Variable<String>(sha256Hex.value);
    }
    if (signatureHex.present) {
      map['signature_hex'] = Variable<String>(signatureHex.value);
    }
    if (appliedAtUtcMs.present) {
      map['applied_at_utc_ms'] = Variable<int>(appliedAtUtcMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DatasetVersionsCompanion(')
          ..write('datasetId: $datasetId, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('contentVersion: $contentVersion, ')
          ..write('sha256Hex: $sha256Hex, ')
          ..write('signatureHex: $signatureHex, ')
          ..write('appliedAtUtcMs: $appliedAtUtcMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SamvatsarasTable samvatsaras = $SamvatsarasTable(this);
  late final $RuthuvusTable ruthuvus = $RuthuvusTable(this);
  late final $AyanasTable ayanas = $AyanasTable(this);
  late final $TeluguMonthsTable teluguMonths = $TeluguMonthsTable(this);
  late final $TithisTable tithis = $TithisTable(this);
  late final $NakshatrasTable nakshatras = $NakshatrasTable(this);
  late final $YogasTable yogas = $YogasTable(this);
  late final $KaranasTable karanas = $KaranasTable(this);
  late final $VaaramsTable vaarams = $VaaramsTable(this);
  late final $RashisTable rashis = $RashisTable(this);
  late final $FestivalDefinitionsTable festivalDefinitions =
      $FestivalDefinitionsTable(this);
  late final $FestivalCalculationRulesTable festivalCalculationRules =
      $FestivalCalculationRulesTable(this);
  late final $LocationsTable locations = $LocationsTable(this);
  late final $CalculationProfilesTable calculationProfiles =
      $CalculationProfilesTable(this);
  late final $FestivalOccurrencesTable festivalOccurrences =
      $FestivalOccurrencesTable(this);
  late final $NationalHolidaysTable nationalHolidays = $NationalHolidaysTable(
    this,
  );
  late final $StateHolidaysTable stateHolidays = $StateHolidaysTable(this);
  late final $UserPreferencesTable userPreferences = $UserPreferencesTable(
    this,
  );
  late final $AstroEventCacheTable astroEventCache = $AstroEventCacheTable(
    this,
  );
  late final $DayCacheTable dayCache = $DayCacheTable(this);
  late final $DatasetVersionsTable datasetVersions = $DatasetVersionsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    samvatsaras,
    ruthuvus,
    ayanas,
    teluguMonths,
    tithis,
    nakshatras,
    yogas,
    karanas,
    vaarams,
    rashis,
    festivalDefinitions,
    festivalCalculationRules,
    locations,
    calculationProfiles,
    festivalOccurrences,
    nationalHolidays,
    stateHolidays,
    userPreferences,
    astroEventCache,
    dayCache,
    datasetVersions,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'locations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('calculation_profiles', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'calculation_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('festival_occurrences', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'calculation_profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('day_cache', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SamvatsarasTableCreateCompanionBuilder =
    SamvatsarasCompanion Function({
      Value<int> cycleIndex,
      required String nameTe,
      required String nameEn,
    });
typedef $$SamvatsarasTableUpdateCompanionBuilder =
    SamvatsarasCompanion Function({
      Value<int> cycleIndex,
      Value<String> nameTe,
      Value<String> nameEn,
    });

class $$SamvatsarasTableFilterComposer
    extends Composer<_$AppDatabase, $SamvatsarasTable> {
  $$SamvatsarasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get cycleIndex => $composableBuilder(
    column: $table.cycleIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SamvatsarasTableOrderingComposer
    extends Composer<_$AppDatabase, $SamvatsarasTable> {
  $$SamvatsarasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get cycleIndex => $composableBuilder(
    column: $table.cycleIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SamvatsarasTableAnnotationComposer
    extends Composer<_$AppDatabase, $SamvatsarasTable> {
  $$SamvatsarasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get cycleIndex => $composableBuilder(
    column: $table.cycleIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);
}

class $$SamvatsarasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SamvatsarasTable,
          Samvatsara,
          $$SamvatsarasTableFilterComposer,
          $$SamvatsarasTableOrderingComposer,
          $$SamvatsarasTableAnnotationComposer,
          $$SamvatsarasTableCreateCompanionBuilder,
          $$SamvatsarasTableUpdateCompanionBuilder,
          (
            Samvatsara,
            BaseReferences<_$AppDatabase, $SamvatsarasTable, Samvatsara>,
          ),
          Samvatsara,
          PrefetchHooks Function()
        > {
  $$SamvatsarasTableTableManager(_$AppDatabase db, $SamvatsarasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SamvatsarasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SamvatsarasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SamvatsarasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> cycleIndex = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
              }) => SamvatsarasCompanion(
                cycleIndex: cycleIndex,
                nameTe: nameTe,
                nameEn: nameEn,
              ),
          createCompanionCallback:
              ({
                Value<int> cycleIndex = const Value.absent(),
                required String nameTe,
                required String nameEn,
              }) => SamvatsarasCompanion.insert(
                cycleIndex: cycleIndex,
                nameTe: nameTe,
                nameEn: nameEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SamvatsarasTable, Samvatsara>(table),
                  BaseReferences<_$AppDatabase, $SamvatsarasTable, Samvatsara>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SamvatsarasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SamvatsarasTable,
      Samvatsara,
      $$SamvatsarasTableFilterComposer,
      $$SamvatsarasTableOrderingComposer,
      $$SamvatsarasTableAnnotationComposer,
      $$SamvatsarasTableCreateCompanionBuilder,
      $$SamvatsarasTableUpdateCompanionBuilder,
      (
        Samvatsara,
        BaseReferences<_$AppDatabase, $SamvatsarasTable, Samvatsara>,
      ),
      Samvatsara,
      PrefetchHooks Function()
    >;
typedef $$RuthuvusTableCreateCompanionBuilder =
    RuthuvusCompanion Function({
      Value<int> ruthuvuIndex,
      required String nameTe,
      required String nameEn,
      required String seasonMeaningEn,
    });
typedef $$RuthuvusTableUpdateCompanionBuilder =
    RuthuvusCompanion Function({
      Value<int> ruthuvuIndex,
      Value<String> nameTe,
      Value<String> nameEn,
      Value<String> seasonMeaningEn,
    });

final class $$RuthuvusTableReferences
    extends BaseReferences<_$AppDatabase, $RuthuvusTable, RuthuvusData> {
  $$RuthuvusTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TeluguMonthsTable, List<TeluguMonth>>
  _teluguMonthsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.teluguMonths,
    aliasName: 'ruthuvus__ruthuvu_index__telugu_months__ruthuvu_index',
  );

  $$TeluguMonthsTableProcessedTableManager get teluguMonthsRefs {
    final manager = $$TeluguMonthsTableTableManager($_db, $_db.teluguMonths)
        .filter(
          (f) => f.ruthuvuIndex.ruthuvuIndex.sqlEquals(
            $_itemColumn<int>('ruthuvu_index')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_teluguMonthsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RuthuvusTableFilterComposer
    extends Composer<_$AppDatabase, $RuthuvusTable> {
  $$RuthuvusTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get ruthuvuIndex => $composableBuilder(
    column: $table.ruthuvuIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seasonMeaningEn => $composableBuilder(
    column: $table.seasonMeaningEn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> teluguMonthsRefs(
    Expression<bool> Function($$TeluguMonthsTableFilterComposer f) f,
  ) {
    final $$TeluguMonthsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ruthuvuIndex,
      referencedTable: $db.teluguMonths,
      getReferencedColumn: (t) => t.ruthuvuIndex,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeluguMonthsTableFilterComposer(
            $db: $db,
            $table: $db.teluguMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RuthuvusTableOrderingComposer
    extends Composer<_$AppDatabase, $RuthuvusTable> {
  $$RuthuvusTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get ruthuvuIndex => $composableBuilder(
    column: $table.ruthuvuIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seasonMeaningEn => $composableBuilder(
    column: $table.seasonMeaningEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RuthuvusTableAnnotationComposer
    extends Composer<_$AppDatabase, $RuthuvusTable> {
  $$RuthuvusTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ruthuvuIndex => $composableBuilder(
    column: $table.ruthuvuIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get seasonMeaningEn => $composableBuilder(
    column: $table.seasonMeaningEn,
    builder: (column) => column,
  );

  Expression<T> teluguMonthsRefs<T extends Object>(
    Expression<T> Function($$TeluguMonthsTableAnnotationComposer a) f,
  ) {
    final $$TeluguMonthsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ruthuvuIndex,
      referencedTable: $db.teluguMonths,
      getReferencedColumn: (t) => t.ruthuvuIndex,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TeluguMonthsTableAnnotationComposer(
            $db: $db,
            $table: $db.teluguMonths,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RuthuvusTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RuthuvusTable,
          RuthuvusData,
          $$RuthuvusTableFilterComposer,
          $$RuthuvusTableOrderingComposer,
          $$RuthuvusTableAnnotationComposer,
          $$RuthuvusTableCreateCompanionBuilder,
          $$RuthuvusTableUpdateCompanionBuilder,
          (RuthuvusData, $$RuthuvusTableReferences),
          RuthuvusData,
          PrefetchHooks Function({bool teluguMonthsRefs})
        > {
  $$RuthuvusTableTableManager(_$AppDatabase db, $RuthuvusTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RuthuvusTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RuthuvusTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RuthuvusTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> ruthuvuIndex = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> seasonMeaningEn = const Value.absent(),
              }) => RuthuvusCompanion(
                ruthuvuIndex: ruthuvuIndex,
                nameTe: nameTe,
                nameEn: nameEn,
                seasonMeaningEn: seasonMeaningEn,
              ),
          createCompanionCallback:
              ({
                Value<int> ruthuvuIndex = const Value.absent(),
                required String nameTe,
                required String nameEn,
                required String seasonMeaningEn,
              }) => RuthuvusCompanion.insert(
                ruthuvuIndex: ruthuvuIndex,
                nameTe: nameTe,
                nameEn: nameEn,
                seasonMeaningEn: seasonMeaningEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RuthuvusTable, RuthuvusData>(table),
                  $$RuthuvusTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({teluguMonthsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (teluguMonthsRefs) db.teluguMonths],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (teluguMonthsRefs)
                    await $_getPrefetchedDataByColumns<
                      RuthuvusData,
                      $RuthuvusTable,
                      TeluguMonth,
                      $TeluguMonthsTable
                    >(
                      currentTable: table,
                      referencedTable: $$RuthuvusTableReferences
                          ._teluguMonthsRefsTable(db),
                      managerFromTypedResult: (p0) => $$RuthuvusTableReferences(
                        db,
                        table,
                        p0,
                      ).teluguMonthsRefs,
                      currentColumn: 'ruthuvu_index',
                      referencedColumn: 'ruthuvu_index',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RuthuvusTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RuthuvusTable,
      RuthuvusData,
      $$RuthuvusTableFilterComposer,
      $$RuthuvusTableOrderingComposer,
      $$RuthuvusTableAnnotationComposer,
      $$RuthuvusTableCreateCompanionBuilder,
      $$RuthuvusTableUpdateCompanionBuilder,
      (RuthuvusData, $$RuthuvusTableReferences),
      RuthuvusData,
      PrefetchHooks Function({bool teluguMonthsRefs})
    >;
typedef $$AyanasTableCreateCompanionBuilder =
    AyanasCompanion Function({
      Value<int> ayanaIndex,
      required String nameTe,
      required String nameEn,
    });
typedef $$AyanasTableUpdateCompanionBuilder =
    AyanasCompanion Function({
      Value<int> ayanaIndex,
      Value<String> nameTe,
      Value<String> nameEn,
    });

class $$AyanasTableFilterComposer
    extends Composer<_$AppDatabase, $AyanasTable> {
  $$AyanasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get ayanaIndex => $composableBuilder(
    column: $table.ayanaIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AyanasTableOrderingComposer
    extends Composer<_$AppDatabase, $AyanasTable> {
  $$AyanasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get ayanaIndex => $composableBuilder(
    column: $table.ayanaIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AyanasTableAnnotationComposer
    extends Composer<_$AppDatabase, $AyanasTable> {
  $$AyanasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ayanaIndex => $composableBuilder(
    column: $table.ayanaIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);
}

class $$AyanasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AyanasTable,
          Ayana,
          $$AyanasTableFilterComposer,
          $$AyanasTableOrderingComposer,
          $$AyanasTableAnnotationComposer,
          $$AyanasTableCreateCompanionBuilder,
          $$AyanasTableUpdateCompanionBuilder,
          (Ayana, BaseReferences<_$AppDatabase, $AyanasTable, Ayana>),
          Ayana,
          PrefetchHooks Function()
        > {
  $$AyanasTableTableManager(_$AppDatabase db, $AyanasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyanasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyanasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyanasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> ayanaIndex = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
              }) => AyanasCompanion(
                ayanaIndex: ayanaIndex,
                nameTe: nameTe,
                nameEn: nameEn,
              ),
          createCompanionCallback:
              ({
                Value<int> ayanaIndex = const Value.absent(),
                required String nameTe,
                required String nameEn,
              }) => AyanasCompanion.insert(
                ayanaIndex: ayanaIndex,
                nameTe: nameTe,
                nameEn: nameEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AyanasTable, Ayana>(table),
                  BaseReferences<_$AppDatabase, $AyanasTable, Ayana>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AyanasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AyanasTable,
      Ayana,
      $$AyanasTableFilterComposer,
      $$AyanasTableOrderingComposer,
      $$AyanasTableAnnotationComposer,
      $$AyanasTableCreateCompanionBuilder,
      $$AyanasTableUpdateCompanionBuilder,
      (Ayana, BaseReferences<_$AppDatabase, $AyanasTable, Ayana>),
      Ayana,
      PrefetchHooks Function()
    >;
typedef $$TeluguMonthsTableCreateCompanionBuilder =
    TeluguMonthsCompanion Function({
      Value<int> monthIndex,
      required String nameTe,
      required String nameEn,
      required int ruthuvuIndex,
    });
typedef $$TeluguMonthsTableUpdateCompanionBuilder =
    TeluguMonthsCompanion Function({
      Value<int> monthIndex,
      Value<String> nameTe,
      Value<String> nameEn,
      Value<int> ruthuvuIndex,
    });

final class $$TeluguMonthsTableReferences
    extends BaseReferences<_$AppDatabase, $TeluguMonthsTable, TeluguMonth> {
  $$TeluguMonthsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RuthuvusTable _ruthuvuIndexTable(_$AppDatabase db) => db.ruthuvus
      .createAlias('telugu_months__ruthuvu_index__ruthuvus__ruthuvu_index');

  $$RuthuvusTableProcessedTableManager get ruthuvuIndex {
    final $_column = $_itemColumn<int>('ruthuvu_index')!;

    final manager = $$RuthuvusTableTableManager(
      $_db,
      $_db.ruthuvus,
    ).filter((f) => f.ruthuvuIndex.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ruthuvuIndexTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TeluguMonthsTableFilterComposer
    extends Composer<_$AppDatabase, $TeluguMonthsTable> {
  $$TeluguMonthsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get monthIndex => $composableBuilder(
    column: $table.monthIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  $$RuthuvusTableFilterComposer get ruthuvuIndex {
    final $$RuthuvusTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ruthuvuIndex,
      referencedTable: $db.ruthuvus,
      getReferencedColumn: (t) => t.ruthuvuIndex,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuthuvusTableFilterComposer(
            $db: $db,
            $table: $db.ruthuvus,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TeluguMonthsTableOrderingComposer
    extends Composer<_$AppDatabase, $TeluguMonthsTable> {
  $$TeluguMonthsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get monthIndex => $composableBuilder(
    column: $table.monthIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$RuthuvusTableOrderingComposer get ruthuvuIndex {
    final $$RuthuvusTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ruthuvuIndex,
      referencedTable: $db.ruthuvus,
      getReferencedColumn: (t) => t.ruthuvuIndex,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuthuvusTableOrderingComposer(
            $db: $db,
            $table: $db.ruthuvus,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TeluguMonthsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TeluguMonthsTable> {
  $$TeluguMonthsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get monthIndex => $composableBuilder(
    column: $table.monthIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  $$RuthuvusTableAnnotationComposer get ruthuvuIndex {
    final $$RuthuvusTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ruthuvuIndex,
      referencedTable: $db.ruthuvus,
      getReferencedColumn: (t) => t.ruthuvuIndex,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RuthuvusTableAnnotationComposer(
            $db: $db,
            $table: $db.ruthuvus,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TeluguMonthsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TeluguMonthsTable,
          TeluguMonth,
          $$TeluguMonthsTableFilterComposer,
          $$TeluguMonthsTableOrderingComposer,
          $$TeluguMonthsTableAnnotationComposer,
          $$TeluguMonthsTableCreateCompanionBuilder,
          $$TeluguMonthsTableUpdateCompanionBuilder,
          (TeluguMonth, $$TeluguMonthsTableReferences),
          TeluguMonth,
          PrefetchHooks Function({bool ruthuvuIndex})
        > {
  $$TeluguMonthsTableTableManager(_$AppDatabase db, $TeluguMonthsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TeluguMonthsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TeluguMonthsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TeluguMonthsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> monthIndex = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<int> ruthuvuIndex = const Value.absent(),
              }) => TeluguMonthsCompanion(
                monthIndex: monthIndex,
                nameTe: nameTe,
                nameEn: nameEn,
                ruthuvuIndex: ruthuvuIndex,
              ),
          createCompanionCallback:
              ({
                Value<int> monthIndex = const Value.absent(),
                required String nameTe,
                required String nameEn,
                required int ruthuvuIndex,
              }) => TeluguMonthsCompanion.insert(
                monthIndex: monthIndex,
                nameTe: nameTe,
                nameEn: nameEn,
                ruthuvuIndex: ruthuvuIndex,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TeluguMonthsTable, TeluguMonth>(table),
                  $$TeluguMonthsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ruthuvuIndex = false}) {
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
                    if (ruthuvuIndex) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ruthuvuIndex,
                                referencedTable: $$TeluguMonthsTableReferences
                                    ._ruthuvuIndexTable(db),
                                referencedColumn: $$TeluguMonthsTableReferences
                                    ._ruthuvuIndexTable(db)
                                    .ruthuvuIndex,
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

typedef $$TeluguMonthsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TeluguMonthsTable,
      TeluguMonth,
      $$TeluguMonthsTableFilterComposer,
      $$TeluguMonthsTableOrderingComposer,
      $$TeluguMonthsTableAnnotationComposer,
      $$TeluguMonthsTableCreateCompanionBuilder,
      $$TeluguMonthsTableUpdateCompanionBuilder,
      (TeluguMonth, $$TeluguMonthsTableReferences),
      TeluguMonth,
      PrefetchHooks Function({bool ruthuvuIndex})
    >;
typedef $$TithisTableCreateCompanionBuilder =
    TithisCompanion Function({
      Value<int> tithiIndex,
      required String paksha,
      required int pakshaDay,
      required String nameTe,
      required String nameEn,
      required String abbrevTe,
      required String tithiClass,
    });
typedef $$TithisTableUpdateCompanionBuilder =
    TithisCompanion Function({
      Value<int> tithiIndex,
      Value<String> paksha,
      Value<int> pakshaDay,
      Value<String> nameTe,
      Value<String> nameEn,
      Value<String> abbrevTe,
      Value<String> tithiClass,
    });

class $$TithisTableFilterComposer
    extends Composer<_$AppDatabase, $TithisTable> {
  $$TithisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get tithiIndex => $composableBuilder(
    column: $table.tithiIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paksha => $composableBuilder(
    column: $table.paksha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pakshaDay => $composableBuilder(
    column: $table.pakshaDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get abbrevTe => $composableBuilder(
    column: $table.abbrevTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tithiClass => $composableBuilder(
    column: $table.tithiClass,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TithisTableOrderingComposer
    extends Composer<_$AppDatabase, $TithisTable> {
  $$TithisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get tithiIndex => $composableBuilder(
    column: $table.tithiIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paksha => $composableBuilder(
    column: $table.paksha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pakshaDay => $composableBuilder(
    column: $table.pakshaDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get abbrevTe => $composableBuilder(
    column: $table.abbrevTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tithiClass => $composableBuilder(
    column: $table.tithiClass,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TithisTableAnnotationComposer
    extends Composer<_$AppDatabase, $TithisTable> {
  $$TithisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get tithiIndex => $composableBuilder(
    column: $table.tithiIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paksha =>
      $composableBuilder(column: $table.paksha, builder: (column) => column);

  GeneratedColumn<int> get pakshaDay =>
      $composableBuilder(column: $table.pakshaDay, builder: (column) => column);

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get abbrevTe =>
      $composableBuilder(column: $table.abbrevTe, builder: (column) => column);

  GeneratedColumn<String> get tithiClass => $composableBuilder(
    column: $table.tithiClass,
    builder: (column) => column,
  );
}

class $$TithisTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TithisTable,
          Tithi,
          $$TithisTableFilterComposer,
          $$TithisTableOrderingComposer,
          $$TithisTableAnnotationComposer,
          $$TithisTableCreateCompanionBuilder,
          $$TithisTableUpdateCompanionBuilder,
          (Tithi, BaseReferences<_$AppDatabase, $TithisTable, Tithi>),
          Tithi,
          PrefetchHooks Function()
        > {
  $$TithisTableTableManager(_$AppDatabase db, $TithisTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TithisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TithisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TithisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> tithiIndex = const Value.absent(),
                Value<String> paksha = const Value.absent(),
                Value<int> pakshaDay = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> abbrevTe = const Value.absent(),
                Value<String> tithiClass = const Value.absent(),
              }) => TithisCompanion(
                tithiIndex: tithiIndex,
                paksha: paksha,
                pakshaDay: pakshaDay,
                nameTe: nameTe,
                nameEn: nameEn,
                abbrevTe: abbrevTe,
                tithiClass: tithiClass,
              ),
          createCompanionCallback:
              ({
                Value<int> tithiIndex = const Value.absent(),
                required String paksha,
                required int pakshaDay,
                required String nameTe,
                required String nameEn,
                required String abbrevTe,
                required String tithiClass,
              }) => TithisCompanion.insert(
                tithiIndex: tithiIndex,
                paksha: paksha,
                pakshaDay: pakshaDay,
                nameTe: nameTe,
                nameEn: nameEn,
                abbrevTe: abbrevTe,
                tithiClass: tithiClass,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TithisTable, Tithi>(table),
                  BaseReferences<_$AppDatabase, $TithisTable, Tithi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TithisTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TithisTable,
      Tithi,
      $$TithisTableFilterComposer,
      $$TithisTableOrderingComposer,
      $$TithisTableAnnotationComposer,
      $$TithisTableCreateCompanionBuilder,
      $$TithisTableUpdateCompanionBuilder,
      (Tithi, BaseReferences<_$AppDatabase, $TithisTable, Tithi>),
      Tithi,
      PrefetchHooks Function()
    >;
typedef $$NakshatrasTableCreateCompanionBuilder =
    NakshatrasCompanion Function({
      Value<int> nakshatraIndex,
      required String nameTe,
      required String nameEn,
      required double startDeg,
      required double endDeg,
      Value<double?> varjyamOffsetGhatis,
      Value<double?> varjyamSecondaryOffsetGhatis,
      Value<double?> amritaOffsetGhatis,
    });
typedef $$NakshatrasTableUpdateCompanionBuilder =
    NakshatrasCompanion Function({
      Value<int> nakshatraIndex,
      Value<String> nameTe,
      Value<String> nameEn,
      Value<double> startDeg,
      Value<double> endDeg,
      Value<double?> varjyamOffsetGhatis,
      Value<double?> varjyamSecondaryOffsetGhatis,
      Value<double?> amritaOffsetGhatis,
    });

class $$NakshatrasTableFilterComposer
    extends Composer<_$AppDatabase, $NakshatrasTable> {
  $$NakshatrasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get nakshatraIndex => $composableBuilder(
    column: $table.nakshatraIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startDeg => $composableBuilder(
    column: $table.startDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endDeg => $composableBuilder(
    column: $table.endDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get varjyamOffsetGhatis => $composableBuilder(
    column: $table.varjyamOffsetGhatis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get varjyamSecondaryOffsetGhatis => $composableBuilder(
    column: $table.varjyamSecondaryOffsetGhatis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amritaOffsetGhatis => $composableBuilder(
    column: $table.amritaOffsetGhatis,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NakshatrasTableOrderingComposer
    extends Composer<_$AppDatabase, $NakshatrasTable> {
  $$NakshatrasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get nakshatraIndex => $composableBuilder(
    column: $table.nakshatraIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startDeg => $composableBuilder(
    column: $table.startDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endDeg => $composableBuilder(
    column: $table.endDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get varjyamOffsetGhatis => $composableBuilder(
    column: $table.varjyamOffsetGhatis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get varjyamSecondaryOffsetGhatis =>
      $composableBuilder(
        column: $table.varjyamSecondaryOffsetGhatis,
        builder: (column) => ColumnOrderings(column),
      );

  ColumnOrderings<double> get amritaOffsetGhatis => $composableBuilder(
    column: $table.amritaOffsetGhatis,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NakshatrasTableAnnotationComposer
    extends Composer<_$AppDatabase, $NakshatrasTable> {
  $$NakshatrasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get nakshatraIndex => $composableBuilder(
    column: $table.nakshatraIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<double> get startDeg =>
      $composableBuilder(column: $table.startDeg, builder: (column) => column);

  GeneratedColumn<double> get endDeg =>
      $composableBuilder(column: $table.endDeg, builder: (column) => column);

  GeneratedColumn<double> get varjyamOffsetGhatis => $composableBuilder(
    column: $table.varjyamOffsetGhatis,
    builder: (column) => column,
  );

  GeneratedColumn<double> get varjyamSecondaryOffsetGhatis =>
      $composableBuilder(
        column: $table.varjyamSecondaryOffsetGhatis,
        builder: (column) => column,
      );

  GeneratedColumn<double> get amritaOffsetGhatis => $composableBuilder(
    column: $table.amritaOffsetGhatis,
    builder: (column) => column,
  );
}

class $$NakshatrasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NakshatrasTable,
          Nakshatra,
          $$NakshatrasTableFilterComposer,
          $$NakshatrasTableOrderingComposer,
          $$NakshatrasTableAnnotationComposer,
          $$NakshatrasTableCreateCompanionBuilder,
          $$NakshatrasTableUpdateCompanionBuilder,
          (
            Nakshatra,
            BaseReferences<_$AppDatabase, $NakshatrasTable, Nakshatra>,
          ),
          Nakshatra,
          PrefetchHooks Function()
        > {
  $$NakshatrasTableTableManager(_$AppDatabase db, $NakshatrasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NakshatrasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NakshatrasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NakshatrasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> nakshatraIndex = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<double> startDeg = const Value.absent(),
                Value<double> endDeg = const Value.absent(),
                Value<double?> varjyamOffsetGhatis = const Value.absent(),
                Value<double?> varjyamSecondaryOffsetGhatis =
                    const Value.absent(),
                Value<double?> amritaOffsetGhatis = const Value.absent(),
              }) => NakshatrasCompanion(
                nakshatraIndex: nakshatraIndex,
                nameTe: nameTe,
                nameEn: nameEn,
                startDeg: startDeg,
                endDeg: endDeg,
                varjyamOffsetGhatis: varjyamOffsetGhatis,
                varjyamSecondaryOffsetGhatis: varjyamSecondaryOffsetGhatis,
                amritaOffsetGhatis: amritaOffsetGhatis,
              ),
          createCompanionCallback:
              ({
                Value<int> nakshatraIndex = const Value.absent(),
                required String nameTe,
                required String nameEn,
                required double startDeg,
                required double endDeg,
                Value<double?> varjyamOffsetGhatis = const Value.absent(),
                Value<double?> varjyamSecondaryOffsetGhatis =
                    const Value.absent(),
                Value<double?> amritaOffsetGhatis = const Value.absent(),
              }) => NakshatrasCompanion.insert(
                nakshatraIndex: nakshatraIndex,
                nameTe: nameTe,
                nameEn: nameEn,
                startDeg: startDeg,
                endDeg: endDeg,
                varjyamOffsetGhatis: varjyamOffsetGhatis,
                varjyamSecondaryOffsetGhatis: varjyamSecondaryOffsetGhatis,
                amritaOffsetGhatis: amritaOffsetGhatis,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NakshatrasTable, Nakshatra>(table),
                  BaseReferences<_$AppDatabase, $NakshatrasTable, Nakshatra>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NakshatrasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NakshatrasTable,
      Nakshatra,
      $$NakshatrasTableFilterComposer,
      $$NakshatrasTableOrderingComposer,
      $$NakshatrasTableAnnotationComposer,
      $$NakshatrasTableCreateCompanionBuilder,
      $$NakshatrasTableUpdateCompanionBuilder,
      (Nakshatra, BaseReferences<_$AppDatabase, $NakshatrasTable, Nakshatra>),
      Nakshatra,
      PrefetchHooks Function()
    >;
typedef $$YogasTableCreateCompanionBuilder =
    YogasCompanion Function({
      Value<int> yogaIndex,
      required String nameTe,
      required String nameEn,
      required String auspiciousness,
    });
typedef $$YogasTableUpdateCompanionBuilder =
    YogasCompanion Function({
      Value<int> yogaIndex,
      Value<String> nameTe,
      Value<String> nameEn,
      Value<String> auspiciousness,
    });

class $$YogasTableFilterComposer extends Composer<_$AppDatabase, $YogasTable> {
  $$YogasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get yogaIndex => $composableBuilder(
    column: $table.yogaIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get auspiciousness => $composableBuilder(
    column: $table.auspiciousness,
    builder: (column) => ColumnFilters(column),
  );
}

class $$YogasTableOrderingComposer
    extends Composer<_$AppDatabase, $YogasTable> {
  $$YogasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get yogaIndex => $composableBuilder(
    column: $table.yogaIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get auspiciousness => $composableBuilder(
    column: $table.auspiciousness,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$YogasTableAnnotationComposer
    extends Composer<_$AppDatabase, $YogasTable> {
  $$YogasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get yogaIndex =>
      $composableBuilder(column: $table.yogaIndex, builder: (column) => column);

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get auspiciousness => $composableBuilder(
    column: $table.auspiciousness,
    builder: (column) => column,
  );
}

class $$YogasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $YogasTable,
          Yoga,
          $$YogasTableFilterComposer,
          $$YogasTableOrderingComposer,
          $$YogasTableAnnotationComposer,
          $$YogasTableCreateCompanionBuilder,
          $$YogasTableUpdateCompanionBuilder,
          (Yoga, BaseReferences<_$AppDatabase, $YogasTable, Yoga>),
          Yoga,
          PrefetchHooks Function()
        > {
  $$YogasTableTableManager(_$AppDatabase db, $YogasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$YogasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$YogasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$YogasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> yogaIndex = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> auspiciousness = const Value.absent(),
              }) => YogasCompanion(
                yogaIndex: yogaIndex,
                nameTe: nameTe,
                nameEn: nameEn,
                auspiciousness: auspiciousness,
              ),
          createCompanionCallback:
              ({
                Value<int> yogaIndex = const Value.absent(),
                required String nameTe,
                required String nameEn,
                required String auspiciousness,
              }) => YogasCompanion.insert(
                yogaIndex: yogaIndex,
                nameTe: nameTe,
                nameEn: nameEn,
                auspiciousness: auspiciousness,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$YogasTable, Yoga>(table),
                  BaseReferences<_$AppDatabase, $YogasTable, Yoga>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$YogasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $YogasTable,
      Yoga,
      $$YogasTableFilterComposer,
      $$YogasTableOrderingComposer,
      $$YogasTableAnnotationComposer,
      $$YogasTableCreateCompanionBuilder,
      $$YogasTableUpdateCompanionBuilder,
      (Yoga, BaseReferences<_$AppDatabase, $YogasTable, Yoga>),
      Yoga,
      PrefetchHooks Function()
    >;
typedef $$KaranasTableCreateCompanionBuilder =
    KaranasCompanion Function({
      Value<int> karanaIndex,
      required String karanaKind,
      Value<int?> charaCycleOrder,
      required String nameTe,
      required String nameEn,
    });
typedef $$KaranasTableUpdateCompanionBuilder =
    KaranasCompanion Function({
      Value<int> karanaIndex,
      Value<String> karanaKind,
      Value<int?> charaCycleOrder,
      Value<String> nameTe,
      Value<String> nameEn,
    });

class $$KaranasTableFilterComposer
    extends Composer<_$AppDatabase, $KaranasTable> {
  $$KaranasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get karanaIndex => $composableBuilder(
    column: $table.karanaIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get karanaKind => $composableBuilder(
    column: $table.karanaKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get charaCycleOrder => $composableBuilder(
    column: $table.charaCycleOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KaranasTableOrderingComposer
    extends Composer<_$AppDatabase, $KaranasTable> {
  $$KaranasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get karanaIndex => $composableBuilder(
    column: $table.karanaIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get karanaKind => $composableBuilder(
    column: $table.karanaKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get charaCycleOrder => $composableBuilder(
    column: $table.charaCycleOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KaranasTableAnnotationComposer
    extends Composer<_$AppDatabase, $KaranasTable> {
  $$KaranasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get karanaIndex => $composableBuilder(
    column: $table.karanaIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get karanaKind => $composableBuilder(
    column: $table.karanaKind,
    builder: (column) => column,
  );

  GeneratedColumn<int> get charaCycleOrder => $composableBuilder(
    column: $table.charaCycleOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);
}

class $$KaranasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KaranasTable,
          Karana,
          $$KaranasTableFilterComposer,
          $$KaranasTableOrderingComposer,
          $$KaranasTableAnnotationComposer,
          $$KaranasTableCreateCompanionBuilder,
          $$KaranasTableUpdateCompanionBuilder,
          (Karana, BaseReferences<_$AppDatabase, $KaranasTable, Karana>),
          Karana,
          PrefetchHooks Function()
        > {
  $$KaranasTableTableManager(_$AppDatabase db, $KaranasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KaranasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KaranasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KaranasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> karanaIndex = const Value.absent(),
                Value<String> karanaKind = const Value.absent(),
                Value<int?> charaCycleOrder = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
              }) => KaranasCompanion(
                karanaIndex: karanaIndex,
                karanaKind: karanaKind,
                charaCycleOrder: charaCycleOrder,
                nameTe: nameTe,
                nameEn: nameEn,
              ),
          createCompanionCallback:
              ({
                Value<int> karanaIndex = const Value.absent(),
                required String karanaKind,
                Value<int?> charaCycleOrder = const Value.absent(),
                required String nameTe,
                required String nameEn,
              }) => KaranasCompanion.insert(
                karanaIndex: karanaIndex,
                karanaKind: karanaKind,
                charaCycleOrder: charaCycleOrder,
                nameTe: nameTe,
                nameEn: nameEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KaranasTable, Karana>(table),
                  BaseReferences<_$AppDatabase, $KaranasTable, Karana>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KaranasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KaranasTable,
      Karana,
      $$KaranasTableFilterComposer,
      $$KaranasTableOrderingComposer,
      $$KaranasTableAnnotationComposer,
      $$KaranasTableCreateCompanionBuilder,
      $$KaranasTableUpdateCompanionBuilder,
      (Karana, BaseReferences<_$AppDatabase, $KaranasTable, Karana>),
      Karana,
      PrefetchHooks Function()
    >;
typedef $$VaaramsTableCreateCompanionBuilder =
    VaaramsCompanion Function({
      Value<int> weekdayIso,
      required String nameTe,
      required String sanskritNameTe,
      required String nameEn,
      required String abbrevTe,
      required int rahuOctant,
      required int yamaOctant,
      required int gulikaOctant,
      Value<String?> durmuhurthamSlotsJson,
    });
typedef $$VaaramsTableUpdateCompanionBuilder =
    VaaramsCompanion Function({
      Value<int> weekdayIso,
      Value<String> nameTe,
      Value<String> sanskritNameTe,
      Value<String> nameEn,
      Value<String> abbrevTe,
      Value<int> rahuOctant,
      Value<int> yamaOctant,
      Value<int> gulikaOctant,
      Value<String?> durmuhurthamSlotsJson,
    });

class $$VaaramsTableFilterComposer
    extends Composer<_$AppDatabase, $VaaramsTable> {
  $$VaaramsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get weekdayIso => $composableBuilder(
    column: $table.weekdayIso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sanskritNameTe => $composableBuilder(
    column: $table.sanskritNameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get abbrevTe => $composableBuilder(
    column: $table.abbrevTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rahuOctant => $composableBuilder(
    column: $table.rahuOctant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get yamaOctant => $composableBuilder(
    column: $table.yamaOctant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gulikaOctant => $composableBuilder(
    column: $table.gulikaOctant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get durmuhurthamSlotsJson => $composableBuilder(
    column: $table.durmuhurthamSlotsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VaaramsTableOrderingComposer
    extends Composer<_$AppDatabase, $VaaramsTable> {
  $$VaaramsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get weekdayIso => $composableBuilder(
    column: $table.weekdayIso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sanskritNameTe => $composableBuilder(
    column: $table.sanskritNameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get abbrevTe => $composableBuilder(
    column: $table.abbrevTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rahuOctant => $composableBuilder(
    column: $table.rahuOctant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get yamaOctant => $composableBuilder(
    column: $table.yamaOctant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gulikaOctant => $composableBuilder(
    column: $table.gulikaOctant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get durmuhurthamSlotsJson => $composableBuilder(
    column: $table.durmuhurthamSlotsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VaaramsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VaaramsTable> {
  $$VaaramsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get weekdayIso => $composableBuilder(
    column: $table.weekdayIso,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get sanskritNameTe => $composableBuilder(
    column: $table.sanskritNameTe,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get abbrevTe =>
      $composableBuilder(column: $table.abbrevTe, builder: (column) => column);

  GeneratedColumn<int> get rahuOctant => $composableBuilder(
    column: $table.rahuOctant,
    builder: (column) => column,
  );

  GeneratedColumn<int> get yamaOctant => $composableBuilder(
    column: $table.yamaOctant,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gulikaOctant => $composableBuilder(
    column: $table.gulikaOctant,
    builder: (column) => column,
  );

  GeneratedColumn<String> get durmuhurthamSlotsJson => $composableBuilder(
    column: $table.durmuhurthamSlotsJson,
    builder: (column) => column,
  );
}

class $$VaaramsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VaaramsTable,
          Vaaram,
          $$VaaramsTableFilterComposer,
          $$VaaramsTableOrderingComposer,
          $$VaaramsTableAnnotationComposer,
          $$VaaramsTableCreateCompanionBuilder,
          $$VaaramsTableUpdateCompanionBuilder,
          (Vaaram, BaseReferences<_$AppDatabase, $VaaramsTable, Vaaram>),
          Vaaram,
          PrefetchHooks Function()
        > {
  $$VaaramsTableTableManager(_$AppDatabase db, $VaaramsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VaaramsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VaaramsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VaaramsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> weekdayIso = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> sanskritNameTe = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> abbrevTe = const Value.absent(),
                Value<int> rahuOctant = const Value.absent(),
                Value<int> yamaOctant = const Value.absent(),
                Value<int> gulikaOctant = const Value.absent(),
                Value<String?> durmuhurthamSlotsJson = const Value.absent(),
              }) => VaaramsCompanion(
                weekdayIso: weekdayIso,
                nameTe: nameTe,
                sanskritNameTe: sanskritNameTe,
                nameEn: nameEn,
                abbrevTe: abbrevTe,
                rahuOctant: rahuOctant,
                yamaOctant: yamaOctant,
                gulikaOctant: gulikaOctant,
                durmuhurthamSlotsJson: durmuhurthamSlotsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> weekdayIso = const Value.absent(),
                required String nameTe,
                required String sanskritNameTe,
                required String nameEn,
                required String abbrevTe,
                required int rahuOctant,
                required int yamaOctant,
                required int gulikaOctant,
                Value<String?> durmuhurthamSlotsJson = const Value.absent(),
              }) => VaaramsCompanion.insert(
                weekdayIso: weekdayIso,
                nameTe: nameTe,
                sanskritNameTe: sanskritNameTe,
                nameEn: nameEn,
                abbrevTe: abbrevTe,
                rahuOctant: rahuOctant,
                yamaOctant: yamaOctant,
                gulikaOctant: gulikaOctant,
                durmuhurthamSlotsJson: durmuhurthamSlotsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VaaramsTable, Vaaram>(table),
                  BaseReferences<_$AppDatabase, $VaaramsTable, Vaaram>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VaaramsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VaaramsTable,
      Vaaram,
      $$VaaramsTableFilterComposer,
      $$VaaramsTableOrderingComposer,
      $$VaaramsTableAnnotationComposer,
      $$VaaramsTableCreateCompanionBuilder,
      $$VaaramsTableUpdateCompanionBuilder,
      (Vaaram, BaseReferences<_$AppDatabase, $VaaramsTable, Vaaram>),
      Vaaram,
      PrefetchHooks Function()
    >;
typedef $$RashisTableCreateCompanionBuilder =
    RashisCompanion Function({
      Value<int> rashiIndex,
      required String nameTe,
      required String nameEn,
      required String sankramanaNameTe,
      required String sankramanaNameEn,
      required double startDeg,
      required double endDeg,
    });
typedef $$RashisTableUpdateCompanionBuilder =
    RashisCompanion Function({
      Value<int> rashiIndex,
      Value<String> nameTe,
      Value<String> nameEn,
      Value<String> sankramanaNameTe,
      Value<String> sankramanaNameEn,
      Value<double> startDeg,
      Value<double> endDeg,
    });

class $$RashisTableFilterComposer
    extends Composer<_$AppDatabase, $RashisTable> {
  $$RashisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get rashiIndex => $composableBuilder(
    column: $table.rashiIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sankramanaNameTe => $composableBuilder(
    column: $table.sankramanaNameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sankramanaNameEn => $composableBuilder(
    column: $table.sankramanaNameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startDeg => $composableBuilder(
    column: $table.startDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endDeg => $composableBuilder(
    column: $table.endDeg,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RashisTableOrderingComposer
    extends Composer<_$AppDatabase, $RashisTable> {
  $$RashisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get rashiIndex => $composableBuilder(
    column: $table.rashiIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sankramanaNameTe => $composableBuilder(
    column: $table.sankramanaNameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sankramanaNameEn => $composableBuilder(
    column: $table.sankramanaNameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startDeg => $composableBuilder(
    column: $table.startDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endDeg => $composableBuilder(
    column: $table.endDeg,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RashisTableAnnotationComposer
    extends Composer<_$AppDatabase, $RashisTable> {
  $$RashisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get rashiIndex => $composableBuilder(
    column: $table.rashiIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get sankramanaNameTe => $composableBuilder(
    column: $table.sankramanaNameTe,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sankramanaNameEn => $composableBuilder(
    column: $table.sankramanaNameEn,
    builder: (column) => column,
  );

  GeneratedColumn<double> get startDeg =>
      $composableBuilder(column: $table.startDeg, builder: (column) => column);

  GeneratedColumn<double> get endDeg =>
      $composableBuilder(column: $table.endDeg, builder: (column) => column);
}

class $$RashisTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RashisTable,
          Rashi,
          $$RashisTableFilterComposer,
          $$RashisTableOrderingComposer,
          $$RashisTableAnnotationComposer,
          $$RashisTableCreateCompanionBuilder,
          $$RashisTableUpdateCompanionBuilder,
          (Rashi, BaseReferences<_$AppDatabase, $RashisTable, Rashi>),
          Rashi,
          PrefetchHooks Function()
        > {
  $$RashisTableTableManager(_$AppDatabase db, $RashisTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RashisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RashisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RashisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> rashiIndex = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> sankramanaNameTe = const Value.absent(),
                Value<String> sankramanaNameEn = const Value.absent(),
                Value<double> startDeg = const Value.absent(),
                Value<double> endDeg = const Value.absent(),
              }) => RashisCompanion(
                rashiIndex: rashiIndex,
                nameTe: nameTe,
                nameEn: nameEn,
                sankramanaNameTe: sankramanaNameTe,
                sankramanaNameEn: sankramanaNameEn,
                startDeg: startDeg,
                endDeg: endDeg,
              ),
          createCompanionCallback:
              ({
                Value<int> rashiIndex = const Value.absent(),
                required String nameTe,
                required String nameEn,
                required String sankramanaNameTe,
                required String sankramanaNameEn,
                required double startDeg,
                required double endDeg,
              }) => RashisCompanion.insert(
                rashiIndex: rashiIndex,
                nameTe: nameTe,
                nameEn: nameEn,
                sankramanaNameTe: sankramanaNameTe,
                sankramanaNameEn: sankramanaNameEn,
                startDeg: startDeg,
                endDeg: endDeg,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RashisTable, Rashi>(table),
                  BaseReferences<_$AppDatabase, $RashisTable, Rashi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RashisTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RashisTable,
      Rashi,
      $$RashisTableFilterComposer,
      $$RashisTableOrderingComposer,
      $$RashisTableAnnotationComposer,
      $$RashisTableCreateCompanionBuilder,
      $$RashisTableUpdateCompanionBuilder,
      (Rashi, BaseReferences<_$AppDatabase, $RashisTable, Rashi>),
      Rashi,
      PrefetchHooks Function()
    >;
typedef $$FestivalDefinitionsTableCreateCompanionBuilder =
    FestivalDefinitionsCompanion Function({
      required String festivalCode,
      required String nameTe,
      required String nameEn,
      required String shortDescTe,
      required String shortDescEn,
      required String category,
      required String regionalApplicability,
      Value<bool> isMajor,
      Value<int> rowid,
    });
typedef $$FestivalDefinitionsTableUpdateCompanionBuilder =
    FestivalDefinitionsCompanion Function({
      Value<String> festivalCode,
      Value<String> nameTe,
      Value<String> nameEn,
      Value<String> shortDescTe,
      Value<String> shortDescEn,
      Value<String> category,
      Value<String> regionalApplicability,
      Value<bool> isMajor,
      Value<int> rowid,
    });

final class $$FestivalDefinitionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FestivalDefinitionsTable,
          FestivalDefinition
        > {
  $$FestivalDefinitionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $FestivalCalculationRulesTable,
    List<FestivalCalculationRule>
  >
  _festivalCalculationRulesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.festivalCalculationRules,
    aliasName:
        'festival_definitions__festival_code__festival_calculation_rules__festival_code',
  );

  $$FestivalCalculationRulesTableProcessedTableManager
  get festivalCalculationRulesRefs {
    final manager =
        $$FestivalCalculationRulesTableTableManager(
          $_db,
          $_db.festivalCalculationRules,
        ).filter(
          (f) => f.festivalCode.festivalCode.sqlEquals(
            $_itemColumn<String>('festival_code')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _festivalCalculationRulesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FestivalDefinitionsTableFilterComposer
    extends Composer<_$AppDatabase, $FestivalDefinitionsTable> {
  $$FestivalDefinitionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get festivalCode => $composableBuilder(
    column: $table.festivalCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortDescTe => $composableBuilder(
    column: $table.shortDescTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortDescEn => $composableBuilder(
    column: $table.shortDescEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get regionalApplicability => $composableBuilder(
    column: $table.regionalApplicability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMajor => $composableBuilder(
    column: $table.isMajor,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> festivalCalculationRulesRefs(
    Expression<bool> Function($$FestivalCalculationRulesTableFilterComposer f)
    f,
  ) {
    final $$FestivalCalculationRulesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.festivalCode,
          referencedTable: $db.festivalCalculationRules,
          getReferencedColumn: (t) => t.festivalCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FestivalCalculationRulesTableFilterComposer(
                $db: $db,
                $table: $db.festivalCalculationRules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$FestivalDefinitionsTableOrderingComposer
    extends Composer<_$AppDatabase, $FestivalDefinitionsTable> {
  $$FestivalDefinitionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get festivalCode => $composableBuilder(
    column: $table.festivalCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortDescTe => $composableBuilder(
    column: $table.shortDescTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortDescEn => $composableBuilder(
    column: $table.shortDescEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get regionalApplicability => $composableBuilder(
    column: $table.regionalApplicability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMajor => $composableBuilder(
    column: $table.isMajor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FestivalDefinitionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FestivalDefinitionsTable> {
  $$FestivalDefinitionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get festivalCode => $composableBuilder(
    column: $table.festivalCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get shortDescTe => $composableBuilder(
    column: $table.shortDescTe,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shortDescEn => $composableBuilder(
    column: $table.shortDescEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get regionalApplicability => $composableBuilder(
    column: $table.regionalApplicability,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMajor =>
      $composableBuilder(column: $table.isMajor, builder: (column) => column);

  Expression<T> festivalCalculationRulesRefs<T extends Object>(
    Expression<T> Function($$FestivalCalculationRulesTableAnnotationComposer a)
    f,
  ) {
    final $$FestivalCalculationRulesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.festivalCode,
          referencedTable: $db.festivalCalculationRules,
          getReferencedColumn: (t) => t.festivalCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FestivalCalculationRulesTableAnnotationComposer(
                $db: $db,
                $table: $db.festivalCalculationRules,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$FestivalDefinitionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FestivalDefinitionsTable,
          FestivalDefinition,
          $$FestivalDefinitionsTableFilterComposer,
          $$FestivalDefinitionsTableOrderingComposer,
          $$FestivalDefinitionsTableAnnotationComposer,
          $$FestivalDefinitionsTableCreateCompanionBuilder,
          $$FestivalDefinitionsTableUpdateCompanionBuilder,
          (FestivalDefinition, $$FestivalDefinitionsTableReferences),
          FestivalDefinition,
          PrefetchHooks Function({bool festivalCalculationRulesRefs})
        > {
  $$FestivalDefinitionsTableTableManager(
    _$AppDatabase db,
    $FestivalDefinitionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FestivalDefinitionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FestivalDefinitionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FestivalDefinitionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> festivalCode = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> shortDescTe = const Value.absent(),
                Value<String> shortDescEn = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> regionalApplicability = const Value.absent(),
                Value<bool> isMajor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FestivalDefinitionsCompanion(
                festivalCode: festivalCode,
                nameTe: nameTe,
                nameEn: nameEn,
                shortDescTe: shortDescTe,
                shortDescEn: shortDescEn,
                category: category,
                regionalApplicability: regionalApplicability,
                isMajor: isMajor,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String festivalCode,
                required String nameTe,
                required String nameEn,
                required String shortDescTe,
                required String shortDescEn,
                required String category,
                required String regionalApplicability,
                Value<bool> isMajor = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FestivalDefinitionsCompanion.insert(
                festivalCode: festivalCode,
                nameTe: nameTe,
                nameEn: nameEn,
                shortDescTe: shortDescTe,
                shortDescEn: shortDescEn,
                category: category,
                regionalApplicability: regionalApplicability,
                isMajor: isMajor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FestivalDefinitionsTable, FestivalDefinition>(
                    table,
                  ),
                  $$FestivalDefinitionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({festivalCalculationRulesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (festivalCalculationRulesRefs) db.festivalCalculationRules,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (festivalCalculationRulesRefs)
                    await $_getPrefetchedDataByColumns<
                      FestivalDefinition,
                      $FestivalDefinitionsTable,
                      FestivalCalculationRule,
                      $FestivalCalculationRulesTable
                    >(
                      currentTable: table,
                      referencedTable: $$FestivalDefinitionsTableReferences
                          ._festivalCalculationRulesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$FestivalDefinitionsTableReferences(
                            db,
                            table,
                            p0,
                          ).festivalCalculationRulesRefs,
                      currentColumn: 'festival_code',
                      referencedColumn: 'festival_code',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$FestivalDefinitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FestivalDefinitionsTable,
      FestivalDefinition,
      $$FestivalDefinitionsTableFilterComposer,
      $$FestivalDefinitionsTableOrderingComposer,
      $$FestivalDefinitionsTableAnnotationComposer,
      $$FestivalDefinitionsTableCreateCompanionBuilder,
      $$FestivalDefinitionsTableUpdateCompanionBuilder,
      (FestivalDefinition, $$FestivalDefinitionsTableReferences),
      FestivalDefinition,
      PrefetchHooks Function({bool festivalCalculationRulesRefs})
    >;
typedef $$FestivalCalculationRulesTableCreateCompanionBuilder =
    FestivalCalculationRulesCompanion Function({
      Value<int> ruleId,
      required String festivalCode,
      Value<String> calendarConvention,
      Value<String> festivalTradition,
      required String ruleType,
      Value<int?> targetMonthIndex,
      Value<int?> targetTithiIndex,
      Value<String?> kalaVyapti,
      Value<String> adhikaMasamPolicy,
      Value<String?> extraParamsJson,
    });
typedef $$FestivalCalculationRulesTableUpdateCompanionBuilder =
    FestivalCalculationRulesCompanion Function({
      Value<int> ruleId,
      Value<String> festivalCode,
      Value<String> calendarConvention,
      Value<String> festivalTradition,
      Value<String> ruleType,
      Value<int?> targetMonthIndex,
      Value<int?> targetTithiIndex,
      Value<String?> kalaVyapti,
      Value<String> adhikaMasamPolicy,
      Value<String?> extraParamsJson,
    });

final class $$FestivalCalculationRulesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FestivalCalculationRulesTable,
          FestivalCalculationRule
        > {
  $$FestivalCalculationRulesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FestivalDefinitionsTable _festivalCodeTable(
    _$AppDatabase db,
  ) => db.festivalDefinitions.createAlias(
    'festival_calculation_rules__festival_code__festival_definitions__festival_code',
  );

  $$FestivalDefinitionsTableProcessedTableManager get festivalCode {
    final $_column = $_itemColumn<String>('festival_code')!;

    final manager = $$FestivalDefinitionsTableTableManager(
      $_db,
      $_db.festivalDefinitions,
    ).filter((f) => f.festivalCode.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_festivalCodeTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FestivalCalculationRulesTableFilterComposer
    extends Composer<_$AppDatabase, $FestivalCalculationRulesTable> {
  $$FestivalCalculationRulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get ruleId => $composableBuilder(
    column: $table.ruleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calendarConvention => $composableBuilder(
    column: $table.calendarConvention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get festivalTradition => $composableBuilder(
    column: $table.festivalTradition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleType => $composableBuilder(
    column: $table.ruleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetMonthIndex => $composableBuilder(
    column: $table.targetMonthIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetTithiIndex => $composableBuilder(
    column: $table.targetTithiIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kalaVyapti => $composableBuilder(
    column: $table.kalaVyapti,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get adhikaMasamPolicy => $composableBuilder(
    column: $table.adhikaMasamPolicy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extraParamsJson => $composableBuilder(
    column: $table.extraParamsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$FestivalDefinitionsTableFilterComposer get festivalCode {
    final $$FestivalDefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.festivalCode,
      referencedTable: $db.festivalDefinitions,
      getReferencedColumn: (t) => t.festivalCode,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FestivalDefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.festivalDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FestivalCalculationRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $FestivalCalculationRulesTable> {
  $$FestivalCalculationRulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get ruleId => $composableBuilder(
    column: $table.ruleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calendarConvention => $composableBuilder(
    column: $table.calendarConvention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get festivalTradition => $composableBuilder(
    column: $table.festivalTradition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleType => $composableBuilder(
    column: $table.ruleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetMonthIndex => $composableBuilder(
    column: $table.targetMonthIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetTithiIndex => $composableBuilder(
    column: $table.targetTithiIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kalaVyapti => $composableBuilder(
    column: $table.kalaVyapti,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get adhikaMasamPolicy => $composableBuilder(
    column: $table.adhikaMasamPolicy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extraParamsJson => $composableBuilder(
    column: $table.extraParamsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$FestivalDefinitionsTableOrderingComposer get festivalCode {
    final $$FestivalDefinitionsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.festivalCode,
          referencedTable: $db.festivalDefinitions,
          getReferencedColumn: (t) => t.festivalCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FestivalDefinitionsTableOrderingComposer(
                $db: $db,
                $table: $db.festivalDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$FestivalCalculationRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FestivalCalculationRulesTable> {
  $$FestivalCalculationRulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ruleId =>
      $composableBuilder(column: $table.ruleId, builder: (column) => column);

  GeneratedColumn<String> get calendarConvention => $composableBuilder(
    column: $table.calendarConvention,
    builder: (column) => column,
  );

  GeneratedColumn<String> get festivalTradition => $composableBuilder(
    column: $table.festivalTradition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruleType =>
      $composableBuilder(column: $table.ruleType, builder: (column) => column);

  GeneratedColumn<int> get targetMonthIndex => $composableBuilder(
    column: $table.targetMonthIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetTithiIndex => $composableBuilder(
    column: $table.targetTithiIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kalaVyapti => $composableBuilder(
    column: $table.kalaVyapti,
    builder: (column) => column,
  );

  GeneratedColumn<String> get adhikaMasamPolicy => $composableBuilder(
    column: $table.adhikaMasamPolicy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extraParamsJson => $composableBuilder(
    column: $table.extraParamsJson,
    builder: (column) => column,
  );

  $$FestivalDefinitionsTableAnnotationComposer get festivalCode {
    final $$FestivalDefinitionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.festivalCode,
          referencedTable: $db.festivalDefinitions,
          getReferencedColumn: (t) => t.festivalCode,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FestivalDefinitionsTableAnnotationComposer(
                $db: $db,
                $table: $db.festivalDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$FestivalCalculationRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FestivalCalculationRulesTable,
          FestivalCalculationRule,
          $$FestivalCalculationRulesTableFilterComposer,
          $$FestivalCalculationRulesTableOrderingComposer,
          $$FestivalCalculationRulesTableAnnotationComposer,
          $$FestivalCalculationRulesTableCreateCompanionBuilder,
          $$FestivalCalculationRulesTableUpdateCompanionBuilder,
          (FestivalCalculationRule, $$FestivalCalculationRulesTableReferences),
          FestivalCalculationRule,
          PrefetchHooks Function({bool festivalCode})
        > {
  $$FestivalCalculationRulesTableTableManager(
    _$AppDatabase db,
    $FestivalCalculationRulesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FestivalCalculationRulesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$FestivalCalculationRulesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FestivalCalculationRulesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> ruleId = const Value.absent(),
                Value<String> festivalCode = const Value.absent(),
                Value<String> calendarConvention = const Value.absent(),
                Value<String> festivalTradition = const Value.absent(),
                Value<String> ruleType = const Value.absent(),
                Value<int?> targetMonthIndex = const Value.absent(),
                Value<int?> targetTithiIndex = const Value.absent(),
                Value<String?> kalaVyapti = const Value.absent(),
                Value<String> adhikaMasamPolicy = const Value.absent(),
                Value<String?> extraParamsJson = const Value.absent(),
              }) => FestivalCalculationRulesCompanion(
                ruleId: ruleId,
                festivalCode: festivalCode,
                calendarConvention: calendarConvention,
                festivalTradition: festivalTradition,
                ruleType: ruleType,
                targetMonthIndex: targetMonthIndex,
                targetTithiIndex: targetTithiIndex,
                kalaVyapti: kalaVyapti,
                adhikaMasamPolicy: adhikaMasamPolicy,
                extraParamsJson: extraParamsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> ruleId = const Value.absent(),
                required String festivalCode,
                Value<String> calendarConvention = const Value.absent(),
                Value<String> festivalTradition = const Value.absent(),
                required String ruleType,
                Value<int?> targetMonthIndex = const Value.absent(),
                Value<int?> targetTithiIndex = const Value.absent(),
                Value<String?> kalaVyapti = const Value.absent(),
                Value<String> adhikaMasamPolicy = const Value.absent(),
                Value<String?> extraParamsJson = const Value.absent(),
              }) => FestivalCalculationRulesCompanion.insert(
                ruleId: ruleId,
                festivalCode: festivalCode,
                calendarConvention: calendarConvention,
                festivalTradition: festivalTradition,
                ruleType: ruleType,
                targetMonthIndex: targetMonthIndex,
                targetTithiIndex: targetTithiIndex,
                kalaVyapti: kalaVyapti,
                adhikaMasamPolicy: adhikaMasamPolicy,
                extraParamsJson: extraParamsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $FestivalCalculationRulesTable,
                    FestivalCalculationRule
                  >(table),
                  $$FestivalCalculationRulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({festivalCode = false}) {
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
                    if (festivalCode) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.festivalCode,
                                referencedTable:
                                    $$FestivalCalculationRulesTableReferences
                                        ._festivalCodeTable(db),
                                referencedColumn:
                                    $$FestivalCalculationRulesTableReferences
                                        ._festivalCodeTable(db)
                                        .festivalCode,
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

typedef $$FestivalCalculationRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FestivalCalculationRulesTable,
      FestivalCalculationRule,
      $$FestivalCalculationRulesTableFilterComposer,
      $$FestivalCalculationRulesTableOrderingComposer,
      $$FestivalCalculationRulesTableAnnotationComposer,
      $$FestivalCalculationRulesTableCreateCompanionBuilder,
      $$FestivalCalculationRulesTableUpdateCompanionBuilder,
      (FestivalCalculationRule, $$FestivalCalculationRulesTableReferences),
      FestivalCalculationRule,
      PrefetchHooks Function({bool festivalCode})
    >;
typedef $$LocationsTableCreateCompanionBuilder =
    LocationsCompanion Function({
      Value<int> locationId,
      required String cityNameEn,
      required String cityNameTe,
      required String stateRegionEn,
      required String stateRegionTe,
      required String countryCode,
      required double latitude,
      required double longitude,
      Value<double> elevationM,
      required String timezoneId,
      Value<bool> isBuiltin,
      Value<bool> isFavorite,
      required int createdAtUtcMs,
    });
typedef $$LocationsTableUpdateCompanionBuilder =
    LocationsCompanion Function({
      Value<int> locationId,
      Value<String> cityNameEn,
      Value<String> cityNameTe,
      Value<String> stateRegionEn,
      Value<String> stateRegionTe,
      Value<String> countryCode,
      Value<double> latitude,
      Value<double> longitude,
      Value<double> elevationM,
      Value<String> timezoneId,
      Value<bool> isBuiltin,
      Value<bool> isFavorite,
      Value<int> createdAtUtcMs,
    });

final class $$LocationsTableReferences
    extends BaseReferences<_$AppDatabase, $LocationsTable, Location> {
  $$LocationsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $CalculationProfilesTable,
    List<CalculationProfile>
  >
  _calculationProfilesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.calculationProfiles,
        aliasName: 'locations__location_id__calculation_profiles__location_id',
      );

  $$CalculationProfilesTableProcessedTableManager get calculationProfilesRefs {
    final manager =
        $$CalculationProfilesTableTableManager(
          $_db,
          $_db.calculationProfiles,
        ).filter(
          (f) => f.locationId.locationId.sqlEquals(
            $_itemColumn<int>('location_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _calculationProfilesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UserPreferencesTable, List<UserPreference>>
  _userPreferencesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.userPreferences,
    aliasName: 'locations__location_id__user_preferences__active_location_id',
  );

  $$UserPreferencesTableProcessedTableManager get userPreferencesRefs {
    final manager =
        $$UserPreferencesTableTableManager($_db, $_db.userPreferences).filter(
          (f) => f.activeLocationId.locationId.sqlEquals(
            $_itemColumn<int>('location_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _userPreferencesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocationsTableFilterComposer
    extends Composer<_$AppDatabase, $LocationsTable> {
  $$LocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cityNameEn => $composableBuilder(
    column: $table.cityNameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cityNameTe => $composableBuilder(
    column: $table.cityNameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateRegionEn => $composableBuilder(
    column: $table.stateRegionEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateRegionTe => $composableBuilder(
    column: $table.stateRegionTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elevationM => $composableBuilder(
    column: $table.elevationM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBuiltin => $composableBuilder(
    column: $table.isBuiltin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> calculationProfilesRefs(
    Expression<bool> Function($$CalculationProfilesTableFilterComposer f) f,
  ) {
    final $$CalculationProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.calculationProfiles,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalculationProfilesTableFilterComposer(
            $db: $db,
            $table: $db.calculationProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> userPreferencesRefs(
    Expression<bool> Function($$UserPreferencesTableFilterComposer f) f,
  ) {
    final $$UserPreferencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.userPreferences,
      getReferencedColumn: (t) => t.activeLocationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserPreferencesTableFilterComposer(
            $db: $db,
            $table: $db.userPreferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocationsTable> {
  $$LocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cityNameEn => $composableBuilder(
    column: $table.cityNameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cityNameTe => $composableBuilder(
    column: $table.cityNameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateRegionEn => $composableBuilder(
    column: $table.stateRegionEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateRegionTe => $composableBuilder(
    column: $table.stateRegionTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevationM => $composableBuilder(
    column: $table.elevationM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBuiltin => $composableBuilder(
    column: $table.isBuiltin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocationsTable> {
  $$LocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cityNameEn => $composableBuilder(
    column: $table.cityNameEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cityNameTe => $composableBuilder(
    column: $table.cityNameTe,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stateRegionEn => $composableBuilder(
    column: $table.stateRegionEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stateRegionTe => $composableBuilder(
    column: $table.stateRegionTe,
    builder: (column) => column,
  );

  GeneratedColumn<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get elevationM => $composableBuilder(
    column: $table.elevationM,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBuiltin =>
      $composableBuilder(column: $table.isBuiltin, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => column,
  );

  Expression<T> calculationProfilesRefs<T extends Object>(
    Expression<T> Function($$CalculationProfilesTableAnnotationComposer a) f,
  ) {
    final $$CalculationProfilesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.locationId,
          referencedTable: $db.calculationProfiles,
          getReferencedColumn: (t) => t.locationId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CalculationProfilesTableAnnotationComposer(
                $db: $db,
                $table: $db.calculationProfiles,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> userPreferencesRefs<T extends Object>(
    Expression<T> Function($$UserPreferencesTableAnnotationComposer a) f,
  ) {
    final $$UserPreferencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.userPreferences,
      getReferencedColumn: (t) => t.activeLocationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserPreferencesTableAnnotationComposer(
            $db: $db,
            $table: $db.userPreferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocationsTable,
          Location,
          $$LocationsTableFilterComposer,
          $$LocationsTableOrderingComposer,
          $$LocationsTableAnnotationComposer,
          $$LocationsTableCreateCompanionBuilder,
          $$LocationsTableUpdateCompanionBuilder,
          (Location, $$LocationsTableReferences),
          Location,
          PrefetchHooks Function({
            bool calculationProfilesRefs,
            bool userPreferencesRefs,
          })
        > {
  $$LocationsTableTableManager(_$AppDatabase db, $LocationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> locationId = const Value.absent(),
                Value<String> cityNameEn = const Value.absent(),
                Value<String> cityNameTe = const Value.absent(),
                Value<String> stateRegionEn = const Value.absent(),
                Value<String> stateRegionTe = const Value.absent(),
                Value<String> countryCode = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> elevationM = const Value.absent(),
                Value<String> timezoneId = const Value.absent(),
                Value<bool> isBuiltin = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<int> createdAtUtcMs = const Value.absent(),
              }) => LocationsCompanion(
                locationId: locationId,
                cityNameEn: cityNameEn,
                cityNameTe: cityNameTe,
                stateRegionEn: stateRegionEn,
                stateRegionTe: stateRegionTe,
                countryCode: countryCode,
                latitude: latitude,
                longitude: longitude,
                elevationM: elevationM,
                timezoneId: timezoneId,
                isBuiltin: isBuiltin,
                isFavorite: isFavorite,
                createdAtUtcMs: createdAtUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> locationId = const Value.absent(),
                required String cityNameEn,
                required String cityNameTe,
                required String stateRegionEn,
                required String stateRegionTe,
                required String countryCode,
                required double latitude,
                required double longitude,
                Value<double> elevationM = const Value.absent(),
                required String timezoneId,
                Value<bool> isBuiltin = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                required int createdAtUtcMs,
              }) => LocationsCompanion.insert(
                locationId: locationId,
                cityNameEn: cityNameEn,
                cityNameTe: cityNameTe,
                stateRegionEn: stateRegionEn,
                stateRegionTe: stateRegionTe,
                countryCode: countryCode,
                latitude: latitude,
                longitude: longitude,
                elevationM: elevationM,
                timezoneId: timezoneId,
                isBuiltin: isBuiltin,
                isFavorite: isFavorite,
                createdAtUtcMs: createdAtUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocationsTable, Location>(table),
                  $$LocationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({calculationProfilesRefs = false, userPreferencesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (calculationProfilesRefs) db.calculationProfiles,
                    if (userPreferencesRefs) db.userPreferences,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (calculationProfilesRefs)
                        await $_getPrefetchedDataByColumns<
                          Location,
                          $LocationsTable,
                          CalculationProfile,
                          $CalculationProfilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LocationsTableReferences
                              ._calculationProfilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LocationsTableReferences(
                                db,
                                table,
                                p0,
                              ).calculationProfilesRefs,
                          currentColumn: 'location_id',
                          referencedColumn: 'location_id',
                          typedResults: items,
                        ),
                      if (userPreferencesRefs)
                        await $_getPrefetchedDataByColumns<
                          Location,
                          $LocationsTable,
                          UserPreference,
                          $UserPreferencesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LocationsTableReferences
                              ._userPreferencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LocationsTableReferences(
                                db,
                                table,
                                p0,
                              ).userPreferencesRefs,
                          currentColumn: 'location_id',
                          referencedColumn: 'active_location_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocationsTable,
      Location,
      $$LocationsTableFilterComposer,
      $$LocationsTableOrderingComposer,
      $$LocationsTableAnnotationComposer,
      $$LocationsTableCreateCompanionBuilder,
      $$LocationsTableUpdateCompanionBuilder,
      (Location, $$LocationsTableReferences),
      Location,
      PrefetchHooks Function({
        bool calculationProfilesRefs,
        bool userPreferencesRefs,
      })
    >;
typedef $$CalculationProfilesTableCreateCompanionBuilder =
    CalculationProfilesCompanion Function({
      Value<int> profileId,
      required String profileKey,
      required String engineId,
      required String engineVersion,
      required String ayanamsaSpecId,
      required String sunriseConvention,
      Value<double> observerElevationMUsed,
      required String dayLabelPolicy,
      required String monthNaming,
      required String samvatsaraScheme,
      required String ayanaScheme,
      required String ruthuvuScheme,
      required String festivalTradition,
      Value<int?> locationId,
      required double latitude,
      required double longitude,
      required String timezoneId,
      required String tzdataVersion,
      required int createdAtUtcMs,
    });
typedef $$CalculationProfilesTableUpdateCompanionBuilder =
    CalculationProfilesCompanion Function({
      Value<int> profileId,
      Value<String> profileKey,
      Value<String> engineId,
      Value<String> engineVersion,
      Value<String> ayanamsaSpecId,
      Value<String> sunriseConvention,
      Value<double> observerElevationMUsed,
      Value<String> dayLabelPolicy,
      Value<String> monthNaming,
      Value<String> samvatsaraScheme,
      Value<String> ayanaScheme,
      Value<String> ruthuvuScheme,
      Value<String> festivalTradition,
      Value<int?> locationId,
      Value<double> latitude,
      Value<double> longitude,
      Value<String> timezoneId,
      Value<String> tzdataVersion,
      Value<int> createdAtUtcMs,
    });

final class $$CalculationProfilesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CalculationProfilesTable,
          CalculationProfile
        > {
  $$CalculationProfilesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LocationsTable _locationIdTable(_$AppDatabase db) => db.locations
      .createAlias('calculation_profiles__location_id__locations__location_id');

  $$LocationsTableProcessedTableManager? get locationId {
    final $_column = $_itemColumn<int>('location_id');
    if ($_column == null) return null;
    final manager = $$LocationsTableTableManager(
      $_db,
      $_db.locations,
    ).filter((f) => f.locationId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_locationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $FestivalOccurrencesTable,
    List<FestivalOccurrence>
  >
  _festivalOccurrencesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.festivalOccurrences,
    aliasName:
        'calculation_profiles__profile_id__festival_occurrences__profile_id',
  );

  $$FestivalOccurrencesTableProcessedTableManager get festivalOccurrencesRefs {
    final manager =
        $$FestivalOccurrencesTableTableManager(
          $_db,
          $_db.festivalOccurrences,
        ).filter(
          (f) =>
              f.profileId.profileId.sqlEquals($_itemColumn<int>('profile_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _festivalOccurrencesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DayCacheTable, List<DayCacheData>>
  _dayCacheRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dayCache,
    aliasName: 'calculation_profiles__profile_id__day_cache__profile_id',
  );

  $$DayCacheTableProcessedTableManager get dayCacheRefs {
    final manager = $$DayCacheTableTableManager($_db, $_db.dayCache).filter(
      (f) => f.profileId.profileId.sqlEquals($_itemColumn<int>('profile_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_dayCacheRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CalculationProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $CalculationProfilesTable> {
  $$CalculationProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profileKey => $composableBuilder(
    column: $table.profileKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engineId => $composableBuilder(
    column: $table.engineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ayanamsaSpecId => $composableBuilder(
    column: $table.ayanamsaSpecId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sunriseConvention => $composableBuilder(
    column: $table.sunriseConvention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get observerElevationMUsed => $composableBuilder(
    column: $table.observerElevationMUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayLabelPolicy => $composableBuilder(
    column: $table.dayLabelPolicy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get monthNaming => $composableBuilder(
    column: $table.monthNaming,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get samvatsaraScheme => $composableBuilder(
    column: $table.samvatsaraScheme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ayanaScheme => $composableBuilder(
    column: $table.ayanaScheme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruthuvuScheme => $composableBuilder(
    column: $table.ruthuvuScheme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get festivalTradition => $composableBuilder(
    column: $table.festivalTradition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tzdataVersion => $composableBuilder(
    column: $table.tzdataVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  $$LocationsTableFilterComposer get locationId {
    final $$LocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.locations,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocationsTableFilterComposer(
            $db: $db,
            $table: $db.locations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> festivalOccurrencesRefs(
    Expression<bool> Function($$FestivalOccurrencesTableFilterComposer f) f,
  ) {
    final $$FestivalOccurrencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.festivalOccurrences,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FestivalOccurrencesTableFilterComposer(
            $db: $db,
            $table: $db.festivalOccurrences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dayCacheRefs(
    Expression<bool> Function($$DayCacheTableFilterComposer f) f,
  ) {
    final $$DayCacheTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.dayCache,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayCacheTableFilterComposer(
            $db: $db,
            $table: $db.dayCache,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CalculationProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $CalculationProfilesTable> {
  $$CalculationProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profileKey => $composableBuilder(
    column: $table.profileKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineId => $composableBuilder(
    column: $table.engineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ayanamsaSpecId => $composableBuilder(
    column: $table.ayanamsaSpecId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sunriseConvention => $composableBuilder(
    column: $table.sunriseConvention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get observerElevationMUsed => $composableBuilder(
    column: $table.observerElevationMUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayLabelPolicy => $composableBuilder(
    column: $table.dayLabelPolicy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get monthNaming => $composableBuilder(
    column: $table.monthNaming,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get samvatsaraScheme => $composableBuilder(
    column: $table.samvatsaraScheme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ayanaScheme => $composableBuilder(
    column: $table.ayanaScheme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruthuvuScheme => $composableBuilder(
    column: $table.ruthuvuScheme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get festivalTradition => $composableBuilder(
    column: $table.festivalTradition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tzdataVersion => $composableBuilder(
    column: $table.tzdataVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocationsTableOrderingComposer get locationId {
    final $$LocationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.locations,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocationsTableOrderingComposer(
            $db: $db,
            $table: $db.locations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CalculationProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalculationProfilesTable> {
  $$CalculationProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get profileKey => $composableBuilder(
    column: $table.profileKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get engineId =>
      $composableBuilder(column: $table.engineId, builder: (column) => column);

  GeneratedColumn<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ayanamsaSpecId => $composableBuilder(
    column: $table.ayanamsaSpecId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sunriseConvention => $composableBuilder(
    column: $table.sunriseConvention,
    builder: (column) => column,
  );

  GeneratedColumn<double> get observerElevationMUsed => $composableBuilder(
    column: $table.observerElevationMUsed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dayLabelPolicy => $composableBuilder(
    column: $table.dayLabelPolicy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get monthNaming => $composableBuilder(
    column: $table.monthNaming,
    builder: (column) => column,
  );

  GeneratedColumn<String> get samvatsaraScheme => $composableBuilder(
    column: $table.samvatsaraScheme,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ayanaScheme => $composableBuilder(
    column: $table.ayanaScheme,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruthuvuScheme => $composableBuilder(
    column: $table.ruthuvuScheme,
    builder: (column) => column,
  );

  GeneratedColumn<String> get festivalTradition => $composableBuilder(
    column: $table.festivalTradition,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get timezoneId => $composableBuilder(
    column: $table.timezoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tzdataVersion => $composableBuilder(
    column: $table.tzdataVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtcMs => $composableBuilder(
    column: $table.createdAtUtcMs,
    builder: (column) => column,
  );

  $$LocationsTableAnnotationComposer get locationId {
    final $$LocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.locationId,
      referencedTable: $db.locations,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.locations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> festivalOccurrencesRefs<T extends Object>(
    Expression<T> Function($$FestivalOccurrencesTableAnnotationComposer a) f,
  ) {
    final $$FestivalOccurrencesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.profileId,
          referencedTable: $db.festivalOccurrences,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FestivalOccurrencesTableAnnotationComposer(
                $db: $db,
                $table: $db.festivalOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> dayCacheRefs<T extends Object>(
    Expression<T> Function($$DayCacheTableAnnotationComposer a) f,
  ) {
    final $$DayCacheTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.dayCache,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayCacheTableAnnotationComposer(
            $db: $db,
            $table: $db.dayCache,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CalculationProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalculationProfilesTable,
          CalculationProfile,
          $$CalculationProfilesTableFilterComposer,
          $$CalculationProfilesTableOrderingComposer,
          $$CalculationProfilesTableAnnotationComposer,
          $$CalculationProfilesTableCreateCompanionBuilder,
          $$CalculationProfilesTableUpdateCompanionBuilder,
          (CalculationProfile, $$CalculationProfilesTableReferences),
          CalculationProfile,
          PrefetchHooks Function({
            bool locationId,
            bool festivalOccurrencesRefs,
            bool dayCacheRefs,
          })
        > {
  $$CalculationProfilesTableTableManager(
    _$AppDatabase db,
    $CalculationProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalculationProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalculationProfilesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CalculationProfilesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<String> profileKey = const Value.absent(),
                Value<String> engineId = const Value.absent(),
                Value<String> engineVersion = const Value.absent(),
                Value<String> ayanamsaSpecId = const Value.absent(),
                Value<String> sunriseConvention = const Value.absent(),
                Value<double> observerElevationMUsed = const Value.absent(),
                Value<String> dayLabelPolicy = const Value.absent(),
                Value<String> monthNaming = const Value.absent(),
                Value<String> samvatsaraScheme = const Value.absent(),
                Value<String> ayanaScheme = const Value.absent(),
                Value<String> ruthuvuScheme = const Value.absent(),
                Value<String> festivalTradition = const Value.absent(),
                Value<int?> locationId = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<String> timezoneId = const Value.absent(),
                Value<String> tzdataVersion = const Value.absent(),
                Value<int> createdAtUtcMs = const Value.absent(),
              }) => CalculationProfilesCompanion(
                profileId: profileId,
                profileKey: profileKey,
                engineId: engineId,
                engineVersion: engineVersion,
                ayanamsaSpecId: ayanamsaSpecId,
                sunriseConvention: sunriseConvention,
                observerElevationMUsed: observerElevationMUsed,
                dayLabelPolicy: dayLabelPolicy,
                monthNaming: monthNaming,
                samvatsaraScheme: samvatsaraScheme,
                ayanaScheme: ayanaScheme,
                ruthuvuScheme: ruthuvuScheme,
                festivalTradition: festivalTradition,
                locationId: locationId,
                latitude: latitude,
                longitude: longitude,
                timezoneId: timezoneId,
                tzdataVersion: tzdataVersion,
                createdAtUtcMs: createdAtUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                required String profileKey,
                required String engineId,
                required String engineVersion,
                required String ayanamsaSpecId,
                required String sunriseConvention,
                Value<double> observerElevationMUsed = const Value.absent(),
                required String dayLabelPolicy,
                required String monthNaming,
                required String samvatsaraScheme,
                required String ayanaScheme,
                required String ruthuvuScheme,
                required String festivalTradition,
                Value<int?> locationId = const Value.absent(),
                required double latitude,
                required double longitude,
                required String timezoneId,
                required String tzdataVersion,
                required int createdAtUtcMs,
              }) => CalculationProfilesCompanion.insert(
                profileId: profileId,
                profileKey: profileKey,
                engineId: engineId,
                engineVersion: engineVersion,
                ayanamsaSpecId: ayanamsaSpecId,
                sunriseConvention: sunriseConvention,
                observerElevationMUsed: observerElevationMUsed,
                dayLabelPolicy: dayLabelPolicy,
                monthNaming: monthNaming,
                samvatsaraScheme: samvatsaraScheme,
                ayanaScheme: ayanaScheme,
                ruthuvuScheme: ruthuvuScheme,
                festivalTradition: festivalTradition,
                locationId: locationId,
                latitude: latitude,
                longitude: longitude,
                timezoneId: timezoneId,
                tzdataVersion: tzdataVersion,
                createdAtUtcMs: createdAtUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CalculationProfilesTable, CalculationProfile>(
                    table,
                  ),
                  $$CalculationProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                locationId = false,
                festivalOccurrencesRefs = false,
                dayCacheRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (festivalOccurrencesRefs) db.festivalOccurrences,
                    if (dayCacheRefs) db.dayCache,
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
                        if (locationId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.locationId,
                                    referencedTable:
                                        $$CalculationProfilesTableReferences
                                            ._locationIdTable(db),
                                    referencedColumn:
                                        $$CalculationProfilesTableReferences
                                            ._locationIdTable(db)
                                            .locationId,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (festivalOccurrencesRefs)
                        await $_getPrefetchedDataByColumns<
                          CalculationProfile,
                          $CalculationProfilesTable,
                          FestivalOccurrence,
                          $FestivalOccurrencesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CalculationProfilesTableReferences
                              ._festivalOccurrencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CalculationProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).festivalOccurrencesRefs,
                          currentColumn: 'profile_id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (dayCacheRefs)
                        await $_getPrefetchedDataByColumns<
                          CalculationProfile,
                          $CalculationProfilesTable,
                          DayCacheData,
                          $DayCacheTable
                        >(
                          currentTable: table,
                          referencedTable: $$CalculationProfilesTableReferences
                              ._dayCacheRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CalculationProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).dayCacheRefs,
                          currentColumn: 'profile_id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CalculationProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalculationProfilesTable,
      CalculationProfile,
      $$CalculationProfilesTableFilterComposer,
      $$CalculationProfilesTableOrderingComposer,
      $$CalculationProfilesTableAnnotationComposer,
      $$CalculationProfilesTableCreateCompanionBuilder,
      $$CalculationProfilesTableUpdateCompanionBuilder,
      (CalculationProfile, $$CalculationProfilesTableReferences),
      CalculationProfile,
      PrefetchHooks Function({
        bool locationId,
        bool festivalOccurrencesRefs,
        bool dayCacheRefs,
      })
    >;
typedef $$FestivalOccurrencesTableCreateCompanionBuilder =
    FestivalOccurrencesCompanion Function({
      Value<int> occurrenceId,
      required String festivalCode,
      required int profileId,
      required int gregorianYear,
      required String observanceDate,
      Value<int?> pujaStartUtcMs,
      Value<int?> pujaEndUtcMs,
      Value<bool> isBorderline,
      required String nirnayaExplanation,
      required int computedAtUtcMs,
    });
typedef $$FestivalOccurrencesTableUpdateCompanionBuilder =
    FestivalOccurrencesCompanion Function({
      Value<int> occurrenceId,
      Value<String> festivalCode,
      Value<int> profileId,
      Value<int> gregorianYear,
      Value<String> observanceDate,
      Value<int?> pujaStartUtcMs,
      Value<int?> pujaEndUtcMs,
      Value<bool> isBorderline,
      Value<String> nirnayaExplanation,
      Value<int> computedAtUtcMs,
    });

final class $$FestivalOccurrencesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FestivalOccurrencesTable,
          FestivalOccurrence
        > {
  $$FestivalOccurrencesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CalculationProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.calculationProfiles.createAlias(
        'festival_occurrences__profile_id__calculation_profiles__profile_id',
      );

  $$CalculationProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$CalculationProfilesTableTableManager(
      $_db,
      $_db.calculationProfiles,
    ).filter((f) => f.profileId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FestivalOccurrencesTableFilterComposer
    extends Composer<_$AppDatabase, $FestivalOccurrencesTable> {
  $$FestivalOccurrencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get festivalCode => $composableBuilder(
    column: $table.festivalCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gregorianYear => $composableBuilder(
    column: $table.gregorianYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observanceDate => $composableBuilder(
    column: $table.observanceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pujaStartUtcMs => $composableBuilder(
    column: $table.pujaStartUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pujaEndUtcMs => $composableBuilder(
    column: $table.pujaEndUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBorderline => $composableBuilder(
    column: $table.isBorderline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nirnayaExplanation => $composableBuilder(
    column: $table.nirnayaExplanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get computedAtUtcMs => $composableBuilder(
    column: $table.computedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  $$CalculationProfilesTableFilterComposer get profileId {
    final $$CalculationProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.calculationProfiles,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalculationProfilesTableFilterComposer(
            $db: $db,
            $table: $db.calculationProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FestivalOccurrencesTableOrderingComposer
    extends Composer<_$AppDatabase, $FestivalOccurrencesTable> {
  $$FestivalOccurrencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get festivalCode => $composableBuilder(
    column: $table.festivalCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gregorianYear => $composableBuilder(
    column: $table.gregorianYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observanceDate => $composableBuilder(
    column: $table.observanceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pujaStartUtcMs => $composableBuilder(
    column: $table.pujaStartUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pujaEndUtcMs => $composableBuilder(
    column: $table.pujaEndUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBorderline => $composableBuilder(
    column: $table.isBorderline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nirnayaExplanation => $composableBuilder(
    column: $table.nirnayaExplanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get computedAtUtcMs => $composableBuilder(
    column: $table.computedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$CalculationProfilesTableOrderingComposer get profileId {
    final $$CalculationProfilesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.profileId,
          referencedTable: $db.calculationProfiles,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CalculationProfilesTableOrderingComposer(
                $db: $db,
                $table: $db.calculationProfiles,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$FestivalOccurrencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FestivalOccurrencesTable> {
  $$FestivalOccurrencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get occurrenceId => $composableBuilder(
    column: $table.occurrenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get festivalCode => $composableBuilder(
    column: $table.festivalCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get gregorianYear => $composableBuilder(
    column: $table.gregorianYear,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observanceDate => $composableBuilder(
    column: $table.observanceDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pujaStartUtcMs => $composableBuilder(
    column: $table.pujaStartUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pujaEndUtcMs => $composableBuilder(
    column: $table.pujaEndUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBorderline => $composableBuilder(
    column: $table.isBorderline,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nirnayaExplanation => $composableBuilder(
    column: $table.nirnayaExplanation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get computedAtUtcMs => $composableBuilder(
    column: $table.computedAtUtcMs,
    builder: (column) => column,
  );

  $$CalculationProfilesTableAnnotationComposer get profileId {
    final $$CalculationProfilesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.profileId,
          referencedTable: $db.calculationProfiles,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CalculationProfilesTableAnnotationComposer(
                $db: $db,
                $table: $db.calculationProfiles,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$FestivalOccurrencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FestivalOccurrencesTable,
          FestivalOccurrence,
          $$FestivalOccurrencesTableFilterComposer,
          $$FestivalOccurrencesTableOrderingComposer,
          $$FestivalOccurrencesTableAnnotationComposer,
          $$FestivalOccurrencesTableCreateCompanionBuilder,
          $$FestivalOccurrencesTableUpdateCompanionBuilder,
          (FestivalOccurrence, $$FestivalOccurrencesTableReferences),
          FestivalOccurrence,
          PrefetchHooks Function({bool profileId})
        > {
  $$FestivalOccurrencesTableTableManager(
    _$AppDatabase db,
    $FestivalOccurrencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FestivalOccurrencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FestivalOccurrencesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FestivalOccurrencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> occurrenceId = const Value.absent(),
                Value<String> festivalCode = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<int> gregorianYear = const Value.absent(),
                Value<String> observanceDate = const Value.absent(),
                Value<int?> pujaStartUtcMs = const Value.absent(),
                Value<int?> pujaEndUtcMs = const Value.absent(),
                Value<bool> isBorderline = const Value.absent(),
                Value<String> nirnayaExplanation = const Value.absent(),
                Value<int> computedAtUtcMs = const Value.absent(),
              }) => FestivalOccurrencesCompanion(
                occurrenceId: occurrenceId,
                festivalCode: festivalCode,
                profileId: profileId,
                gregorianYear: gregorianYear,
                observanceDate: observanceDate,
                pujaStartUtcMs: pujaStartUtcMs,
                pujaEndUtcMs: pujaEndUtcMs,
                isBorderline: isBorderline,
                nirnayaExplanation: nirnayaExplanation,
                computedAtUtcMs: computedAtUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> occurrenceId = const Value.absent(),
                required String festivalCode,
                required int profileId,
                required int gregorianYear,
                required String observanceDate,
                Value<int?> pujaStartUtcMs = const Value.absent(),
                Value<int?> pujaEndUtcMs = const Value.absent(),
                Value<bool> isBorderline = const Value.absent(),
                required String nirnayaExplanation,
                required int computedAtUtcMs,
              }) => FestivalOccurrencesCompanion.insert(
                occurrenceId: occurrenceId,
                festivalCode: festivalCode,
                profileId: profileId,
                gregorianYear: gregorianYear,
                observanceDate: observanceDate,
                pujaStartUtcMs: pujaStartUtcMs,
                pujaEndUtcMs: pujaEndUtcMs,
                isBorderline: isBorderline,
                nirnayaExplanation: nirnayaExplanation,
                computedAtUtcMs: computedAtUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FestivalOccurrencesTable, FestivalOccurrence>(
                    table,
                  ),
                  $$FestivalOccurrencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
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
                    if (profileId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.profileId,
                                referencedTable:
                                    $$FestivalOccurrencesTableReferences
                                        ._profileIdTable(db),
                                referencedColumn:
                                    $$FestivalOccurrencesTableReferences
                                        ._profileIdTable(db)
                                        .profileId,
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

typedef $$FestivalOccurrencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FestivalOccurrencesTable,
      FestivalOccurrence,
      $$FestivalOccurrencesTableFilterComposer,
      $$FestivalOccurrencesTableOrderingComposer,
      $$FestivalOccurrencesTableAnnotationComposer,
      $$FestivalOccurrencesTableCreateCompanionBuilder,
      $$FestivalOccurrencesTableUpdateCompanionBuilder,
      (FestivalOccurrence, $$FestivalOccurrencesTableReferences),
      FestivalOccurrence,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$NationalHolidaysTableCreateCompanionBuilder =
    NationalHolidaysCompanion Function({
      Value<int> holidayId,
      required String holidayDate,
      required int notificationYear,
      required String nameEn,
      required String nameTe,
      required String category,
      required String regionScope,
      required String notificationSource,
      Value<bool> isMoonSightingDependent,
      Value<String?> sourceUrl,
      Value<int?> sourceRetrievedUtcMs,
      Value<String> verificationStatus,
      required int lastUpdatedUtcMs,
    });
typedef $$NationalHolidaysTableUpdateCompanionBuilder =
    NationalHolidaysCompanion Function({
      Value<int> holidayId,
      Value<String> holidayDate,
      Value<int> notificationYear,
      Value<String> nameEn,
      Value<String> nameTe,
      Value<String> category,
      Value<String> regionScope,
      Value<String> notificationSource,
      Value<bool> isMoonSightingDependent,
      Value<String?> sourceUrl,
      Value<int?> sourceRetrievedUtcMs,
      Value<String> verificationStatus,
      Value<int> lastUpdatedUtcMs,
    });

class $$NationalHolidaysTableFilterComposer
    extends Composer<_$AppDatabase, $NationalHolidaysTable> {
  $$NationalHolidaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get holidayId => $composableBuilder(
    column: $table.holidayId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get holidayDate => $composableBuilder(
    column: $table.holidayDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notificationYear => $composableBuilder(
    column: $table.notificationYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get regionScope => $composableBuilder(
    column: $table.regionScope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notificationSource => $composableBuilder(
    column: $table.notificationSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMoonSightingDependent => $composableBuilder(
    column: $table.isMoonSightingDependent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceRetrievedUtcMs => $composableBuilder(
    column: $table.sourceRetrievedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUpdatedUtcMs => $composableBuilder(
    column: $table.lastUpdatedUtcMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NationalHolidaysTableOrderingComposer
    extends Composer<_$AppDatabase, $NationalHolidaysTable> {
  $$NationalHolidaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get holidayId => $composableBuilder(
    column: $table.holidayId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get holidayDate => $composableBuilder(
    column: $table.holidayDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notificationYear => $composableBuilder(
    column: $table.notificationYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get regionScope => $composableBuilder(
    column: $table.regionScope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notificationSource => $composableBuilder(
    column: $table.notificationSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMoonSightingDependent => $composableBuilder(
    column: $table.isMoonSightingDependent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceRetrievedUtcMs => $composableBuilder(
    column: $table.sourceRetrievedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUpdatedUtcMs => $composableBuilder(
    column: $table.lastUpdatedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NationalHolidaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $NationalHolidaysTable> {
  $$NationalHolidaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get holidayId =>
      $composableBuilder(column: $table.holidayId, builder: (column) => column);

  GeneratedColumn<String> get holidayDate => $composableBuilder(
    column: $table.holidayDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notificationYear => $composableBuilder(
    column: $table.notificationYear,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get regionScope => $composableBuilder(
    column: $table.regionScope,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notificationSource => $composableBuilder(
    column: $table.notificationSource,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMoonSightingDependent => $composableBuilder(
    column: $table.isMoonSightingDependent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<int> get sourceRetrievedUtcMs => $composableBuilder(
    column: $table.sourceRetrievedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastUpdatedUtcMs => $composableBuilder(
    column: $table.lastUpdatedUtcMs,
    builder: (column) => column,
  );
}

class $$NationalHolidaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NationalHolidaysTable,
          NationalHoliday,
          $$NationalHolidaysTableFilterComposer,
          $$NationalHolidaysTableOrderingComposer,
          $$NationalHolidaysTableAnnotationComposer,
          $$NationalHolidaysTableCreateCompanionBuilder,
          $$NationalHolidaysTableUpdateCompanionBuilder,
          (
            NationalHoliday,
            BaseReferences<
              _$AppDatabase,
              $NationalHolidaysTable,
              NationalHoliday
            >,
          ),
          NationalHoliday,
          PrefetchHooks Function()
        > {
  $$NationalHolidaysTableTableManager(
    _$AppDatabase db,
    $NationalHolidaysTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NationalHolidaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NationalHolidaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NationalHolidaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> holidayId = const Value.absent(),
                Value<String> holidayDate = const Value.absent(),
                Value<int> notificationYear = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> regionScope = const Value.absent(),
                Value<String> notificationSource = const Value.absent(),
                Value<bool> isMoonSightingDependent = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<int?> sourceRetrievedUtcMs = const Value.absent(),
                Value<String> verificationStatus = const Value.absent(),
                Value<int> lastUpdatedUtcMs = const Value.absent(),
              }) => NationalHolidaysCompanion(
                holidayId: holidayId,
                holidayDate: holidayDate,
                notificationYear: notificationYear,
                nameEn: nameEn,
                nameTe: nameTe,
                category: category,
                regionScope: regionScope,
                notificationSource: notificationSource,
                isMoonSightingDependent: isMoonSightingDependent,
                sourceUrl: sourceUrl,
                sourceRetrievedUtcMs: sourceRetrievedUtcMs,
                verificationStatus: verificationStatus,
                lastUpdatedUtcMs: lastUpdatedUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> holidayId = const Value.absent(),
                required String holidayDate,
                required int notificationYear,
                required String nameEn,
                required String nameTe,
                required String category,
                required String regionScope,
                required String notificationSource,
                Value<bool> isMoonSightingDependent = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<int?> sourceRetrievedUtcMs = const Value.absent(),
                Value<String> verificationStatus = const Value.absent(),
                required int lastUpdatedUtcMs,
              }) => NationalHolidaysCompanion.insert(
                holidayId: holidayId,
                holidayDate: holidayDate,
                notificationYear: notificationYear,
                nameEn: nameEn,
                nameTe: nameTe,
                category: category,
                regionScope: regionScope,
                notificationSource: notificationSource,
                isMoonSightingDependent: isMoonSightingDependent,
                sourceUrl: sourceUrl,
                sourceRetrievedUtcMs: sourceRetrievedUtcMs,
                verificationStatus: verificationStatus,
                lastUpdatedUtcMs: lastUpdatedUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NationalHolidaysTable, NationalHoliday>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $NationalHolidaysTable,
                    NationalHoliday
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NationalHolidaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NationalHolidaysTable,
      NationalHoliday,
      $$NationalHolidaysTableFilterComposer,
      $$NationalHolidaysTableOrderingComposer,
      $$NationalHolidaysTableAnnotationComposer,
      $$NationalHolidaysTableCreateCompanionBuilder,
      $$NationalHolidaysTableUpdateCompanionBuilder,
      (
        NationalHoliday,
        BaseReferences<_$AppDatabase, $NationalHolidaysTable, NationalHoliday>,
      ),
      NationalHoliday,
      PrefetchHooks Function()
    >;
typedef $$StateHolidaysTableCreateCompanionBuilder =
    StateHolidaysCompanion Function({
      Value<int> holidayId,
      required String holidayDate,
      required int notificationYear,
      required String stateCode,
      required String stateName,
      required String nameEn,
      required String nameTe,
      required String category,
      required String notificationSource,
      Value<bool> isMoonSightingDependent,
      Value<String?> sourceUrl,
      Value<int?> sourceRetrievedUtcMs,
      Value<String> verificationStatus,
      required int lastUpdatedUtcMs,
    });
typedef $$StateHolidaysTableUpdateCompanionBuilder =
    StateHolidaysCompanion Function({
      Value<int> holidayId,
      Value<String> holidayDate,
      Value<int> notificationYear,
      Value<String> stateCode,
      Value<String> stateName,
      Value<String> nameEn,
      Value<String> nameTe,
      Value<String> category,
      Value<String> notificationSource,
      Value<bool> isMoonSightingDependent,
      Value<String?> sourceUrl,
      Value<int?> sourceRetrievedUtcMs,
      Value<String> verificationStatus,
      Value<int> lastUpdatedUtcMs,
    });

class $$StateHolidaysTableFilterComposer
    extends Composer<_$AppDatabase, $StateHolidaysTable> {
  $$StateHolidaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get holidayId => $composableBuilder(
    column: $table.holidayId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get holidayDate => $composableBuilder(
    column: $table.holidayDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notificationYear => $composableBuilder(
    column: $table.notificationYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateCode => $composableBuilder(
    column: $table.stateCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateName => $composableBuilder(
    column: $table.stateName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notificationSource => $composableBuilder(
    column: $table.notificationSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMoonSightingDependent => $composableBuilder(
    column: $table.isMoonSightingDependent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceRetrievedUtcMs => $composableBuilder(
    column: $table.sourceRetrievedUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUpdatedUtcMs => $composableBuilder(
    column: $table.lastUpdatedUtcMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StateHolidaysTableOrderingComposer
    extends Composer<_$AppDatabase, $StateHolidaysTable> {
  $$StateHolidaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get holidayId => $composableBuilder(
    column: $table.holidayId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get holidayDate => $composableBuilder(
    column: $table.holidayDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notificationYear => $composableBuilder(
    column: $table.notificationYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateCode => $composableBuilder(
    column: $table.stateCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateName => $composableBuilder(
    column: $table.stateName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTe => $composableBuilder(
    column: $table.nameTe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notificationSource => $composableBuilder(
    column: $table.notificationSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMoonSightingDependent => $composableBuilder(
    column: $table.isMoonSightingDependent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceRetrievedUtcMs => $composableBuilder(
    column: $table.sourceRetrievedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUpdatedUtcMs => $composableBuilder(
    column: $table.lastUpdatedUtcMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StateHolidaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $StateHolidaysTable> {
  $$StateHolidaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get holidayId =>
      $composableBuilder(column: $table.holidayId, builder: (column) => column);

  GeneratedColumn<String> get holidayDate => $composableBuilder(
    column: $table.holidayDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notificationYear => $composableBuilder(
    column: $table.notificationYear,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stateCode =>
      $composableBuilder(column: $table.stateCode, builder: (column) => column);

  GeneratedColumn<String> get stateName =>
      $composableBuilder(column: $table.stateName, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameTe =>
      $composableBuilder(column: $table.nameTe, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get notificationSource => $composableBuilder(
    column: $table.notificationSource,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMoonSightingDependent => $composableBuilder(
    column: $table.isMoonSightingDependent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<int> get sourceRetrievedUtcMs => $composableBuilder(
    column: $table.sourceRetrievedUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get verificationStatus => $composableBuilder(
    column: $table.verificationStatus,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastUpdatedUtcMs => $composableBuilder(
    column: $table.lastUpdatedUtcMs,
    builder: (column) => column,
  );
}

class $$StateHolidaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StateHolidaysTable,
          StateHoliday,
          $$StateHolidaysTableFilterComposer,
          $$StateHolidaysTableOrderingComposer,
          $$StateHolidaysTableAnnotationComposer,
          $$StateHolidaysTableCreateCompanionBuilder,
          $$StateHolidaysTableUpdateCompanionBuilder,
          (
            StateHoliday,
            BaseReferences<_$AppDatabase, $StateHolidaysTable, StateHoliday>,
          ),
          StateHoliday,
          PrefetchHooks Function()
        > {
  $$StateHolidaysTableTableManager(_$AppDatabase db, $StateHolidaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StateHolidaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StateHolidaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StateHolidaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> holidayId = const Value.absent(),
                Value<String> holidayDate = const Value.absent(),
                Value<int> notificationYear = const Value.absent(),
                Value<String> stateCode = const Value.absent(),
                Value<String> stateName = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameTe = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> notificationSource = const Value.absent(),
                Value<bool> isMoonSightingDependent = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<int?> sourceRetrievedUtcMs = const Value.absent(),
                Value<String> verificationStatus = const Value.absent(),
                Value<int> lastUpdatedUtcMs = const Value.absent(),
              }) => StateHolidaysCompanion(
                holidayId: holidayId,
                holidayDate: holidayDate,
                notificationYear: notificationYear,
                stateCode: stateCode,
                stateName: stateName,
                nameEn: nameEn,
                nameTe: nameTe,
                category: category,
                notificationSource: notificationSource,
                isMoonSightingDependent: isMoonSightingDependent,
                sourceUrl: sourceUrl,
                sourceRetrievedUtcMs: sourceRetrievedUtcMs,
                verificationStatus: verificationStatus,
                lastUpdatedUtcMs: lastUpdatedUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> holidayId = const Value.absent(),
                required String holidayDate,
                required int notificationYear,
                required String stateCode,
                required String stateName,
                required String nameEn,
                required String nameTe,
                required String category,
                required String notificationSource,
                Value<bool> isMoonSightingDependent = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<int?> sourceRetrievedUtcMs = const Value.absent(),
                Value<String> verificationStatus = const Value.absent(),
                required int lastUpdatedUtcMs,
              }) => StateHolidaysCompanion.insert(
                holidayId: holidayId,
                holidayDate: holidayDate,
                notificationYear: notificationYear,
                stateCode: stateCode,
                stateName: stateName,
                nameEn: nameEn,
                nameTe: nameTe,
                category: category,
                notificationSource: notificationSource,
                isMoonSightingDependent: isMoonSightingDependent,
                sourceUrl: sourceUrl,
                sourceRetrievedUtcMs: sourceRetrievedUtcMs,
                verificationStatus: verificationStatus,
                lastUpdatedUtcMs: lastUpdatedUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StateHolidaysTable, StateHoliday>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StateHolidaysTable,
                    StateHoliday
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StateHolidaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StateHolidaysTable,
      StateHoliday,
      $$StateHolidaysTableFilterComposer,
      $$StateHolidaysTableOrderingComposer,
      $$StateHolidaysTableAnnotationComposer,
      $$StateHolidaysTableCreateCompanionBuilder,
      $$StateHolidaysTableUpdateCompanionBuilder,
      (
        StateHoliday,
        BaseReferences<_$AppDatabase, $StateHolidaysTable, StateHoliday>,
      ),
      StateHoliday,
      PrefetchHooks Function()
    >;
typedef $$UserPreferencesTableCreateCompanionBuilder =
    UserPreferencesCompanion Function({
      Value<int> singletonId,
      Value<String> languageMode,
      required int activeLocationId,
      Value<String> selectedStateCode,
      Value<String> calculationTradition,
      Value<String> ayanamsaSpecId,
      Value<String> sunriseConvention,
      Value<bool> observerElevationDipEnabled,
      Value<String> dayLabelPolicy,
      Value<String> monthNaming,
      Value<String> samvatsaraScheme,
      Value<String> ayanaScheme,
      Value<String> ruthuvuScheme,
      Value<String> festivalTradition,
      Value<String> sankrantiRulePack,
      Value<String> themeMode,
      Value<bool> use24hFormat,
      Value<bool> notificationsEnabled,
      required int updatedAtUtcMs,
    });
typedef $$UserPreferencesTableUpdateCompanionBuilder =
    UserPreferencesCompanion Function({
      Value<int> singletonId,
      Value<String> languageMode,
      Value<int> activeLocationId,
      Value<String> selectedStateCode,
      Value<String> calculationTradition,
      Value<String> ayanamsaSpecId,
      Value<String> sunriseConvention,
      Value<bool> observerElevationDipEnabled,
      Value<String> dayLabelPolicy,
      Value<String> monthNaming,
      Value<String> samvatsaraScheme,
      Value<String> ayanaScheme,
      Value<String> ruthuvuScheme,
      Value<String> festivalTradition,
      Value<String> sankrantiRulePack,
      Value<String> themeMode,
      Value<bool> use24hFormat,
      Value<bool> notificationsEnabled,
      Value<int> updatedAtUtcMs,
    });

final class $$UserPreferencesTableReferences
    extends
        BaseReferences<_$AppDatabase, $UserPreferencesTable, UserPreference> {
  $$UserPreferencesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LocationsTable _activeLocationIdTable(_$AppDatabase db) =>
      db.locations.createAlias(
        'user_preferences__active_location_id__locations__location_id',
      );

  $$LocationsTableProcessedTableManager get activeLocationId {
    final $_column = $_itemColumn<int>('active_location_id')!;

    final manager = $$LocationsTableTableManager(
      $_db,
      $_db.locations,
    ).filter((f) => f.locationId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activeLocationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get singletonId => $composableBuilder(
    column: $table.singletonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageMode => $composableBuilder(
    column: $table.languageMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedStateCode => $composableBuilder(
    column: $table.selectedStateCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calculationTradition => $composableBuilder(
    column: $table.calculationTradition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ayanamsaSpecId => $composableBuilder(
    column: $table.ayanamsaSpecId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sunriseConvention => $composableBuilder(
    column: $table.sunriseConvention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get observerElevationDipEnabled => $composableBuilder(
    column: $table.observerElevationDipEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dayLabelPolicy => $composableBuilder(
    column: $table.dayLabelPolicy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get monthNaming => $composableBuilder(
    column: $table.monthNaming,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get samvatsaraScheme => $composableBuilder(
    column: $table.samvatsaraScheme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ayanaScheme => $composableBuilder(
    column: $table.ayanaScheme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruthuvuScheme => $composableBuilder(
    column: $table.ruthuvuScheme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get festivalTradition => $composableBuilder(
    column: $table.festivalTradition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sankrantiRulePack => $composableBuilder(
    column: $table.sankrantiRulePack,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get use24hFormat => $composableBuilder(
    column: $table.use24hFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtcMs => $composableBuilder(
    column: $table.updatedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  $$LocationsTableFilterComposer get activeLocationId {
    final $$LocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activeLocationId,
      referencedTable: $db.locations,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocationsTableFilterComposer(
            $db: $db,
            $table: $db.locations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get singletonId => $composableBuilder(
    column: $table.singletonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageMode => $composableBuilder(
    column: $table.languageMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedStateCode => $composableBuilder(
    column: $table.selectedStateCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calculationTradition => $composableBuilder(
    column: $table.calculationTradition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ayanamsaSpecId => $composableBuilder(
    column: $table.ayanamsaSpecId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sunriseConvention => $composableBuilder(
    column: $table.sunriseConvention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get observerElevationDipEnabled => $composableBuilder(
    column: $table.observerElevationDipEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dayLabelPolicy => $composableBuilder(
    column: $table.dayLabelPolicy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get monthNaming => $composableBuilder(
    column: $table.monthNaming,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get samvatsaraScheme => $composableBuilder(
    column: $table.samvatsaraScheme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ayanaScheme => $composableBuilder(
    column: $table.ayanaScheme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruthuvuScheme => $composableBuilder(
    column: $table.ruthuvuScheme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get festivalTradition => $composableBuilder(
    column: $table.festivalTradition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sankrantiRulePack => $composableBuilder(
    column: $table.sankrantiRulePack,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get use24hFormat => $composableBuilder(
    column: $table.use24hFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtcMs => $composableBuilder(
    column: $table.updatedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocationsTableOrderingComposer get activeLocationId {
    final $$LocationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activeLocationId,
      referencedTable: $db.locations,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocationsTableOrderingComposer(
            $db: $db,
            $table: $db.locations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get singletonId => $composableBuilder(
    column: $table.singletonId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get languageMode => $composableBuilder(
    column: $table.languageMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectedStateCode => $composableBuilder(
    column: $table.selectedStateCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get calculationTradition => $composableBuilder(
    column: $table.calculationTradition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ayanamsaSpecId => $composableBuilder(
    column: $table.ayanamsaSpecId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sunriseConvention => $composableBuilder(
    column: $table.sunriseConvention,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get observerElevationDipEnabled => $composableBuilder(
    column: $table.observerElevationDipEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dayLabelPolicy => $composableBuilder(
    column: $table.dayLabelPolicy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get monthNaming => $composableBuilder(
    column: $table.monthNaming,
    builder: (column) => column,
  );

  GeneratedColumn<String> get samvatsaraScheme => $composableBuilder(
    column: $table.samvatsaraScheme,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ayanaScheme => $composableBuilder(
    column: $table.ayanaScheme,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruthuvuScheme => $composableBuilder(
    column: $table.ruthuvuScheme,
    builder: (column) => column,
  );

  GeneratedColumn<String> get festivalTradition => $composableBuilder(
    column: $table.festivalTradition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sankrantiRulePack => $composableBuilder(
    column: $table.sankrantiRulePack,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<bool> get use24hFormat => $composableBuilder(
    column: $table.use24hFormat,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtcMs => $composableBuilder(
    column: $table.updatedAtUtcMs,
    builder: (column) => column,
  );

  $$LocationsTableAnnotationComposer get activeLocationId {
    final $$LocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activeLocationId,
      referencedTable: $db.locations,
      getReferencedColumn: (t) => t.locationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.locations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserPreferencesTable,
          UserPreference,
          $$UserPreferencesTableFilterComposer,
          $$UserPreferencesTableOrderingComposer,
          $$UserPreferencesTableAnnotationComposer,
          $$UserPreferencesTableCreateCompanionBuilder,
          $$UserPreferencesTableUpdateCompanionBuilder,
          (UserPreference, $$UserPreferencesTableReferences),
          UserPreference,
          PrefetchHooks Function({bool activeLocationId})
        > {
  $$UserPreferencesTableTableManager(
    _$AppDatabase db,
    $UserPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> singletonId = const Value.absent(),
                Value<String> languageMode = const Value.absent(),
                Value<int> activeLocationId = const Value.absent(),
                Value<String> selectedStateCode = const Value.absent(),
                Value<String> calculationTradition = const Value.absent(),
                Value<String> ayanamsaSpecId = const Value.absent(),
                Value<String> sunriseConvention = const Value.absent(),
                Value<bool> observerElevationDipEnabled = const Value.absent(),
                Value<String> dayLabelPolicy = const Value.absent(),
                Value<String> monthNaming = const Value.absent(),
                Value<String> samvatsaraScheme = const Value.absent(),
                Value<String> ayanaScheme = const Value.absent(),
                Value<String> ruthuvuScheme = const Value.absent(),
                Value<String> festivalTradition = const Value.absent(),
                Value<String> sankrantiRulePack = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> use24hFormat = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<int> updatedAtUtcMs = const Value.absent(),
              }) => UserPreferencesCompanion(
                singletonId: singletonId,
                languageMode: languageMode,
                activeLocationId: activeLocationId,
                selectedStateCode: selectedStateCode,
                calculationTradition: calculationTradition,
                ayanamsaSpecId: ayanamsaSpecId,
                sunriseConvention: sunriseConvention,
                observerElevationDipEnabled: observerElevationDipEnabled,
                dayLabelPolicy: dayLabelPolicy,
                monthNaming: monthNaming,
                samvatsaraScheme: samvatsaraScheme,
                ayanaScheme: ayanaScheme,
                ruthuvuScheme: ruthuvuScheme,
                festivalTradition: festivalTradition,
                sankrantiRulePack: sankrantiRulePack,
                themeMode: themeMode,
                use24hFormat: use24hFormat,
                notificationsEnabled: notificationsEnabled,
                updatedAtUtcMs: updatedAtUtcMs,
              ),
          createCompanionCallback:
              ({
                Value<int> singletonId = const Value.absent(),
                Value<String> languageMode = const Value.absent(),
                required int activeLocationId,
                Value<String> selectedStateCode = const Value.absent(),
                Value<String> calculationTradition = const Value.absent(),
                Value<String> ayanamsaSpecId = const Value.absent(),
                Value<String> sunriseConvention = const Value.absent(),
                Value<bool> observerElevationDipEnabled = const Value.absent(),
                Value<String> dayLabelPolicy = const Value.absent(),
                Value<String> monthNaming = const Value.absent(),
                Value<String> samvatsaraScheme = const Value.absent(),
                Value<String> ayanaScheme = const Value.absent(),
                Value<String> ruthuvuScheme = const Value.absent(),
                Value<String> festivalTradition = const Value.absent(),
                Value<String> sankrantiRulePack = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> use24hFormat = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                required int updatedAtUtcMs,
              }) => UserPreferencesCompanion.insert(
                singletonId: singletonId,
                languageMode: languageMode,
                activeLocationId: activeLocationId,
                selectedStateCode: selectedStateCode,
                calculationTradition: calculationTradition,
                ayanamsaSpecId: ayanamsaSpecId,
                sunriseConvention: sunriseConvention,
                observerElevationDipEnabled: observerElevationDipEnabled,
                dayLabelPolicy: dayLabelPolicy,
                monthNaming: monthNaming,
                samvatsaraScheme: samvatsaraScheme,
                ayanaScheme: ayanaScheme,
                ruthuvuScheme: ruthuvuScheme,
                festivalTradition: festivalTradition,
                sankrantiRulePack: sankrantiRulePack,
                themeMode: themeMode,
                use24hFormat: use24hFormat,
                notificationsEnabled: notificationsEnabled,
                updatedAtUtcMs: updatedAtUtcMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserPreferencesTable, UserPreference>(table),
                  $$UserPreferencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({activeLocationId = false}) {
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
                    if (activeLocationId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.activeLocationId,
                                referencedTable:
                                    $$UserPreferencesTableReferences
                                        ._activeLocationIdTable(db),
                                referencedColumn:
                                    $$UserPreferencesTableReferences
                                        ._activeLocationIdTable(db)
                                        .locationId,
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

typedef $$UserPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserPreferencesTable,
      UserPreference,
      $$UserPreferencesTableFilterComposer,
      $$UserPreferencesTableOrderingComposer,
      $$UserPreferencesTableAnnotationComposer,
      $$UserPreferencesTableCreateCompanionBuilder,
      $$UserPreferencesTableUpdateCompanionBuilder,
      (UserPreference, $$UserPreferencesTableReferences),
      UserPreference,
      PrefetchHooks Function({bool activeLocationId})
    >;
typedef $$AstroEventCacheTableCreateCompanionBuilder =
    AstroEventCacheCompanion Function({
      required String engineVersion,
      Value<String> ayanamsaSpecId,
      required String kind,
      required int utcMs,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$AstroEventCacheTableUpdateCompanionBuilder =
    AstroEventCacheCompanion Function({
      Value<String> engineVersion,
      Value<String> ayanamsaSpecId,
      Value<String> kind,
      Value<int> utcMs,
      Value<String> payloadJson,
      Value<int> rowid,
    });

class $$AstroEventCacheTableFilterComposer
    extends Composer<_$AppDatabase, $AstroEventCacheTable> {
  $$AstroEventCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ayanamsaSpecId => $composableBuilder(
    column: $table.ayanamsaSpecId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcMs => $composableBuilder(
    column: $table.utcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AstroEventCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $AstroEventCacheTable> {
  $$AstroEventCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ayanamsaSpecId => $composableBuilder(
    column: $table.ayanamsaSpecId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcMs => $composableBuilder(
    column: $table.utcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AstroEventCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $AstroEventCacheTable> {
  $$AstroEventCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ayanamsaSpecId => $composableBuilder(
    column: $table.ayanamsaSpecId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get utcMs =>
      $composableBuilder(column: $table.utcMs, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );
}

class $$AstroEventCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AstroEventCacheTable,
          AstroEventCacheData,
          $$AstroEventCacheTableFilterComposer,
          $$AstroEventCacheTableOrderingComposer,
          $$AstroEventCacheTableAnnotationComposer,
          $$AstroEventCacheTableCreateCompanionBuilder,
          $$AstroEventCacheTableUpdateCompanionBuilder,
          (
            AstroEventCacheData,
            BaseReferences<
              _$AppDatabase,
              $AstroEventCacheTable,
              AstroEventCacheData
            >,
          ),
          AstroEventCacheData,
          PrefetchHooks Function()
        > {
  $$AstroEventCacheTableTableManager(
    _$AppDatabase db,
    $AstroEventCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AstroEventCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AstroEventCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AstroEventCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> engineVersion = const Value.absent(),
                Value<String> ayanamsaSpecId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> utcMs = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AstroEventCacheCompanion(
                engineVersion: engineVersion,
                ayanamsaSpecId: ayanamsaSpecId,
                kind: kind,
                utcMs: utcMs,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String engineVersion,
                Value<String> ayanamsaSpecId = const Value.absent(),
                required String kind,
                required int utcMs,
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => AstroEventCacheCompanion.insert(
                engineVersion: engineVersion,
                ayanamsaSpecId: ayanamsaSpecId,
                kind: kind,
                utcMs: utcMs,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AstroEventCacheTable, AstroEventCacheData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $AstroEventCacheTable,
                    AstroEventCacheData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AstroEventCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AstroEventCacheTable,
      AstroEventCacheData,
      $$AstroEventCacheTableFilterComposer,
      $$AstroEventCacheTableOrderingComposer,
      $$AstroEventCacheTableAnnotationComposer,
      $$AstroEventCacheTableCreateCompanionBuilder,
      $$AstroEventCacheTableUpdateCompanionBuilder,
      (
        AstroEventCacheData,
        BaseReferences<
          _$AppDatabase,
          $AstroEventCacheTable,
          AstroEventCacheData
        >,
      ),
      AstroEventCacheData,
      PrefetchHooks Function()
    >;
typedef $$DayCacheTableCreateCompanionBuilder =
    DayCacheCompanion Function({
      required int profileId,
      required String gregorianDate,
      required int epochDay,
      required int samvatsaraIndex,
      required int teluguMonthIndex,
      Value<int?> secondaryTeluguMonthIndex,
      required bool isAdhikaMasam,
      required bool isKshayaMasam,
      required int udayaTithiIndex,
      required int udayaNakshatraIndex,
      required bool isPournami,
      required bool isAmavasya,
      Value<int?> sankramanaRashiIndex,
      Value<int?> sunriseUtcMs,
      Value<int?> sunsetUtcMs,
      Value<int> borderlineFlags,
      Value<double> deltaTUncertaintyS,
      required String payloadJson,
      required int calculatedAtUtcMs,
      Value<int> rowid,
    });
typedef $$DayCacheTableUpdateCompanionBuilder =
    DayCacheCompanion Function({
      Value<int> profileId,
      Value<String> gregorianDate,
      Value<int> epochDay,
      Value<int> samvatsaraIndex,
      Value<int> teluguMonthIndex,
      Value<int?> secondaryTeluguMonthIndex,
      Value<bool> isAdhikaMasam,
      Value<bool> isKshayaMasam,
      Value<int> udayaTithiIndex,
      Value<int> udayaNakshatraIndex,
      Value<bool> isPournami,
      Value<bool> isAmavasya,
      Value<int?> sankramanaRashiIndex,
      Value<int?> sunriseUtcMs,
      Value<int?> sunsetUtcMs,
      Value<int> borderlineFlags,
      Value<double> deltaTUncertaintyS,
      Value<String> payloadJson,
      Value<int> calculatedAtUtcMs,
      Value<int> rowid,
    });

final class $$DayCacheTableReferences
    extends BaseReferences<_$AppDatabase, $DayCacheTable, DayCacheData> {
  $$DayCacheTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CalculationProfilesTable _profileIdTable(_$AppDatabase db) => db
      .calculationProfiles
      .createAlias('day_cache__profile_id__calculation_profiles__profile_id');

  $$CalculationProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<int>('profile_id')!;

    final manager = $$CalculationProfilesTableTableManager(
      $_db,
      $_db.calculationProfiles,
    ).filter((f) => f.profileId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DayCacheTableFilterComposer
    extends Composer<_$AppDatabase, $DayCacheTable> {
  $$DayCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get gregorianDate => $composableBuilder(
    column: $table.gregorianDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get epochDay => $composableBuilder(
    column: $table.epochDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get samvatsaraIndex => $composableBuilder(
    column: $table.samvatsaraIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get teluguMonthIndex => $composableBuilder(
    column: $table.teluguMonthIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get secondaryTeluguMonthIndex => $composableBuilder(
    column: $table.secondaryTeluguMonthIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAdhikaMasam => $composableBuilder(
    column: $table.isAdhikaMasam,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isKshayaMasam => $composableBuilder(
    column: $table.isKshayaMasam,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get udayaTithiIndex => $composableBuilder(
    column: $table.udayaTithiIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get udayaNakshatraIndex => $composableBuilder(
    column: $table.udayaNakshatraIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPournami => $composableBuilder(
    column: $table.isPournami,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAmavasya => $composableBuilder(
    column: $table.isAmavasya,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sankramanaRashiIndex => $composableBuilder(
    column: $table.sankramanaRashiIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sunriseUtcMs => $composableBuilder(
    column: $table.sunriseUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sunsetUtcMs => $composableBuilder(
    column: $table.sunsetUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get borderlineFlags => $composableBuilder(
    column: $table.borderlineFlags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get deltaTUncertaintyS => $composableBuilder(
    column: $table.deltaTUncertaintyS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get calculatedAtUtcMs => $composableBuilder(
    column: $table.calculatedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );

  $$CalculationProfilesTableFilterComposer get profileId {
    final $$CalculationProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.calculationProfiles,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CalculationProfilesTableFilterComposer(
            $db: $db,
            $table: $db.calculationProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $DayCacheTable> {
  $$DayCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get gregorianDate => $composableBuilder(
    column: $table.gregorianDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get epochDay => $composableBuilder(
    column: $table.epochDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get samvatsaraIndex => $composableBuilder(
    column: $table.samvatsaraIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get teluguMonthIndex => $composableBuilder(
    column: $table.teluguMonthIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get secondaryTeluguMonthIndex => $composableBuilder(
    column: $table.secondaryTeluguMonthIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAdhikaMasam => $composableBuilder(
    column: $table.isAdhikaMasam,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isKshayaMasam => $composableBuilder(
    column: $table.isKshayaMasam,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get udayaTithiIndex => $composableBuilder(
    column: $table.udayaTithiIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get udayaNakshatraIndex => $composableBuilder(
    column: $table.udayaNakshatraIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPournami => $composableBuilder(
    column: $table.isPournami,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAmavasya => $composableBuilder(
    column: $table.isAmavasya,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sankramanaRashiIndex => $composableBuilder(
    column: $table.sankramanaRashiIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sunriseUtcMs => $composableBuilder(
    column: $table.sunriseUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sunsetUtcMs => $composableBuilder(
    column: $table.sunsetUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get borderlineFlags => $composableBuilder(
    column: $table.borderlineFlags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get deltaTUncertaintyS => $composableBuilder(
    column: $table.deltaTUncertaintyS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get calculatedAtUtcMs => $composableBuilder(
    column: $table.calculatedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$CalculationProfilesTableOrderingComposer get profileId {
    final $$CalculationProfilesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.profileId,
          referencedTable: $db.calculationProfiles,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CalculationProfilesTableOrderingComposer(
                $db: $db,
                $table: $db.calculationProfiles,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$DayCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayCacheTable> {
  $$DayCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get gregorianDate => $composableBuilder(
    column: $table.gregorianDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get epochDay =>
      $composableBuilder(column: $table.epochDay, builder: (column) => column);

  GeneratedColumn<int> get samvatsaraIndex => $composableBuilder(
    column: $table.samvatsaraIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get teluguMonthIndex => $composableBuilder(
    column: $table.teluguMonthIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get secondaryTeluguMonthIndex => $composableBuilder(
    column: $table.secondaryTeluguMonthIndex,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAdhikaMasam => $composableBuilder(
    column: $table.isAdhikaMasam,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isKshayaMasam => $composableBuilder(
    column: $table.isKshayaMasam,
    builder: (column) => column,
  );

  GeneratedColumn<int> get udayaTithiIndex => $composableBuilder(
    column: $table.udayaTithiIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get udayaNakshatraIndex => $composableBuilder(
    column: $table.udayaNakshatraIndex,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPournami => $composableBuilder(
    column: $table.isPournami,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAmavasya => $composableBuilder(
    column: $table.isAmavasya,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sankramanaRashiIndex => $composableBuilder(
    column: $table.sankramanaRashiIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sunriseUtcMs => $composableBuilder(
    column: $table.sunriseUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sunsetUtcMs => $composableBuilder(
    column: $table.sunsetUtcMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get borderlineFlags => $composableBuilder(
    column: $table.borderlineFlags,
    builder: (column) => column,
  );

  GeneratedColumn<double> get deltaTUncertaintyS => $composableBuilder(
    column: $table.deltaTUncertaintyS,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get calculatedAtUtcMs => $composableBuilder(
    column: $table.calculatedAtUtcMs,
    builder: (column) => column,
  );

  $$CalculationProfilesTableAnnotationComposer get profileId {
    final $$CalculationProfilesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.profileId,
          referencedTable: $db.calculationProfiles,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CalculationProfilesTableAnnotationComposer(
                $db: $db,
                $table: $db.calculationProfiles,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$DayCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayCacheTable,
          DayCacheData,
          $$DayCacheTableFilterComposer,
          $$DayCacheTableOrderingComposer,
          $$DayCacheTableAnnotationComposer,
          $$DayCacheTableCreateCompanionBuilder,
          $$DayCacheTableUpdateCompanionBuilder,
          (DayCacheData, $$DayCacheTableReferences),
          DayCacheData,
          PrefetchHooks Function({bool profileId})
        > {
  $$DayCacheTableTableManager(_$AppDatabase db, $DayCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<String> gregorianDate = const Value.absent(),
                Value<int> epochDay = const Value.absent(),
                Value<int> samvatsaraIndex = const Value.absent(),
                Value<int> teluguMonthIndex = const Value.absent(),
                Value<int?> secondaryTeluguMonthIndex = const Value.absent(),
                Value<bool> isAdhikaMasam = const Value.absent(),
                Value<bool> isKshayaMasam = const Value.absent(),
                Value<int> udayaTithiIndex = const Value.absent(),
                Value<int> udayaNakshatraIndex = const Value.absent(),
                Value<bool> isPournami = const Value.absent(),
                Value<bool> isAmavasya = const Value.absent(),
                Value<int?> sankramanaRashiIndex = const Value.absent(),
                Value<int?> sunriseUtcMs = const Value.absent(),
                Value<int?> sunsetUtcMs = const Value.absent(),
                Value<int> borderlineFlags = const Value.absent(),
                Value<double> deltaTUncertaintyS = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> calculatedAtUtcMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayCacheCompanion(
                profileId: profileId,
                gregorianDate: gregorianDate,
                epochDay: epochDay,
                samvatsaraIndex: samvatsaraIndex,
                teluguMonthIndex: teluguMonthIndex,
                secondaryTeluguMonthIndex: secondaryTeluguMonthIndex,
                isAdhikaMasam: isAdhikaMasam,
                isKshayaMasam: isKshayaMasam,
                udayaTithiIndex: udayaTithiIndex,
                udayaNakshatraIndex: udayaNakshatraIndex,
                isPournami: isPournami,
                isAmavasya: isAmavasya,
                sankramanaRashiIndex: sankramanaRashiIndex,
                sunriseUtcMs: sunriseUtcMs,
                sunsetUtcMs: sunsetUtcMs,
                borderlineFlags: borderlineFlags,
                deltaTUncertaintyS: deltaTUncertaintyS,
                payloadJson: payloadJson,
                calculatedAtUtcMs: calculatedAtUtcMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int profileId,
                required String gregorianDate,
                required int epochDay,
                required int samvatsaraIndex,
                required int teluguMonthIndex,
                Value<int?> secondaryTeluguMonthIndex = const Value.absent(),
                required bool isAdhikaMasam,
                required bool isKshayaMasam,
                required int udayaTithiIndex,
                required int udayaNakshatraIndex,
                required bool isPournami,
                required bool isAmavasya,
                Value<int?> sankramanaRashiIndex = const Value.absent(),
                Value<int?> sunriseUtcMs = const Value.absent(),
                Value<int?> sunsetUtcMs = const Value.absent(),
                Value<int> borderlineFlags = const Value.absent(),
                Value<double> deltaTUncertaintyS = const Value.absent(),
                required String payloadJson,
                required int calculatedAtUtcMs,
                Value<int> rowid = const Value.absent(),
              }) => DayCacheCompanion.insert(
                profileId: profileId,
                gregorianDate: gregorianDate,
                epochDay: epochDay,
                samvatsaraIndex: samvatsaraIndex,
                teluguMonthIndex: teluguMonthIndex,
                secondaryTeluguMonthIndex: secondaryTeluguMonthIndex,
                isAdhikaMasam: isAdhikaMasam,
                isKshayaMasam: isKshayaMasam,
                udayaTithiIndex: udayaTithiIndex,
                udayaNakshatraIndex: udayaNakshatraIndex,
                isPournami: isPournami,
                isAmavasya: isAmavasya,
                sankramanaRashiIndex: sankramanaRashiIndex,
                sunriseUtcMs: sunriseUtcMs,
                sunsetUtcMs: sunsetUtcMs,
                borderlineFlags: borderlineFlags,
                deltaTUncertaintyS: deltaTUncertaintyS,
                payloadJson: payloadJson,
                calculatedAtUtcMs: calculatedAtUtcMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayCacheTable, DayCacheData>(table),
                  $$DayCacheTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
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
                    if (profileId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.profileId,
                                referencedTable: $$DayCacheTableReferences
                                    ._profileIdTable(db),
                                referencedColumn: $$DayCacheTableReferences
                                    ._profileIdTable(db)
                                    .profileId,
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

typedef $$DayCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayCacheTable,
      DayCacheData,
      $$DayCacheTableFilterComposer,
      $$DayCacheTableOrderingComposer,
      $$DayCacheTableAnnotationComposer,
      $$DayCacheTableCreateCompanionBuilder,
      $$DayCacheTableUpdateCompanionBuilder,
      (DayCacheData, $$DayCacheTableReferences),
      DayCacheData,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$DatasetVersionsTableCreateCompanionBuilder =
    DatasetVersionsCompanion Function({
      required String datasetId,
      required String schemaVersion,
      required String contentVersion,
      required String sha256Hex,
      Value<String?> signatureHex,
      required int appliedAtUtcMs,
      Value<int> rowid,
    });
typedef $$DatasetVersionsTableUpdateCompanionBuilder =
    DatasetVersionsCompanion Function({
      Value<String> datasetId,
      Value<String> schemaVersion,
      Value<String> contentVersion,
      Value<String> sha256Hex,
      Value<String?> signatureHex,
      Value<int> appliedAtUtcMs,
      Value<int> rowid,
    });

class $$DatasetVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $DatasetVersionsTable> {
  $$DatasetVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get datasetId => $composableBuilder(
    column: $table.datasetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256Hex => $composableBuilder(
    column: $table.sha256Hex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signatureHex => $composableBuilder(
    column: $table.signatureHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get appliedAtUtcMs => $composableBuilder(
    column: $table.appliedAtUtcMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DatasetVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DatasetVersionsTable> {
  $$DatasetVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get datasetId => $composableBuilder(
    column: $table.datasetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256Hex => $composableBuilder(
    column: $table.sha256Hex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signatureHex => $composableBuilder(
    column: $table.signatureHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get appliedAtUtcMs => $composableBuilder(
    column: $table.appliedAtUtcMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DatasetVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DatasetVersionsTable> {
  $$DatasetVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get datasetId =>
      $composableBuilder(column: $table.datasetId, builder: (column) => column);

  GeneratedColumn<String> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentVersion => $composableBuilder(
    column: $table.contentVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha256Hex =>
      $composableBuilder(column: $table.sha256Hex, builder: (column) => column);

  GeneratedColumn<String> get signatureHex => $composableBuilder(
    column: $table.signatureHex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get appliedAtUtcMs => $composableBuilder(
    column: $table.appliedAtUtcMs,
    builder: (column) => column,
  );
}

class $$DatasetVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DatasetVersionsTable,
          DatasetVersion,
          $$DatasetVersionsTableFilterComposer,
          $$DatasetVersionsTableOrderingComposer,
          $$DatasetVersionsTableAnnotationComposer,
          $$DatasetVersionsTableCreateCompanionBuilder,
          $$DatasetVersionsTableUpdateCompanionBuilder,
          (
            DatasetVersion,
            BaseReferences<
              _$AppDatabase,
              $DatasetVersionsTable,
              DatasetVersion
            >,
          ),
          DatasetVersion,
          PrefetchHooks Function()
        > {
  $$DatasetVersionsTableTableManager(
    _$AppDatabase db,
    $DatasetVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DatasetVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DatasetVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DatasetVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> datasetId = const Value.absent(),
                Value<String> schemaVersion = const Value.absent(),
                Value<String> contentVersion = const Value.absent(),
                Value<String> sha256Hex = const Value.absent(),
                Value<String?> signatureHex = const Value.absent(),
                Value<int> appliedAtUtcMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DatasetVersionsCompanion(
                datasetId: datasetId,
                schemaVersion: schemaVersion,
                contentVersion: contentVersion,
                sha256Hex: sha256Hex,
                signatureHex: signatureHex,
                appliedAtUtcMs: appliedAtUtcMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String datasetId,
                required String schemaVersion,
                required String contentVersion,
                required String sha256Hex,
                Value<String?> signatureHex = const Value.absent(),
                required int appliedAtUtcMs,
                Value<int> rowid = const Value.absent(),
              }) => DatasetVersionsCompanion.insert(
                datasetId: datasetId,
                schemaVersion: schemaVersion,
                contentVersion: contentVersion,
                sha256Hex: sha256Hex,
                signatureHex: signatureHex,
                appliedAtUtcMs: appliedAtUtcMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DatasetVersionsTable, DatasetVersion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DatasetVersionsTable,
                    DatasetVersion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DatasetVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DatasetVersionsTable,
      DatasetVersion,
      $$DatasetVersionsTableFilterComposer,
      $$DatasetVersionsTableOrderingComposer,
      $$DatasetVersionsTableAnnotationComposer,
      $$DatasetVersionsTableCreateCompanionBuilder,
      $$DatasetVersionsTableUpdateCompanionBuilder,
      (
        DatasetVersion,
        BaseReferences<_$AppDatabase, $DatasetVersionsTable, DatasetVersion>,
      ),
      DatasetVersion,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SamvatsarasTableTableManager get samvatsaras =>
      $$SamvatsarasTableTableManager(_db, _db.samvatsaras);
  $$RuthuvusTableTableManager get ruthuvus =>
      $$RuthuvusTableTableManager(_db, _db.ruthuvus);
  $$AyanasTableTableManager get ayanas =>
      $$AyanasTableTableManager(_db, _db.ayanas);
  $$TeluguMonthsTableTableManager get teluguMonths =>
      $$TeluguMonthsTableTableManager(_db, _db.teluguMonths);
  $$TithisTableTableManager get tithis =>
      $$TithisTableTableManager(_db, _db.tithis);
  $$NakshatrasTableTableManager get nakshatras =>
      $$NakshatrasTableTableManager(_db, _db.nakshatras);
  $$YogasTableTableManager get yogas =>
      $$YogasTableTableManager(_db, _db.yogas);
  $$KaranasTableTableManager get karanas =>
      $$KaranasTableTableManager(_db, _db.karanas);
  $$VaaramsTableTableManager get vaarams =>
      $$VaaramsTableTableManager(_db, _db.vaarams);
  $$RashisTableTableManager get rashis =>
      $$RashisTableTableManager(_db, _db.rashis);
  $$FestivalDefinitionsTableTableManager get festivalDefinitions =>
      $$FestivalDefinitionsTableTableManager(_db, _db.festivalDefinitions);
  $$FestivalCalculationRulesTableTableManager get festivalCalculationRules =>
      $$FestivalCalculationRulesTableTableManager(
        _db,
        _db.festivalCalculationRules,
      );
  $$LocationsTableTableManager get locations =>
      $$LocationsTableTableManager(_db, _db.locations);
  $$CalculationProfilesTableTableManager get calculationProfiles =>
      $$CalculationProfilesTableTableManager(_db, _db.calculationProfiles);
  $$FestivalOccurrencesTableTableManager get festivalOccurrences =>
      $$FestivalOccurrencesTableTableManager(_db, _db.festivalOccurrences);
  $$NationalHolidaysTableTableManager get nationalHolidays =>
      $$NationalHolidaysTableTableManager(_db, _db.nationalHolidays);
  $$StateHolidaysTableTableManager get stateHolidays =>
      $$StateHolidaysTableTableManager(_db, _db.stateHolidays);
  $$UserPreferencesTableTableManager get userPreferences =>
      $$UserPreferencesTableTableManager(_db, _db.userPreferences);
  $$AstroEventCacheTableTableManager get astroEventCache =>
      $$AstroEventCacheTableTableManager(_db, _db.astroEventCache);
  $$DayCacheTableTableManager get dayCache =>
      $$DayCacheTableTableManager(_db, _db.dayCache);
  $$DatasetVersionsTableTableManager get datasetVersions =>
      $$DatasetVersionsTableTableManager(_db, _db.datasetVersions);
}
