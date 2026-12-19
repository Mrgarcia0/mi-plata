# Mi plata

App de finanzas personales para Android. Por ahora tiene la base del proyecto
(navegación, tema, idioma y la utilidad para dar formato a la plata), el
esquema inicial de la base de datos y el ingreso con código al correo.

## Requisitos

- Flutter estable (probado con Flutter 3.50.x / Dart 3.14.x).
- Android Studio (o el Android SDK) para compilar y correr en Android.
- Un emulador o un dispositivo Android conectado.
- Un proyecto de Supabase enlazado con `supabase link`.

## Configuración

1. Copia `env.example.json` a `env.json` y escribe los valores reales de tu
   proyecto (el archivo `env.json` no se sube al repositorio):

   ```json
   {
     "SUPABASE_URL": "https://tu-proyecto.supabase.co",
     "SUPABASE_ANON_KEY": "tu-anon-key"
   }
   ```

## Cómo correrla

1. Instala las dependencias:

   ```sh
   flutter pub get
   ```

2. Corre la app con `--dart-define-from-file=env.json` (los valores nunca se
   escriben en el código):

   ```sh
   flutter run --dart-define-from-file=env.json
   ```

   Si no creas `env.json`, la app arranca igual: muestra una pantalla que
   explica cómo configurarla, en vez de fallar.

## Base de datos

La migración `supabase/migrations/*_initial_schema.sql` crea las tablas
`profiles`, `accounts`, `categories` y `transactions`, con Row Level Security
activo (cada usuario solo ve y toca lo suyo), el alta automática del perfil y
las categorías básicas, y la vista `account_balances` con los saldos.

```sh
supabase db push
```

## Ingreso

Sin contraseñas: se escribe el correo, Supabase envía un código de 6 dígitos y
con ese código se entra. La sesión se maneja con Riverpod y el router redirige
a "Entrar" cuando no hay sesión.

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
  features/                # auth, inicio, movimientos, metas, mi_app
supabase/                  # config local y migrations/
test/                      # pruebas de plata, validaciones, router y app
```

## Convenciones

- La plata siempre se maneja como entero (`int`) de pesos, nunca como `double`.
  El formato colombiano se genera con `formatCop` en `lib/core/utils/money.dart`.
  En la base de datos la plata es `bigint`, nunca `numeric` ni `float`.
- Todo el texto visible para el usuario está en español (`es_CO`).
- El modo del tema (claro, oscuro o automático) se controla con Riverpod y por
  ahora vive solo en memoria.
- El estado de la sesión se expone con Riverpod en `sessionProvider` y se
  escucha con `onAuthStateChange`; las pruebas lo simulan con `mocktail`.
