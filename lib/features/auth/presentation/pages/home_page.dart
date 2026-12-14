import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).asData?.value;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    const colorPrincipal = Color(0xFF17365D);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),

      appBar: AppBar(
        title: const Text('DataTruck'),
        backgroundColor: colorPrincipal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              try {
                await ref.read(authProvider.notifier).logout();
              } catch (_) {
                debugPrint('No se pudo confirmar el cierre de sesión remoto.');
              }
            },
          ),
        ],
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Información del usuario
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colorPrincipal,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hola, ${user.nombres}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user.rol,
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Panel del superadministrador
            if (user.esSuperadministrador) ...[
              const Text(
                'Administración',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 16),

              Card(
                color: Colors.white,
                elevation: 0,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(20),
                  leading: const Icon(
                    Icons.person_add_alt_1,
                    color: colorPrincipal,
                    size: 36,
                  ),
                  title: const Text(
                    'Registrar conductor',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text('Crear una nueva cuenta de usuario'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),

                  // Abrir formulario de registro
                  onTap: () {
                    context.push('/usuarios/crear');
                  },
                ),
              ),
            ],

            // Panel del conductor
            if (user.esConductor) ...[
              const Text(
                'Mi panel',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 16),

              const Card(
                color: Colors.white,
                elevation: 0,
                child: ListTile(
                  contentPadding: EdgeInsets.all(20),
                  leading: Icon(
                    Icons.local_shipping_outlined,
                    color: colorPrincipal,
                    size: 36,
                  ),
                  title: Text('Mi vehículo'),
                  subtitle: Text('Módulo próximamente disponible'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
