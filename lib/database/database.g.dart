// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $MangaTable extends Manga with TableInfo<$MangaTable, MangaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MangaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentPathMeta = const VerificationMeta(
    'parentPath',
  );
  @override
  late final GeneratedColumn<String> parentPath = GeneratedColumn<String>(
    'parent_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coverPathMeta = const VerificationMeta(
    'coverPath',
  );
  @override
  late final GeneratedColumn<String> coverPath = GeneratedColumn<String>(
    'cover_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _groupNameMeta = const VerificationMeta(
    'groupName',
  );
  @override
  late final GeneratedColumn<String> groupName = GeneratedColumn<String>(
    'group_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: Constant(Constants.defaultGroupName),
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReadTimeMeta = const VerificationMeta(
    'lastReadTime',
  );
  @override
  late final GeneratedColumn<DateTime> lastReadTime = GeneratedColumn<DateTime>(
    'last_read_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReadPageMeta = const VerificationMeta(
    'lastReadPage',
  );
  @override
  late final GeneratedColumn<int> lastReadPage = GeneratedColumn<int>(
    'last_read_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: Constant(0),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<int> type = GeneratedColumn<int>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parsedTitleMeta = const VerificationMeta(
    'parsedTitle',
  );
  @override
  late final GeneratedColumn<String> parsedTitle = GeneratedColumn<String>(
    'parsed_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _circleMeta = const VerificationMeta('circle');
  @override
  late final GeneratedColumn<String> circle = GeneratedColumn<String>(
    'circle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorSourceMeta = const VerificationMeta(
    'authorSource',
  );
  @override
  late final GeneratedColumn<int> authorSource = GeneratedColumn<int>(
    'author_source',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _matchedRuleIdMeta = const VerificationMeta(
    'matchedRuleId',
  );
  @override
  late final GeneratedColumn<int> matchedRuleId = GeneratedColumn<int>(
    'matched_rule_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recognitionVersionMeta =
      const VerificationMeta('recognitionVersion');
  @override
  late final GeneratedColumn<int> recognitionVersion = GeneratedColumn<int>(
    'recognition_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    parentPath,
    title,
    coverPath,
    groupName,
    tags,
    lastReadTime,
    lastReadPage,
    sortOrder,
    type,
    size,
    pageCount,
    parsedTitle,
    circle,
    authorSource,
    matchedRuleId,
    recognitionVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'manga';
  @override
  VerificationContext validateIntegrity(
    Insertable<MangaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('parent_path')) {
      context.handle(
        _parentPathMeta,
        parentPath.isAcceptableOrUnknown(data['parent_path']!, _parentPathMeta),
      );
    } else if (isInserting) {
      context.missing(_parentPathMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('cover_path')) {
      context.handle(
        _coverPathMeta,
        coverPath.isAcceptableOrUnknown(data['cover_path']!, _coverPathMeta),
      );
    }
    if (data.containsKey('group_name')) {
      context.handle(
        _groupNameMeta,
        groupName.isAcceptableOrUnknown(data['group_name']!, _groupNameMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('last_read_time')) {
      context.handle(
        _lastReadTimeMeta,
        lastReadTime.isAcceptableOrUnknown(
          data['last_read_time']!,
          _lastReadTimeMeta,
        ),
      );
    }
    if (data.containsKey('last_read_page')) {
      context.handle(
        _lastReadPageMeta,
        lastReadPage.isAcceptableOrUnknown(
          data['last_read_page']!,
          _lastReadPageMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    } else if (isInserting) {
      context.missing(_pageCountMeta);
    }
    if (data.containsKey('parsed_title')) {
      context.handle(
        _parsedTitleMeta,
        parsedTitle.isAcceptableOrUnknown(
          data['parsed_title']!,
          _parsedTitleMeta,
        ),
      );
    }
    if (data.containsKey('circle')) {
      context.handle(
        _circleMeta,
        circle.isAcceptableOrUnknown(data['circle']!, _circleMeta),
      );
    }
    if (data.containsKey('author_source')) {
      context.handle(
        _authorSourceMeta,
        authorSource.isAcceptableOrUnknown(
          data['author_source']!,
          _authorSourceMeta,
        ),
      );
    }
    if (data.containsKey('matched_rule_id')) {
      context.handle(
        _matchedRuleIdMeta,
        matchedRuleId.isAcceptableOrUnknown(
          data['matched_rule_id']!,
          _matchedRuleIdMeta,
        ),
      );
    }
    if (data.containsKey('recognition_version')) {
      context.handle(
        _recognitionVersionMeta,
        recognitionVersion.isAcceptableOrUnknown(
          data['recognition_version']!,
          _recognitionVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MangaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MangaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      parentPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_path'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      coverPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_path'],
      )!,
      groupName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_name'],
      )!,
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      ),
      lastReadTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_read_time'],
      ),
      lastReadPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_read_page'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      )!,
      parsedTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parsed_title'],
      ),
      circle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}circle'],
      ),
      authorSource: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}author_source'],
      )!,
      matchedRuleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}matched_rule_id'],
      ),
      recognitionVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recognition_version'],
      )!,
    );
  }

  @override
  $MangaTable createAlias(String alias) {
    return $MangaTable(attachedDatabase, alias);
  }
}

class MangaData extends DataClass implements Insertable<MangaData> {
  final String id;
  final String parentPath;
  final String title;
  final String coverPath;
  final String groupName;
  final String? tags;
  final DateTime? lastReadTime;
  final int lastReadPage;
  final int sortOrder;
  final int type;
  final int size;
  final int pageCount;
  final String? parsedTitle;
  final String? circle;
  final int authorSource;
  final int? matchedRuleId;
  final int recognitionVersion;
  const MangaData({
    required this.id,
    required this.parentPath,
    required this.title,
    required this.coverPath,
    required this.groupName,
    this.tags,
    this.lastReadTime,
    required this.lastReadPage,
    required this.sortOrder,
    required this.type,
    required this.size,
    required this.pageCount,
    this.parsedTitle,
    this.circle,
    required this.authorSource,
    this.matchedRuleId,
    required this.recognitionVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['parent_path'] = Variable<String>(parentPath);
    map['title'] = Variable<String>(title);
    map['cover_path'] = Variable<String>(coverPath);
    map['group_name'] = Variable<String>(groupName);
    if (!nullToAbsent || tags != null) {
      map['tags'] = Variable<String>(tags);
    }
    if (!nullToAbsent || lastReadTime != null) {
      map['last_read_time'] = Variable<DateTime>(lastReadTime);
    }
    map['last_read_page'] = Variable<int>(lastReadPage);
    map['sort_order'] = Variable<int>(sortOrder);
    map['type'] = Variable<int>(type);
    map['size'] = Variable<int>(size);
    map['page_count'] = Variable<int>(pageCount);
    if (!nullToAbsent || parsedTitle != null) {
      map['parsed_title'] = Variable<String>(parsedTitle);
    }
    if (!nullToAbsent || circle != null) {
      map['circle'] = Variable<String>(circle);
    }
    map['author_source'] = Variable<int>(authorSource);
    if (!nullToAbsent || matchedRuleId != null) {
      map['matched_rule_id'] = Variable<int>(matchedRuleId);
    }
    map['recognition_version'] = Variable<int>(recognitionVersion);
    return map;
  }

  MangaCompanion toCompanion(bool nullToAbsent) {
    return MangaCompanion(
      id: Value(id),
      parentPath: Value(parentPath),
      title: Value(title),
      coverPath: Value(coverPath),
      groupName: Value(groupName),
      tags: tags == null && nullToAbsent ? const Value.absent() : Value(tags),
      lastReadTime: lastReadTime == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadTime),
      lastReadPage: Value(lastReadPage),
      sortOrder: Value(sortOrder),
      type: Value(type),
      size: Value(size),
      pageCount: Value(pageCount),
      parsedTitle: parsedTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(parsedTitle),
      circle: circle == null && nullToAbsent
          ? const Value.absent()
          : Value(circle),
      authorSource: Value(authorSource),
      matchedRuleId: matchedRuleId == null && nullToAbsent
          ? const Value.absent()
          : Value(matchedRuleId),
      recognitionVersion: Value(recognitionVersion),
    );
  }

