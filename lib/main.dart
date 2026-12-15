import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/auth/data/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  captureWebAuthCallback();
  runApp(const ProviderScope(child: GestionFlotaApp()));
}
