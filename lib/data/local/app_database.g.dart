// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AnimeTableTable extends AnimeTable
    with TableInfo<$AnimeTableTable, AnimeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnimeTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleEnglishMeta =
      const VerificationMeta('titleEnglish');
  @override
  late final GeneratedColumn<String> titleEnglish = GeneratedColumn<String>(
      'title_english', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _imageUrlMeta =
      const VerificationMeta('imageUrl');
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
      'image_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _synopsisMeta =
      const VerificationMeta('synopsis');
  @override
  late final GeneratedColumn<String> synopsis = GeneratedColumn<String>(
      'synopsis', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _episodesMeta =
      const VerificationMeta('episodes');
  @override
  late final GeneratedColumn<int> episodes = GeneratedColumn<int>(
      'episodes', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
      'score', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
      'year', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _lastFetchedMeta =
      const VerificationMeta('lastFetched');
  @override
  late final GeneratedColumn<DateTime> lastFetched = GeneratedColumn<DateTime>(
      'last_fetched', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _discoverOrderMeta =
      const VerificationMeta('discoverOrder');
  @override
  late final GeneratedColumn<int> discoverOrder = GeneratedColumn<int>(
      'discover_order', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        titleEnglish,
        imageUrl,
        synopsis,
        type,
        episodes,
        status,
        score,
        year,
        lastFetched,
        discoverOrder
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'anime';
  @override
  VerificationContext validateIntegrity(Insertable<AnimeRow> instance,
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
    if (data.containsKey('title_english')) {
      context.handle(
          _titleEnglishMeta,
          titleEnglish.isAcceptableOrUnknown(
              data['title_english']!, _titleEnglishMeta));
    }
    if (data.containsKey('image_url')) {
      context.handle(_imageUrlMeta,
          imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta));
    }
    if (data.containsKey('synopsis')) {
      context.handle(_synopsisMeta,
          synopsis.isAcceptableOrUnknown(data['synopsis']!, _synopsisMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    if (data.containsKey('episodes')) {
      context.handle(_episodesMeta,
          episodes.isAcceptableOrUnknown(data['episodes']!, _episodesMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('score')) {
      context.handle(
          _scoreMeta, score.isAcceptableOrUnknown(data['score']!, _scoreMeta));
    }
    if (data.containsKey('year')) {
      context.handle(
          _yearMeta, year.isAcceptableOrUnknown(data['year']!, _yearMeta));
    }
    if (data.containsKey('last_fetched')) {
      context.handle(
          _lastFetchedMeta,
          lastFetched.isAcceptableOrUnknown(
              data['last_fetched']!, _lastFetchedMeta));
    } else if (isInserting) {
      context.missing(_lastFetchedMeta);
    }
    if (data.containsKey('discover_order')) {
      context.handle(
          _discoverOrderMeta,
          discoverOrder.isAcceptableOrUnknown(
              data['discover_order']!, _discoverOrderMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnimeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnimeRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      titleEnglish: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title_english']),
      imageUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_url']),
      synopsis: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}synopsis']),
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type']),
      episodes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}episodes']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status']),
      score: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}score']),
      year: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}year']),
      lastFetched: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_fetched'])!,
      discoverOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}discover_order']),
    );
  }

  @override
  $AnimeTableTable createAlias(String alias) {
    return $AnimeTableTable(attachedDatabase, alias);
  }
}

class AnimeRow extends DataClass implements Insertable<AnimeRow> {
  /// MyAnimeList id (`mal_id`). Not auto-incremented: it comes from the API.
  final int id;
  final String title;
  final String? titleEnglish;
  final String? imageUrl;
  final String? synopsis;
  final String? type;
  final int? episodes;
  final String? status;
  final double? score;
  final int? year;

  /// When this row was last written from the API.
  final DateTime lastFetched;

  /// Position in the Discover feed, or null when the anime is not in it
  /// (for example a search result or an old season).
  final int? discoverOrder;
  const AnimeRow(
      {required this.id,
      required this.title,
      this.titleEnglish,
      this.imageUrl,
      this.synopsis,
      this.type,
      this.episodes,
      this.status,
      this.score,
      this.year,
      required this.lastFetched,
      this.discoverOrder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || titleEnglish != null) {
      map['title_english'] = Variable<String>(titleEnglish);
    }
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || synopsis != null) {
      map['synopsis'] = Variable<String>(synopsis);
    }
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    if (!nullToAbsent || episodes != null) {
      map['episodes'] = Variable<int>(episodes);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<double>(score);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    map['last_fetched'] = Variable<DateTime>(lastFetched);
    if (!nullToAbsent || discoverOrder != null) {
      map['discover_order'] = Variable<int>(discoverOrder);
    }
    return map;
  }

  AnimeTableCompanion toCompanion(bool nullToAbsent) {
    return AnimeTableCompanion(
      id: Value(id),
      title: Value(title),
      titleEnglish: titleEnglish == null && nullToAbsent
          ? const Value.absent()
          : Value(titleEnglish),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      synopsis: synopsis == null && nullToAbsent
          ? const Value.absent()
          : Value(synopsis),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      episodes: episodes == null && nullToAbsent
          ? const Value.absent()
          : Value(episodes),
      status:
          status == null && nullToAbsent ? const Value.absent() : Value(status),
      score:
          score == null && nullToAbsent ? const Value.absent() : Value(score),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      lastFetched: Value(lastFetched),
      discoverOrder: discoverOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(discoverOrder),
    );
  }

  factory AnimeRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnimeRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      titleEnglish: serializer.fromJson<String?>(json['titleEnglish']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      synopsis: serializer.fromJson<String?>(json['synopsis']),
      type: serializer.fromJson<String?>(json['type']),
      episodes: serializer.fromJson<int?>(json['episodes']),
      status: serializer.fromJson<String?>(json['status']),
      score: serializer.fromJson<double?>(json['score']),
      year: serializer.fromJson<int?>(json['year']),
      lastFetched: serializer.fromJson<DateTime>(json['lastFetched']),
      discoverOrder: serializer.fromJson<int?>(json['discoverOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'titleEnglish': serializer.toJson<String?>(titleEnglish),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'synopsis': serializer.toJson<String?>(synopsis),
      'type': serializer.toJson<String?>(type),
      'episodes': serializer.toJson<int?>(episodes),
      'status': serializer.toJson<String?>(status),
      'score': serializer.toJson<double?>(score),
      'year': serializer.toJson<int?>(year),
      'lastFetched': serializer.toJson<DateTime>(lastFetched),
      'discoverOrder': serializer.toJson<int?>(discoverOrder),
    };
  }

  AnimeRow copyWith(
          {int? id,
          String? title,
          Value<String?> titleEnglish = const Value.absent(),
          Value<String?> imageUrl = const Value.absent(),
          Value<String?> synopsis = const Value.absent(),
          Value<String?> type = const Value.absent(),
          Value<int?> episodes = const Value.absent(),
          Value<String?> status = const Value.absent(),
          Value<double?> score = const Value.absent(),
          Value<int?> year = const Value.absent(),
          DateTime? lastFetched,
          Value<int?> discoverOrder = const Value.absent()}) =>
      AnimeRow(
        id: id ?? this.id,
        title: title ?? this.title,
        titleEnglish:
            titleEnglish.present ? titleEnglish.value : this.titleEnglish,
        imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
        synopsis: synopsis.present ? synopsis.value : this.synopsis,
        type: type.present ? type.value : this.type,
        episodes: episodes.present ? episodes.value : this.episodes,
        status: status.present ? status.value : this.status,
        score: score.present ? score.value : this.score,
        year: year.present ? year.value : this.year,
        lastFetched: lastFetched ?? this.lastFetched,
        discoverOrder:
            discoverOrder.present ? discoverOrder.value : this.discoverOrder,
      );
  AnimeRow copyWithCompanion(AnimeTableCompanion data) {
    return AnimeRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      titleEnglish: data.titleEnglish.present
          ? data.titleEnglish.value
          : this.titleEnglish,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      synopsis: data.synopsis.present ? data.synopsis.value : this.synopsis,
      type: data.type.present ? data.type.value : this.type,
      episodes: data.episodes.present ? data.episodes.value : this.episodes,
      status: data.status.present ? data.status.value : this.status,
      score: data.score.present ? data.score.value : this.score,
      year: data.year.present ? data.year.value : this.year,
      lastFetched:
          data.lastFetched.present ? data.lastFetched.value : this.lastFetched,
      discoverOrder: data.discoverOrder.present
          ? data.discoverOrder.value
          : this.discoverOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnimeRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('titleEnglish: $titleEnglish, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('synopsis: $synopsis, ')
          ..write('type: $type, ')
          ..write('episodes: $episodes, ')
          ..write('status: $status, ')
          ..write('score: $score, ')
          ..write('year: $year, ')
          ..write('lastFetched: $lastFetched, ')
          ..write('discoverOrder: $discoverOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, titleEnglish, imageUrl, synopsis,
      type, episodes, status, score, year, lastFetched, discoverOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnimeRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.titleEnglish == this.titleEnglish &&
          other.imageUrl == this.imageUrl &&
          other.synopsis == this.synopsis &&
          other.type == this.type &&
          other.episodes == this.episodes &&
          other.status == this.status &&
          other.score == this.score &&
          other.year == this.year &&
          other.lastFetched == this.lastFetched &&
          other.discoverOrder == this.discoverOrder);
}

class AnimeTableCompanion extends UpdateCompanion<AnimeRow> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> titleEnglish;
  final Value<String?> imageUrl;
  final Value<String?> synopsis;
  final Value<String?> type;
  final Value<int?> episodes;
  final Value<String?> status;
  final Value<double?> score;
  final Value<int?> year;
  final Value<DateTime> lastFetched;
  final Value<int?> discoverOrder;
  const AnimeTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.titleEnglish = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.synopsis = const Value.absent(),
    this.type = const Value.absent(),
    this.episodes = const Value.absent(),
    this.status = const Value.absent(),
    this.score = const Value.absent(),
    this.year = const Value.absent(),
    this.lastFetched = const Value.absent(),
    this.discoverOrder = const Value.absent(),
  });
  AnimeTableCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.titleEnglish = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.synopsis = const Value.absent(),
    this.type = const Value.absent(),
    this.episodes = const Value.absent(),
    this.status = const Value.absent(),
    this.score = const Value.absent(),
    this.year = const Value.absent(),
    required DateTime lastFetched,
    this.discoverOrder = const Value.absent(),
  })  : title = Value(title),
        lastFetched = Value(lastFetched);
  static Insertable<AnimeRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? titleEnglish,
    Expression<String>? imageUrl,
    Expression<String>? synopsis,
    Expression<String>? type,
    Expression<int>? episodes,
    Expression<String>? status,
    Expression<double>? score,
    Expression<int>? year,
    Expression<DateTime>? lastFetched,
    Expression<int>? discoverOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (titleEnglish != null) 'title_english': titleEnglish,
      if (imageUrl != null) 'image_url': imageUrl,
      if (synopsis != null) 'synopsis': synopsis,
      if (type != null) 'type': type,
      if (episodes != null) 'episodes': episodes,
      if (status != null) 'status': status,
      if (score != null) 'score': score,
      if (year != null) 'year': year,
      if (lastFetched != null) 'last_fetched': lastFetched,
      if (discoverOrder != null) 'discover_order': discoverOrder,
    });
  }

  AnimeTableCompanion copyWith(
      {Value<int>? id,
      Value<String>? title,
      Value<String?>? titleEnglish,
      Value<String?>? imageUrl,
      Value<String?>? synopsis,
      Value<String?>? type,
      Value<int?>? episodes,
      Value<String?>? status,
      Value<double?>? score,
      Value<int?>? year,
      Value<DateTime>? lastFetched,
      Value<int?>? discoverOrder}) {
    return AnimeTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      titleEnglish: titleEnglish ?? this.titleEnglish,
      imageUrl: imageUrl ?? this.imageUrl,
      synopsis: synopsis ?? this.synopsis,
      type: type ?? this.type,
      episodes: episodes ?? this.episodes,
      status: status ?? this.status,
      score: score ?? this.score,
      year: year ?? this.year,
      lastFetched: lastFetched ?? this.lastFetched,
      discoverOrder: discoverOrder ?? this.discoverOrder,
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
    if (titleEnglish.present) {
      map['title_english'] = Variable<String>(titleEnglish.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (synopsis.present) {
      map['synopsis'] = Variable<String>(synopsis.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (episodes.present) {
      map['episodes'] = Variable<int>(episodes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (lastFetched.present) {
      map['last_fetched'] = Variable<DateTime>(lastFetched.value);
    }
    if (discoverOrder.present) {
      map['discover_order'] = Variable<int>(discoverOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnimeTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('titleEnglish: $titleEnglish, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('synopsis: $synopsis, ')
          ..write('type: $type, ')
          ..write('episodes: $episodes, ')
          ..write('status: $status, ')
          ..write('score: $score, ')
          ..write('year: $year, ')
          ..write('lastFetched: $lastFetched, ')
          ..write('discoverOrder: $discoverOrder')
          ..write(')'))
        .toString();
  }
}

class $ListEntriesTableTable extends ListEntriesTable
    with TableInfo<$ListEntriesTableTable, ListEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListEntriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _animeIdMeta =
      const VerificationMeta('animeId');
  @override
  late final GeneratedColumn<int> animeId = GeneratedColumn<int>(
      'anime_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES anime (id)'));
  @override
  late final GeneratedColumnWithTypeConverter<WatchStatus, String> status =
      GeneratedColumn<String>('status', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<WatchStatus>($ListEntriesTableTable.$converterstatus);
  static const VerificationMeta _episodesWatchedMeta =
      const VerificationMeta('episodesWatched');
  @override
  late final GeneratedColumn<int> episodesWatched = GeneratedColumn<int>(
      'episodes_watched', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
      'rating', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [animeId, status, episodesWatched, rating, notes, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'list_entries';
  @override
  VerificationContext validateIntegrity(Insertable<ListEntryRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anime_id')) {
      context.handle(_animeIdMeta,
          animeId.isAcceptableOrUnknown(data['anime_id']!, _animeIdMeta));
    }
    if (data.containsKey('episodes_watched')) {
      context.handle(
          _episodesWatchedMeta,
          episodesWatched.isAcceptableOrUnknown(
              data['episodes_watched']!, _episodesWatchedMeta));
    }
    if (data.containsKey('rating')) {
      context.handle(_ratingMeta,
          rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {animeId};
  @override
  ListEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListEntryRow(
      animeId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}anime_id'])!,
      status: $ListEntriesTableTable.$converterstatus.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!),
      episodesWatched: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}episodes_watched'])!,
      rating: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rating']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ListEntriesTableTable createAlias(String alias) {
    return $ListEntriesTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<WatchStatus, String, String> $converterstatus =
      const EnumNameConverter<WatchStatus>(WatchStatus.values);
}

class ListEntryRow extends DataClass implements Insertable<ListEntryRow> {
  final int animeId;
  final WatchStatus status;
  final int episodesWatched;

  /// Personal score 1-10, or null when not rated.
  final int? rating;
  final String? notes;
  final DateTime updatedAt;
  const ListEntryRow(
      {required this.animeId,
      required this.status,
      required this.episodesWatched,
      this.rating,
      this.notes,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anime_id'] = Variable<int>(animeId);
    {
      map['status'] = Variable<String>(
          $ListEntriesTableTable.$converterstatus.toSql(status));
    }
    map['episodes_watched'] = Variable<int>(episodesWatched);
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<int>(rating);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ListEntriesTableCompanion toCompanion(bool nullToAbsent) {
    return ListEntriesTableCompanion(
      animeId: Value(animeId),
      status: Value(status),
      episodesWatched: Value(episodesWatched),
      rating:
          rating == null && nullToAbsent ? const Value.absent() : Value(rating),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      updatedAt: Value(updatedAt),
    );
  }

  factory ListEntryRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListEntryRow(
      animeId: serializer.fromJson<int>(json['animeId']),
      status: $ListEntriesTableTable.$converterstatus
          .fromJson(serializer.fromJson<String>(json['status'])),
      episodesWatched: serializer.fromJson<int>(json['episodesWatched']),
      rating: serializer.fromJson<int?>(json['rating']),
      notes: serializer.fromJson<String?>(json['notes']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'animeId': serializer.toJson<int>(animeId),
      'status': serializer.toJson<String>(
          $ListEntriesTableTable.$converterstatus.toJson(status)),
      'episodesWatched': serializer.toJson<int>(episodesWatched),
      'rating': serializer.toJson<int?>(rating),
      'notes': serializer.toJson<String?>(notes),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ListEntryRow copyWith(
          {int? animeId,
          WatchStatus? status,
          int? episodesWatched,
          Value<int?> rating = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          DateTime? updatedAt}) =>
      ListEntryRow(
        animeId: animeId ?? this.animeId,
        status: status ?? this.status,
        episodesWatched: episodesWatched ?? this.episodesWatched,
        rating: rating.present ? rating.value : this.rating,
        notes: notes.present ? notes.value : this.notes,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ListEntryRow copyWithCompanion(ListEntriesTableCompanion data) {
    return ListEntryRow(
      animeId: data.animeId.present ? data.animeId.value : this.animeId,
      status: data.status.present ? data.status.value : this.status,
      episodesWatched: data.episodesWatched.present
          ? data.episodesWatched.value
          : this.episodesWatched,
      rating: data.rating.present ? data.rating.value : this.rating,
      notes: data.notes.present ? data.notes.value : this.notes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListEntryRow(')
          ..write('animeId: $animeId, ')
          ..write('status: $status, ')
          ..write('episodesWatched: $episodesWatched, ')
          ..write('rating: $rating, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(animeId, status, episodesWatched, rating, notes, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListEntryRow &&
          other.animeId == this.animeId &&
          other.status == this.status &&
          other.episodesWatched == this.episodesWatched &&
          other.rating == this.rating &&
          other.notes == this.notes &&
          other.updatedAt == this.updatedAt);
}

class ListEntriesTableCompanion extends UpdateCompanion<ListEntryRow> {
  final Value<int> animeId;
  final Value<WatchStatus> status;
  final Value<int> episodesWatched;
  final Value<int?> rating;
  final Value<String?> notes;
  final Value<DateTime> updatedAt;
  const ListEntriesTableCompanion({
    this.animeId = const Value.absent(),
    this.status = const Value.absent(),
    this.episodesWatched = const Value.absent(),
    this.rating = const Value.absent(),
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ListEntriesTableCompanion.insert({
    this.animeId = const Value.absent(),
    required WatchStatus status,
    this.episodesWatched = const Value.absent(),
    this.rating = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime updatedAt,
  })  : status = Value(status),
        updatedAt = Value(updatedAt);
  static Insertable<ListEntryRow> custom({
    Expression<int>? animeId,
    Expression<String>? status,
    Expression<int>? episodesWatched,
    Expression<int>? rating,
    Expression<String>? notes,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (animeId != null) 'anime_id': animeId,
      if (status != null) 'status': status,
      if (episodesWatched != null) 'episodes_watched': episodesWatched,
      if (rating != null) 'rating': rating,
      if (notes != null) 'notes': notes,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ListEntriesTableCompanion copyWith(
      {Value<int>? animeId,
      Value<WatchStatus>? status,
      Value<int>? episodesWatched,
      Value<int?>? rating,
      Value<String?>? notes,
      Value<DateTime>? updatedAt}) {
    return ListEntriesTableCompanion(
      animeId: animeId ?? this.animeId,
      status: status ?? this.status,
      episodesWatched: episodesWatched ?? this.episodesWatched,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (animeId.present) {
      map['anime_id'] = Variable<int>(animeId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
          $ListEntriesTableTable.$converterstatus.toSql(status.value));
    }
    if (episodesWatched.present) {
      map['episodes_watched'] = Variable<int>(episodesWatched.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListEntriesTableCompanion(')
          ..write('animeId: $animeId, ')
          ..write('status: $status, ')
          ..write('episodesWatched: $episodesWatched, ')
          ..write('rating: $rating, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AnimeTableTable animeTable = $AnimeTableTable(this);
  late final $ListEntriesTableTable listEntriesTable =
      $ListEntriesTableTable(this);
  late final AnimeDao animeDao = AnimeDao(this as AppDatabase);
  late final EntriesDao entriesDao = EntriesDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [animeTable, listEntriesTable];
}

typedef $$AnimeTableTableCreateCompanionBuilder = AnimeTableCompanion Function({
  Value<int> id,
  required String title,
  Value<String?> titleEnglish,
  Value<String?> imageUrl,
  Value<String?> synopsis,
  Value<String?> type,
  Value<int?> episodes,
  Value<String?> status,
  Value<double?> score,
  Value<int?> year,
  required DateTime lastFetched,
  Value<int?> discoverOrder,
});
typedef $$AnimeTableTableUpdateCompanionBuilder = AnimeTableCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String?> titleEnglish,
  Value<String?> imageUrl,
  Value<String?> synopsis,
  Value<String?> type,
  Value<int?> episodes,
  Value<String?> status,
  Value<double?> score,
  Value<int?> year,
  Value<DateTime> lastFetched,
  Value<int?> discoverOrder,
});

final class $$AnimeTableTableReferences
    extends BaseReferences<_$AppDatabase, $AnimeTableTable, AnimeRow> {
  $$AnimeTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ListEntriesTableTable, List<ListEntryRow>>
      _listEntriesTableRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.listEntriesTable,
              aliasName: 'anime__id__list_entries__anime_id');

  $$ListEntriesTableTableProcessedTableManager get listEntriesTableRefs {
    final manager =
        $$ListEntriesTableTableTableManager($_db, $_db.listEntriesTable)
            .filter((f) => f.animeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_listEntriesTableRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$AnimeTableTableFilterComposer
    extends Composer<_$AppDatabase, $AnimeTableTable> {
  $$AnimeTableTableFilterComposer({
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

  ColumnFilters<String> get titleEnglish => $composableBuilder(
      column: $table.titleEnglish, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageUrl => $composableBuilder(
      column: $table.imageUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get synopsis => $composableBuilder(
      column: $table.synopsis, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get episodes => $composableBuilder(
      column: $table.episodes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastFetched => $composableBuilder(
      column: $table.lastFetched, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get discoverOrder => $composableBuilder(
      column: $table.discoverOrder, builder: (column) => ColumnFilters(column));

  Expression<bool> listEntriesTableRefs(
      Expression<bool> Function($$ListEntriesTableTableFilterComposer f) f) {
    final $$ListEntriesTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.listEntriesTable,
        getReferencedColumn: (t) => t.animeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ListEntriesTableTableFilterComposer(
              $db: $db,
              $table: $db.listEntriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AnimeTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AnimeTableTable> {
  $$AnimeTableTableOrderingComposer({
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

  ColumnOrderings<String> get titleEnglish => $composableBuilder(
      column: $table.titleEnglish,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageUrl => $composableBuilder(
      column: $table.imageUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get synopsis => $composableBuilder(
      column: $table.synopsis, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get episodes => $composableBuilder(
      column: $table.episodes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get score => $composableBuilder(
      column: $table.score, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get year => $composableBuilder(
      column: $table.year, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastFetched => $composableBuilder(
      column: $table.lastFetched, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get discoverOrder => $composableBuilder(
      column: $table.discoverOrder,
      builder: (column) => ColumnOrderings(column));
}

class $$AnimeTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnimeTableTable> {
  $$AnimeTableTableAnnotationComposer({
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

  GeneratedColumn<String> get titleEnglish => $composableBuilder(
      column: $table.titleEnglish, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get synopsis =>
      $composableBuilder(column: $table.synopsis, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get episodes =>
      $composableBuilder(column: $table.episodes, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<DateTime> get lastFetched => $composableBuilder(
      column: $table.lastFetched, builder: (column) => column);

  GeneratedColumn<int> get discoverOrder => $composableBuilder(
      column: $table.discoverOrder, builder: (column) => column);

  Expression<T> listEntriesTableRefs<T extends Object>(
      Expression<T> Function($$ListEntriesTableTableAnnotationComposer a) f) {
    final $$ListEntriesTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.listEntriesTable,
        getReferencedColumn: (t) => t.animeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ListEntriesTableTableAnnotationComposer(
              $db: $db,
              $table: $db.listEntriesTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AnimeTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AnimeTableTable,
    AnimeRow,
    $$AnimeTableTableFilterComposer,
    $$AnimeTableTableOrderingComposer,
    $$AnimeTableTableAnnotationComposer,
    $$AnimeTableTableCreateCompanionBuilder,
    $$AnimeTableTableUpdateCompanionBuilder,
    (AnimeRow, $$AnimeTableTableReferences),
    AnimeRow,
    PrefetchHooks Function({bool listEntriesTableRefs})> {
  $$AnimeTableTableTableManager(_$AppDatabase db, $AnimeTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnimeTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnimeTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnimeTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> titleEnglish = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<String?> synopsis = const Value.absent(),
            Value<String?> type = const Value.absent(),
            Value<int?> episodes = const Value.absent(),
            Value<String?> status = const Value.absent(),
            Value<double?> score = const Value.absent(),
            Value<int?> year = const Value.absent(),
            Value<DateTime> lastFetched = const Value.absent(),
            Value<int?> discoverOrder = const Value.absent(),
          }) =>
              AnimeTableCompanion(
            id: id,
            title: title,
            titleEnglish: titleEnglish,
            imageUrl: imageUrl,
            synopsis: synopsis,
            type: type,
            episodes: episodes,
            status: status,
            score: score,
            year: year,
            lastFetched: lastFetched,
            discoverOrder: discoverOrder,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
            Value<String?> titleEnglish = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<String?> synopsis = const Value.absent(),
            Value<String?> type = const Value.absent(),
            Value<int?> episodes = const Value.absent(),
            Value<String?> status = const Value.absent(),
            Value<double?> score = const Value.absent(),
            Value<int?> year = const Value.absent(),
            required DateTime lastFetched,
            Value<int?> discoverOrder = const Value.absent(),
          }) =>
              AnimeTableCompanion.insert(
            id: id,
            title: title,
            titleEnglish: titleEnglish,
            imageUrl: imageUrl,
            synopsis: synopsis,
            type: type,
            episodes: episodes,
            status: status,
            score: score,
            year: year,
            lastFetched: lastFetched,
            discoverOrder: discoverOrder,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$AnimeTableTable, AnimeRow>(table),
                    $$AnimeTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({listEntriesTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (listEntriesTableRefs) db.listEntriesTable
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (listEntriesTableRefs)
                    await $_getPrefetchedDataByColumns<
                            AnimeRow,
                            $AnimeTableTable,
                            ListEntryRow,
                            $ListEntriesTableTable>(
                        currentTable: table,
                        referencedTable: $$AnimeTableTableReferences
                            ._listEntriesTableRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$AnimeTableTableReferences(db, table, p0)
                                .listEntriesTableRefs,
                        currentColumn: 'id',
                        referencedColumn: 'anime_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$AnimeTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AnimeTableTable,
    AnimeRow,
    $$AnimeTableTableFilterComposer,
    $$AnimeTableTableOrderingComposer,
    $$AnimeTableTableAnnotationComposer,
    $$AnimeTableTableCreateCompanionBuilder,
    $$AnimeTableTableUpdateCompanionBuilder,
    (AnimeRow, $$AnimeTableTableReferences),
    AnimeRow,
    PrefetchHooks Function({bool listEntriesTableRefs})>;
typedef $$ListEntriesTableTableCreateCompanionBuilder
    = ListEntriesTableCompanion Function({
  Value<int> animeId,
  required WatchStatus status,
  Value<int> episodesWatched,
  Value<int?> rating,
  Value<String?> notes,
  required DateTime updatedAt,
});
typedef $$ListEntriesTableTableUpdateCompanionBuilder
    = ListEntriesTableCompanion Function({
  Value<int> animeId,
  Value<WatchStatus> status,
  Value<int> episodesWatched,
  Value<int?> rating,
  Value<String?> notes,
  Value<DateTime> updatedAt,
});

final class $$ListEntriesTableTableReferences extends BaseReferences<
    _$AppDatabase, $ListEntriesTableTable, ListEntryRow> {
  $$ListEntriesTableTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $AnimeTableTable _animeIdTable(_$AppDatabase db) =>
      db.animeTable.createAlias('list_entries__anime_id__anime__id');

  $$AnimeTableTableProcessedTableManager get animeId {
    final $_column = $_itemColumn<int>('anime_id')!;

    final manager = $$AnimeTableTableTableManager($_db, $_db.animeTable)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_animeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ListEntriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $ListEntriesTableTable> {
  $$ListEntriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<WatchStatus, WatchStatus, String> get status =>
      $composableBuilder(
          column: $table.status,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<int> get episodesWatched => $composableBuilder(
      column: $table.episodesWatched,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rating => $composableBuilder(
      column: $table.rating, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$AnimeTableTableFilterComposer get animeId {
    final $$AnimeTableTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.animeId,
        referencedTable: $db.animeTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AnimeTableTableFilterComposer(
              $db: $db,
              $table: $db.animeTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ListEntriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ListEntriesTableTable> {
  $$ListEntriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get episodesWatched => $composableBuilder(
      column: $table.episodesWatched,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rating => $composableBuilder(
      column: $table.rating, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$AnimeTableTableOrderingComposer get animeId {
    final $$AnimeTableTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.animeId,
        referencedTable: $db.animeTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AnimeTableTableOrderingComposer(
              $db: $db,
              $table: $db.animeTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ListEntriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ListEntriesTableTable> {
  $$ListEntriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<WatchStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get episodesWatched => $composableBuilder(
      column: $table.episodesWatched, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$AnimeTableTableAnnotationComposer get animeId {
    final $$AnimeTableTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.animeId,
        referencedTable: $db.animeTable,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AnimeTableTableAnnotationComposer(
              $db: $db,
              $table: $db.animeTable,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ListEntriesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ListEntriesTableTable,
    ListEntryRow,
    $$ListEntriesTableTableFilterComposer,
    $$ListEntriesTableTableOrderingComposer,
    $$ListEntriesTableTableAnnotationComposer,
    $$ListEntriesTableTableCreateCompanionBuilder,
    $$ListEntriesTableTableUpdateCompanionBuilder,
    (ListEntryRow, $$ListEntriesTableTableReferences),
    ListEntryRow,
    PrefetchHooks Function({bool animeId})> {
  $$ListEntriesTableTableTableManager(
      _$AppDatabase db, $ListEntriesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListEntriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListEntriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListEntriesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> animeId = const Value.absent(),
            Value<WatchStatus> status = const Value.absent(),
            Value<int> episodesWatched = const Value.absent(),
            Value<int?> rating = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ListEntriesTableCompanion(
            animeId: animeId,
            status: status,
            episodesWatched: episodesWatched,
            rating: rating,
            notes: notes,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> animeId = const Value.absent(),
            required WatchStatus status,
            Value<int> episodesWatched = const Value.absent(),
            Value<int?> rating = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            required DateTime updatedAt,
          }) =>
              ListEntriesTableCompanion.insert(
            animeId: animeId,
            status: status,
            episodesWatched: episodesWatched,
            rating: rating,
            notes: notes,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ListEntriesTableTable, ListEntryRow>(table),
                    $$ListEntriesTableTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({animeId = false}) {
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
                if (animeId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.animeId,
                    referencedTable:
                        $$ListEntriesTableTableReferences._animeIdTable(db),
                    referencedColumn:
                        $$ListEntriesTableTableReferences._animeIdTable(db).id,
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

typedef $$ListEntriesTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ListEntriesTableTable,
    ListEntryRow,
    $$ListEntriesTableTableFilterComposer,
    $$ListEntriesTableTableOrderingComposer,
    $$ListEntriesTableTableAnnotationComposer,
    $$ListEntriesTableTableCreateCompanionBuilder,
    $$ListEntriesTableTableUpdateCompanionBuilder,
    (ListEntryRow, $$ListEntriesTableTableReferences),
    ListEntryRow,
    PrefetchHooks Function({bool animeId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AnimeTableTableTableManager get animeTable =>
      $$AnimeTableTableTableManager(_db, _db.animeTable);
  $$ListEntriesTableTableTableManager get listEntriesTable =>
      $$ListEntriesTableTableTableManager(_db, _db.listEntriesTable);
}
