import 'dart:io';

import 'package:n3e2/models/item.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class ItemService {
  static final instance = ItemService();

  ItemService({this.databasePath, DatabaseFactory? factory})
    : _factory = factory ?? databaseFactory;

  final String? databasePath;
  final DatabaseFactory _factory;
  Future<Database>? _database;

  Future<Database> get database async {
    // Compartilha a abertura entre chamadas simultâneas. Falhas permitem tentar de novo.
    _database ??= _openDatabase();
    try {
      return await _database!;
    } catch (error) {
      _database = null;
      rethrow;
    }
  }

  Future<Database> _openDatabase() async {
    String? filePath = databasePath;
    if (filePath == null) {
      final directory = Platform.isWindows || Platform.isLinux
          ? path.join(
              (await getApplicationSupportDirectory()).path,
              'databases',
            )
          : await _factory.getDatabasesPath();
      filePath = path.join(directory, 'minha_colecao.db');
    }
    // Banco em arquivo, no armazenamento do aplicativo. Não usa internet.
    return _factory.openDatabase(
      filePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          // Estrutura criada somente na primeira abertura; CHECK reforça a validação.
          await db.execute('''
            CREATE TABLE items (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL CHECK(length(trim(name)) > 0),
              category TEXT NOT NULL CHECK(length(trim(category)) > 0),
              description TEXT NOT NULL CHECK(length(trim(description)) > 0),
              status TEXT NOT NULL CHECK(status IN ('Quero ouvir', 'Ouvindo', 'Ouvida'))
            )
          ''');
        },
      ),
    );
  }

  Future<List<Item>> loadItems() async {
    final db = await database;
    // READ: consulta o arquivo a cada carregamento, em ordem de cadastro recente.
    final rows = await db.query('items', orderBy: 'id DESC');
    return rows.map(Item.fromMap).toList();
  }

  Future<void> addItem(Item item) async {
    final db = await database;
    // CREATE: não envia um ID informado pela interface.
    final values = item.toMap()..remove('id');
    await db.insert('items', values);
  }

  Future<void> updateItem(Item item) async {
    if (item.id == null) {
      throw ArgumentError('Informe o identificador da música.');
    }
    final db = await database;
    // UPDATE: parâmetros separados do SQL e filtro por ID evitam alteração geral.
    final values = item.toMap()..remove('id');
    final count = await db.update(
      'items',
      values,
      where: 'id = ?',
      whereArgs: [item.id],
    );
    if (count != 1) throw StateError('Música não encontrada.');
  }

  Future<void> deleteItem(int id) async {
    final db = await database;
    // DELETE: remove somente a linha confirmada pelo usuário.
    final count = await db.delete('items', where: 'id = ?', whereArgs: [id]);
    if (count != 1) throw StateError('Música não encontrada.');
  }

  Future<void> close() async {
    final current = _database;
    _database = null;
    if (current != null) await (await current).close();
  }
}
