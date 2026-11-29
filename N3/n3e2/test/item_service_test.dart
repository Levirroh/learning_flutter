import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:n3e2/models/item.dart';
import 'package:n3e2/services/item_service.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  late Directory directory;
  late ItemService service;
  late String filePath;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('n3e2_test_');
    filePath = path.join(directory.path, 'collection.db');
    service = ItemService(databasePath: filePath, factory: databaseFactoryFfi);
  });
  tearDown(() async {
    await service.close();
    await directory.delete(recursive: true);
  });

  test(
    'SQLite em arquivo preserva três músicas após fechar e reabrir a conexão',
    () async {
      for (final name in ['Tempo Perdido', 'Oceano', 'Velha Infância']) {
        await service.addItem(
          Item(
            name: name,
            category: 'MPB',
            description: 'Música de teste',
            status: 'Quero ouvir',
          ),
        );
      }
      final before = await service.loadItems();
      expect(before, hasLength(3));
      expect(before.every((item) => item.id != null), isTrue);
      await service.close();
      service = ItemService(
        databasePath: filePath,
        factory: databaseFactoryFfi,
      );
      final after = await service.loadItems();
      expect(
        after.map((item) => item.toMap()),
        before.map((item) => item.toMap()),
      );
      expect(await File(filePath).length(), greaterThan(0));
    },
  );

  test(
    'atualização e exclusão por ID persistem sem alterar outro registro',
    () async {
      await service.addItem(
        const Item(
          name: 'Oceano',
          category: 'MPB',
          description: 'Djavan',
          status: 'Quero ouvir',
        ),
      );
      await service.addItem(
        const Item(
          name: 'Tempo Perdido',
          category: 'Rock',
          description: 'Legião Urbana',
          status: 'Ouvindo',
        ),
      );
      final rows = await service.loadItems();
      await service.updateItem(
        Item(
          id: rows.last.id,
          name: 'Oceano',
          category: 'MPB brasileira',
          description: 'Djavan - álbum de 1989',
          status: 'Ouvida',
        ),
      );
      await service.deleteItem(rows.first.id!);
      await service.close();
      service = ItemService(
        databasePath: filePath,
        factory: databaseFactoryFfi,
      );
      final saved = (await service.loadItems()).single;
      expect(saved.id, rows.last.id);
      expect(saved.category, 'MPB brasileira');
      expect(saved.description, 'Djavan - álbum de 1989');
      expect(saved.status, 'Ouvida');
    },
  );

  test('constraints recusam nome vazio e status inválido', () async {
    await expectLater(
      service.addItem(
        const Item(
          name: ' ',
          category: 'Rock',
          description: 'Teste',
          status: 'Ouvida',
        ),
      ),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      service.addItem(
        const Item(
          name: 'Teste',
          category: 'Rock',
          description: 'Teste',
          status: 'Inválido',
        ),
      ),
      throwsA(isA<DatabaseException>()),
    );
    expect(await service.loadItems(), isEmpty);
  });

  test('operações em ID inexistente não retornam sucesso', () async {
    await expectLater(service.deleteItem(999), throwsStateError);
    await expectLater(
      service.updateItem(
        const Item(
          id: 999,
          name: 'Teste',
          category: 'Rock',
          description: 'Teste',
          status: 'Ouvida',
        ),
      ),
      throwsStateError,
    );
  });
}
