// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'entries_dao.dart';

// ignore_for_file: type=lint
mixin _$EntriesDaoMixin on DatabaseAccessor<AppDatabase> {
  $AnimeTableTable get animeTable => attachedDatabase.animeTable;
  $ListEntriesTableTable get listEntriesTable =>
      attachedDatabase.listEntriesTable;
  EntriesDaoManager get managers => EntriesDaoManager(this);
}

class EntriesDaoManager {
  final _$EntriesDaoMixin _db;
  EntriesDaoManager(this._db);
  $$AnimeTableTableTableManager get animeTable =>
      $$AnimeTableTableTableManager(_db.attachedDatabase, _db.animeTable);
  $$ListEntriesTableTableTableManager get listEntriesTable =>
      $$ListEntriesTableTableTableManager(
          _db.attachedDatabase, _db.listEntriesTable);
}
