# Mi plata

App de finanzas personales para Android. Por ahora es solo la base del
proyecto: navegación, tema, idioma y la utilidad para dar formato a la plata.
Todavía no hay funcionalidades de negocio.

## Requisitos

- Flutter estable (probado con Flutter 3.50.x / Dart 3.14.x).
- Android Studio (o el Android SDK) para compilar y correr en Android.
- Un emulador o un dispositivo Android conectado.

## Cómo correrla

1. Instala las dependencias:

   ```sh
   flutter pub get
   ```

2. Corre la app pasando las variables de Supabase con `--dart-define` (los
   valores nunca se escriben en el código):

   ```sh
   flutter run \
     --dart-define=SUPABASE_URL=https://tu-proyecto.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=tu-anon-key
   ```

   Si no defines esas variables, la app arranca igual: simplemente no
   inicializa Supabase y muestra un aviso en consola (solo en modo debug).

## Cómo correr las pruebas

```sh
flutter test
```

Para revisar formato y análisis estático (lo mismo que corre el CI):

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
```

## Estructura

```text
lib/
  main.dart                # solo arranca la app
  app/                     # app.dart (MaterialApp.router), router.dart, theme/
  core/                    # config/ (variables de entorno) y utils/ (formato de plata)
  features/                # inicio, movimientos, metas, mi_app (cada una con presentation/)
test/                      # pruebas de la utilidad de plata y de la app
```

## Convenciones

- La plata siempre se maneja como entero (`int`) de pesos, nunca como `double`.
  El formato colombiano se genera con `formatCop` en `lib/core/utils/money.dart`.
- Todo el texto visible para el usuario está en español (`es_CO`).
- El modo del tema (claro, oscuro o automático) se controla con Riverpod y por
  ahora vive solo en memoria.
