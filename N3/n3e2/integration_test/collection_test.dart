import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:n3e2/main.dart' as app;
import 'package:n3e2/services/item_service.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('CRUD pela interface e três músicas no SQLite do Android', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();
    expect((await ItemService.instance.loadItems()), isEmpty);
    await binding.takeScreenshot('01_lista_vazia');

    Future<void> add(
      String name,
      String category,
      String description, {
      bool capture = false,
    }) async {
      await tester.tap(find.text('Nova música'));
      await tester.pumpAndSettle();
      if (capture) {
        await tester.tap(find.text('Salvar música'));
        await tester.pumpAndSettle();
        expect(find.text('Preencha este campo.'), findsNWidgets(3));
        await binding.takeScreenshot('02_validacao');
      }
      await tester.enterText(find.byKey(const Key('name')), name);
      await tester.enterText(find.byKey(const Key('category')), category);
      await tester.enterText(find.byKey(const Key('description')), description);
      // Fecha o teclado para capturar o formulário e alcançar o botão.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      if (capture) await binding.takeScreenshot('03_cadastro');
      await tester.ensureVisible(find.text('Salvar música'));
      await tester.tap(find.text('Salvar música'));
      await tester.pumpAndSettle();
    }

    await add(
      'Tempo Perdido',
      'Rock',
      'Legião Urbana - Dois (1986)',
      capture: true,
    );
    await add('Oceano', 'MPB', 'Djavan - Djavan (1989)');
    await add('Velha Infância', 'MPB', 'Tribalistas - Tribalistas (2002)');
    await binding.takeScreenshot('04_tres_musicas');
    await tester.tap(find.text('Editar').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('description')),
      'Tribalistas - uma das minhas favoritas',
    );
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ouvida').last);
    await tester.pumpAndSettle();
    await binding.takeScreenshot('05_edicao');
    await tester.tap(find.text('Atualizar música'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('search')), 'oceano');
    await tester.pumpAndSettle();
    expect(find.text('Oceano'), findsOneWidget);
    expect(find.text('Tempo Perdido'), findsNothing);
    await binding.takeScreenshot('06_pesquisa');
    await tester.enterText(find.byKey(const Key('search')), '');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await add(
      'Música temporária',
      'Teste',
      'Registro usado para validar a exclusão',
    );
    await tester.tap(find.text('Excluir').first);
    await tester.pumpAndSettle();
    await binding.takeScreenshot('07_confirmacao_exclusao');
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect((await ItemService.instance.loadItems()), hasLength(4));
    await tester.tap(find.text('Excluir').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Excluir'));
    await tester.pumpAndSettle();
    final rows = await ItemService.instance.loadItems();
    expect(rows, hasLength(3));
    expect(rows.first.status, 'Ouvida');
    expect(rows.first.description, 'Tribalistas - uma das minhas favoritas');
    await binding.takeScreenshot('08_antes_de_fechar');
  });
}
