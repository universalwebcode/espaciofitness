# Desarrollo local

Este documento es solo para el entorno local. Las cuentas y contrasenas de abajo **no son productivas** y no deben usarse en un proyecto real ni reutilizarse.

## Requisitos

- Docker Desktop en ejecucion
- Node.js 20 o superior
- Flutter 3.50 o superior

## Supabase local

Desde la raiz del repositorio:

```bash
npm install
npx supabase start
npx supabase db reset
npx supabase test db
npx supabase functions serve
```

Las Edge Functions no las sirve Postgres. Las sirve el runtime Deno de Supabase, detras de Kong en `http://127.0.0.1:54321/functions/v1/<nombre>`. `npx supabase start` levanta el stack; `npx supabase functions serve` es el proceso que publica `admin-create-member`, `admin-reset-member-password` y `complete-password-change`. Deja esa terminal abierta.

`npx supabase db reset` aplica las migraciones y `supabase/seed.sql`.

Studio local: [http://127.0.0.1:54323](http://127.0.0.1:54323)

API local: `http://127.0.0.1:54321`

La `service_role` local la muestra `npx supabase status`. Nunca la coloques en la app Flutter.

## Cuentas de prueba (NO PRODUCTIVAS)

Contrasena compartida de desarrollo, **no productiva**:

`DevOnly-NuncaProduccion!`

| Gimnasio | Rol | Correo |
| --- | --- | --- |
| Espacio Norte | admin | admin.norte@espaciofitness.test |
| Espacio Norte | member | socio1.norte@espaciofitness.test |
| Espacio Norte | member | socio2.norte@espaciofitness.test |
| Espacio Norte | member | socio3.norte@espaciofitness.test |
| Espacio Norte | member | socio4.norte@espaciofitness.test |
| Espacio Sur | admin | admin.sur@espaciofitness.test |
| Espacio Sur | member | socio1.sur@espaciofitness.test |
| Espacio Sur | member | socio2.sur@espaciofitness.test |
| Espacio Sur | member | socio3.sur@espaciofitness.test |
| Espacio Sur | member | socio4.sur@espaciofitness.test |

`socio1.norte@espaciofitness.test` tambien es socio activo de Espacio Sur, para probar que un mismo correo puede pertenecer a varios gimnasios.

Estas cuentas se crean solo en el stack local. No las cargues en un proyecto hospedado.

## App Flutter

Pasa `--dart-define` con la URL y la anon key locales que muestra `npx supabase status`:

```bash
flutter run --dart-define=SUPABASE_URL=http://127.0.0.1:54321 --dart-define=SUPABASE_ANON_KEY=TU_ANON_KEY
```

Con las funciones servidas, las pruebas de alta de socios son:

```bash
$env:SUPABASE_ANON_KEY="TU_ANON_KEY"
$env:SUPABASE_SERVICE_ROLE_KEY="TU_SERVICE_ROLE_LOCAL"
node scripts/test_edge_functions.mjs
```

Mientras `must_change_password` sea true, RLS niega rutinas, entrenamientos, quedadas y el resto de datos de negocio. El flag solo lo quita `complete-password-change` en el servidor, y solo si la clave nueva es valida y distinta de la actual. Despues hay que refrescar la sesion (`refreshSession`) o volver a iniciar sesion para que el JWT nuevo deje de traer el flag.

El reset directo de un socio de un solo gimnasio cierra sus sesiones activas. El rate limit de las funciones es en memoria; antes de produccion hay que persistirlo.
