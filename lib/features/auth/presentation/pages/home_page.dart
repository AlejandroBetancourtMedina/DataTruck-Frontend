import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).asData?.value;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión Flota'),
        backgroundColor: const Color(0xFF17365D),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 90,
                  color: Colors.green,
                ),

                const SizedBox(height: 24),

                Text(
                  'Bienvenido, ${user.username}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Autenticación exitosa',
                  style: TextStyle(fontSize: 16, color: Colors.green),
                ),

                const SizedBox(height: 32),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const ListTile(
                          leading: Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),
                          title: Text('AWS Cognito'),
                          subtitle: Text('Autenticación correcta'),
                        ),

                        const ListTile(
                          leading: Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),
                          title: Text('FastAPI'),
                          subtitle: Text('Conexión correcta'),
                        ),

                        const ListTile(
                          leading: Icon(
                            Icons.verified_user,
                            color: Colors.green,
                          ),
                          title: Text('Access Token'),
                          subtitle: Text('Validado por el backend'),
                        ),

                        const Divider(),

                        ListTile(
                          title: const Text('Usuario'),
                          subtitle: Text(user.username),
                        ),

                        ListTile(
                          title: const Text('Identificador Cognito'),
                          subtitle: SelectableText(user.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
