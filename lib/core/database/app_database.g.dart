// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SongsTable extends Songs with TableInfo<$SongsTable, Song> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 255),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
      'artist', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _musicalKeyMeta =
      const VerificationMeta('musicalKey');
  @override
  late final GeneratedColumn<String> musicalKey = GeneratedColumn<String>(
      'musical_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _defaultBpmMeta =
      const VerificationMeta('defaultBpm');
  @override
  late final GeneratedColumn<int> defaultBpm = GeneratedColumn<int>(
      'default_bpm', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(120));
  static const VerificationMeta _timeSignatureMeta =
      const VerificationMeta('timeSignature');
  @override
  late final GeneratedColumn<String> timeSignature = GeneratedColumn<String>(
      'time_signature', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('4/4'));
  static const VerificationMeta _barsPerLineMeta =
      const VerificationMeta('barsPerLine');
  @override
  late final GeneratedColumn<int> barsPerLine = GeneratedColumn<int>(
      'bars_per_line', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(4));
  static const VerificationMeta _sectionsMeta =
      const VerificationMeta('sections');
  @override
  late final GeneratedColumn<String> sections = GeneratedColumn<String>(
      'sections', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _importedFilePathMeta =
      const VerificationMeta('importedFilePath');
  @override
  late final GeneratedColumn<String> importedFilePath = GeneratedColumn<String>(
      'imported_file_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _backingTrackPathMeta =
      const VerificationMeta('backingTrackPath');
  @override
  late final GeneratedColumn<String> backingTrackPath = GeneratedColumn<String>(
      'backing_track_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _backingTrackOffsetMeta =
      const VerificationMeta('backingTrackOffset');
  @override
  late final GeneratedColumn<double> backingTrackOffset =
      GeneratedColumn<double>('backing_track_offset', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _backingTrackIntroDurationMeta =
      const VerificationMeta('backingTrackIntroDuration');
  @override
  late final GeneratedColumn<double> backingTrackIntroDuration =
      GeneratedColumn<double>('backing_track_intro_duration', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _backingTrackSectionMapMeta =
      const VerificationMeta('backingTrackSectionMap');
  @override
  late final GeneratedColumn<String> backingTrackSectionMap =
      GeneratedColumn<String>('backing_track_section_map', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _usageCountMeta =
      const VerificationMeta('usageCount');
  @override
  late final GeneratedColumn<int> usageCount = GeneratedColumn<int>(
      'usage_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        artist,
        musicalKey,
        defaultBpm,
        timeSignature,
        barsPerLine,
        sections,
        importedFilePath,
        backingTrackPath,
        backingTrackOffset,
        backingTrackIntroDuration,
        backingTrackSectionMap,
        usageCount,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'songs';
  @override
  VerificationContext validateIntegrity(Insertable<Song> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(_artistMeta,
          artist.isAcceptableOrUnknown(data['artist']!, _artistMeta));
    }
    if (data.containsKey('musical_key')) {
      context.handle(
          _musicalKeyMeta,
          musicalKey.isAcceptableOrUnknown(
              data['musical_key']!, _musicalKeyMeta));
    }
    if (data.containsKey('default_bpm')) {
      context.handle(
          _defaultBpmMeta,
          defaultBpm.isAcceptableOrUnknown(
              data['default_bpm']!, _defaultBpmMeta));
    }
    if (data.containsKey('time_signature')) {
      context.handle(
          _timeSignatureMeta,
          timeSignature.isAcceptableOrUnknown(
              data['time_signature']!, _timeSignatureMeta));
    }
    if (data.containsKey('bars_per_line')) {
      context.handle(
          _barsPerLineMeta,
          barsPerLine.isAcceptableOrUnknown(
              data['bars_per_line']!, _barsPerLineMeta));
    }
    if (data.containsKey('sections')) {
      context.handle(_sectionsMeta,
          sections.isAcceptableOrUnknown(data['sections']!, _sectionsMeta));
    }
    if (data.containsKey('imported_file_path')) {
      context.handle(
          _importedFilePathMeta,
          importedFilePath.isAcceptableOrUnknown(
              data['imported_file_path']!, _importedFilePathMeta));
    }
    if (data.containsKey('backing_track_path')) {
      context.handle(
          _backingTrackPathMeta,
          backingTrackPath.isAcceptableOrUnknown(
              data['backing_track_path']!, _backingTrackPathMeta));
    }
    if (data.containsKey('backing_track_offset')) {
      context.handle(
          _backingTrackOffsetMeta,
          backingTrackOffset.isAcceptableOrUnknown(
              data['backing_track_offset']!, _backingTrackOffsetMeta));
    }
    if (data.containsKey('backing_track_intro_duration')) {
      context.handle(
          _backingTrackIntroDurationMeta,
          backingTrackIntroDuration.isAcceptableOrUnknown(
              data['backing_track_intro_duration']!,
              _backingTrackIntroDurationMeta));
    }
    if (data.containsKey('backing_track_section_map')) {
      context.handle(
          _backingTrackSectionMapMeta,
          backingTrackSectionMap.isAcceptableOrUnknown(
              data['backing_track_section_map']!, _backingTrackSectionMapMeta));
    }
    if (data.containsKey('usage_count')) {
      context.handle(
          _usageCountMeta,
          usageCount.isAcceptableOrUnknown(
              data['usage_count']!, _usageCountMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Song map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Song(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      artist: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}artist']),
      musicalKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}musical_key']),
      defaultBpm: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}default_bpm'])!,
      timeSignature: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}time_signature'])!,
      barsPerLine: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}bars_per_line'])!,
      sections: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sections'])!,
      importedFilePath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}imported_file_path']),
      backingTrackPath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}backing_track_path']),
      backingTrackOffset: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}backing_track_offset']),
      backingTrackIntroDuration: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}backing_track_intro_duration']),
      backingTrackSectionMap: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}backing_track_section_map']),
      usageCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}usage_count'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SongsTable createAlias(String alias) {
    return $SongsTable(attachedDatabase, alias);
  }
}