  factory MangaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MangaData(
      id: serializer.fromJson<String>(json['id']),
      parentPath: serializer.fromJson<String>(json['parentPath']),
      title: serializer.fromJson<String>(json['title']),
      coverPath: serializer.fromJson<String>(json['coverPath']),
      groupName: serializer.fromJson<String>(json['groupName']),
      tags: serializer.fromJson<String?>(json['tags']),
      lastReadTime: serializer.fromJson<DateTime?>(json['lastReadTime']),
      lastReadPage: serializer.fromJson<int>(json['lastReadPage']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      type: serializer.fromJson<int>(json['type']),
      size: serializer.fromJson<int>(json['size']),
      pageCount: serializer.fromJson<int>(json['pageCount']),
      parsedTitle: serializer.fromJson<String?>(json['parsedTitle']),
      circle: serializer.fromJson<String?>(json['circle']),
      authorSource: serializer.fromJson<int>(json['authorSource']),
      matchedRuleId: serializer.fromJson<int?>(json['matchedRuleId']),
      recognitionVersion: serializer.fromJson<int>(json['recognitionVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'parentPath': serializer.toJson<String>(parentPath),
      'title': serializer.toJson<String>(title),
      'coverPath': serializer.toJson<String>(coverPath),
      'groupName': serializer.toJson<String>(groupName),
      'tags': serializer.toJson<String?>(tags),
      'lastReadTime': serializer.toJson<DateTime?>(lastReadTime),
      'lastReadPage': serializer.toJson<int>(lastReadPage),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'type': serializer.toJson<int>(type),
      'size': serializer.toJson<int>(size),
      'pageCount': serializer.toJson<int>(pageCount),
      'parsedTitle': serializer.toJson<String?>(parsedTitle),
      'circle': serializer.toJson<String?>(circle),
      'authorSource': serializer.toJson<int>(authorSource),
      'matchedRuleId': serializer.toJson<int?>(matchedRuleId),
      'recognitionVersion': serializer.toJson<int>(recognitionVersion),
    };
  }

  MangaData copyWith({
    String? id,
    String? parentPath,
    String? title,
    String? coverPath,
    String? groupName,
    Value<String?> tags = const Value.absent(),
    Value<DateTime?> lastReadTime = const Value.absent(),
    int? lastReadPage,
    int? sortOrder,
    int? type,
    int? size,
    int? pageCount,
    Value<String?> parsedTitle = const Value.absent(),
    Value<String?> circle = const Value.absent(),
    int? authorSource,
    Value<int?> matchedRuleId = const Value.absent(),
    int? recognitionVersion,
  }) => MangaData(
    id: id ?? this.id,
    parentPath: parentPath ?? this.parentPath,
    title: title ?? this.title,
    coverPath: coverPath ?? this.coverPath,
    groupName: groupName ?? this.groupName,
    tags: tags.present ? tags.value : this.tags,
    lastReadTime: lastReadTime.present ? lastReadTime.value : this.lastReadTime,
    lastReadPage: lastReadPage ?? this.lastReadPage,
    sortOrder: sortOrder ?? this.sortOrder,
    type: type ?? this.type,
    size: size ?? this.size,
    pageCount: pageCount ?? this.pageCount,
    parsedTitle: parsedTitle.present ? parsedTitle.value : this.parsedTitle,
    circle: circle.present ? circle.value : this.circle,
    authorSource: authorSource ?? this.authorSource,
    matchedRuleId: matchedRuleId.present
        ? matchedRuleId.value
        : this.matchedRuleId,
    recognitionVersion: recognitionVersion ?? this.recognitionVersion,
  );
  MangaData copyWithCompanion(MangaCompanion data) {
    return MangaData(
      id: data.id.present ? data.id.value : this.id,
      parentPath: data.parentPath.present
          ? data.parentPath.value
          : this.parentPath,
      title: data.title.present ? data.title.value : this.title,
      coverPath: data.coverPath.present ? data.coverPath.value : this.coverPath,
      groupName: data.groupName.present ? data.groupName.value : this.groupName,
      tags: data.tags.present ? data.tags.value : this.tags,
      lastReadTime: data.lastReadTime.present
          ? data.lastReadTime.value
          : this.lastReadTime,
      lastReadPage: data.lastReadPage.present
          ? data.lastReadPage.value
          : this.lastReadPage,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      type: data.type.present ? data.type.value : this.type,
      size: data.size.present ? data.size.value : this.size,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      parsedTitle: data.parsedTitle.present
          ? data.parsedTitle.value
          : this.parsedTitle,
      circle: data.circle.present ? data.circle.value : this.circle,
      authorSource: data.authorSource.present
          ? data.authorSource.value
          : this.authorSource,
      matchedRuleId: data.matchedRuleId.present
          ? data.matchedRuleId.value
          : this.matchedRuleId,
      recognitionVersion: data.recognitionVersion.present
          ? data.recognitionVersion.value
          : this.recognitionVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MangaData(')
          ..write('id: $id, ')
          ..write('parentPath: $parentPath, ')
          ..write('title: $title, ')
          ..write('coverPath: $coverPath, ')
          ..write('groupName: $groupName, ')
          ..write('tags: $tags, ')
          ..write('lastReadTime: $lastReadTime, ')
          ..write('lastReadPage: $lastReadPage, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('type: $type, ')
          ..write('size: $size, ')
          ..write('pageCount: $pageCount, ')
          ..write('parsedTitle: $parsedTitle, ')
          ..write('circle: $circle, ')
          ..write('authorSource: $authorSource, ')
          ..write('matchedRuleId: $matchedRuleId, ')
          ..write('recognitionVersion: $recognitionVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    parentPath,
    title,
    coverPath,
    groupName,
    tags,
    lastReadTime,
    lastReadPage,
    sortOrder,
    type,
    size,
    pageCount,
    parsedTitle,
    circle,
    authorSource,
    matchedRuleId,
    recognitionVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MangaData &&
          other.id == this.id &&
          other.parentPath == this.parentPath &&
          other.title == this.title &&
          other.coverPath == this.coverPath &&
          other.groupName == this.groupName &&
          other.tags == this.tags &&
          other.lastReadTime == this.lastReadTime &&
          other.lastReadPage == this.lastReadPage &&
          other.sortOrder == this.sortOrder &&
          other.type == this.type &&
          other.size == this.size &&
          other.pageCount == this.pageCount &&
          other.parsedTitle == this.parsedTitle &&
          other.circle == this.circle &&
          other.authorSource == this.authorSource &&
          other.matchedRuleId == this.matchedRuleId &&
          other.recognitionVersion == this.recognitionVersion);
}

class MangaCompanion extends UpdateCompanion<MangaData> {
  final Value<String> id;
  final Value<String> parentPath;
  final Value<String> title;
  final Value<String> coverPath;
  final Value<String> groupName;
  final Value<String?> tags;
  final Value<DateTime?> lastReadTime;
  final Value<int> lastReadPage;
  final Value<int> sortOrder;
  final Value<int> type;
  final Value<int> size;
  final Value<int> pageCount;
  final Value<String?> parsedTitle;
  final Value<String?> circle;
  final Value<int> authorSource;
  final Value<int?> matchedRuleId;
  final Value<int> recognitionVersion;
  final Value<int> rowid;
  const MangaCompanion({
    this.id = const Value.absent(),
    this.parentPath = const Value.absent(),
    this.title = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.groupName = const Value.absent(),
    this.tags = const Value.absent(),
    this.lastReadTime = const Value.absent(),
    this.lastReadPage = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.type = const Value.absent(),
    this.size = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.parsedTitle = const Value.absent(),
    this.circle = const Value.absent(),
    this.authorSource = const Value.absent(),
    this.matchedRuleId = const Value.absent(),
    this.recognitionVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MangaCompanion.insert({
    required String id,
    required String parentPath,
    required String title,
    this.coverPath = const Value.absent(),
    this.groupName = const Value.absent(),
    this.tags = const Value.absent(),
    this.lastReadTime = const Value.absent(),
    this.lastReadPage = const Value.absent(),
    required int sortOrder,
    required int type,
    required int size,
    required int pageCount,
    this.parsedTitle = const Value.absent(),
    this.circle = const Value.absent(),
    this.authorSource = const Value.absent(),
    this.matchedRuleId = const Value.absent(),
    this.recognitionVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       parentPath = Value(parentPath),
       title = Value(title),
       sortOrder = Value(sortOrder),
       type = Value(type),
       size = Value(size),
       pageCount = Value(pageCount);
  static Insertable<MangaData> custom({
    Expression<String>? id,
    Expression<String>? parentPath,
    Expression<String>? title,
    Expression<String>? coverPath,
    Expression<String>? groupName,
    Expression<String>? tags,
    Expression<DateTime>? lastReadTime,
    Expression<int>? lastReadPage,
    Expression<int>? sortOrder,
    Expression<int>? type,
    Expression<int>? size,
    Expression<int>? pageCount,
    Expression<String>? parsedTitle,
    Expression<String>? circle,
    Expression<int>? authorSource,
    Expression<int>? matchedRuleId,
    Expression<int>? recognitionVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (parentPath != null) 'parent_path': parentPath,
      if (title != null) 'title': title,
      if (coverPath != null) 'cover_path': coverPath,
      if (groupName != null) 'group_name': groupName,
      if (tags != null) 'tags': tags,
      if (lastReadTime != null) 'last_read_time': lastReadTime,
      if (lastReadPage != null) 'last_read_page': lastReadPage,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (type != null) 'type': type,
      if (size != null) 'size': size,
      if (pageCount != null) 'page_count': pageCount,
      if (parsedTitle != null) 'parsed_title': parsedTitle,
      if (circle != null) 'circle': circle,
      if (authorSource != null) 'author_source': authorSource,
      if (matchedRuleId != null) 'matched_rule_id': matchedRuleId,
      if (recognitionVersion != null) 'recognition_version': recognitionVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MangaCompanion copyWith({
    Value<String>? id,
    Value<String>? parentPath,
    Value<String>? title,
    Value<String>? coverPath,
    Value<String>? groupName,
    Value<String?>? tags,
    Value<DateTime?>? lastReadTime,
    Value<int>? lastReadPage,
    Value<int>? sortOrder,
    Value<int>? type,
    Value<int>? size,
    Value<int>? pageCount,
    Value<String?>? parsedTitle,
    Value<String?>? circle,
    Value<int>? authorSource,
    Value<int?>? matchedRuleId,
    Value<int>? recognitionVersion,
    Value<int>? rowid,
  }) {
    return MangaCompanion(
      id: id ?? this.id,
      parentPath: parentPath ?? this.parentPath,
      title: title ?? this.title,
      coverPath: coverPath ?? this.coverPath,
      groupName: groupName ?? this.groupName,
      tags: tags ?? this.tags,
      lastReadTime: lastReadTime ?? this.lastReadTime,
      lastReadPage: lastReadPage ?? this.lastReadPage,
      sortOrder: sortOrder ?? this.sortOrder,
      type: type ?? this.type,
      size: size ?? this.size,
      pageCount: pageCount ?? this.pageCount,
      parsedTitle: parsedTitle ?? this.parsedTitle,
      circle: circle ?? this.circle,
      authorSource: authorSource ?? this.authorSource,
      matchedRuleId: matchedRuleId ?? this.matchedRuleId,
      recognitionVersion: recognitionVersion ?? this.recognitionVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (parentPath.present) {
      map['parent_path'] = Variable<String>(parentPath.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (coverPath.present) {
      map['cover_path'] = Variable<String>(coverPath.value);
    }
    if (groupName.present) {
      map['group_name'] = Variable<String>(groupName.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (lastReadTime.present) {
      map['last_read_time'] = Variable<DateTime>(lastReadTime.value);
    }
    if (lastReadPage.present) {
      map['last_read_page'] = Variable<int>(lastReadPage.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (parsedTitle.present) {
      map['parsed_title'] = Variable<String>(parsedTitle.value);
    }
    if (circle.present) {
      map['circle'] = Variable<String>(circle.value);
    }
    if (authorSource.present) {
      map['author_source'] = Variable<int>(authorSource.value);
    }
    if (matchedRuleId.present) {
      map['matched_rule_id'] = Variable<int>(matchedRuleId.value);
    }
    if (recognitionVersion.present) {
      map['recognition_version'] = Variable<int>(recognitionVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MangaCompanion(')
          ..write('id: $id, ')
          ..write('parentPath: $parentPath, ')
          ..write('title: $title, ')
          ..write('coverPath: $coverPath, ')
          ..write('groupName: $groupName, ')
          ..write('tags: $tags, ')
          ..write('lastReadTime: $lastReadTime, ')
          ..write('lastReadPage: $lastReadPage, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('type: $type, ')
          ..write('size: $size, ')
          ..write('pageCount: $pageCount, ')
          ..write('parsedTitle: $parsedTitle, ')
          ..write('circle: $circle, ')
          ..write('authorSource: $authorSource, ')
          ..write('matchedRuleId: $matchedRuleId, ')
          ..write('recognitionVersion: $recognitionVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GroupTable extends Group with TableInfo<$GroupTable, GroupData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GroupTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _groupNameMeta = const VerificationMeta(
    'groupName',
  );
  @override
  late final GeneratedColumn<String> groupName = GeneratedColumn<String>(
    'group_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentPathMeta = const VerificationMeta(
    'parentPath',
  );
  @override
  late final GeneratedColumn<String> parentPath = GeneratedColumn<String>(
    'parent_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isExpandedMeta = const VerificationMeta(
    'isExpanded',
  );
  @override
  late final GeneratedColumn<bool> isExpanded = GeneratedColumn<bool>(
    'is_expanded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_expanded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    groupName,
    parentPath,
    sortOrder,
    isExpanded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'group';
  @override
  VerificationContext validateIntegrity(
    Insertable<GroupData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('group_name')) {
      context.handle(
        _groupNameMeta,
        groupName.isAcceptableOrUnknown(data['group_name']!, _groupNameMeta),
      );
    } else if (isInserting) {
      context.missing(_groupNameMeta);
    }
    if (data.containsKey('parent_path')) {
      context.handle(
        _parentPathMeta,
        parentPath.isAcceptableOrUnknown(data['parent_path']!, _parentPathMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('is_expanded')) {
      context.handle(
        _isExpandedMeta,
        isExpanded.isAcceptableOrUnknown(data['is_expanded']!, _isExpandedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {groupName, parentPath};
  @override
  GroupData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GroupData(
      groupName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_name'],
      )!,
      parentPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_path'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isExpanded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_expanded'],
      )!,
    );
  }

  @override
  $GroupTable createAlias(String alias) {
    return $GroupTable(attachedDatabase, alias);
  }
}

class GroupData extends DataClass implements Insertable<GroupData> {
  final String groupName;
  final String parentPath;
  final int sortOrder;
  final bool isExpanded;
  const GroupData({
    required this.groupName,
    required this.parentPath,
    required this.sortOrder,
    required this.isExpanded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['group_name'] = Variable<String>(groupName);
    map['parent_path'] = Variable<String>(parentPath);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_expanded'] = Variable<bool>(isExpanded);
    return map;
  }

  GroupCompanion toCompanion(bool nullToAbsent) {
    return GroupCompanion(
      groupName: Value(groupName),
      parentPath: Value(parentPath),
      sortOrder: Value(sortOrder),
      isExpanded: Value(isExpanded),
    );
  }

  factory GroupData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GroupData(
      groupName: serializer.fromJson<String>(json['groupName']),
      parentPath: serializer.fromJson<String>(json['parentPath']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isExpanded: serializer.fromJson<bool>(json['isExpanded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'groupName': serializer.toJson<String>(groupName),
      'parentPath': serializer.toJson<String>(parentPath),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isExpanded': serializer.toJson<bool>(isExpanded),
    };
  }

  GroupData copyWith({
    String? groupName,
    String? parentPath,
    int? sortOrder,
    bool? isExpanded,
  }) => GroupData(
    groupName: groupName ?? this.groupName,
    parentPath: parentPath ?? this.parentPath,
    sortOrder: sortOrder ?? this.sortOrder,
    isExpanded: isExpanded ?? this.isExpanded,
  );
  GroupData copyWithCompanion(GroupCompanion data) {
    return GroupData(
      groupName: data.groupName.present ? data.groupName.value : this.groupName,
      parentPath: data.parentPath.present
          ? data.parentPath.value
          : this.parentPath,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isExpanded: data.isExpanded.present
          ? data.isExpanded.value
          : this.isExpanded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GroupData(')
          ..write('groupName: $groupName, ')
          ..write('parentPath: $parentPath, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isExpanded: $isExpanded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(groupName, parentPath, sortOrder, isExpanded);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GroupData &&
          other.groupName == this.groupName &&
          other.parentPath == this.parentPath &&
          other.sortOrder == this.sortOrder &&
          other.isExpanded == this.isExpanded);
}

class GroupCompanion extends UpdateCompanion<GroupData> {
  final Value<String> groupName;
  final Value<String> parentPath;
  final Value<int> sortOrder;
  final Value<bool> isExpanded;
  final Value<int> rowid;
  const GroupCompanion({
    this.groupName = const Value.absent(),
    this.parentPath = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isExpanded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GroupCompanion.insert({
    required String groupName,
    this.parentPath = const Value.absent(),
    required int sortOrder,
    this.isExpanded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : groupName = Value(groupName),
       sortOrder = Value(sortOrder);
  static Insertable<GroupData> custom({
    Expression<String>? groupName,
    Expression<String>? parentPath,
    Expression<int>? sortOrder,
    Expression<bool>? isExpanded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (groupName != null) 'group_name': groupName,
      if (parentPath != null) 'parent_path': parentPath,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isExpanded != null) 'is_expanded': isExpanded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GroupCompanion copyWith({
    Value<String>? groupName,
    Value<String>? parentPath,
    Value<int>? sortOrder,
    Value<bool>? isExpanded,
    Value<int>? rowid,
  }) {
    return GroupCompanion(
      groupName: groupName ?? this.groupName,
      parentPath: parentPath ?? this.parentPath,
      sortOrder: sortOrder ?? this.sortOrder,
      isExpanded: isExpanded ?? this.isExpanded,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (groupName.present) {
      map['group_name'] = Variable<String>(groupName.value);
    }
    if (parentPath.present) {
      map['parent_path'] = Variable<String>(parentPath.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isExpanded.present) {
      map['is_expanded'] = Variable<bool>(isExpanded.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroupCompanion(')
          ..write('groupName: $groupName, ')
          ..write('parentPath: $parentPath, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isExpanded: $isExpanded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, TagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, color];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class TagRow extends DataClass implements Insertable<TagRow> {
  final int id;
  final String name;
  final int color;
  const TagRow({required this.id, required this.name, required this.color});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['color'] = Variable<int>(color);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(id: Value(id), name: Value(name), color: Value(color));
  }

  factory TagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<int>(json['color']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<int>(color),
    };
  }

  TagRow copyWith({int? id, String? name, int? color}) => TagRow(
    id: id ?? this.id,
    name: name ?? this.name,
    color: color ?? this.color,
  );
  TagRow copyWithCompanion(TagsCompanion data) {
    return TagRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, color);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.color == this.color);
}

class TagsCompanion extends UpdateCompanion<TagRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> color;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
  });
  TagsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int color,
  }) : name = Value(name),
       color = Value(color);
  static Insertable<TagRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? color,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
    });
  }

  TagsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? color,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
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
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color')
          ..write(')'))
        .toString();
  }
}

class $MangaTagsTable extends MangaTags
    with TableInfo<$MangaTagsTable, MangaTagLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MangaTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mangaIdMeta = const VerificationMeta(
    'mangaId',
  );
  @override
  late final GeneratedColumn<String> mangaId = GeneratedColumn<String>(
    'manga_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [mangaId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'manga_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<MangaTagLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('manga_id')) {
      context.handle(
        _mangaIdMeta,
        mangaId.isAcceptableOrUnknown(data['manga_id']!, _mangaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mangaIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mangaId, tagId};
  @override
  MangaTagLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MangaTagLink(
      mangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manga_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $MangaTagsTable createAlias(String alias) {
    return $MangaTagsTable(attachedDatabase, alias);
  }
}

class MangaTagLink extends DataClass implements Insertable<MangaTagLink> {
  final String mangaId;
  final int tagId;
  const MangaTagLink({required this.mangaId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['manga_id'] = Variable<String>(mangaId);
    map['tag_id'] = Variable<int>(tagId);
    return map;
  }

  MangaTagsCompanion toCompanion(bool nullToAbsent) {
    return MangaTagsCompanion(mangaId: Value(mangaId), tagId: Value(tagId));
  }

  factory MangaTagLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MangaTagLink(
      mangaId: serializer.fromJson<String>(json['mangaId']),
      tagId: serializer.fromJson<int>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mangaId': serializer.toJson<String>(mangaId),
      'tagId': serializer.toJson<int>(tagId),
    };
  }

  MangaTagLink copyWith({String? mangaId, int? tagId}) => MangaTagLink(
    mangaId: mangaId ?? this.mangaId,
    tagId: tagId ?? this.tagId,
  );
  MangaTagLink copyWithCompanion(MangaTagsCompanion data) {
    return MangaTagLink(
      mangaId: data.mangaId.present ? data.mangaId.value : this.mangaId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MangaTagLink(')
          ..write('mangaId: $mangaId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mangaId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MangaTagLink &&
          other.mangaId == this.mangaId &&
          other.tagId == this.tagId);
}

class MangaTagsCompanion extends UpdateCompanion<MangaTagLink> {
  final Value<String> mangaId;
  final Value<int> tagId;
  final Value<int> rowid;
  const MangaTagsCompanion({
    this.mangaId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MangaTagsCompanion.insert({
    required String mangaId,
    required int tagId,
    this.rowid = const Value.absent(),
  }) : mangaId = Value(mangaId),
       tagId = Value(tagId);
  static Insertable<MangaTagLink> custom({
    Expression<String>? mangaId,
    Expression<int>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mangaId != null) 'manga_id': mangaId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MangaTagsCompanion copyWith({
    Value<String>? mangaId,
    Value<int>? tagId,
    Value<int>? rowid,
  }) {
    return MangaTagsCompanion(
      mangaId: mangaId ?? this.mangaId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mangaId.present) {
      map['manga_id'] = Variable<String>(mangaId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MangaTagsCompanion(')
          ..write('mangaId: $mangaId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuthorsTable extends Authors with TableInfo<$AuthorsTable, AuthorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuthorsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'authors';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuthorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuthorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuthorRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $AuthorsTable createAlias(String alias) {
    return $AuthorsTable(attachedDatabase, alias);
  }
}

class AuthorRow extends DataClass implements Insertable<AuthorRow> {
  final int id;
  final String name;
  const AuthorRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  AuthorsCompanion toCompanion(bool nullToAbsent) {
    return AuthorsCompanion(id: Value(id), name: Value(name));
  }

  factory AuthorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuthorRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  AuthorRow copyWith({int? id, String? name}) =>
      AuthorRow(id: id ?? this.id, name: name ?? this.name);
  AuthorRow copyWithCompanion(AuthorsCompanion data) {
    return AuthorRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuthorRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuthorRow && other.id == this.id && other.name == this.name);
}

class AuthorsCompanion extends UpdateCompanion<AuthorRow> {
  final Value<int> id;
  final Value<String> name;
  const AuthorsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  AuthorsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<AuthorRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  AuthorsCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return AuthorsCompanion(id: id ?? this.id, name: name ?? this.name);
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
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuthorsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $MangaAuthorsTable extends MangaAuthors
    with TableInfo<$MangaAuthorsTable, MangaAuthorLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MangaAuthorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mangaIdMeta = const VerificationMeta(
    'mangaId',
  );
  @override
  late final GeneratedColumn<String> mangaId = GeneratedColumn<String>(
    'manga_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorIdMeta = const VerificationMeta(
    'authorId',
  );
  @override
  late final GeneratedColumn<int> authorId = GeneratedColumn<int>(
    'author_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [mangaId, authorId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'manga_authors';
  @override
  VerificationContext validateIntegrity(
    Insertable<MangaAuthorLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('manga_id')) {
      context.handle(
        _mangaIdMeta,
        mangaId.isAcceptableOrUnknown(data['manga_id']!, _mangaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mangaIdMeta);
    }
    if (data.containsKey('author_id')) {
      context.handle(
        _authorIdMeta,
        authorId.isAcceptableOrUnknown(data['author_id']!, _authorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_authorIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mangaId, authorId};
  @override
  MangaAuthorLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MangaAuthorLink(
      mangaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manga_id'],
      )!,
      authorId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}author_id'],
      )!,
    );
  }

  @override
  $MangaAuthorsTable createAlias(String alias) {
    return $MangaAuthorsTable(attachedDatabase, alias);
  }
}

class MangaAuthorLink extends DataClass implements Insertable<MangaAuthorLink> {
  final String mangaId;
  final int authorId;
  const MangaAuthorLink({required this.mangaId, required this.authorId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['manga_id'] = Variable<String>(mangaId);
    map['author_id'] = Variable<int>(authorId);
    return map;
  }

  MangaAuthorsCompanion toCompanion(bool nullToAbsent) {
    return MangaAuthorsCompanion(
      mangaId: Value(mangaId),
      authorId: Value(authorId),
    );
  }

  factory MangaAuthorLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MangaAuthorLink(
      mangaId: serializer.fromJson<String>(json['mangaId']),
      authorId: serializer.fromJson<int>(json['authorId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mangaId': serializer.toJson<String>(mangaId),
      'authorId': serializer.toJson<int>(authorId),
    };
  }

  MangaAuthorLink copyWith({String? mangaId, int? authorId}) => MangaAuthorLink(
    mangaId: mangaId ?? this.mangaId,
    authorId: authorId ?? this.authorId,
  );
  MangaAuthorLink copyWithCompanion(MangaAuthorsCompanion data) {
    return MangaAuthorLink(
      mangaId: data.mangaId.present ? data.mangaId.value : this.mangaId,
      authorId: data.authorId.present ? data.authorId.value : this.authorId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MangaAuthorLink(')
          ..write('mangaId: $mangaId, ')
          ..write('authorId: $authorId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mangaId, authorId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MangaAuthorLink &&
          other.mangaId == this.mangaId &&
          other.authorId == this.authorId);
}

class MangaAuthorsCompanion extends UpdateCompanion<MangaAuthorLink> {
  final Value<String> mangaId;
  final Value<int> authorId;
  final Value<int> rowid;
  const MangaAuthorsCompanion({
    this.mangaId = const Value.absent(),
    this.authorId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MangaAuthorsCompanion.insert({
    required String mangaId,
    required int authorId,
    this.rowid = const Value.absent(),
  }) : mangaId = Value(mangaId),
       authorId = Value(authorId);
  static Insertable<MangaAuthorLink> custom({
    Expression<String>? mangaId,
    Expression<int>? authorId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mangaId != null) 'manga_id': mangaId,
      if (authorId != null) 'author_id': authorId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MangaAuthorsCompanion copyWith({
    Value<String>? mangaId,
    Value<int>? authorId,
    Value<int>? rowid,
  }) {
    return MangaAuthorsCompanion(
      mangaId: mangaId ?? this.mangaId,
      authorId: authorId ?? this.authorId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mangaId.present) {
      map['manga_id'] = Variable<String>(mangaId.value);
    }
    if (authorId.present) {
      map['author_id'] = Variable<int>(authorId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MangaAuthorsCompanion(')
          ..write('mangaId: $mangaId, ')
          ..write('authorId: $authorId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuthorRulesTable extends AuthorRules
    with TableInfo<$AuthorRulesTable, AuthorRuleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuthorRulesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _patternMeta = const VerificationMeta(
    'pattern',
  );
  @override
  late final GeneratedColumn<String> pattern = GeneratedColumn<String>(
    'pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isBuiltInMeta = const VerificationMeta(
    'isBuiltIn',
  );
  @override
  late final GeneratedColumn<bool> isBuiltIn = GeneratedColumn<bool>(
    'is_built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_built_in" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    pattern,
    priority,
    enabled,
    isBuiltIn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'author_rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuthorRuleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('pattern')) {
      context.handle(
        _patternMeta,
        pattern.isAcceptableOrUnknown(data['pattern']!, _patternMeta),
      );
    } else if (isInserting) {
      context.missing(_patternMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('is_built_in')) {
      context.handle(
        _isBuiltInMeta,
        isBuiltIn.isAcceptableOrUnknown(data['is_built_in']!, _isBuiltInMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuthorRuleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuthorRuleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      pattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pattern'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      isBuiltIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_built_in'],
      )!,
    );
  }

  @override
  $AuthorRulesTable createAlias(String alias) {
    return $AuthorRulesTable(attachedDatabase, alias);
  }
}

class AuthorRuleRow extends DataClass implements Insertable<AuthorRuleRow> {
  final int id;
  final String name;
  final String pattern;
  final int priority;
  final bool enabled;
  final bool isBuiltIn;
  const AuthorRuleRow({
    required this.id,
    required this.name,
    required this.pattern,
    required this.priority,
    required this.enabled,
    required this.isBuiltIn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['pattern'] = Variable<String>(pattern);
    map['priority'] = Variable<int>(priority);
    map['enabled'] = Variable<bool>(enabled);
    map['is_built_in'] = Variable<bool>(isBuiltIn);
    return map;
  }

  AuthorRulesCompanion toCompanion(bool nullToAbsent) {
    return AuthorRulesCompanion(
      id: Value(id),
      name: Value(name),
      pattern: Value(pattern),
      priority: Value(priority),
      enabled: Value(enabled),
      isBuiltIn: Value(isBuiltIn),
    );
  }

  factory AuthorRuleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuthorRuleRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      pattern: serializer.fromJson<String>(json['pattern']),
      priority: serializer.fromJson<int>(json['priority']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      isBuiltIn: serializer.fromJson<bool>(json['isBuiltIn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'pattern': serializer.toJson<String>(pattern),
      'priority': serializer.toJson<int>(priority),
      'enabled': serializer.toJson<bool>(enabled),
      'isBuiltIn': serializer.toJson<bool>(isBuiltIn),
    };
  }

  AuthorRuleRow copyWith({
    int? id,
    String? name,
    String? pattern,
    int? priority,
    bool? enabled,
    bool? isBuiltIn,
  }) => AuthorRuleRow(
    id: id ?? this.id,
    name: name ?? this.name,
    pattern: pattern ?? this.pattern,
    priority: priority ?? this.priority,
    enabled: enabled ?? this.enabled,
    isBuiltIn: isBuiltIn ?? this.isBuiltIn,
  );
  AuthorRuleRow copyWithCompanion(AuthorRulesCompanion data) {
    return AuthorRuleRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      pattern: data.pattern.present ? data.pattern.value : this.pattern,
      priority: data.priority.present ? data.priority.value : this.priority,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      isBuiltIn: data.isBuiltIn.present ? data.isBuiltIn.value : this.isBuiltIn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuthorRuleRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('pattern: $pattern, ')
          ..write('priority: $priority, ')
          ..write('enabled: $enabled, ')
          ..write('isBuiltIn: $isBuiltIn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, pattern, priority, enabled, isBuiltIn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuthorRuleRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.pattern == this.pattern &&
          other.priority == this.priority &&
          other.enabled == this.enabled &&
          other.isBuiltIn == this.isBuiltIn);
}

class AuthorRulesCompanion extends UpdateCompanion<AuthorRuleRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> pattern;
  final Value<int> priority;
  final Value<bool> enabled;
  final Value<bool> isBuiltIn;
  const AuthorRulesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.pattern = const Value.absent(),
    this.priority = const Value.absent(),
    this.enabled = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
  });
  AuthorRulesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String pattern,
    required int priority,
    this.enabled = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
  }) : name = Value(name),
       pattern = Value(pattern),
       priority = Value(priority);
  static Insertable<AuthorRuleRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? pattern,
    Expression<int>? priority,
    Expression<bool>? enabled,
    Expression<bool>? isBuiltIn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (pattern != null) 'pattern': pattern,
      if (priority != null) 'priority': priority,
      if (enabled != null) 'enabled': enabled,
      if (isBuiltIn != null) 'is_built_in': isBuiltIn,
    });
  }

  AuthorRulesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? pattern,
    Value<int>? priority,
    Value<bool>? enabled,
    Value<bool>? isBuiltIn,
  }) {
    return AuthorRulesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      pattern: pattern ?? this.pattern,
      priority: priority ?? this.priority,
      enabled: enabled ?? this.enabled,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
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
    if (pattern.present) {
      map['pattern'] = Variable<String>(pattern.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (isBuiltIn.present) {
      map['is_built_in'] = Variable<bool>(isBuiltIn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuthorRulesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('pattern: $pattern, ')
          ..write('priority: $priority, ')
          ..write('enabled: $enabled, ')
          ..write('isBuiltIn: $isBuiltIn')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MangaTable manga = $MangaTable(this);
  late final $GroupTable group = $GroupTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $MangaTagsTable mangaTags = $MangaTagsTable(this);
  late final $AuthorsTable authors = $AuthorsTable(this);
  late final $MangaAuthorsTable mangaAuthors = $MangaAuthorsTable(this);
  late final $AuthorRulesTable authorRules = $AuthorRulesTable(this);
  late final Index aIdxParentPath = Index(
    'a_idx_parent_path',
    'CREATE INDEX a_idx_parent_path ON manga (parent_path)',
  );
  late final Index aIdxTitle = Index(
    'a_idx_title',
    'CREATE INDEX a_idx_title ON manga (title)',
  );
  late final Index aIdxGroupName = Index(
    'a_idx_group_name',
    'CREATE INDEX a_idx_group_name ON manga (group_name)',
  );
  late final Index aIdxLastReadPage = Index(
    'a_idx_last_read_page',
    'CREATE INDEX a_idx_last_read_page ON manga (last_read_page)',
  );
  late final Index mangaTagsTagId = Index(
    'manga_tags_tag_id',
    'CREATE INDEX manga_tags_tag_id ON manga_tags (tag_id)',
  );
  late final Index mangaAuthorsAuthorId = Index(
    'manga_authors_author_id',
    'CREATE INDEX manga_authors_author_id ON manga_authors (author_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    manga,
    group,
    tags,
    mangaTags,
    authors,
    mangaAuthors,
    authorRules,
    aIdxParentPath,
    aIdxTitle,
    aIdxGroupName,
    aIdxLastReadPage,
    mangaTagsTagId,
    mangaAuthorsAuthorId,
  ];
}

typedef $$MangaTableCreateCompanionBuilder =
    MangaCompanion Function({
      required String id,
      required String parentPath,
      required String title,
      Value<String> coverPath,
      Value<String> groupName,
      Value<String?> tags,
      Value<DateTime?> lastReadTime,
      Value<int> lastReadPage,
      required int sortOrder,
      required int type,
      required int size,
      required int pageCount,
      Value<String?> parsedTitle,
      Value<String?> circle,
      Value<int> authorSource,
      Value<int?> matchedRuleId,
      Value<int> recognitionVersion,
      Value<int> rowid,
    });
typedef $$MangaTableUpdateCompanionBuilder =
    MangaCompanion Function({
      Value<String> id,
      Value<String> parentPath,
      Value<String> title,
      Value<String> coverPath,
      Value<String> groupName,
      Value<String?> tags,
      Value<DateTime?> lastReadTime,
      Value<int> lastReadPage,
      Value<int> sortOrder,
      Value<int> type,
      Value<int> size,
      Value<int> pageCount,
      Value<String?> parsedTitle,
      Value<String?> circle,
      Value<int> authorSource,
      Value<int?> matchedRuleId,
      Value<int> recognitionVersion,
      Value<int> rowid,
    });

class $$MangaTableFilterComposer extends Composer<_$AppDatabase, $MangaTable> {
  $$MangaTableFilterComposer({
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

  ColumnFilters<String> get parentPath => $composableBuilder(
    column: $table.parentPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReadTime => $composableBuilder(
    column: $table.lastReadTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReadPage => $composableBuilder(
    column: $table.lastReadPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parsedTitle => $composableBuilder(
    column: $table.parsedTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get circle => $composableBuilder(
    column: $table.circle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get authorSource => $composableBuilder(
    column: $table.authorSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchedRuleId => $composableBuilder(
    column: $table.matchedRuleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recognitionVersion => $composableBuilder(
    column: $table.recognitionVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MangaTableOrderingComposer
    extends Composer<_$AppDatabase, $MangaTable> {
  $$MangaTableOrderingComposer({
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

  ColumnOrderings<String> get parentPath => $composableBuilder(
    column: $table.parentPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReadTime => $composableBuilder(
    column: $table.lastReadTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReadPage => $composableBuilder(
    column: $table.lastReadPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parsedTitle => $composableBuilder(
    column: $table.parsedTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get circle => $composableBuilder(
    column: $table.circle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get authorSource => $composableBuilder(
    column: $table.authorSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchedRuleId => $composableBuilder(
    column: $table.matchedRuleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recognitionVersion => $composableBuilder(
    column: $table.recognitionVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MangaTableAnnotationComposer
    extends Composer<_$AppDatabase, $MangaTable> {
  $$MangaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get parentPath => $composableBuilder(
    column: $table.parentPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => column);

  GeneratedColumn<String> get groupName =>
      $composableBuilder(column: $table.groupName, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReadTime => $composableBuilder(
    column: $table.lastReadTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastReadPage => $composableBuilder(
    column: $table.lastReadPage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<String> get parsedTitle => $composableBuilder(
    column: $table.parsedTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get circle =>
      $composableBuilder(column: $table.circle, builder: (column) => column);

  GeneratedColumn<int> get authorSource => $composableBuilder(
    column: $table.authorSource,
    builder: (column) => column,
  );

  GeneratedColumn<int> get matchedRuleId => $composableBuilder(
    column: $table.matchedRuleId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recognitionVersion => $composableBuilder(
    column: $table.recognitionVersion,
    builder: (column) => column,
  );
}

class $$MangaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MangaTable,
          MangaData,
          $$MangaTableFilterComposer,
          $$MangaTableOrderingComposer,
          $$MangaTableAnnotationComposer,
          $$MangaTableCreateCompanionBuilder,
          $$MangaTableUpdateCompanionBuilder,
          (MangaData, BaseReferences<_$AppDatabase, $MangaTable, MangaData>),
          MangaData,
          PrefetchHooks Function()
        > {
  $$MangaTableTableManager(_$AppDatabase db, $MangaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MangaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MangaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MangaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> parentPath = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> coverPath = const Value.absent(),
                Value<String> groupName = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<DateTime?> lastReadTime = const Value.absent(),
                Value<int> lastReadPage = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<int> pageCount = const Value.absent(),
                Value<String?> parsedTitle = const Value.absent(),
                Value<String?> circle = const Value.absent(),
                Value<int> authorSource = const Value.absent(),
                Value<int?> matchedRuleId = const Value.absent(),
                Value<int> recognitionVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MangaCompanion(
                id: id,
                parentPath: parentPath,
                title: title,
                coverPath: coverPath,
                groupName: groupName,
                tags: tags,
                lastReadTime: lastReadTime,
                lastReadPage: lastReadPage,
                sortOrder: sortOrder,
                type: type,
                size: size,
                pageCount: pageCount,
                parsedTitle: parsedTitle,
                circle: circle,
                authorSource: authorSource,
                matchedRuleId: matchedRuleId,
                recognitionVersion: recognitionVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String parentPath,
                required String title,
                Value<String> coverPath = const Value.absent(),
                Value<String> groupName = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<DateTime?> lastReadTime = const Value.absent(),
                Value<int> lastReadPage = const Value.absent(),
                required int sortOrder,
                required int type,
                required int size,
                required int pageCount,
                Value<String?> parsedTitle = const Value.absent(),
                Value<String?> circle = const Value.absent(),
                Value<int> authorSource = const Value.absent(),
                Value<int?> matchedRuleId = const Value.absent(),
                Value<int> recognitionVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MangaCompanion.insert(
                id: id,
                parentPath: parentPath,
                title: title,
                coverPath: coverPath,
                groupName: groupName,
                tags: tags,
                lastReadTime: lastReadTime,
                lastReadPage: lastReadPage,
                sortOrder: sortOrder,
                type: type,
                size: size,
                pageCount: pageCount,
                parsedTitle: parsedTitle,
                circle: circle,
                authorSource: authorSource,
                matchedRuleId: matchedRuleId,
                recognitionVersion: recognitionVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MangaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MangaTable,
      MangaData,
      $$MangaTableFilterComposer,
      $$MangaTableOrderingComposer,
      $$MangaTableAnnotationComposer,
      $$MangaTableCreateCompanionBuilder,
      $$MangaTableUpdateCompanionBuilder,
      (MangaData, BaseReferences<_$AppDatabase, $MangaTable, MangaData>),
      MangaData,
      PrefetchHooks Function()
    >;
typedef $$GroupTableCreateCompanionBuilder =
    GroupCompanion Function({
      required String groupName,
      Value<String> parentPath,
      required int sortOrder,
      Value<bool> isExpanded,
      Value<int> rowid,
    });
typedef $$GroupTableUpdateCompanionBuilder =
    GroupCompanion Function({
      Value<String> groupName,
      Value<String> parentPath,
      Value<int> sortOrder,
      Value<bool> isExpanded,
      Value<int> rowid,
    });

class $$GroupTableFilterComposer extends Composer<_$AppDatabase, $GroupTable> {
  $$GroupTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentPath => $composableBuilder(
    column: $table.parentPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isExpanded => $composableBuilder(
    column: $table.isExpanded,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GroupTableOrderingComposer
    extends Composer<_$AppDatabase, $GroupTable> {
  $$GroupTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentPath => $composableBuilder(
    column: $table.parentPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isExpanded => $composableBuilder(
    column: $table.isExpanded,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GroupTableAnnotationComposer
    extends Composer<_$AppDatabase, $GroupTable> {
  $$GroupTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get groupName =>
      $composableBuilder(column: $table.groupName, builder: (column) => column);

  GeneratedColumn<String> get parentPath => $composableBuilder(
    column: $table.parentPath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isExpanded => $composableBuilder(
    column: $table.isExpanded,
    builder: (column) => column,
  );
}

class $$GroupTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GroupTable,
          GroupData,
          $$GroupTableFilterComposer,
          $$GroupTableOrderingComposer,
          $$GroupTableAnnotationComposer,
          $$GroupTableCreateCompanionBuilder,
          $$GroupTableUpdateCompanionBuilder,
          (GroupData, BaseReferences<_$AppDatabase, $GroupTable, GroupData>),
          GroupData,
          PrefetchHooks Function()
        > {
  $$GroupTableTableManager(_$AppDatabase db, $GroupTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GroupTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GroupTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GroupTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> groupName = const Value.absent(),
                Value<String> parentPath = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isExpanded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GroupCompanion(
                groupName: groupName,
                parentPath: parentPath,
                sortOrder: sortOrder,
                isExpanded: isExpanded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String groupName,
                Value<String> parentPath = const Value.absent(),
                required int sortOrder,
                Value<bool> isExpanded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GroupCompanion.insert(
                groupName: groupName,
                parentPath: parentPath,
                sortOrder: sortOrder,
                isExpanded: isExpanded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GroupTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GroupTable,
      GroupData,
      $$GroupTableFilterComposer,
      $$GroupTableOrderingComposer,
      $$GroupTableAnnotationComposer,
      $$GroupTableCreateCompanionBuilder,
      $$GroupTableUpdateCompanionBuilder,
      (GroupData, BaseReferences<_$AppDatabase, $GroupTable, GroupData>),
      GroupData,
      PrefetchHooks Function()
    >;
typedef $$TagsTableCreateCompanionBuilder =
    TagsCompanion Function({
      Value<int> id,
      required String name,
      required int color,
    });
typedef $$TagsTableUpdateCompanionBuilder =
    TagsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> color,
    });

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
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

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          TagRow,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (TagRow, BaseReferences<_$AppDatabase, $TagsTable, TagRow>),
          TagRow,
          PrefetchHooks Function()
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> color = const Value.absent(),
              }) => TagsCompanion(id: id, name: name, color: color),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int color,
              }) => TagsCompanion.insert(id: id, name: name, color: color),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      TagRow,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (TagRow, BaseReferences<_$AppDatabase, $TagsTable, TagRow>),
      TagRow,
      PrefetchHooks Function()
    >;
typedef $$MangaTagsTableCreateCompanionBuilder =
    MangaTagsCompanion Function({
      required String mangaId,
      required int tagId,
      Value<int> rowid,
    });
typedef $$MangaTagsTableUpdateCompanionBuilder =
    MangaTagsCompanion Function({
      Value<String> mangaId,
      Value<int> tagId,
      Value<int> rowid,
    });

class $$MangaTagsTableFilterComposer
    extends Composer<_$AppDatabase, $MangaTagsTable> {
  $$MangaTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mangaId => $composableBuilder(
    column: $table.mangaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MangaTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $MangaTagsTable> {
  $$MangaTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mangaId => $composableBuilder(
    column: $table.mangaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MangaTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MangaTagsTable> {
  $$MangaTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mangaId =>
      $composableBuilder(column: $table.mangaId, builder: (column) => column);

  GeneratedColumn<int> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);
}

class $$MangaTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MangaTagsTable,
          MangaTagLink,
          $$MangaTagsTableFilterComposer,
          $$MangaTagsTableOrderingComposer,
          $$MangaTagsTableAnnotationComposer,
          $$MangaTagsTableCreateCompanionBuilder,
          $$MangaTagsTableUpdateCompanionBuilder,
          (
            MangaTagLink,
            BaseReferences<_$AppDatabase, $MangaTagsTable, MangaTagLink>,
          ),
          MangaTagLink,
          PrefetchHooks Function()
        > {
  $$MangaTagsTableTableManager(_$AppDatabase db, $MangaTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MangaTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MangaTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MangaTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> mangaId = const Value.absent(),
                Value<int> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MangaTagsCompanion(
                mangaId: mangaId,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mangaId,
                required int tagId,
                Value<int> rowid = const Value.absent(),
              }) => MangaTagsCompanion.insert(
                mangaId: mangaId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MangaTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MangaTagsTable,
      MangaTagLink,
      $$MangaTagsTableFilterComposer,
      $$MangaTagsTableOrderingComposer,
      $$MangaTagsTableAnnotationComposer,
      $$MangaTagsTableCreateCompanionBuilder,
      $$MangaTagsTableUpdateCompanionBuilder,
      (
        MangaTagLink,
        BaseReferences<_$AppDatabase, $MangaTagsTable, MangaTagLink>,
      ),
      MangaTagLink,
      PrefetchHooks Function()
    >;
typedef $$AuthorsTableCreateCompanionBuilder =
    AuthorsCompanion Function({Value<int> id, required String name});
typedef $$AuthorsTableUpdateCompanionBuilder =
    AuthorsCompanion Function({Value<int> id, Value<String> name});

class $$AuthorsTableFilterComposer
    extends Composer<_$AppDatabase, $AuthorsTable> {
  $$AuthorsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuthorsTableOrderingComposer
    extends Composer<_$AppDatabase, $AuthorsTable> {
  $$AuthorsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuthorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuthorsTable> {
  $$AuthorsTableAnnotationComposer({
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
}

class $$AuthorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AuthorsTable,
          AuthorRow,
          $$AuthorsTableFilterComposer,
          $$AuthorsTableOrderingComposer,
          $$AuthorsTableAnnotationComposer,
          $$AuthorsTableCreateCompanionBuilder,
          $$AuthorsTableUpdateCompanionBuilder,
          (AuthorRow, BaseReferences<_$AppDatabase, $AuthorsTable, AuthorRow>),
          AuthorRow,
          PrefetchHooks Function()
        > {
  $$AuthorsTableTableManager(_$AppDatabase db, $AuthorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuthorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuthorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuthorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => AuthorsCompanion(id: id, name: name),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String name}) =>
                  AuthorsCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuthorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AuthorsTable,
      AuthorRow,
      $$AuthorsTableFilterComposer,
      $$AuthorsTableOrderingComposer,
      $$AuthorsTableAnnotationComposer,
      $$AuthorsTableCreateCompanionBuilder,
      $$AuthorsTableUpdateCompanionBuilder,
      (AuthorRow, BaseReferences<_$AppDatabase, $AuthorsTable, AuthorRow>),
      AuthorRow,
      PrefetchHooks Function()
    >;
typedef $$MangaAuthorsTableCreateCompanionBuilder =
    MangaAuthorsCompanion Function({
      required String mangaId,
      required int authorId,
      Value<int> rowid,
    });
typedef $$MangaAuthorsTableUpdateCompanionBuilder =
    MangaAuthorsCompanion Function({
      Value<String> mangaId,
      Value<int> authorId,
      Value<int> rowid,
    });

class $$MangaAuthorsTableFilterComposer
    extends Composer<_$AppDatabase, $MangaAuthorsTable> {
  $$MangaAuthorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mangaId => $composableBuilder(
    column: $table.mangaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MangaAuthorsTableOrderingComposer
    extends Composer<_$AppDatabase, $MangaAuthorsTable> {
  $$MangaAuthorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mangaId => $composableBuilder(
    column: $table.mangaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get authorId => $composableBuilder(
    column: $table.authorId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MangaAuthorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MangaAuthorsTable> {
  $$MangaAuthorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mangaId =>
      $composableBuilder(column: $table.mangaId, builder: (column) => column);

  GeneratedColumn<int> get authorId =>
      $composableBuilder(column: $table.authorId, builder: (column) => column);
}

class $$MangaAuthorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MangaAuthorsTable,
          MangaAuthorLink,
          $$MangaAuthorsTableFilterComposer,
          $$MangaAuthorsTableOrderingComposer,
          $$MangaAuthorsTableAnnotationComposer,
          $$MangaAuthorsTableCreateCompanionBuilder,
          $$MangaAuthorsTableUpdateCompanionBuilder,
          (
            MangaAuthorLink,
            BaseReferences<_$AppDatabase, $MangaAuthorsTable, MangaAuthorLink>,
          ),
          MangaAuthorLink,
          PrefetchHooks Function()
        > {
  $$MangaAuthorsTableTableManager(_$AppDatabase db, $MangaAuthorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MangaAuthorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MangaAuthorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MangaAuthorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> mangaId = const Value.absent(),
                Value<int> authorId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MangaAuthorsCompanion(
                mangaId: mangaId,
                authorId: authorId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mangaId,
                required int authorId,
                Value<int> rowid = const Value.absent(),
              }) => MangaAuthorsCompanion.insert(
                mangaId: mangaId,
                authorId: authorId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MangaAuthorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MangaAuthorsTable,
      MangaAuthorLink,
      $$MangaAuthorsTableFilterComposer,
      $$MangaAuthorsTableOrderingComposer,
      $$MangaAuthorsTableAnnotationComposer,
      $$MangaAuthorsTableCreateCompanionBuilder,
      $$MangaAuthorsTableUpdateCompanionBuilder,
      (
        MangaAuthorLink,
        BaseReferences<_$AppDatabase, $MangaAuthorsTable, MangaAuthorLink>,
      ),
      MangaAuthorLink,
      PrefetchHooks Function()
    >;
typedef $$AuthorRulesTableCreateCompanionBuilder =
    AuthorRulesCompanion Function({
      Value<int> id,
      required String name,
      required String pattern,
      required int priority,
      Value<bool> enabled,
      Value<bool> isBuiltIn,
    });
typedef $$AuthorRulesTableUpdateCompanionBuilder =
    AuthorRulesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> pattern,
      Value<int> priority,
      Value<bool> enabled,
      Value<bool> isBuiltIn,
    });

class $$AuthorRulesTableFilterComposer
    extends Composer<_$AppDatabase, $AuthorRulesTable> {
  $$AuthorRulesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuthorRulesTableOrderingComposer
    extends Composer<_$AppDatabase, $AuthorRulesTable> {
  $$AuthorRulesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuthorRulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuthorRulesTable> {
  $$AuthorRulesTableAnnotationComposer({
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

  GeneratedColumn<String> get pattern =>
      $composableBuilder(column: $table.pattern, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get isBuiltIn =>
      $composableBuilder(column: $table.isBuiltIn, builder: (column) => column);
}

class $$AuthorRulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AuthorRulesTable,
          AuthorRuleRow,
          $$AuthorRulesTableFilterComposer,
          $$AuthorRulesTableOrderingComposer,
          $$AuthorRulesTableAnnotationComposer,
          $$AuthorRulesTableCreateCompanionBuilder,
          $$AuthorRulesTableUpdateCompanionBuilder,
          (
            AuthorRuleRow,
            BaseReferences<_$AppDatabase, $AuthorRulesTable, AuthorRuleRow>,
          ),
          AuthorRuleRow,
          PrefetchHooks Function()
        > {
  $$AuthorRulesTableTableManager(_$AppDatabase db, $AuthorRulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuthorRulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuthorRulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuthorRulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> pattern = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
              }) => AuthorRulesCompanion(
                id: id,
                name: name,
                pattern: pattern,
                priority: priority,
                enabled: enabled,
                isBuiltIn: isBuiltIn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String pattern,
                required int priority,
                Value<bool> enabled = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
              }) => AuthorRulesCompanion.insert(
                id: id,
                name: name,
                pattern: pattern,
                priority: priority,
                enabled: enabled,
                isBuiltIn: isBuiltIn,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuthorRulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AuthorRulesTable,
      AuthorRuleRow,
      $$AuthorRulesTableFilterComposer,
      $$AuthorRulesTableOrderingComposer,
      $$AuthorRulesTableAnnotationComposer,
      $$AuthorRulesTableCreateCompanionBuilder,
      $$AuthorRulesTableUpdateCompanionBuilder,
      (
        AuthorRuleRow,
        BaseReferences<_$AppDatabase, $AuthorRulesTable, AuthorRuleRow>,
      ),
      AuthorRuleRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MangaTableTableManager get manga =>
      $$MangaTableTableManager(_db, _db.manga);
  $$GroupTableTableManager get group =>
      $$GroupTableTableManager(_db, _db.group);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$MangaTagsTableTableManager get mangaTags =>
      $$MangaTagsTableTableManager(_db, _db.mangaTags);
  $$AuthorsTableTableManager get authors =>
      $$AuthorsTableTableManager(_db, _db.authors);
  $$MangaAuthorsTableTableManager get mangaAuthors =>
      $$MangaAuthorsTableTableManager(_db, _db.mangaAuthors);
  $$AuthorRulesTableTableManager get authorRules =>
      $$AuthorRulesTableTableManager(_db, _db.authorRules);
}
