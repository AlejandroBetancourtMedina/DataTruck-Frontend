# DataTruck como PWA

Esta rama conserva las pantallas, las rutas y la API actuales. Agrega salida web
instalable para Chrome en Android, Safari en iPhone y Edge en Windows. No
requiere distribuir un APK ni agrega operación offline.

## Probar en el PC

1. En el cliente público de Cognito, habilita Authorization Code con el alcance
   `openid` y agrega **exactamente** `http://localhost:3000/` como URL de retorno
   de inicio y de cierre de sesión. No agregues secretos al frontend. Conserva
   las URLs existentes. Por defecto se usa el mismo client ID que en Android.
   Si usas otro, el backend de prueba debe aceptar ese client ID al verificar
   los tokens.
2. Levanta DataTruck-Backend desde su rama `dot/cambios`. Agrega en el `.env`
   local `CORS_ORIGINS='["http://localhost:3000"]'` y reinicia la API.
3. En este repositorio, con el SDK Flutter del proyecto:

   ```powershell
   flutter pub get
   flutter run -d chrome --web-hostname localhost --web-port 3000 --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1 --dart-define=COGNITO_WEB_REDIRECT_URL=http://localhost:3000/
   ```

   Si cambias de cliente, agrega `--dart-define=COGNITO_WEB_CLIENT_ID=...`.

## Probar la instalación desde el teléfono

Publica **solo en un entorno de prueba** el resultado de:

```powershell
flutter build web --release --dart-define=API_BASE_URL=https://api.ejemplo.cl/api/v1 --dart-define=COGNITO_WEB_REDIRECT_URL=https://app.ejemplo.cl/
```

Reemplaza ambos dominios por los reales de prueba. Sirve `build/web` por HTTPS,
desde la raíz del sitio. Agrega el retorno HTTPS exacto en Cognito para inicio
y cierre de sesión y agrega el origen del frontend (sin ruta ni slash final) a
`CORS_ORIGINS` en la API. El teléfono no puede usar la API en `127.0.0.1` de tu PC.

- Android/Chrome: menú → Instalar app.
- iPhone/Safari: Compartir → Agregar a inicio → Abrir como app web.
- Windows/Edge: menú → Aplicaciones → Instalar este sitio como una aplicación.

Prueba iniciar/cerrar sesión, recargar la pantalla, abrir desde el ícono y
usar el formulario de creación de choferes como superadministrador. Comprueba
que el perfil conductor no pueda abrir ese formulario ni ejecutar la
operación en la API. No concedas acceso a todos los orígenes para resolver
un error CORS. La sesión web se conserva al recargar la pestaña y no intenta
persistir un refresh token entre cierres del navegador.
