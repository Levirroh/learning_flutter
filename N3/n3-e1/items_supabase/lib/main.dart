import 'package:flutter/material.dart';
import 'package:items_supabase/pages/login_page.dart';
import 'package:items_supabase/pages/items_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    publishableKey: const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );

  runApp(const MyApp());
}

final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final user = supabase.auth.currentUser;
        return MaterialApp(
          // Ao trocar de conta, descarta também as rotas da sessão anterior.
          key: ValueKey(user?.id),
          home: Column(
            children: [
              if (snapshot.hasError)
                const Material(
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'Não foi possível atualizar a sessão. Verifique a conexão.',
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: user == null
                    ? const LoginPage()
                    : ItemsPage(email: user.email ?? ''),
              ),
            ],
          ),
        );
      },
    );
  }
}
