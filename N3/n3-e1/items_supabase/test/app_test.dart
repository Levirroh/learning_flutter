import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:items_supabase/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MemoryPkceStorage extends GotrueAsyncStorage {
  final values = <String, String>{};
  @override
  Future<String?> getItem({required String key}) async => values[key];
  @override
  Future<void> removeItem({required String key}) async {
    values.remove(key);
  }

  @override
  Future<void> setItem({required String key, required String value}) async {
    values[key] = value;
  }
}

class MemoryStorage extends LocalStorage {
  String? value;
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> hasAccessToken() async => value != null;
  @override
  Future<String?> accessToken() async => value;
  @override
  Future<void> persistSession(String persistSessionString) async {
    value = persistSessionString;
  }

  @override
  Future<void> removePersistedSession() async {
    value = null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const userId = '11111111-1111-4111-8111-111111111111';
  final user = {
    'id': userId,
    'aud': 'authenticated',
    'role': 'authenticated',
    'email': 'a@example.com',
    'created_at': '2026-01-01T00:00:00Z',
  };
  String encode(Object data) =>
      base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');
  Map<String, dynamic> session() => {
    'access_token':
        '${encode({'alg': 'HS256'})}.${encode({'sub': userId, 'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600})}.fake',
    'token_type': 'bearer',
    'refresh_token': 'fake-refresh',
    'expires_in': 3600,
    'user': user,
  };
  late MemoryStorage storage;
  late List<Map<String, dynamic>> rows;
  late List<http.Request> requests;
  bool failSave = false;
  bool failLoad = false;

  Future<void> initialize({bool restore = false}) async {
    storage = MemoryStorage();
    if (restore) storage.value = jsonEncode(session());
    rows = [];
    requests = [];
    failSave = false;
    failLoad = false;
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      publishableKey: 'fake-public-key',
      authOptions: FlutterAuthClientOptions(
        pkceAsyncStorage: MemoryPkceStorage(),
        localStorage: storage,
        detectSessionInUri: false,
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
      httpClient: MockClient((request) async {
        requests.add(request);
        Object body = {};
        int status = 200;
        if (request.url.path.endsWith('/token')) {
          body = session();
        } else if (request.url.path.endsWith('/signup')) {
          body = user;
        } else if (request.url.path.endsWith('/items')) {
          if ((request.method == 'GET' && failLoad) ||
              (request.method != 'GET' && failSave)) {
            return http.Response(
              jsonEncode({'message': 'Permission denied', 'code': '42501'}),
              403,
              headers: {'content-type': 'application/json'},
              request: request,
            );
          }
          if (request.method == 'POST') {
            final data = jsonDecode(request.body) as Map<String, dynamic>;
            rows.insert(0, {
              'id': '22222222-2222-4222-8222-222222222222',
              'name': data['name'],
              'user_id': data['user_id'],
              'created_at': '2026-11-29T12:00:00Z',
            });
          } else if (request.method == 'PATCH') {
            expect(request.url.queryParameters['id'], startsWith('eq.'));
            expect(request.url.queryParameters['user_id'], 'eq.$userId');
            rows.first['name'] = jsonDecode(request.body)['name'];
          } else if (request.method == 'DELETE') {
            expect(request.url.queryParameters['id'], startsWith('eq.'));
            final deleted = rows.map((row) => {'id': row['id']}).toList();
            rows.clear();
            body = deleted;
          }
          if (request.method != 'DELETE') {
            body = request.method == 'GET' ? rows : rows.first;
          }
        }
        return http.Response(
          jsonEncode(body),
          status,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }),
    );
  }

  tearDown(() async {
    await Supabase.instance.dispose();
  });

  testWidgets('valida campos sem enviar credenciais vazias', (tester) async {
    await tester.runAsync(() => initialize());
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pump();
    expect(find.text('Preencha o e-mail e a senha.'), findsOneWidget);
    expect(requests, isEmpty);
  });

  testWidgets('cadastro sem sessão solicita confirmação de e-mail', (
    tester,
  ) async {
    await tester.runAsync(() => initialize());
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Não possui conta? Cadastre-se'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'a@example.com');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
    await tester.pumpAndSettle();
    expect(
      find.text('Verifique seu e-mail para confirmar o cadastro.'),
      findsOneWidget,
    );
    expect(find.text('Lista de itens'), findsNothing);
  });

  testWidgets('login, adicionar, falha de edição, editar, excluir e logout', (
    tester,
  ) async {
    await tester.runAsync(() => initialize());
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'a@example.com');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Lista de itens'), findsOneWidget);
    await tester.tap(find.text('Novo item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar item'));
    await tester.pumpAndSettle();
    expect(find.text('Informe o nome.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '  Meu registro A  ');
    await tester.tap(find.text('Salvar item'));
    await tester.pumpAndSettle();
    expect(rows.single['name'], 'Meu registro A');
    expect(rows.single['user_id'], userId);
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    expect(find.text('Meu registro A'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Nome atualizado');
    failSave = true;
    await tester.tap(find.text('Atualizar item'));
    await tester.pumpAndSettle();
    expect(find.text('Nome atualizado'), findsOneWidget);
    expect(rows.single['name'], 'Meu registro A');
    expect(find.textContaining('Não foi possível salvar'), findsOneWidget);
    failSave = false;
    await tester.tap(find.text('Atualizar item'));
    await tester.pumpAndSettle();
    expect(rows.single['name'], 'Nome atualizado');
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(rows, isEmpty);
    await tester.tap(find.byTooltip('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Bem-vindo!'), findsOneWidget);
    expect(Supabase.instance.client.auth.currentSession, isNull);
    expect(storage.value, isNull);
  });

  testWidgets('restaura sessão e remove formulário aberto ao sair', (
    tester,
  ) async {
    await tester.runAsync(() => initialize(restore: true));
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('Lista de itens'), findsOneWidget);
    await tester.tap(find.text('Novo item'));
    await tester.pumpAndSettle();
    await tester.runAsync(() => Supabase.instance.client.auth.signOut());
    await tester.pumpAndSettle();
    expect(find.text('Bem-vindo!'), findsOneWidget);
    expect(find.text('Salvar item'), findsNothing);
  });

  testWidgets('falha da lista permite nova tentativa', (tester) async {
    await tester.runAsync(() => initialize(restore: true));
    failLoad = true;
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('Não foi possível carregar'), findsOneWidget);
    failLoad = false;
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum item cadastrado.'), findsOneWidget);
    expect(find.textContaining('Não foi possível carregar'), findsNothing);
  });
}
