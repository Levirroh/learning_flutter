# n3e2 - Minha Coleção

Aplicativo Flutter para uma coleção de músicas, com SQLite local real.
Estudante: Johann Gossen Ruth.

## Executar

```powershell
flutter pub get
flutter run -d emulator-5554
# Alternativa no Windows:
flutter run -d windows
```

Requer Flutter com Dart >= 3.14.0. O Android precisa do SDK e emulador/dispositivo;
o Windows precisa das ferramentas de build desktop do Flutter. As dependências
podem precisar de internet na primeira instalação/build. Depois de instalado,
o aplicativo funciona sem internet, conta ou serviço externo. Não há configuração
de Supabase/Firebase, chaves, login ou dependência de API.

## Bibliotecas

```powershell
flutter pub add sqflite path sqflite_common_ffi path_provider
```

SQLite via sqflite no Android; sqflite_common_ffi no Windows. path monta o caminho
e path_provider fornece a pasta de suporte do aplicativo no desktop.

## Organização

- lib/main.dart: inicialização e tela inicial.
- lib/models/item.dart: dados e conversão entre objeto e Map.
- lib/services/item_service.dart: abertura, estrutura e CRUD do SQLite.
- lib/pages/items_page.dart: lista, busca por nome e confirmação de exclusão.
- lib/pages/new_item_page.dart: formulário de cadastro/edição com validação.
- lib/widgets/item_card.dart: card de música com Editar e Excluir.
- test/: testes de banco em arquivo e de estados/interação da interface.
- integration_test/: teste completo pela interface no Android.
- evidencias/: capturas e registro do teste de persistência.

## Dados e comportamento

Tabela items: id INTEGER PRIMARY KEY AUTOINCREMENT; name, category, description
e status TEXT NOT NULL. Os textos obrigatórios têm CHECK para não ficarem vazios.
Status permitido: Quero ouvir, Ouvindo ou Ouvida.

O banco minha_colecao.db fica na pasta privada de bancos do aplicativo no Android.
No Windows fica em databases dentro da pasta de suporte retornada por path_provider.
As listas Dart servem à exibição: após cada alteração, a tela consulta novamente o
SQLite. Não há registros fixos ou pré-cadastro no aplicativo de produção.
A busca por nome ignora maiúsculas/minúsculas, mas considera acentos.

Fechar o aplicativo preserva o arquivo; desinstalar ou limpar seus dados pode
apagá-lo. Não há sincronização, backup ou reprodução de áudio nesta atividade.

## Verificar

```powershell
flutter analyze
flutter test
flutter drive --keep-app-running --driver=test_driver/integration_test.dart --target=integration_test/collection_test.dart -d emulator-5554
```

O teste de integração requer uma instalação de teste sem registros anteriores e
cadastra músicas pela interface; não o execute sobre uma coleção pessoal. Não
existe limpeza automática de dados no código da aplicação.

Teste manual obrigatório: cadastrar três músicas; fechar completamente (não
somente minimizar); reabrir; conferir nomes, categorias, descrições e status.
Conferir também editar, cancelar/confirmar exclusão, pesquisar e salvar campos vazios.
O relatório PDF contém a pesquisa, a justificativa, telas e resultados observados.

