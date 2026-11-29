import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:n3e2/models/item.dart';
import 'package:n3e2/pages/items_page.dart';
import 'package:n3e2/services/item_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class TestService extends ItemService {
  TestService() : super(factory: databaseFactoryFfiNoIsolate);
  List<Item> rows = [];
  bool failLoad = false;
  bool failSave = false;
  Completer<List<Item>>? pending;
  int deleted = 0;
  @override
  Future<List<Item>> loadItems() async {
    if (failLoad) throw StateError('Falha de leitura');
    return pending == null ? List.of(rows) : pending!.future;
  }

  @override
  Future<void> addItem(Item item) async {
    if (failSave) throw StateError('Falha de gravação');
    rows.add(
      Item(
        id: rows.length + 1,
        name: item.name,
        category: item.category,
        description: item.description,
        status: item.status,
      ),
    );
  }

  @override
  Future<void> deleteItem(int id) async {
    deleted++;
    rows.removeWhere((row) => row.id == id);
  }
}

void main() {
  testWidgets('carregamento, erro, nova tentativa e lista vazia', (
    tester,
  ) async {
    final service = TestService()..pending = Completer<List<Item>>();
    await tester.pumpWidget(MaterialApp(home: ItemsPage(service: service)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    service.pending!.completeError(StateError('Falha de leitura'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Não foi possível carregar'), findsOneWidget);
    service.pending = null;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhuma música cadastrada.'), findsOneWidget);
  });

  testWidgets('validação e erro de gravação preservam o formulário', (
    tester,
  ) async {
    final service = TestService()..failSave = true;
    await tester.pumpWidget(MaterialApp(home: ItemsPage(service: service)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nova música'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar música'));
    await tester.pumpAndSettle();
    expect(find.text('Preencha este campo.'), findsNWidgets(3));
    await tester.enterText(find.byKey(const Key('name')), 'Oceano');
    await tester.enterText(find.byKey(const Key('category')), 'MPB');
    await tester.enterText(find.byKey(const Key('description')), 'Djavan');
    await tester.tap(find.text('Salvar música'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Não foi possível salvar'), findsOneWidget);
    expect(find.text('Oceano'), findsOneWidget);
    expect(service.rows, isEmpty);
  });

  testWidgets('pesquisa por nome e confirmação antes de excluir', (
    tester,
  ) async {
    final service = TestService()
      ..rows = [
        const Item(
          id: 1,
          name: 'Oceano',
          category: 'MPB',
          description: 'Djavan',
          status: 'Ouvida',
        ),
        const Item(
          id: 2,
          name: 'Tempo Perdido',
          category: 'Rock',
          description: 'Legião Urbana',
          status: 'Ouvindo',
        ),
      ];
    await tester.pumpWidget(MaterialApp(home: ItemsPage(service: service)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search')), 'oCEa');
    await tester.pumpAndSettle();
    expect(find.text('Oceano'), findsOneWidget);
    expect(find.text('Tempo Perdido'), findsNothing);
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(service.deleted, 0);
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
    await tester.pumpAndSettle();
    expect(service.deleted, 1);
    expect(service.rows.single.name, 'Tempo Perdido');
    expect(find.text('Nenhuma música encontrada.'), findsOneWidget);
  });
}
