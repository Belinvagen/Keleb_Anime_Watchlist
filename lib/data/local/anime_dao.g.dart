// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'anime_dao.dart';

// ignore_for_file: type=lint
mixin _$AnimeDaoMixin on DatabaseAccessor<AppDatabase> {
  $AnimeTableTable get animeTable => attachedDatabase.animeTable;
  AnimeDaoManager get managers => AnimeDaoManager(this);
}

class AnimeDaoManager {
  final _$AnimeDaoMixin _db;
  AnimeDaoManager(this._db);
  $$AnimeTableTableTableManager get animeTable =>
      $$AnimeTableTableTableManager(_db.attachedDatabase, _db.animeTable);
}
