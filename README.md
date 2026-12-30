# Espacio Fitness

App de fitness multi-gimnasio para Latinoamerica. Cada gimnasio es un tenant: un usuario entra con el correo con el que su gimnasio lo registro.

Este repositorio incluye el proyecto Flutter (iOS, Android y web), el sistema de diseno, el esquema multi-gimnasio y el flujo de autenticacion con alta de socios.

## Requisitos

- Flutter 3.50 o superior (Dart 3.14+)
- Un editor con soporte Dart/Flutter
- Docker Desktop y Node.js 20+ para el stack local de Supabase

## Arranque desde cero

Docker Desktop tiene que estar en ejecucion.

```bash
npm install
npx supabase stop
npx supabase start
npx supabase db reset
npx supabase functions serve
```

Deja `functions serve` abierto. En otra terminal, copia la anon key que muestra `npx supabase status` y arranca la app:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter run --dart-define=SUPABASE_URL=http://127.0.0.1:54321 --dart-define=SUPABASE_ANON_KEY=TU_ANON_KEY
```

Sustituye `TU_ANON_KEY` por el valor `ANON_KEY` de `npx supabase status`. Nunca uses la `service_role` en `flutter run`.

Para web:

```bash
flutter run -d chrome --dart-define=SUPABASE_URL=http://127.0.0.1:54321 --dart-define=SUPABASE_ANON_KEY=TU_ANON_KEY
```

## Tema

La app respeta el tema del sistema y permite forzar claro u oscuro. La preferencia se guarda en el dispositivo.

## Galeria de diseno

Pantalla oculta de componentes:

- Web: [http://localhost:puerto/dev/design](http://localhost/dev/design) (usa el puerto que muestre `flutter run`)
- En tests: ruta `/dev/design`

## Configuracion de entorno

Copia `.env.example` y completa los valores, o pasalos al ejecutar:

```bash
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Para el stack local usa `http://127.0.0.1:54321` y la anon key que muestra `npx supabase status`. Nunca coloques la `service_role` key en la app.

El esquema, las politicas RLS y el arranque local de Supabase estan en `docs/MODELO_DATOS.md` y `docs/DESARROLLO.md`.

## Edge Functions

Las funciones `admin-create-member`, `admin-reset-member-password` y `complete-password-change` usan la service role solo en el servidor.

En local:

```bash
npx supabase start
npx supabase functions serve
```

Para desplegarlas mas adelante a un proyecto hospedado:

```bash
npx supabase login
npx supabase link --project-ref TU_PROJECT_REF
npx supabase functions deploy admin-create-member
npx supabase functions deploy admin-reset-member-password
npx supabase functions deploy complete-password-change
```

No hace falta subir la service role: Supabase la inyecta en el entorno de cada funcion.

## Primer admin de un gimnasio nuevo

El registro publico esta deshabilitado. El primer administrador se crea con la service role, nunca desde la app:

1. Obtén `SUPABASE_URL` y `SUPABASE_SERVICE_ROLE_KEY` del entorno (en local, `npx supabase status`).
2. Ejecuta:

```bash
node scripts/create_first_admin.mjs --gym-name "Mi Gym" --gym-slug mi-gym --email admin@migym.test --name "Admin" --password "Temporal123!"
```

3. El admin entra, cambia la contrasena inicial y desde el panel da de alta a los socios.

En local tambien puedes usar las cuentas de `docs/DESARROLLO.md`.

## Calidad

```bash
flutter analyze
flutter test
```

## Estructura

```
lib/
  core/           tema, config, router, widgets comunes
  features/       funcionalidades (auth, rutinas, quedadas, admin...)
  l10n/           textos en espanol e ingles
docs/DECISIONES.md
docs/MODELO_DATOS.md
docs/DESARROLLO.md
supabase/migrations
```