class Song extends DataClass implements Insertable<Song> {
  final int id;
  final String title;
  final String? artist;
  final String? musicalKey;
  final int defaultBpm;
  final String timeSignature;
  final int barsPerLine;
  final String sections;
  final String? importedFilePath;
  final String? backingTrackPath;
  final double? backingTrackOffset;
  final double? backingTrackIntroDuration;
  final String? backingTrackSectionMap;
  final int usageCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Song(
      {required this.id,
      required this.title,
      this.artist,
      this.musicalKey,
      required this.defaultBpm,
      required this.timeSignature,
      required this.barsPerLine,
      required this.sections,
      this.importedFilePath,
      this.backingTrackPath,
      this.backingTrackOffset,
      this.backingTrackIntroDuration,
      this.backingTrackSectionMap,
      required this.usageCount,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    if (!nullToAbsent || musicalKey != null) {
      map['musical_key'] = Variable<String>(musicalKey);
    }
    map['default_bpm'] = Variable<int>(defaultBpm);
    map['time_signature'] = Variable<String>(timeSignature);
    map['bars_per_line'] = Variable<int>(barsPerLine);
    map['sections'] = Variable<String>(sections);
    if (!nullToAbsent || importedFilePath != null) {
      map['imported_file_path'] = Variable<String>(importedFilePath);
    }
    if (!nullToAbsent || backingTrackPath != null) {
      map['backing_track_path'] = Variable<String>(backingTrackPath);
    }
    if (!nullToAbsent || backingTrackOffset != null) {
      map['backing_track_offset'] = Variable<double>(backingTrackOffset);
    }
    if (!nullToAbsent || backingTrackIntroDuration != null) {
      map['backing_track_intro_duration'] =
          Variable<double>(backingTrackIntroDuration);
    }
    if (!nullToAbsent || backingTrackSectionMap != null) {
      map['backing_track_section_map'] =
          Variable<String>(backingTrackSectionMap);
    }
    map['usage_count'] = Variable<int>(usageCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SongsCompanion toCompanion(bool nullToAbsent) {
    return SongsCompanion(
      id: Value(id),
      title: Value(title),
      artist:
          artist == null && nullToAbsent ? const Value.absent() : Value(artist),
      musicalKey: musicalKey == null && nullToAbsent
          ? const Value.absent()
          : Value(musicalKey),
      defaultBpm: Value(defaultBpm),
      timeSignature: Value(timeSignature),
      barsPerLine: Value(barsPerLine),
      sections: Value(sections),
      importedFilePath: importedFilePath == null && nullToAbsent
          ? const Value.absent()
          : Value(importedFilePath),
      backingTrackPath: backingTrackPath == null && nullToAbsent
          ? const Value.absent()
          : Value(backingTrackPath),
      backingTrackOffset: backingTrackOffset == null && nullToAbsent
          ? const Value.absent()
          : Value(backingTrackOffset),
      backingTrackIntroDuration:
          backingTrackIntroDuration == null && nullToAbsent
              ? const Value.absent()
              : Value(backingTrackIntroDuration),
      backingTrackSectionMap: backingTrackSectionMap == null && nullToAbsent
          ? const Value.absent()
          : Value(backingTrackSectionMap),
      usageCount: Value(usageCount),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Song.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Song(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String?>(json['artist']),
      musicalKey: serializer.fromJson<String?>(json['musicalKey']),
      defaultBpm: serializer.fromJson<int>(json['defaultBpm']),
      timeSignature: serializer.fromJson<String>(json['timeSignature']),
      barsPerLine: serializer.fromJson<int>(json['barsPerLine']),
      sections: serializer.fromJson<String>(json['sections']),
      importedFilePath: serializer.fromJson<String?>(json['importedFilePath']),
      backingTrackPath: serializer.fromJson<String?>(json['backingTrackPath']),
      backingTrackOffset:
          serializer.fromJson<double?>(json['backingTrackOffset']),
      backingTrackIntroDuration:
          serializer.fromJson<double?>(json['backingTrackIntroDuration']),
      backingTrackSectionMap:
          serializer.fromJson<String?>(json['backingTrackSectionMap']),
      usageCount: serializer.fromJson<int>(json['usageCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String?>(artist),
      'musicalKey': serializer.toJson<String?>(musicalKey),
      'defaultBpm': serializer.toJson<int>(defaultBpm),
      'timeSignature': serializer.toJson<String>(timeSignature),
      'barsPerLine': serializer.toJson<int>(barsPerLine),
      'sections': serializer.toJson<String>(sections),
      'importedFilePath': serializer.toJson<String?>(importedFilePath),
      'backingTrackPath': serializer.toJson<String?>(backingTrackPath),
      'backingTrackOffset': serializer.toJson<double?>(backingTrackOffset),
      'backingTrackIntroDuration':
          serializer.toJson<double?>(backingTrackIntroDuration),
      'backingTrackSectionMap':
          serializer.toJson<String?>(backingTrackSectionMap),
      'usageCount': serializer.toJson<int>(usageCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Song copyWith(
          {int? id,
          String? title,
          Value<String?> artist = const Value.absent(),
          Value<String?> musicalKey = const Value.absent(),
          int? defaultBpm,
          String? timeSignature,
          int? barsPerLine,
          String? sections,
          Value<String?> importedFilePath = const Value.absent(),
          Value<String?> backingTrackPath = const Value.absent(),
          Value<double?> backingTrackOffset = const Value.absent(),
          Value<double?> backingTrackIntroDuration = const Value.absent(),
          Value<String?> backingTrackSectionMap = const Value.absent(),
          int? usageCount,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Song(
        id: id ?? this.id,
        title: title ?? this.title,
        artist: artist.present ? artist.value : this.artist,
        musicalKey: musicalKey.present ? musicalKey.value : this.musicalKey,
        defaultBpm: defaultBpm ?? this.defaultBpm,
        timeSignature: timeSignature ?? this.timeSignature,
        barsPerLine: barsPerLine ?? this.barsPerLine,
        sections: sections ?? this.sections,
        importedFilePath: importedFilePath.present
            ? importedFilePath.value
            : this.importedFilePath,
        backingTrackPath: backingTrackPath.present
            ? backingTrackPath.value
            : this.backingTrackPath,
        backingTrackOffset: backingTrackOffset.present
            ? backingTrackOffset.value
            : this.backingTrackOffset,
        backingTrackIntroDuration: backingTrackIntroDuration.present
            ? backingTrackIntroDuration.value
            : this.backingTrackIntroDuration,
        backingTrackSectionMap: backingTrackSectionMap.present
            ? backingTrackSectionMap.value
            : this.backingTrackSectionMap,
        usageCount: usageCount ?? this.usageCount,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Song copyWithCompanion(SongsCompanion data) {
    return Song(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      musicalKey:
          data.musicalKey.present ? data.musicalKey.value : this.musicalKey,
      defaultBpm:
          data.defaultBpm.present ? data.defaultBpm.value : this.defaultBpm,
      timeSignature: data.timeSignature.present
          ? data.timeSignature.value
          : this.timeSignature,
      barsPerLine:
          data.barsPerLine.present ? data.barsPerLine.value : this.barsPerLine,
      sections: data.sections.present ? data.sections.value : this.sections,
      importedFilePath: data.importedFilePath.present
          ? data.importedFilePath.value
          : this.importedFilePath,
      backingTrackPath: data.backingTrackPath.present
          ? data.backingTrackPath.value
          : this.backingTrackPath,
      backingTrackOffset: data.backingTrackOffset.present
          ? data.backingTrackOffset.value
          : this.backingTrackOffset,
      backingTrackIntroDuration: data.backingTrackIntroDuration.present
          ? data.backingTrackIntroDuration.value
          : this.backingTrackIntroDuration,
      backingTrackSectionMap: data.backingTrackSectionMap.present
          ? data.backingTrackSectionMap.value
          : this.backingTrackSectionMap,
      usageCount:
          data.usageCount.present ? data.usageCount.value : this.usageCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Song(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('musicalKey: $musicalKey, ')
          ..write('defaultBpm: $defaultBpm, ')
          ..write('timeSignature: $timeSignature, ')
          ..write('barsPerLine: $barsPerLine, ')
          ..write('sections: $sections, ')
          ..write('importedFilePath: $importedFilePath, ')
          ..write('backingTrackPath: $backingTrackPath, ')
          ..write('backingTrackOffset: $backingTrackOffset, ')
          ..write('backingTrackIntroDuration: $backingTrackIntroDuration, ')
          ..write('backingTrackSectionMap: $backingTrackSectionMap, ')
          ..write('usageCount: $usageCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      title,
      artist,
      musicalKey,
      defaultBpm,
      timeSignature,
      barsPerLine,
      sections,
      importedFilePath,
      backingTrackPath,
      backingTrackOffset,
      backingTrackIntroDuration,
      backingTrackSectionMap,
      usageCount,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Song &&
          other.id == this.id &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.musicalKey == this.musicalKey &&
          other.defaultBpm == this.defaultBpm &&
          other.timeSignature == this.timeSignature &&
          other.barsPerLine == this.barsPerLine &&
          other.sections == this.sections &&
          other.importedFilePath == this.importedFilePath &&
          other.backingTrackPath == this.backingTrackPath &&
          other.backingTrackOffset == this.backingTrackOffset &&
          other.backingTrackIntroDuration == this.backingTrackIntroDuration &&
          other.backingTrackSectionMap == this.backingTrackSectionMap &&
          other.usageCount == this.usageCount &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SongsCompanion extends UpdateCompanion<Song> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> artist;
  final Value<String?> musicalKey;
  final Value<int> defaultBpm;
  final Value<String> timeSignature;
  final Value<int> barsPerLine;
  final Value<String> sections;
  final Value<String?> importedFilePath;
  final Value<String?> backingTrackPath;
  final Value<double?> backingTrackOffset;
  final Value<double?> backingTrackIntroDuration;
  final Value<String?> backingTrackSectionMap;
  final Value<int> usageCount;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SongsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.musicalKey = const Value.absent(),
    this.defaultBpm = const Value.absent(),
    this.timeSignature = const Value.absent(),
    this.barsPerLine = const Value.absent(),
    this.sections = const Value.absent(),
    this.importedFilePath = const Value.absent(),
    this.backingTrackPath = const Value.absent(),
    this.backingTrackOffset = const Value.absent(),
    this.backingTrackIntroDuration = const Value.absent(),
    this.backingTrackSectionMap = const Value.absent(),
    this.usageCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SongsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.artist = const Value.absent(),
    this.musicalKey = const Value.absent(),
    this.defaultBpm = const Value.absent(),
    this.timeSignature = const Value.absent(),
    this.barsPerLine = const Value.absent(),
    this.sections = const Value.absent(),
    this.importedFilePath = const Value.absent(),
    this.backingTrackPath = const Value.absent(),
    this.backingTrackOffset = const Value.absent(),
    this.backingTrackIntroDuration = const Value.absent(),
    this.backingTrackSectionMap = const Value.absent(),
    this.usageCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : title = Value(title);
  static Insertable<Song> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? musicalKey,
    Expression<int>? defaultBpm,
    Expression<String>? timeSignature,
    Expression<int>? barsPerLine,
    Expression<String>? sections,
    Expression<String>? importedFilePath,
    Expression<String>? backingTrackPath,
    Expression<double>? backingTrackOffset,
    Expression<double>? backingTrackIntroDuration,
    Expression<String>? backingTrackSectionMap,
    Expression<int>? usageCount,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (musicalKey != null) 'musical_key': musicalKey,
      if (defaultBpm != null) 'default_bpm': defaultBpm,
      if (timeSignature != null) 'time_signature': timeSignature,
      if (barsPerLine != null) 'bars_per_line': barsPerLine,
      if (sections != null) 'sections': sections,
      if (importedFilePath != null) 'imported_file_path': importedFilePath,
      if (backingTrackPath != null) 'backing_track_path': backingTrackPath,
      if (backingTrackOffset != null)
        'backing_track_offset': backingTrackOffset,
      if (backingTrackIntroDuration != null)
        'backing_track_intro_duration': backingTrackIntroDuration,
      if (backingTrackSectionMap != null)
        'backing_track_section_map': backingTrackSectionMap,
      if (usageCount != null) 'usage_count': usageCount,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SongsCompanion copyWith(
      {Value<int>? id,
      Value<String>? title,
      Value<String?>? artist,
      Value<String?>? musicalKey,
      Value<int>? defaultBpm,
      Value<String>? timeSignature,
      Value<int>? barsPerLine,
      Value<String>? sections,
      Value<String?>? importedFilePath,
      Value<String?>? backingTrackPath,
      Value<double?>? backingTrackOffset,
      Value<double?>? backingTrackIntroDuration,
      Value<String?>? backingTrackSectionMap,
      Value<int>? usageCount,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return SongsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      musicalKey: musicalKey ?? this.musicalKey,
      defaultBpm: defaultBpm ?? this.defaultBpm,
      timeSignature: timeSignature ?? this.timeSignature,
      barsPerLine: barsPerLine ?? this.barsPerLine,
      sections: sections ?? this.sections,
      importedFilePath: importedFilePath ?? this.importedFilePath,
      backingTrackPath: backingTrackPath ?? this.backingTrackPath,
      backingTrackOffset: backingTrackOffset ?? this.backingTrackOffset,
      backingTrackIntroDuration:
          backingTrackIntroDuration ?? this.backingTrackIntroDuration,
      backingTrackSectionMap:
          backingTrackSectionMap ?? this.backingTrackSectionMap,
      usageCount: usageCount ?? this.usageCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (musicalKey.present) {
      map['musical_key'] = Variable<String>(musicalKey.value);
    }
    if (defaultBpm.present) {
      map['default_bpm'] = Variable<int>(defaultBpm.value);
    }
    if (timeSignature.present) {
      map['time_signature'] = Variable<String>(timeSignature.value);
    }
    if (barsPerLine.present) {
      map['bars_per_line'] = Variable<int>(barsPerLine.value);
    }
    if (sections.present) {
      map['sections'] = Variable<String>(sections.value);
    }
    if (importedFilePath.present) {
      map['imported_file_path'] = Variable<String>(importedFilePath.value);
    }
    if (backingTrackPath.present) {
      map['backing_track_path'] = Variable<String>(backingTrackPath.value);
    }
    if (backingTrackOffset.present) {
      map['backing_track_offset'] = Variable<double>(backingTrackOffset.value);
    }
    if (backingTrackIntroDuration.present) {
      map['backing_track_intro_duration'] =
          Variable<double>(backingTrackIntroDuration.value);
    }
    if (backingTrackSectionMap.present) {
      map['backing_track_section_map'] =
          Variable<String>(backingTrackSectionMap.value);
    }
    if (usageCount.present) {
      map['usage_count'] = Variable<int>(usageCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('musicalKey: $musicalKey, ')
          ..write('defaultBpm: $defaultBpm, ')
          ..write('timeSignature: $timeSignature, ')
          ..write('barsPerLine: $barsPerLine, ')
          ..write('sections: $sections, ')
          ..write('importedFilePath: $importedFilePath, ')
          ..write('backingTrackPath: $backingTrackPath, ')
          ..write('backingTrackOffset: $backingTrackOffset, ')
          ..write('backingTrackIntroDuration: $backingTrackIntroDuration, ')
          ..write('backingTrackSectionMap: $backingTrackSectionMap, ')
          ..write('usageCount: $usageCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SetlistsTable extends Setlists with TableInfo<$SetlistsTable, Setlist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SetlistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 255),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _songCountMeta =
      const VerificationMeta('songCount');
  @override
  late final GeneratedColumn<int> songCount = GeneratedColumn<int>(
      'song_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, description, songCount, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'setlists';
  @override
  VerificationContext validateIntegrity(Insertable<Setlist> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('song_count')) {
      context.handle(_songCountMeta,
          songCount.isAcceptableOrUnknown(data['song_count']!, _songCountMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Setlist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setlist(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      songCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}song_count'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SetlistsTable createAlias(String alias) {
    return $SetlistsTable(attachedDatabase, alias);
  }
}

class Setlist extends DataClass implements Insertable<Setlist> {
  final int id;
  final String name;
  final String? description;
  final int songCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Setlist(
      {required this.id,
      required this.name,
      this.description,
      required this.songCount,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['song_count'] = Variable<int>(songCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SetlistsCompanion toCompanion(bool nullToAbsent) {
    return SetlistsCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      songCount: Value(songCount),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Setlist.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setlist(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      songCount: serializer.fromJson<int>(json['songCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'songCount': serializer.toJson<int>(songCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Setlist copyWith(
          {int? id,
          String? name,
          Value<String?> description = const Value.absent(),
          int? songCount,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Setlist(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description.present ? description.value : this.description,
        songCount: songCount ?? this.songCount,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Setlist copyWithCompanion(SetlistsCompanion data) {
    return Setlist(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description:
          data.description.present ? data.description.value : this.description,
      songCount: data.songCount.present ? data.songCount.value : this.songCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setlist(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('songCount: $songCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, songCount, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setlist &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.songCount == this.songCount &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SetlistsCompanion extends UpdateCompanion<Setlist> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<int> songCount;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SetlistsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.songCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SetlistsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.songCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Setlist> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? songCount,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (songCount != null) 'song_count': songCount,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SetlistsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String?>? description,
      Value<int>? songCount,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return SetlistsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      songCount: songCount ?? this.songCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (songCount.present) {
      map['song_count'] = Variable<int>(songCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SetlistsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('songCount: $songCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SetlistItemsTable extends SetlistItems
    with TableInfo<$SetlistItemsTable, SetlistItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SetlistItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _setlistIdMeta =
      const VerificationMeta('setlistId');
  @override
  late final GeneratedColumn<int> setlistId = GeneratedColumn<int>(
      'setlist_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES setlists (id) ON DELETE CASCADE'));
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<int> songId = GeneratedColumn<int>(
      'song_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES songs (id) ON DELETE CASCADE'));
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _transposeMeta =
      const VerificationMeta('transpose');
  @override
  late final GeneratedColumn<int> transpose = GeneratedColumn<int>(
      'transpose', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, setlistId, songId, position, transpose];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'setlist_items';
  @override
  VerificationContext validateIntegrity(Insertable<SetlistItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('setlist_id')) {
      context.handle(_setlistIdMeta,
          setlistId.isAcceptableOrUnknown(data['setlist_id']!, _setlistIdMeta));
    } else if (isInserting) {
      context.missing(_setlistIdMeta);
    }
    if (data.containsKey('song_id')) {
      context.handle(_songIdMeta,
          songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta));
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('transpose')) {
      context.handle(_transposeMeta,
          transpose.isAcceptableOrUnknown(data['transpose']!, _transposeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SetlistItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SetlistItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      setlistId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}setlist_id'])!,
      songId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}song_id'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      transpose: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}transpose'])!,
    );
  }

  @override
  $SetlistItemsTable createAlias(String alias) {
    return $SetlistItemsTable(attachedDatabase, alias);
  }
}

class SetlistItem extends DataClass implements Insertable<SetlistItem> {
  final int id;
  final int setlistId;
  final int songId;
  final int position;
  final int transpose;
  const SetlistItem(
      {required this.id,
      required this.setlistId,
      required this.songId,
      required this.position,
      required this.transpose});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['setlist_id'] = Variable<int>(setlistId);
    map['song_id'] = Variable<int>(songId);
    map['position'] = Variable<int>(position);
    map['transpose'] = Variable<int>(transpose);
    return map;
  }

  SetlistItemsCompanion toCompanion(bool nullToAbsent) {
    return SetlistItemsCompanion(
      id: Value(id),
      setlistId: Value(setlistId),
      songId: Value(songId),
      position: Value(position),
      transpose: Value(transpose),
    );
  }

  factory SetlistItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SetlistItem(
      id: serializer.fromJson<int>(json['id']),
      setlistId: serializer.fromJson<int>(json['setlistId']),
      songId: serializer.fromJson<int>(json['songId']),
      position: serializer.fromJson<int>(json['position']),
      transpose: serializer.fromJson<int>(json['transpose']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'setlistId': serializer.toJson<int>(setlistId),
      'songId': serializer.toJson<int>(songId),
      'position': serializer.toJson<int>(position),
      'transpose': serializer.toJson<int>(transpose),
    };
  }

  SetlistItem copyWith(
          {int? id,
          int? setlistId,
          int? songId,
          int? position,
          int? transpose}) =>
      SetlistItem(
        id: id ?? this.id,
        setlistId: setlistId ?? this.setlistId,
        songId: songId ?? this.songId,
        position: position ?? this.position,
        transpose: transpose ?? this.transpose,
      );
  SetlistItem copyWithCompanion(SetlistItemsCompanion data) {
    return SetlistItem(
      id: data.id.present ? data.id.value : this.id,
      setlistId: data.setlistId.present ? data.setlistId.value : this.setlistId,
      songId: data.songId.present ? data.songId.value : this.songId,
      position: data.position.present ? data.position.value : this.position,
      transpose: data.transpose.present ? data.transpose.value : this.transpose,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SetlistItem(')
          ..write('id: $id, ')
          ..write('setlistId: $setlistId, ')
          ..write('songId: $songId, ')
          ..write('position: $position, ')
          ..write('transpose: $transpose')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, setlistId, songId, position, transpose);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SetlistItem &&
          other.id == this.id &&
          other.setlistId == this.setlistId &&
          other.songId == this.songId &&
          other.position == this.position &&
          other.transpose == this.transpose);
}

class SetlistItemsCompanion extends UpdateCompanion<SetlistItem> {
  final Value<int> id;
  final Value<int> setlistId;
  final Value<int> songId;
  final Value<int> position;
  final Value<int> transpose;
  const SetlistItemsCompanion({
    this.id = const Value.absent(),
    this.setlistId = const Value.absent(),
    this.songId = const Value.absent(),
    this.position = const Value.absent(),
    this.transpose = const Value.absent(),
  });
  SetlistItemsCompanion.insert({
    this.id = const Value.absent(),
    required int setlistId,
    required int songId,
    required int position,
    this.transpose = const Value.absent(),
  })  : setlistId = Value(setlistId),
        songId = Value(songId),
        position = Value(position);
  static Insertable<SetlistItem> custom({
    Expression<int>? id,
    Expression<int>? setlistId,
    Expression<int>? songId,
    Expression<int>? position,
    Expression<int>? transpose,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (setlistId != null) 'setlist_id': setlistId,
      if (songId != null) 'song_id': songId,
      if (position != null) 'position': position,
      if (transpose != null) 'transpose': transpose,
    });
  }

  SetlistItemsCompanion copyWith(
      {Value<int>? id,
      Value<int>? setlistId,
      Value<int>? songId,
      Value<int>? position,
      Value<int>? transpose}) {
    return SetlistItemsCompanion(
      id: id ?? this.id,
      setlistId: setlistId ?? this.setlistId,
      songId: songId ?? this.songId,
      position: position ?? this.position,
      transpose: transpose ?? this.transpose,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (setlistId.present) {
      map['setlist_id'] = Variable<int>(setlistId.value);
    }
    if (songId.present) {
      map['song_id'] = Variable<int>(songId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (transpose.present) {
      map['transpose'] = Variable<int>(transpose.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SetlistItemsCompanion(')
          ..write('id: $id, ')
          ..write('setlistId: $setlistId, ')
          ..write('songId: $songId, ')
          ..write('position: $position, ')
          ..write('transpose: $transpose')
          ..write(')'))
        .toString();
  }
}

class $ServiceFlowsTable extends ServiceFlows
    with TableInfo<$ServiceFlowsTable, ServiceFlow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceFlowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 255),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [id, name, date, notes, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_flows';
  @override
  VerificationContext validateIntegrity(Insertable<ServiceFlow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServiceFlow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServiceFlow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ServiceFlowsTable createAlias(String alias) {
    return $ServiceFlowsTable(attachedDatabase, alias);
  }
}

class ServiceFlow extends DataClass implements Insertable<ServiceFlow> {
  final int id;
  final String name;
  final String date;
  final String? notes;
  final DateTime createdAt;
  const ServiceFlow(
      {required this.id,
      required this.name,
      required this.date,
      this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ServiceFlowsCompanion toCompanion(bool nullToAbsent) {
    return ServiceFlowsCompanion(
      id: Value(id),
      name: Value(name),
      date: Value(date),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory ServiceFlow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServiceFlow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      date: serializer.fromJson<String>(json['date']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'date': serializer.toJson<String>(date),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ServiceFlow copyWith(
          {int? id,
          String? name,
          String? date,
          Value<String?> notes = const Value.absent(),
          DateTime? createdAt}) =>
      ServiceFlow(
        id: id ?? this.id,
        name: name ?? this.name,
        date: date ?? this.date,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  ServiceFlow copyWithCompanion(ServiceFlowsCompanion data) {
    return ServiceFlow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      date: data.date.present ? data.date.value : this.date,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServiceFlow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('date: $date, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, date, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServiceFlow &&
          other.id == this.id &&
          other.name == this.name &&
          other.date == this.date &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class ServiceFlowsCompanion extends UpdateCompanion<ServiceFlow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> date;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const ServiceFlowsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.date = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ServiceFlowsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String date,
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : name = Value(name),
        date = Value(date);
  static Insertable<ServiceFlow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? date,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (date != null) 'date': date,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ServiceFlowsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? date,
      Value<String?>? notes,
      Value<DateTime>? createdAt}) {
    return ServiceFlowsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServiceFlowsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('date: $date, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ServiceFlowItemsTable extends ServiceFlowItems
    with TableInfo<$ServiceFlowItemsTable, ServiceFlowItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceFlowItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _serviceFlowIdMeta =
      const VerificationMeta('serviceFlowId');
  @override
  late final GeneratedColumn<int> serviceFlowId = GeneratedColumn<int>(
      'service_flow_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES service_flows (id) ON DELETE CASCADE'));
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<int> songId = GeneratedColumn<int>(
      'song_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES songs (id)'));
  static const VerificationMeta _durationMinutesMeta =
      const VerificationMeta('durationMinutes');
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
      'duration_minutes', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _scriptureRefMeta =
      const VerificationMeta('scriptureRef');
  @override
  late final GeneratedColumn<String> scriptureRef = GeneratedColumn<String>(
      'scripture_ref', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        serviceFlowId,
        type,
        title,
        songId,
        durationMinutes,
        position,
        notes,
        scriptureRef
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_flow_items';
  @override
  VerificationContext validateIntegrity(Insertable<ServiceFlowItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('service_flow_id')) {
      context.handle(
          _serviceFlowIdMeta,
          serviceFlowId.isAcceptableOrUnknown(
              data['service_flow_id']!, _serviceFlowIdMeta));
    } else if (isInserting) {
      context.missing(_serviceFlowIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('song_id')) {
      context.handle(_songIdMeta,
          songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta));
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
          _durationMinutesMeta,
          durationMinutes.isAcceptableOrUnknown(
              data['duration_minutes']!, _durationMinutesMeta));
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('scripture_ref')) {
      context.handle(
          _scriptureRefMeta,
          scriptureRef.isAcceptableOrUnknown(
              data['scripture_ref']!, _scriptureRefMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServiceFlowItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServiceFlowItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      serviceFlowId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}service_flow_id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      songId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}song_id']),
      durationMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration_minutes']),
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      scriptureRef: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scripture_ref']),
    );
  }

  @override
  $ServiceFlowItemsTable createAlias(String alias) {
    return $ServiceFlowItemsTable(attachedDatabase, alias);
  }
}

class ServiceFlowItem extends DataClass implements Insertable<ServiceFlowItem> {
  final int id;
  final int serviceFlowId;
  final String type;
  final String title;
  final int? songId;
  final int? durationMinutes;
  final int position;
  final String? notes;
  final String? scriptureRef;
  const ServiceFlowItem(
      {required this.id,
      required this.serviceFlowId,
      required this.type,
      required this.title,
      this.songId,
      this.durationMinutes,
      required this.position,
      this.notes,
      this.scriptureRef});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['service_flow_id'] = Variable<int>(serviceFlowId);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || songId != null) {
      map['song_id'] = Variable<int>(songId);
    }
    if (!nullToAbsent || durationMinutes != null) {
      map['duration_minutes'] = Variable<int>(durationMinutes);
    }
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || scriptureRef != null) {
      map['scripture_ref'] = Variable<String>(scriptureRef);
    }
    return map;
  }

  ServiceFlowItemsCompanion toCompanion(bool nullToAbsent) {
    return ServiceFlowItemsCompanion(
      id: Value(id),
      serviceFlowId: Value(serviceFlowId),
      type: Value(type),
      title: Value(title),
      songId:
          songId == null && nullToAbsent ? const Value.absent() : Value(songId),
      durationMinutes: durationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMinutes),
      position: Value(position),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      scriptureRef: scriptureRef == null && nullToAbsent
          ? const Value.absent()
          : Value(scriptureRef),
    );
  }

  factory ServiceFlowItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServiceFlowItem(
      id: serializer.fromJson<int>(json['id']),
      serviceFlowId: serializer.fromJson<int>(json['serviceFlowId']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      songId: serializer.fromJson<int?>(json['songId']),
      durationMinutes: serializer.fromJson<int?>(json['durationMinutes']),
      position: serializer.fromJson<int>(json['position']),
      notes: serializer.fromJson<String?>(json['notes']),
      scriptureRef: serializer.fromJson<String?>(json['scriptureRef']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'serviceFlowId': serializer.toJson<int>(serviceFlowId),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'songId': serializer.toJson<int?>(songId),
      'durationMinutes': serializer.toJson<int?>(durationMinutes),
      'position': serializer.toJson<int>(position),
      'notes': serializer.toJson<String?>(notes),
      'scriptureRef': serializer.toJson<String?>(scriptureRef),
    };
  }

  ServiceFlowItem copyWith(
          {int? id,
          int? serviceFlowId,
          String? type,
          String? title,
          Value<int?> songId = const Value.absent(),
          Value<int?> durationMinutes = const Value.absent(),
          int? position,
          Value<String?> notes = const Value.absent(),
          Value<String?> scriptureRef = const Value.absent()}) =>
      ServiceFlowItem(
        id: id ?? this.id,
        serviceFlowId: serviceFlowId ?? this.serviceFlowId,
        type: type ?? this.type,
        title: title ?? this.title,
        songId: songId.present ? songId.value : this.songId,
        durationMinutes: durationMinutes.present
            ? durationMinutes.value
            : this.durationMinutes,
        position: position ?? this.position,
        notes: notes.present ? notes.value : this.notes,
        scriptureRef:
            scriptureRef.present ? scriptureRef.value : this.scriptureRef,
      );
  ServiceFlowItem copyWithCompanion(ServiceFlowItemsCompanion data) {
    return ServiceFlowItem(
      id: data.id.present ? data.id.value : this.id,
      serviceFlowId: data.serviceFlowId.present
          ? data.serviceFlowId.value
          : this.serviceFlowId,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      songId: data.songId.present ? data.songId.value : this.songId,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      position: data.position.present ? data.position.value : this.position,
      notes: data.notes.present ? data.notes.value : this.notes,
      scriptureRef: data.scriptureRef.present
          ? data.scriptureRef.value
          : this.scriptureRef,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServiceFlowItem(')
          ..write('id: $id, ')
          ..write('serviceFlowId: $serviceFlowId, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('songId: $songId, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('position: $position, ')
          ..write('notes: $notes, ')
          ..write('scriptureRef: $scriptureRef')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, serviceFlowId, type, title, songId,
      durationMinutes, position, notes, scriptureRef);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServiceFlowItem &&
          other.id == this.id &&
          other.serviceFlowId == this.serviceFlowId &&
          other.type == this.type &&
          other.title == this.title &&
          other.songId == this.songId &&
          other.durationMinutes == this.durationMinutes &&
          other.position == this.position &&
          other.notes == this.notes &&
          other.scriptureRef == this.scriptureRef);
}

class ServiceFlowItemsCompanion extends UpdateCompanion<ServiceFlowItem> {
  final Value<int> id;
  final Value<int> serviceFlowId;
  final Value<String> type;
  final Value<String> title;
  final Value<int?> songId;
  final Value<int?> durationMinutes;
  final Value<int> position;
  final Value<String?> notes;
  final Value<String?> scriptureRef;
  const ServiceFlowItemsCompanion({
    this.id = const Value.absent(),
    this.serviceFlowId = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.songId = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.position = const Value.absent(),
    this.notes = const Value.absent(),
    this.scriptureRef = const Value.absent(),
  });
  ServiceFlowItemsCompanion.insert({
    this.id = const Value.absent(),
    required int serviceFlowId,
    required String type,
    required String title,
    this.songId = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    required int position,
    this.notes = const Value.absent(),
    this.scriptureRef = const Value.absent(),
  })  : serviceFlowId = Value(serviceFlowId),
        type = Value(type),
        title = Value(title),
        position = Value(position);
  static Insertable<ServiceFlowItem> custom({
    Expression<int>? id,
    Expression<int>? serviceFlowId,
    Expression<String>? type,
    Expression<String>? title,
    Expression<int>? songId,
    Expression<int>? durationMinutes,
    Expression<int>? position,
    Expression<String>? notes,
    Expression<String>? scriptureRef,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serviceFlowId != null) 'service_flow_id': serviceFlowId,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (songId != null) 'song_id': songId,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (position != null) 'position': position,
      if (notes != null) 'notes': notes,
      if (scriptureRef != null) 'scripture_ref': scriptureRef,
    });
  }

  ServiceFlowItemsCompanion copyWith(
      {Value<int>? id,
      Value<int>? serviceFlowId,
      Value<String>? type,
      Value<String>? title,
      Value<int?>? songId,
      Value<int?>? durationMinutes,
      Value<int>? position,
      Value<String?>? notes,
      Value<String?>? scriptureRef}) {
    return ServiceFlowItemsCompanion(
      id: id ?? this.id,
      serviceFlowId: serviceFlowId ?? this.serviceFlowId,
      type: type ?? this.type,
      title: title ?? this.title,
      songId: songId ?? this.songId,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      position: position ?? this.position,
      notes: notes ?? this.notes,
      scriptureRef: scriptureRef ?? this.scriptureRef,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (serviceFlowId.present) {
      map['service_flow_id'] = Variable<int>(serviceFlowId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (songId.present) {
      map['song_id'] = Variable<int>(songId.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (scriptureRef.present) {
      map['scripture_ref'] = Variable<String>(scriptureRef.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServiceFlowItemsCompanion(')
          ..write('id: $id, ')
          ..write('serviceFlowId: $serviceFlowId, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('songId: $songId, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('position: $position, ')
          ..write('notes: $notes, ')
          ..write('scriptureRef: $scriptureRef')
          ..write(')'))
        .toString();
  }
}

class $PerformanceLogTable extends PerformanceLog
    with TableInfo<$PerformanceLogTable, PerformanceLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerformanceLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<int> songId = GeneratedColumn<int>(
      'song_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES songs (id)'));
  static const VerificationMeta _setlistIdMeta =
      const VerificationMeta('setlistId');
  @override
  late final GeneratedColumn<int> setlistId = GeneratedColumn<int>(
      'setlist_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES setlists (id)'));
  static const VerificationMeta _serviceFlowIdMeta =
      const VerificationMeta('serviceFlowId');
  @override
  late final GeneratedColumn<int> serviceFlowId = GeneratedColumn<int>(
      'service_flow_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES service_flows (id)'));
  static const VerificationMeta _playedAtMeta =
      const VerificationMeta('playedAt');
  @override
  late final GeneratedColumn<DateTime> playedAt = GeneratedColumn<DateTime>(
      'played_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _tempoUsedMeta =
      const VerificationMeta('tempoUsed');
  @override
  late final GeneratedColumn<int> tempoUsed = GeneratedColumn<int>(
      'tempo_used', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _keyUsedMeta =
      const VerificationMeta('keyUsed');
  @override
  late final GeneratedColumn<String> keyUsed = GeneratedColumn<String>(
      'key_used', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, songId, setlistId, serviceFlowId, playedAt, tempoUsed, keyUsed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'performance_log';
  @override
  VerificationContext validateIntegrity(Insertable<PerformanceLogData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('song_id')) {
      context.handle(_songIdMeta,
          songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta));
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('setlist_id')) {
      context.handle(_setlistIdMeta,
          setlistId.isAcceptableOrUnknown(data['setlist_id']!, _setlistIdMeta));
    }
    if (data.containsKey('service_flow_id')) {
      context.handle(
          _serviceFlowIdMeta,
          serviceFlowId.isAcceptableOrUnknown(
              data['service_flow_id']!, _serviceFlowIdMeta));
    }
    if (data.containsKey('played_at')) {
      context.handle(_playedAtMeta,
          playedAt.isAcceptableOrUnknown(data['played_at']!, _playedAtMeta));
    }
    if (data.containsKey('tempo_used')) {
      context.handle(_tempoUsedMeta,
          tempoUsed.isAcceptableOrUnknown(data['tempo_used']!, _tempoUsedMeta));
    }
    if (data.containsKey('key_used')) {
      context.handle(_keyUsedMeta,
          keyUsed.isAcceptableOrUnknown(data['key_used']!, _keyUsedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PerformanceLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PerformanceLogData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      songId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}song_id'])!,
      setlistId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}setlist_id']),
      serviceFlowId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}service_flow_id']),
      playedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}played_at'])!,
      tempoUsed: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tempo_used']),
      keyUsed: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key_used']),
    );
  }

  @override
  $PerformanceLogTable createAlias(String alias) {
    return $PerformanceLogTable(attachedDatabase, alias);
  }
}

class PerformanceLogData extends DataClass
    implements Insertable<PerformanceLogData> {
  final int id;
  final int songId;
  final int? setlistId;
  final int? serviceFlowId;
  final DateTime playedAt;
  final int? tempoUsed;
  final String? keyUsed;
  const PerformanceLogData(
      {required this.id,
      required this.songId,
      this.setlistId,
      this.serviceFlowId,
      required this.playedAt,
      this.tempoUsed,
      this.keyUsed});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['song_id'] = Variable<int>(songId);
    if (!nullToAbsent || setlistId != null) {
      map['setlist_id'] = Variable<int>(setlistId);
    }
    if (!nullToAbsent || serviceFlowId != null) {
      map['service_flow_id'] = Variable<int>(serviceFlowId);
    }
    map['played_at'] = Variable<DateTime>(playedAt);
    if (!nullToAbsent || tempoUsed != null) {
      map['tempo_used'] = Variable<int>(tempoUsed);
    }
    if (!nullToAbsent || keyUsed != null) {
      map['key_used'] = Variable<String>(keyUsed);
    }
    return map;
  }

  PerformanceLogCompanion toCompanion(bool nullToAbsent) {
    return PerformanceLogCompanion(
      id: Value(id),
      songId: Value(songId),
      setlistId: setlistId == null && nullToAbsent
          ? const Value.absent()
          : Value(setlistId),
      serviceFlowId: serviceFlowId == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceFlowId),
      playedAt: Value(playedAt),
      tempoUsed: tempoUsed == null && nullToAbsent
          ? const Value.absent()
          : Value(tempoUsed),
      keyUsed: keyUsed == null && nullToAbsent
          ? const Value.absent()
          : Value(keyUsed),
    );
  }

  factory PerformanceLogData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PerformanceLogData(
      id: serializer.fromJson<int>(json['id']),
      songId: serializer.fromJson<int>(json['songId']),
      setlistId: serializer.fromJson<int?>(json['setlistId']),
      serviceFlowId: serializer.fromJson<int?>(json['serviceFlowId']),
      playedAt: serializer.fromJson<DateTime>(json['playedAt']),
      tempoUsed: serializer.fromJson<int?>(json['tempoUsed']),
      keyUsed: serializer.fromJson<String?>(json['keyUsed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'songId': serializer.toJson<int>(songId),
      'setlistId': serializer.toJson<int?>(setlistId),
      'serviceFlowId': serializer.toJson<int?>(serviceFlowId),
      'playedAt': serializer.toJson<DateTime>(playedAt),
      'tempoUsed': serializer.toJson<int?>(tempoUsed),
      'keyUsed': serializer.toJson<String?>(keyUsed),
    };
  }

  PerformanceLogData copyWith(
          {int? id,
          int? songId,
          Value<int?> setlistId = const Value.absent(),
          Value<int?> serviceFlowId = const Value.absent(),
          DateTime? playedAt,
          Value<int?> tempoUsed = const Value.absent(),
          Value<String?> keyUsed = const Value.absent()}) =>
      PerformanceLogData(
        id: id ?? this.id,
        songId: songId ?? this.songId,
        setlistId: setlistId.present ? setlistId.value : this.setlistId,
        serviceFlowId:
            serviceFlowId.present ? serviceFlowId.value : this.serviceFlowId,
        playedAt: playedAt ?? this.playedAt,
        tempoUsed: tempoUsed.present ? tempoUsed.value : this.tempoUsed,
        keyUsed: keyUsed.present ? keyUsed.value : this.keyUsed,
      );
  PerformanceLogData copyWithCompanion(PerformanceLogCompanion data) {
    return PerformanceLogData(
      id: data.id.present ? data.id.value : this.id,
      songId: data.songId.present ? data.songId.value : this.songId,
      setlistId: data.setlistId.present ? data.setlistId.value : this.setlistId,
      serviceFlowId: data.serviceFlowId.present
          ? data.serviceFlowId.value
          : this.serviceFlowId,
      playedAt: data.playedAt.present ? data.playedAt.value : this.playedAt,
      tempoUsed: data.tempoUsed.present ? data.tempoUsed.value : this.tempoUsed,
      keyUsed: data.keyUsed.present ? data.keyUsed.value : this.keyUsed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PerformanceLogData(')
          ..write('id: $id, ')
          ..write('songId: $songId, ')
          ..write('setlistId: $setlistId, ')
          ..write('serviceFlowId: $serviceFlowId, ')
          ..write('playedAt: $playedAt, ')
          ..write('tempoUsed: $tempoUsed, ')
          ..write('keyUsed: $keyUsed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, songId, setlistId, serviceFlowId, playedAt, tempoUsed, keyUsed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PerformanceLogData &&
          other.id == this.id &&
          other.songId == this.songId &&
          other.setlistId == this.setlistId &&
          other.serviceFlowId == this.serviceFlowId &&
          other.playedAt == this.playedAt &&
          other.tempoUsed == this.tempoUsed &&
          other.keyUsed == this.keyUsed);
}

class PerformanceLogCompanion extends UpdateCompanion<PerformanceLogData> {
  final Value<int> id;
  final Value<int> songId;
  final Value<int?> setlistId;
  final Value<int?> serviceFlowId;
  final Value<DateTime> playedAt;
  final Value<int?> tempoUsed;
  final Value<String?> keyUsed;
  const PerformanceLogCompanion({
    this.id = const Value.absent(),
    this.songId = const Value.absent(),
    this.setlistId = const Value.absent(),
    this.serviceFlowId = const Value.absent(),
    this.playedAt = const Value.absent(),
    this.tempoUsed = const Value.absent(),
    this.keyUsed = const Value.absent(),
  });
  PerformanceLogCompanion.insert({
    this.id = const Value.absent(),
    required int songId,
    this.setlistId = const Value.absent(),
    this.serviceFlowId = const Value.absent(),
    this.playedAt = const Value.absent(),
    this.tempoUsed = const Value.absent(),
    this.keyUsed = const Value.absent(),
  }) : songId = Value(songId);
  static Insertable<PerformanceLogData> custom({
    Expression<int>? id,
    Expression<int>? songId,
    Expression<int>? setlistId,
    Expression<int>? serviceFlowId,
    Expression<DateTime>? playedAt,
    Expression<int>? tempoUsed,
    Expression<String>? keyUsed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (songId != null) 'song_id': songId,
      if (setlistId != null) 'setlist_id': setlistId,
      if (serviceFlowId != null) 'service_flow_id': serviceFlowId,
      if (playedAt != null) 'played_at': playedAt,
      if (tempoUsed != null) 'tempo_used': tempoUsed,
      if (keyUsed != null) 'key_used': keyUsed,
    });
  }

  PerformanceLogCompanion copyWith(
      {Value<int>? id,
      Value<int>? songId,
      Value<int?>? setlistId,
      Value<int?>? serviceFlowId,
      Value<DateTime>? playedAt,
      Value<int?>? tempoUsed,
      Value<String?>? keyUsed}) {
    return PerformanceLogCompanion(
      id: id ?? this.id,
      songId: songId ?? this.songId,
      setlistId: setlistId ?? this.setlistId,
      serviceFlowId: serviceFlowId ?? this.serviceFlowId,
      playedAt: playedAt ?? this.playedAt,
      tempoUsed: tempoUsed ?? this.tempoUsed,
      keyUsed: keyUsed ?? this.keyUsed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (songId.present) {
      map['song_id'] = Variable<int>(songId.value);
    }
    if (setlistId.present) {
      map['setlist_id'] = Variable<int>(setlistId.value);
    }
    if (serviceFlowId.present) {
      map['service_flow_id'] = Variable<int>(serviceFlowId.value);
    }
    if (playedAt.present) {
      map['played_at'] = Variable<DateTime>(playedAt.value);
    }
    if (tempoUsed.present) {
      map['tempo_used'] = Variable<int>(tempoUsed.value);
    }
    if (keyUsed.present) {
      map['key_used'] = Variable<String>(keyUsed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerformanceLogCompanion(')
          ..write('id: $id, ')
          ..write('songId: $songId, ')
          ..write('setlistId: $setlistId, ')
          ..write('serviceFlowId: $serviceFlowId, ')
          ..write('playedAt: $playedAt, ')
          ..write('tempoUsed: $tempoUsed, ')
          ..write('keyUsed: $keyUsed')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SongsTable songs = $SongsTable(this);
  late final $SetlistsTable setlists = $SetlistsTable(this);
  late final $SetlistItemsTable setlistItems = $SetlistItemsTable(this);
  late final $ServiceFlowsTable serviceFlows = $ServiceFlowsTable(this);
  late final $ServiceFlowItemsTable serviceFlowItems =
      $ServiceFlowItemsTable(this);
  late final $PerformanceLogTable performanceLog = $PerformanceLogTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        songs,
        setlists,
        setlistItems,
        serviceFlows,
        serviceFlowItems,
        performanceLog
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('setlists',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('setlist_items', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('songs',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('setlist_items', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('service_flows',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('service_flow_items', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$SongsTableCreateCompanionBuilder = SongsCompanion Function({
  Value<int> id,
  required String title,
  Value<String?> artist,
  Value<String?> musicalKey,
  Value<int> defaultBpm,
  Value<String> timeSignature,
  Value<int> barsPerLine,
  Value<String> sections,
  Value<String?> importedFilePath,
  Value<String?> backingTrackPath,
  Value<double?> backingTrackOffset,
  Value<double?> backingTrackIntroDuration,
  Value<String?> backingTrackSectionMap,
  Value<int> usageCount,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$SongsTableUpdateCompanionBuilder = SongsCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String?> artist,
  Value<String?> musicalKey,
  Value<int> defaultBpm,
  Value<String> timeSignature,
  Value<int> barsPerLine,
  Value<String> sections,
  Value<String?> importedFilePath,
  Value<String?> backingTrackPath,
  Value<double?> backingTrackOffset,
  Value<double?> backingTrackIntroDuration,
  Value<String?> backingTrackSectionMap,
  Value<int> usageCount,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$SongsTableReferences
    extends BaseReferences<_$AppDatabase, $SongsTable, Song> {
  $$SongsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SetlistItemsTable, List<SetlistItem>>
      _setlistItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.setlistItems,
          aliasName: $_aliasNameGenerator(db.songs.id, db.setlistItems.songId));

  $$SetlistItemsTableProcessedTableManager get setlistItemsRefs {
    final manager = $$SetlistItemsTableTableManager($_db, $_db.setlistItems)
        .filter((f) => f.songId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_setlistItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ServiceFlowItemsTable, List<ServiceFlowItem>>
      _serviceFlowItemsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.serviceFlowItems,
              aliasName: $_aliasNameGenerator(
                  db.songs.id, db.serviceFlowItems.songId));

  $$ServiceFlowItemsTableProcessedTableManager get serviceFlowItemsRefs {
    final manager =
        $$ServiceFlowItemsTableTableManager($_db, $_db.serviceFlowItems)
            .filter((f) => f.songId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_serviceFlowItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PerformanceLogTable, List<PerformanceLogData>>
      _performanceLogRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.performanceLog,
              aliasName:
                  $_aliasNameGenerator(db.songs.id, db.performanceLog.songId));

  $$PerformanceLogTableProcessedTableManager get performanceLogRefs {
    final manager = $$PerformanceLogTableTableManager($_db, $_db.performanceLog)
        .filter((f) => f.songId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_performanceLogRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SongsTableFilterComposer extends Composer<_$AppDatabase, $SongsTable> {
  $$SongsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get artist => $composableBuilder(
      column: $table.artist, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get musicalKey => $composableBuilder(
      column: $table.musicalKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get defaultBpm => $composableBuilder(
      column: $table.defaultBpm, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get timeSignature => $composableBuilder(
      column: $table.timeSignature, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get barsPerLine => $composableBuilder(
      column: $table.barsPerLine, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sections => $composableBuilder(
      column: $table.sections, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get importedFilePath => $composableBuilder(
      column: $table.importedFilePath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get backingTrackPath => $composableBuilder(
      column: $table.backingTrackPath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get backingTrackOffset => $composableBuilder(
      column: $table.backingTrackOffset,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get backingTrackIntroDuration => $composableBuilder(
      column: $table.backingTrackIntroDuration,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get backingTrackSectionMap => $composableBuilder(
      column: $table.backingTrackSectionMap,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get usageCount => $composableBuilder(
      column: $table.usageCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> setlistItemsRefs(
      Expression<bool> Function($$SetlistItemsTableFilterComposer f) f) {
    final $$SetlistItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.setlistItems,
        getReferencedColumn: (t) => t.songId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SetlistItemsTableFilterComposer(
              $db: $db,
              $table: $db.setlistItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> serviceFlowItemsRefs(
      Expression<bool> Function($$ServiceFlowItemsTableFilterComposer f) f) {
    final $$ServiceFlowItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.serviceFlowItems,
        getReferencedColumn: (t) => t.songId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ServiceFlowItemsTableFilterComposer(
              $db: $db,
              $table: $db.serviceFlowItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> performanceLogRefs(
      Expression<bool> Function($$PerformanceLogTableFilterComposer f) f) {
    final $$PerformanceLogTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.performanceLog,
        getReferencedColumn: (t) => t.songId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PerformanceLogTableFilterComposer(
              $db: $db,
              $table: $db.performanceLog,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SongsTableOrderingComposer
    extends Composer<_$AppDatabase, $SongsTable> {
  $$SongsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get artist => $composableBuilder(
      column: $table.artist, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get musicalKey => $composableBuilder(
      column: $table.musicalKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get defaultBpm => $composableBuilder(
      column: $table.defaultBpm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get timeSignature => $composableBuilder(
      column: $table.timeSignature,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get barsPerLine => $composableBuilder(
      column: $table.barsPerLine, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sections => $composableBuilder(
      column: $table.sections, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get importedFilePath => $composableBuilder(
      column: $table.importedFilePath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get backingTrackPath => $composableBuilder(
      column: $table.backingTrackPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get backingTrackOffset => $composableBuilder(
      column: $table.backingTrackOffset,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get backingTrackIntroDuration => $composableBuilder(
      column: $table.backingTrackIntroDuration,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get backingTrackSectionMap => $composableBuilder(
      column: $table.backingTrackSectionMap,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get usageCount => $composableBuilder(
      column: $table.usageCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SongsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SongsTable> {
  $$SongsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get musicalKey => $composableBuilder(
      column: $table.musicalKey, builder: (column) => column);

  GeneratedColumn<int> get defaultBpm => $composableBuilder(
      column: $table.defaultBpm, builder: (column) => column);

  GeneratedColumn<String> get timeSignature => $composableBuilder(
      column: $table.timeSignature, builder: (column) => column);

  GeneratedColumn<int> get barsPerLine => $composableBuilder(
      column: $table.barsPerLine, builder: (column) => column);

  GeneratedColumn<String> get sections =>
      $composableBuilder(column: $table.sections, builder: (column) => column);

  GeneratedColumn<String> get importedFilePath => $composableBuilder(
      column: $table.importedFilePath, builder: (column) => column);

  GeneratedColumn<String> get backingTrackPath => $composableBuilder(
      column: $table.backingTrackPath, builder: (column) => column);

  GeneratedColumn<double> get backingTrackOffset => $composableBuilder(
      column: $table.backingTrackOffset, builder: (column) => column);

  GeneratedColumn<double> get backingTrackIntroDuration => $composableBuilder(
      column: $table.backingTrackIntroDuration, builder: (column) => column);

  GeneratedColumn<String> get backingTrackSectionMap => $composableBuilder(
      column: $table.backingTrackSectionMap, builder: (column) => column);

  GeneratedColumn<int> get usageCount => $composableBuilder(
      column: $table.usageCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> setlistItemsRefs<T extends Object>(
      Expression<T> Function($$SetlistItemsTableAnnotationComposer a) f) {
    final $$SetlistItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.setlistItems,
        getReferencedColumn: (t) => t.songId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SetlistItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.setlistItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> serviceFlowItemsRefs<T extends Object>(
      Expression<T> Function($$ServiceFlowItemsTableAnnotationComposer a) f) {
    final $$ServiceFlowItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.serviceFlowItems,
        getReferencedColumn: (t) => t.songId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ServiceFlowItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.serviceFlowItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> performanceLogRefs<T extends Object>(
      Expression<T> Function($$PerformanceLogTableAnnotationComposer a) f) {
    final $$PerformanceLogTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.performanceLog,
        getReferencedColumn: (t) => t.songId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PerformanceLogTableAnnotationComposer(
              $db: $db,
              $table: $db.performanceLog,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SongsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SongsTable,
    Song,
    $$SongsTableFilterComposer,
    $$SongsTableOrderingComposer,
    $$SongsTableAnnotationComposer,
    $$SongsTableCreateCompanionBuilder,
    $$SongsTableUpdateCompanionBuilder,
    (Song, $$SongsTableReferences),
    Song,
    PrefetchHooks Function(
        {bool setlistItemsRefs,
        bool serviceFlowItemsRefs,
        bool performanceLogRefs})> {
  $$SongsTableTableManager(_$AppDatabase db, $SongsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> artist = const Value.absent(),
            Value<String?> musicalKey = const Value.absent(),
            Value<int> defaultBpm = const Value.absent(),
            Value<String> timeSignature = const Value.absent(),
            Value<int> barsPerLine = const Value.absent(),
            Value<String> sections = const Value.absent(),
            Value<String?> importedFilePath = const Value.absent(),
            Value<String?> backingTrackPath = const Value.absent(),
            Value<double?> backingTrackOffset = const Value.absent(),
            Value<double?> backingTrackIntroDuration = const Value.absent(),
            Value<String?> backingTrackSectionMap = const Value.absent(),
            Value<int> usageCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SongsCompanion(
            id: id,
            title: title,
            artist: artist,
            musicalKey: musicalKey,
            defaultBpm: defaultBpm,
            timeSignature: timeSignature,
            barsPerLine: barsPerLine,
            sections: sections,
            importedFilePath: importedFilePath,
            backingTrackPath: backingTrackPath,
            backingTrackOffset: backingTrackOffset,
            backingTrackIntroDuration: backingTrackIntroDuration,
            backingTrackSectionMap: backingTrackSectionMap,
            usageCount: usageCount,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
            Value<String?> artist = const Value.absent(),
            Value<String?> musicalKey = const Value.absent(),
            Value<int> defaultBpm = const Value.absent(),
            Value<String> timeSignature = const Value.absent(),
            Value<int> barsPerLine = const Value.absent(),
            Value<String> sections = const Value.absent(),
            Value<String?> importedFilePath = const Value.absent(),
            Value<String?> backingTrackPath = const Value.absent(),
            Value<double?> backingTrackOffset = const Value.absent(),
            Value<double?> backingTrackIntroDuration = const Value.absent(),
            Value<String?> backingTrackSectionMap = const Value.absent(),
            Value<int> usageCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SongsCompanion.insert(
            id: id,
            title: title,
            artist: artist,
            musicalKey: musicalKey,
            defaultBpm: defaultBpm,
            timeSignature: timeSignature,
            barsPerLine: barsPerLine,
            sections: sections,
            importedFilePath: importedFilePath,
            backingTrackPath: backingTrackPath,
            backingTrackOffset: backingTrackOffset,
            backingTrackIntroDuration: backingTrackIntroDuration,
            backingTrackSectionMap: backingTrackSectionMap,
            usageCount: usageCount,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$SongsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {setlistItemsRefs = false,
              serviceFlowItemsRefs = false,
              performanceLogRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (setlistItemsRefs) db.setlistItems,
                if (serviceFlowItemsRefs) db.serviceFlowItems,
                if (performanceLogRefs) db.performanceLog
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (setlistItemsRefs)
                    await $_getPrefetchedData<Song, $SongsTable, SetlistItem>(
                        currentTable: table,
                        referencedTable:
                            $$SongsTableReferences._setlistItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SongsTableReferences(db, table, p0)
                                .setlistItemsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.songId == item.id),
                        typedResults: items),
                  if (serviceFlowItemsRefs)
                    await $_getPrefetchedData<Song, $SongsTable,
                            ServiceFlowItem>(
                        currentTable: table,
                        referencedTable: $$SongsTableReferences
                            ._serviceFlowItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SongsTableReferences(db, table, p0)
                                .serviceFlowItemsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.songId == item.id),
                        typedResults: items),
                  if (performanceLogRefs)
                    await $_getPrefetchedData<Song, $SongsTable,
                            PerformanceLogData>(
                        currentTable: table,
                        referencedTable:
                            $$SongsTableReferences._performanceLogRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SongsTableReferences(db, table, p0)
                                .performanceLogRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.songId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SongsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SongsTable,
    Song,
    $$SongsTableFilterComposer,
    $$SongsTableOrderingComposer,
    $$SongsTableAnnotationComposer,
    $$SongsTableCreateCompanionBuilder,
    $$SongsTableUpdateCompanionBuilder,
    (Song, $$SongsTableReferences),
    Song,
    PrefetchHooks Function(
        {bool setlistItemsRefs,
        bool serviceFlowItemsRefs,
        bool performanceLogRefs})>;
typedef $$SetlistsTableCreateCompanionBuilder = SetlistsCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> description,
  Value<int> songCount,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$SetlistsTableUpdateCompanionBuilder = SetlistsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> description,
  Value<int> songCount,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$SetlistsTableReferences
    extends BaseReferences<_$AppDatabase, $SetlistsTable, Setlist> {
  $$SetlistsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SetlistItemsTable, List<SetlistItem>>
      _setlistItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.setlistItems,
          aliasName:
              $_aliasNameGenerator(db.setlists.id, db.setlistItems.setlistId));

  $$SetlistItemsTableProcessedTableManager get setlistItemsRefs {
    final manager = $$SetlistItemsTableTableManager($_db, $_db.setlistItems)
        .filter((f) => f.setlistId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_setlistItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PerformanceLogTable, List<PerformanceLogData>>
      _performanceLogRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.performanceLog,
              aliasName: $_aliasNameGenerator(
                  db.setlists.id, db.performanceLog.setlistId));

  $$PerformanceLogTableProcessedTableManager get performanceLogRefs {
    final manager = $$PerformanceLogTableTableManager($_db, $_db.performanceLog)
        .filter((f) => f.setlistId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_performanceLogRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SetlistsTableFilterComposer
    extends Composer<_$AppDatabase, $SetlistsTable> {
  $$SetlistsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get songCount => $composableBuilder(
      column: $table.songCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> setlistItemsRefs(
      Expression<bool> Function($$SetlistItemsTableFilterComposer f) f) {
    final $$SetlistItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.setlistItems,
        getReferencedColumn: (t) => t.setlistId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SetlistItemsTableFilterComposer(
              $db: $db,
              $table: $db.setlistItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> performanceLogRefs(
      Expression<bool> Function($$PerformanceLogTableFilterComposer f) f) {
    final $$PerformanceLogTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.performanceLog,
        getReferencedColumn: (t) => t.setlistId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PerformanceLogTableFilterComposer(
              $db: $db,
              $table: $db.performanceLog,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SetlistsTableOrderingComposer
    extends Composer<_$AppDatabase, $SetlistsTable> {
  $$SetlistsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get songCount => $composableBuilder(
      column: $table.songCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SetlistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SetlistsTable> {
  $$SetlistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<int> get songCount =>
      $composableBuilder(column: $table.songCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> setlistItemsRefs<T extends Object>(
      Expression<T> Function($$SetlistItemsTableAnnotationComposer a) f) {
    final $$SetlistItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.setlistItems,
        getReferencedColumn: (t) => t.setlistId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SetlistItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.setlistItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> performanceLogRefs<T extends Object>(
      Expression<T> Function($$PerformanceLogTableAnnotationComposer a) f) {
    final $$PerformanceLogTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.performanceLog,
        getReferencedColumn: (t) => t.setlistId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PerformanceLogTableAnnotationComposer(
              $db: $db,
              $table: $db.performanceLog,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SetlistsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SetlistsTable,
    Setlist,
    $$SetlistsTableFilterComposer,
    $$SetlistsTableOrderingComposer,
    $$SetlistsTableAnnotationComposer,
    $$SetlistsTableCreateCompanionBuilder,
    $$SetlistsTableUpdateCompanionBuilder,
    (Setlist, $$SetlistsTableReferences),
    Setlist,
    PrefetchHooks Function({bool setlistItemsRefs, bool performanceLogRefs})> {
  $$SetlistsTableTableManager(_$AppDatabase db, $SetlistsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SetlistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SetlistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SetlistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<int> songCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SetlistsCompanion(
            id: id,
            name: name,
            description: description,
            songCount: songCount,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String?> description = const Value.absent(),
            Value<int> songCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SetlistsCompanion.insert(
            id: id,
            name: name,
            description: description,
            songCount: songCount,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$SetlistsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {setlistItemsRefs = false, performanceLogRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (setlistItemsRefs) db.setlistItems,
                if (performanceLogRefs) db.performanceLog
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (setlistItemsRefs)
                    await $_getPrefetchedData<Setlist, $SetlistsTable,
                            SetlistItem>(
                        currentTable: table,
                        referencedTable: $$SetlistsTableReferences
                            ._setlistItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SetlistsTableReferences(db, table, p0)
                                .setlistItemsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.setlistId == item.id),
                        typedResults: items),
                  if (performanceLogRefs)
                    await $_getPrefetchedData<Setlist, $SetlistsTable,
                            PerformanceLogData>(
                        currentTable: table,
                        referencedTable: $$SetlistsTableReferences
                            ._performanceLogRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SetlistsTableReferences(db, table, p0)
                                .performanceLogRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.setlistId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SetlistsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SetlistsTable,
    Setlist,
    $$SetlistsTableFilterComposer,
    $$SetlistsTableOrderingComposer,
    $$SetlistsTableAnnotationComposer,
    $$SetlistsTableCreateCompanionBuilder,
    $$SetlistsTableUpdateCompanionBuilder,
    (Setlist, $$SetlistsTableReferences),
    Setlist,
    PrefetchHooks Function({bool setlistItemsRefs, bool performanceLogRefs})>;
typedef $$SetlistItemsTableCreateCompanionBuilder = SetlistItemsCompanion
    Function({
  Value<int> id,
  required int setlistId,
  required int songId,
  required int position,
  Value<int> transpose,
});
typedef $$SetlistItemsTableUpdateCompanionBuilder = SetlistItemsCompanion
    Function({
  Value<int> id,
  Value<int> setlistId,
  Value<int> songId,
  Value<int> position,
  Value<int> transpose,
});

final class $$SetlistItemsTableReferences
    extends BaseReferences<_$AppDatabase, $SetlistItemsTable, SetlistItem> {
  $$SetlistItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SetlistsTable _setlistIdTable(_$AppDatabase db) =>
      db.setlists.createAlias(
          $_aliasNameGenerator(db.setlistItems.setlistId, db.setlists.id));

  $$SetlistsTableProcessedTableManager get setlistId {
    final $_column = $_itemColumn<int>('setlist_id')!;

    final manager = $$SetlistsTableTableManager($_db, $_db.setlists)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_setlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $SongsTable _songIdTable(_$AppDatabase db) => db.songs
      .createAlias($_aliasNameGenerator(db.setlistItems.songId, db.songs.id));

  $$SongsTableProcessedTableManager get songId {
    final $_column = $_itemColumn<int>('song_id')!;

    final manager = $$SongsTableTableManager($_db, $_db.songs)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_songIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$SetlistItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SetlistItemsTable> {
  $$SetlistItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get transpose => $composableBuilder(
      column: $table.transpose, builder: (column) => ColumnFilters(column));

  $$SetlistsTableFilterComposer get setlistId {
    final $$SetlistsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.setlistId,
        referencedTable: $db.setlists,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SetlistsTableFilterComposer(
              $db: $db,
              $table: $db.setlists,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SongsTableFilterComposer get songId {
    final $$SongsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.songId,
        referencedTable: $db.songs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SongsTableFilterComposer(
              $db: $db,
              $table: $db.songs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SetlistItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SetlistItemsTable> {
  $$SetlistItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get transpose => $composableBuilder(
      column: $table.transpose, builder: (column) => ColumnOrderings(column));

  $$SetlistsTableOrderingComposer get setlistId {
    final $$SetlistsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.setlistId,
        referencedTable: $db.setlists,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SetlistsTableOrderingComposer(
              $db: $db,
              $table: $db.setlists,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SongsTableOrderingComposer get songId {
    final $$SongsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.songId,
        referencedTable: $db.songs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SongsTableOrderingComposer(
              $db: $db,
              $table: $db.songs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SetlistItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SetlistItemsTable> {
  $$SetlistItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get transpose =>
      $composableBuilder(column: $table.transpose, builder: (column) => column);

  $$SetlistsTableAnnotationComposer get setlistId {
    final $$SetlistsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.setlistId,
        referencedTable: $db.setlists,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SetlistsTableAnnotationComposer(
              $db: $db,
              $table: $db.setlists,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SongsTableAnnotationComposer get songId {
    final $$SongsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.songId,
        referencedTable: $db.songs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SongsTableAnnotationComposer(
              $db: $db,
              $table: $db.songs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SetlistItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SetlistItemsTable,
    SetlistItem,
    $$SetlistItemsTableFilterComposer,
    $$SetlistItemsTableOrderingComposer,
    $$SetlistItemsTableAnnotationComposer,
    $$SetlistItemsTableCreateCompanionBuilder,
    $$SetlistItemsTableUpdateCompanionBuilder,
    (SetlistItem, $$SetlistItemsTableReferences),
    SetlistItem,
    PrefetchHooks Function({bool setlistId, bool songId})> {
  $$SetlistItemsTableTableManager(_$AppDatabase db, $SetlistItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SetlistItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SetlistItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SetlistItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> setlistId = const Value.absent(),
            Value<int> songId = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<int> transpose = const Value.absent(),
          }) =>
              SetlistItemsCompanion(
            id: id,
            setlistId: setlistId,
            songId: songId,
            position: position,
            transpose: transpose,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int setlistId,
            required int songId,
            required int position,
            Value<int> transpose = const Value.absent(),
          }) =>
              SetlistItemsCompanion.insert(
            id: id,
            setlistId: setlistId,
            songId: songId,
            position: position,
            transpose: transpose,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$SetlistItemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({setlistId = false, songId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (setlistId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.setlistId,
                    referencedTable:
                        $$SetlistItemsTableReferences._setlistIdTable(db),
                    referencedColumn:
                        $$SetlistItemsTableReferences._setlistIdTable(db).id,
                  ) as T;
                }
                if (songId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.songId,
                    referencedTable:
                        $$SetlistItemsTableReferences._songIdTable(db),
                    referencedColumn:
                        $$SetlistItemsTableReferences._songIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$SetlistItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SetlistItemsTable,
    SetlistItem,
    $$SetlistItemsTableFilterComposer,
    $$SetlistItemsTableOrderingComposer,
    $$SetlistItemsTableAnnotationComposer,
    $$SetlistItemsTableCreateCompanionBuilder,
    $$SetlistItemsTableUpdateCompanionBuilder,
    (SetlistItem, $$SetlistItemsTableReferences),
    SetlistItem,
    PrefetchHooks Function({bool setlistId, bool songId})>;
typedef $$ServiceFlowsTableCreateCompanionBuilder = ServiceFlowsCompanion
    Function({
  Value<int> id,
  required String name,
  required String date,
  Value<String?> notes,
  Value<DateTime> createdAt,
});
typedef $$ServiceFlowsTableUpdateCompanionBuilder = ServiceFlowsCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String> date,
  Value<String?> notes,
  Value<DateTime> createdAt,
});

final class $$ServiceFlowsTableReferences
    extends BaseReferences<_$AppDatabase, $ServiceFlowsTable, ServiceFlow> {
  $$ServiceFlowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ServiceFlowItemsTable, List<ServiceFlowItem>>
      _serviceFlowItemsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.serviceFlowItems,
              aliasName: $_aliasNameGenerator(
                  db.serviceFlows.id, db.serviceFlowItems.serviceFlowId));

  $$ServiceFlowItemsTableProcessedTableManager get serviceFlowItemsRefs {
    final manager = $$ServiceFlowItemsTableTableManager(
            $_db, $_db.serviceFlowItems)
        .filter((f) => f.serviceFlowId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_serviceFlowItemsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PerformanceLogTable, List<PerformanceLogData>>
      _performanceLogRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.performanceLog,
              aliasName: $_aliasNameGenerator(
                  db.serviceFlows.id, db.performanceLog.serviceFlowId));

  $$PerformanceLogTableProcessedTableManager get performanceLogRefs {
    final manager = $$PerformanceLogTableTableManager($_db, $_db.performanceLog)
        .filter((f) => f.serviceFlowId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_performanceLogRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ServiceFlowsTableFilterComposer
    extends Composer<_$AppDatabase, $ServiceFlowsTable> {
  $$ServiceFlowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  Expression<bool> serviceFlowItemsRefs(
      Expression<bool> Function($$ServiceFlowItemsTableFilterComposer f) f) {
    final $$ServiceFlowItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.serviceFlowItems,
        getReferencedColumn: (t) => t.serviceFlowId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ServiceFlowItemsTableFilterComposer(
              $db: $db,
              $table: $db.serviceFlowItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> performanceLogRefs(
      Expression<bool> Function($$PerformanceLogTableFilterComposer f) f) {
    final $$PerformanceLogTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.performanceLog,
        getReferencedColumn: (t) => t.serviceFlowId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PerformanceLogTableFilterComposer(
              $db: $db,
              $table: $db.performanceLog,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ServiceFlowsTableOrderingComposer
    extends Composer<_$AppDatabase, $ServiceFlowsTable> {
  $$ServiceFlowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$ServiceFlowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServiceFlowsTable> {
  $$ServiceFlowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> serviceFlowItemsRefs<T extends Object>(
      Expression<T> Function($$ServiceFlowItemsTableAnnotationComposer a) f) {
    final $$ServiceFlowItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.serviceFlowItems,
        getReferencedColumn: (t) => t.serviceFlowId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ServiceFlowItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.serviceFlowItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> performanceLogRefs<T extends Object>(
      Expression<T> Function($$PerformanceLogTableAnnotationComposer a) f) {
    final $$PerformanceLogTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.performanceLog,
        getReferencedColumn: (t) => t.serviceFlowId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PerformanceLogTableAnnotationComposer(
              $db: $db,
              $table: $db.performanceLog,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$ServiceFlowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ServiceFlowsTable,
    ServiceFlow,
    $$ServiceFlowsTableFilterComposer,
    $$ServiceFlowsTableOrderingComposer,
    $$ServiceFlowsTableAnnotationComposer,
    $$ServiceFlowsTableCreateCompanionBuilder,
    $$ServiceFlowsTableUpdateCompanionBuilder,
    (ServiceFlow, $$ServiceFlowsTableReferences),
    ServiceFlow,
    PrefetchHooks Function(
        {bool serviceFlowItemsRefs, bool performanceLogRefs})> {
  $$ServiceFlowsTableTableManager(_$AppDatabase db, $ServiceFlowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServiceFlowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServiceFlowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServiceFlowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ServiceFlowsCompanion(
            id: id,
            name: name,
            date: date,
            notes: notes,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String date,
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ServiceFlowsCompanion.insert(
            id: id,
            name: name,
            date: date,
            notes: notes,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$ServiceFlowsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {serviceFlowItemsRefs = false, performanceLogRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (serviceFlowItemsRefs) db.serviceFlowItems,
                if (performanceLogRefs) db.performanceLog
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (serviceFlowItemsRefs)
                    await $_getPrefetchedData<ServiceFlow, $ServiceFlowsTable,
                            ServiceFlowItem>(
                        currentTable: table,
                        referencedTable: $$ServiceFlowsTableReferences
                            ._serviceFlowItemsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ServiceFlowsTableReferences(db, table, p0)
                                .serviceFlowItemsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.serviceFlowId == item.id),
                        typedResults: items),
                  if (performanceLogRefs)
                    await $_getPrefetchedData<ServiceFlow, $ServiceFlowsTable,
                            PerformanceLogData>(
                        currentTable: table,
                        referencedTable: $$ServiceFlowsTableReferences
                            ._performanceLogRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$ServiceFlowsTableReferences(db, table, p0)
                                .performanceLogRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.serviceFlowId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$ServiceFlowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ServiceFlowsTable,
    ServiceFlow,
    $$ServiceFlowsTableFilterComposer,
    $$ServiceFlowsTableOrderingComposer,
    $$ServiceFlowsTableAnnotationComposer,
    $$ServiceFlowsTableCreateCompanionBuilder,
    $$ServiceFlowsTableUpdateCompanionBuilder,
    (ServiceFlow, $$ServiceFlowsTableReferences),
    ServiceFlow,
    PrefetchHooks Function(
        {bool serviceFlowItemsRefs, bool performanceLogRefs})>;
typedef $$ServiceFlowItemsTableCreateCompanionBuilder
    = ServiceFlowItemsCompanion Function({
  Value<int> id,
  required int serviceFlowId,
  required String type,
  required String title,
  Value<int?> songId,
  Value<int?> durationMinutes,
  required int position,
  Value<String?> notes,
  Value<String?> scriptureRef,
});
typedef $$ServiceFlowItemsTableUpdateCompanionBuilder
    = ServiceFlowItemsCompanion Function({
  Value<int> id,
  Value<int> serviceFlowId,
  Value<String> type,
  Value<String> title,
  Value<int?> songId,
  Value<int?> durationMinutes,
  Value<int> position,
  Value<String?> notes,
  Value<String?> scriptureRef,
});

final class $$ServiceFlowItemsTableReferences extends BaseReferences<
    _$AppDatabase, $ServiceFlowItemsTable, ServiceFlowItem> {
  $$ServiceFlowItemsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $ServiceFlowsTable _serviceFlowIdTable(_$AppDatabase db) =>
      db.serviceFlows.createAlias($_aliasNameGenerator(
          db.serviceFlowItems.serviceFlowId, db.serviceFlows.id));

  $$ServiceFlowsTableProcessedTableManager get serviceFlowId {
    final $_column = $_itemColumn<int>('service_flow_id')!;

    final manager = $$ServiceFlowsTableTableManager($_db, $_db.serviceFlows)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serviceFlowIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $SongsTable _songIdTable(_$AppDatabase db) => db.songs.createAlias(
      $_aliasNameGenerator(db.serviceFlowItems.songId, db.songs.id));

  $$SongsTableProcessedTableManager? get songId {
    final $_column = $_itemColumn<int>('song_id');
    if ($_column == null) return null;
    final manager = $$SongsTableTableManager($_db, $_db.songs)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_songIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ServiceFlowItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ServiceFlowItemsTable> {
  $$ServiceFlowItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationMinutes => $composableBuilder(
      column: $table.durationMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scriptureRef => $composableBuilder(
      column: $table.scriptureRef, builder: (column) => ColumnFilters(column));

  $$ServiceFlowsTableFilterComposer get serviceFlowId {
    final $$ServiceFlowsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.serviceFlowId,
        referencedTable: $db.serviceFlows,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ServiceFlowsTableFilterComposer(
              $db: $db,
              $table: $db.serviceFlows,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SongsTableFilterComposer get songId {
    final $$SongsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.songId,
        referencedTable: $db.songs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SongsTableFilterComposer(
              $db: $db,
              $table: $db.songs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ServiceFlowItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ServiceFlowItemsTable> {
  $$ServiceFlowItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
      column: $table.durationMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scriptureRef => $composableBuilder(
      column: $table.scriptureRef,
      builder: (column) => ColumnOrderings(column));

  $$ServiceFlowsTableOrderingComposer get serviceFlowId {
    final $$ServiceFlowsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.serviceFlowId,
        referencedTable: $db.serviceFlows,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ServiceFlowsTableOrderingComposer(
              $db: $db,
              $table: $db.serviceFlows,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SongsTableOrderingComposer get songId {
    final $$SongsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.songId,
        referencedTable: $db.songs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SongsTableOrderingComposer(
              $db: $db,
              $table: $db.songs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ServiceFlowItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServiceFlowItemsTable> {
  $$ServiceFlowItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
      column: $table.durationMinutes, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get scriptureRef => $composableBuilder(
      column: $table.scriptureRef, builder: (column) => column);

  $$ServiceFlowsTableAnnotationComposer get serviceFlowId {
    final $$ServiceFlowsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.serviceFlowId,
        referencedTable: $db.serviceFlows,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ServiceFlowsTableAnnotationComposer(
              $db: $db,
              $table: $db.serviceFlows,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SongsTableAnnotationComposer get songId {
    final $$SongsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.songId,
        referencedTable: $db.songs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SongsTableAnnotationComposer(
              $db: $db,
              $table: $db.songs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ServiceFlowItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ServiceFlowItemsTable,
    ServiceFlowItem,
    $$ServiceFlowItemsTableFilterComposer,
    $$ServiceFlowItemsTableOrderingComposer,
    $$ServiceFlowItemsTableAnnotationComposer,
    $$ServiceFlowItemsTableCreateCompanionBuilder,
    $$ServiceFlowItemsTableUpdateCompanionBuilder,
    (ServiceFlowItem, $$ServiceFlowItemsTableReferences),
    ServiceFlowItem,
    PrefetchHooks Function({bool serviceFlowId, bool songId})> {
  $$ServiceFlowItemsTableTableManager(
      _$AppDatabase db, $ServiceFlowItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServiceFlowItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServiceFlowItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServiceFlowItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> serviceFlowId = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<int?> songId = const Value.absent(),
            Value<int?> durationMinutes = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> scriptureRef = const Value.absent(),
          }) =>
              ServiceFlowItemsCompanion(
            id: id,
            serviceFlowId: serviceFlowId,
            type: type,
            title: title,
            songId: songId,
            durationMinutes: durationMinutes,
            position: position,
            notes: notes,
            scriptureRef: scriptureRef,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int serviceFlowId,
            required String type,
            required String title,
            Value<int?> songId = const Value.absent(),
            Value<int?> durationMinutes = const Value.absent(),
            required int position,
            Value<String?> notes = const Value.absent(),
            Value<String?> scriptureRef = const Value.absent(),
          }) =>
              ServiceFlowItemsCompanion.insert(
            id: id,
            serviceFlowId: serviceFlowId,
            type: type,
            title: title,
            songId: songId,
            durationMinutes: durationMinutes,
            position: position,
            notes: notes,
            scriptureRef: scriptureRef,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$ServiceFlowItemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({serviceFlowId = false, songId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (serviceFlowId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.serviceFlowId,
                    referencedTable: $$ServiceFlowItemsTableReferences
                        ._serviceFlowIdTable(db),
                    referencedColumn: $$ServiceFlowItemsTableReferences
                        ._serviceFlowIdTable(db)
                        .id,
                  ) as T;
                }
                if (songId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.songId,
                    referencedTable:
                        $$ServiceFlowItemsTableReferences._songIdTable(db),
                    referencedColumn:
                        $$ServiceFlowItemsTableReferences._songIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ServiceFlowItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ServiceFlowItemsTable,
    ServiceFlowItem,
    $$ServiceFlowItemsTableFilterComposer,
    $$ServiceFlowItemsTableOrderingComposer,
    $$ServiceFlowItemsTableAnnotationComposer,
    $$ServiceFlowItemsTableCreateCompanionBuilder,
    $$ServiceFlowItemsTableUpdateCompanionBuilder,
    (ServiceFlowItem, $$ServiceFlowItemsTableReferences),
    ServiceFlowItem,
    PrefetchHooks Function({bool serviceFlowId, bool songId})>;
typedef $$PerformanceLogTableCreateCompanionBuilder = PerformanceLogCompanion
    Function({
  Value<int> id,
  required int songId,
  Value<int?> setlistId,
  Value<int?> serviceFlowId,
  Value<DateTime> playedAt,
  Value<int?> tempoUsed,
  Value<String?> keyUsed,
});
typedef $$PerformanceLogTableUpdateCompanionBuilder = PerformanceLogCompanion
    Function({
  Value<int> id,
  Value<int> songId,
  Value<int?> setlistId,
  Value<int?> serviceFlowId,
  Value<DateTime> playedAt,
  Value<int?> tempoUsed,
  Value<String?> keyUsed,
});

final class $$PerformanceLogTableReferences extends BaseReferences<
    _$AppDatabase, $PerformanceLogTable, PerformanceLogData> {
  $$PerformanceLogTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $SongsTable _songIdTable(_$AppDatabase db) => db.songs
      .createAlias($_aliasNameGenerator(db.performanceLog.songId, db.songs.id));

  $$SongsTableProcessedTableManager get songId {
    final $_column = $_itemColumn<int>('song_id')!;

    final manager = $$SongsTableTableManager($_db, $_db.songs)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_songIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $SetlistsTable _setlistIdTable(_$AppDatabase db) =>
      db.setlists.createAlias(
          $_aliasNameGenerator(db.performanceLog.setlistId, db.setlists.id));

  $$SetlistsTableProcessedTableManager? get setlistId {
    final $_column = $_itemColumn<int>('setlist_id');
    if ($_column == null) return null;
    final manager = $$SetlistsTableTableManager($_db, $_db.setlists)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_setlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ServiceFlowsTable _serviceFlowIdTable(_$AppDatabase db) =>
      db.serviceFlows.createAlias($_aliasNameGenerator(
          db.performanceLog.serviceFlowId, db.serviceFlows.id));

  $$ServiceFlowsTableProcessedTableManager? get serviceFlowId {
    final $_column = $_itemColumn<int>('service_flow_id');
    if ($_column == null) return null;
    final manager = $$ServiceFlowsTableTableManager($_db, $_db.serviceFlows)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serviceFlowIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PerformanceLogTableFilterComposer
    extends Composer<_$AppDatabase, $PerformanceLogTable> {
  $$PerformanceLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get playedAt => $composableBuilder(
      column: $table.playedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tempoUsed => $composableBuilder(
      column: $table.tempoUsed, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get keyUsed => $composableBuilder(
      column: $table.keyUsed, builder: (column) => ColumnFilters(column));

  $$SongsTableFilterComposer get songId {
    final $$SongsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.songId,
        referencedTable: $db.songs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SongsTableFilterComposer(
              $db: $db,
              $table: $db.songs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SetlistsTableFilterComposer get setlistId {
    final $$SetlistsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.setlistId,
        referencedTable: $db.setlists,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SetlistsTableFilterComposer(
              $db: $db,
              $table: $db.setlists,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ServiceFlowsTableFilterComposer get serviceFlowId {
    final $$ServiceFlowsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.serviceFlowId,
        referencedTable: $db.serviceFlows,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ServiceFlowsTableFilterComposer(
              $db: $db,
              $table: $db.serviceFlows,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PerformanceLogTableOrderingComposer
    extends Composer<_$AppDatabase, $PerformanceLogTable> {
  $$PerformanceLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get playedAt => $composableBuilder(
      column: $table.playedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tempoUsed => $composableBuilder(
      column: $table.tempoUsed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get keyUsed => $composableBuilder(
      column: $table.keyUsed, builder: (column) => ColumnOrderings(column));

  $$SongsTableOrderingComposer get songId {
    final $$SongsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.songId,
        referencedTable: $db.songs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SongsTableOrderingComposer(
              $db: $db,
              $table: $db.songs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SetlistsTableOrderingComposer get setlistId {
    final $$SetlistsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.setlistId,
        referencedTable: $db.setlists,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SetlistsTableOrderingComposer(
              $db: $db,
              $table: $db.setlists,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ServiceFlowsTableOrderingComposer get serviceFlowId {
    final $$ServiceFlowsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.serviceFlowId,
        referencedTable: $db.serviceFlows,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ServiceFlowsTableOrderingComposer(
              $db: $db,
              $table: $db.serviceFlows,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PerformanceLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $PerformanceLogTable> {
  $$PerformanceLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get playedAt =>
      $composableBuilder(column: $table.playedAt, builder: (column) => column);

  GeneratedColumn<int> get tempoUsed =>
      $composableBuilder(column: $table.tempoUsed, builder: (column) => column);

  GeneratedColumn<String> get keyUsed =>
      $composableBuilder(column: $table.keyUsed, builder: (column) => column);

  $$SongsTableAnnotationComposer get songId {
    final $$SongsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.songId,
        referencedTable: $db.songs,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SongsTableAnnotationComposer(
              $db: $db,
              $table: $db.songs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SetlistsTableAnnotationComposer get setlistId {
    final $$SetlistsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.setlistId,
        referencedTable: $db.setlists,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SetlistsTableAnnotationComposer(
              $db: $db,
              $table: $db.setlists,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$ServiceFlowsTableAnnotationComposer get serviceFlowId {
    final $$ServiceFlowsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.serviceFlowId,
        referencedTable: $db.serviceFlows,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ServiceFlowsTableAnnotationComposer(
              $db: $db,
              $table: $db.serviceFlows,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PerformanceLogTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PerformanceLogTable,
    PerformanceLogData,
    $$PerformanceLogTableFilterComposer,
    $$PerformanceLogTableOrderingComposer,
    $$PerformanceLogTableAnnotationComposer,
    $$PerformanceLogTableCreateCompanionBuilder,
    $$PerformanceLogTableUpdateCompanionBuilder,
    (PerformanceLogData, $$PerformanceLogTableReferences),
    PerformanceLogData,
    PrefetchHooks Function({bool songId, bool setlistId, bool serviceFlowId})> {
  $$PerformanceLogTableTableManager(
      _$AppDatabase db, $PerformanceLogTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerformanceLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerformanceLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerformanceLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> songId = const Value.absent(),
            Value<int?> setlistId = const Value.absent(),
            Value<int?> serviceFlowId = const Value.absent(),
            Value<DateTime> playedAt = const Value.absent(),
            Value<int?> tempoUsed = const Value.absent(),
            Value<String?> keyUsed = const Value.absent(),
          }) =>
              PerformanceLogCompanion(
            id: id,
            songId: songId,
            setlistId: setlistId,
            serviceFlowId: serviceFlowId,
            playedAt: playedAt,
            tempoUsed: tempoUsed,
            keyUsed: keyUsed,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int songId,
            Value<int?> setlistId = const Value.absent(),
            Value<int?> serviceFlowId = const Value.absent(),
            Value<DateTime> playedAt = const Value.absent(),
            Value<int?> tempoUsed = const Value.absent(),
            Value<String?> keyUsed = const Value.absent(),
          }) =>
              PerformanceLogCompanion.insert(
            id: id,
            songId: songId,
            setlistId: setlistId,
            serviceFlowId: serviceFlowId,
            playedAt: playedAt,
            tempoUsed: tempoUsed,
            keyUsed: keyUsed,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$PerformanceLogTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {songId = false, setlistId = false, serviceFlowId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (songId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.songId,
                    referencedTable:
                        $$PerformanceLogTableReferences._songIdTable(db),
                    referencedColumn:
                        $$PerformanceLogTableReferences._songIdTable(db).id,
                  ) as T;
                }
                if (setlistId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.setlistId,
                    referencedTable:
                        $$PerformanceLogTableReferences._setlistIdTable(db),
                    referencedColumn:
                        $$PerformanceLogTableReferences._setlistIdTable(db).id,
                  ) as T;
                }
                if (serviceFlowId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.serviceFlowId,
                    referencedTable:
                        $$PerformanceLogTableReferences._serviceFlowIdTable(db),
                    referencedColumn: $$PerformanceLogTableReferences
                        ._serviceFlowIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$PerformanceLogTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PerformanceLogTable,
    PerformanceLogData,
    $$PerformanceLogTableFilterComposer,
    $$PerformanceLogTableOrderingComposer,
    $$PerformanceLogTableAnnotationComposer,
    $$PerformanceLogTableCreateCompanionBuilder,
    $$PerformanceLogTableUpdateCompanionBuilder,
    (PerformanceLogData, $$PerformanceLogTableReferences),
    PerformanceLogData,
    PrefetchHooks Function({bool songId, bool setlistId, bool serviceFlowId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SongsTableTableManager get songs =>
      $$SongsTableTableManager(_db, _db.songs);
  $$SetlistsTableTableManager get setlists =>
      $$SetlistsTableTableManager(_db, _db.setlists);
  $$SetlistItemsTableTableManager get setlistItems =>
      $$SetlistItemsTableTableManager(_db, _db.setlistItems);
  $$ServiceFlowsTableTableManager get serviceFlows =>
      $$ServiceFlowsTableTableManager(_db, _db.serviceFlows);
  $$ServiceFlowItemsTableTableManager get serviceFlowItems =>
      $$ServiceFlowItemsTableTableManager(_db, _db.serviceFlowItems);
  $$PerformanceLogTableTableManager get performanceLog =>
      $$PerformanceLogTableTableManager(_db, _db.performanceLog);
}
