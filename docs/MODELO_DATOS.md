# Modelo de datos

Esquema multi-gimnasio de Espacio Fitness. Cada gimnasio es un tenant. El aislamiento se aplica con Row Level Security (RLS) filtrando por `gym_id` a traves de `memberships`.

Un mismo correo (`auth.users`) puede pertenecer a varios gimnasios. El rol es por membresia, no global: la misma persona puede ser `admin` en un gimnasio y `member` en otro.

Las migraciones versionadas estan en `supabase/migrations`. Las semillas locales, en `supabase/seed.sql`.

## Identidad y roles

- `auth.users` guarda el correo y la contrasena hasheada. La app nunca lee esa tabla.
- `profiles` guarda el nombre visible, avatar y bio. No guarda correo.
- `memberships.role` es la fuente de verdad del rol dentro de un gimnasio.
- `app_metadata.must_change_password` queda reservado para el flujo de primer ingreso. El rol de gimnasio no cabe en un unico valor de `app_metadata` porque un usuario puede tener roles distintos en cada tenant.

Funciones auxiliares (`security definer`, `search_path = public`):

- `is_member_of(gym_id)`: membresia `active` en un gimnasio activo.
- `is_admin_of(gym_id)`: membresia `active` con rol `admin`.

## Tablas

Todas usan `id` UUID (salvo `profiles.user_id` y la PK compuesta de `meetup_participants`) y columnas `created_at` / `updated_at`.

| Tabla | Proposito |
| --- | --- |
| `gyms` | Tenant. `slug` unico, marca (`logo_url`, `primary_color`) y `is_active`. |
| `profiles` | Perfil 1:1 con `auth.users`. Incluye `training_level` opcional para ordenar rutinas. |
| `memberships` | Union usuario-gimnasio. `unique(gym_id, user_id)`. Roles `member`/`admin`. Estados `active`/`suspended`/`invited`. |
| `zones` | Zonas del gimnasio (CrossFit, pesas libres, cardio). |
| `exercises` | Catalogo. `gym_id` NULL e `is_global = true`: catalogo global de solo lectura. Con `gym_id`: ejercicio propio del gimnasio. Puede tener `video_url` e `image_url`. |
| `routines` | Rutinas. `is_gym_routine = true`: creada por admin. `false`: rutina personal del socio. |
| `routine_exercises` | Ejercicios de una rutina, con orden, series, repeticiones y descanso. |
| `workout_logs` | Entrenamiento personal de un socio. |
| `workout_log_sets` | Series registradas de un entrenamiento. |
| `meetups` | Quedadas del gimnasio. Estados `open`/`full`/`cancelled`/`done`. |
| `meetup_participants` | Socios unidos a una quedada. PK `(meetup_id, user_id)`. |
| `announcements` | Avisos del gimnasio, publicados por un admin. |
| `audit_log` | Bitacora de cambios en membresias, quedadas y rutinas. |

## Visibilidad de rutinas

- Socio: ve rutinas del gimnasio con `is_gym_routine = true` e `is_published = true`, y sus propias rutinas personales.
- Admin: ve y gestiona las rutinas del gimnasio, publicadas o no. No ve las rutinas personales de otros socios.
- Solo el admin crea, edita o borra rutinas del gimnasio.
- El socio crea, edita y borra solo sus rutinas personales.

## Privacidad de entrenamientos

`workout_logs` y `workout_log_sets` solo son visibles y editables por su dueno.

El admin no lee el detalle. Las metricas agregadas salen de `gym_workout_metrics(gym_id)`:

- socios activos
- entrenamientos de los ultimos 7 y 30 dias
- socios que entrenaron en los ultimos 7 dias

## Correos

Ningun socio puede leer correos de otros. `authenticated` no tiene `SELECT` sobre `auth.users`.

El admin obtiene correos solo de su gimnasio con `admin_gym_member_emails(gym_id)`. Si no es admin activo de ese `gym_id`, la funcion responde `42501`.

## Politicas RLS

RLS esta habilitada en todas las tablas de `public`. Sin politica aplicable, no hay acceso. El rol `anon` no tiene grants. El rol `authenticated` solo tiene las operaciones que la app necesita.

Si `app_metadata.must_change_password` es true, `has_app_access()` devuelve falso y ninguna politica de negocio entrega filas. El usuario solo puede autenticarse y llamar a `complete-password-change`. Esa funcion cambia la clave y baja el flag en la misma operacion; una clave invalida no modifica `app_metadata`.

| Tabla | Socio activo | Admin del gimnasio |
| --- | --- | --- |
| `gyms` | Lee los gimnasios donde es miembro activo | Actualiza su gimnasio |
| `profiles` | Lee su perfil y el de socios que comparten gimnasio activo. Edita solo el propio | Igual, mas perfiles de su gimnasio |
| `memberships` | Lee y actualiza solo su fila (`last_seen_at`). No cambia `role`, `status`, `gym_id` ni `user_id` | Ve y gestiona las de su gimnasio |
| `zones` | Lee | Crea, edita y borra |
| `exercises` | Lee catalogo global y ejercicios de sus gimnasios | Crea, edita y borra ejercicios propios. El catalogo global es de solo lectura |
| `routines` | Lee publicadas del gimnasio y las personales propias | Gestiona rutinas del gimnasio |
| `routine_exercises` | Segun visibilidad/escritura de la rutina | Segun visibilidad/escritura de la rutina |
| `workout_logs` | Solo los propios | Solo los propios; metricas por funcion |
| `workout_log_sets` | Solo series de entrenamientos propios | Igual |
| `meetups` | Ve, crea y se une | Puede cancelar cualquiera (moderacion) |
| `meetup_participants` | Ve participantes de su gimnasio; se une o sale | Puede quitar participantes |
| `announcements` | Lee | Publica y modera |
| `audit_log` | Sin acceso | Lee la bitacora de su gimnasio |

Reglas extra aplicadas con triggers:

- Un socio no puede cambiarse el rol ni el `gym_id`.
- El creador edita o cancela su quedada. El admin solo puede cancelarla.
- Una zona de quedada debe pertenecer al mismo gimnasio.
- Un ejercicio propio de un gimnasio no puede usarse en otro tenant.

## Semillas locales

`supabase db reset` carga dos gimnasios de ejemplo, cada uno con 1 admin, 4 socios, 3 zonas, 6 rutinas de gimnasio (2 por nivel) y 3 quedadas, mas 25 ejercicios globales. Un socio pertenece a ambos gimnasios para demostrar membresia multiple.

Las credenciales de prueba estan solo en `docs/DESARROLLO.md` y no son productivas.
