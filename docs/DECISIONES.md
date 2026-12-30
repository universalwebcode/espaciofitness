# Decisiones

Registro de supuestos razonables tomados cuando el pedido o las reglas dejaban un hueco.

## 2026-12-29 — Arranque del proyecto y sistema de diseno

- El paquete Dart se llama `espacio_fitness`. El nombre visible de la app es siempre `AppConfig.appName` (`Espacio Fitness`).
- Flutter 3.50 deprecó `package:flutter/material.dart`. El proyecto usa `package:material_ui/material_ui.dart`, que es el default de `flutter create` en esta version.
- Se pidio `phosphor_flutter`, pero la version publicada (2.1.0) no compila en Flutter 3.50 porque `IconData` es una clase `final`. Se usa `phosphor_icons` 3.0.1, fork mantenido de Phosphor con la misma familia, estilo regular por defecto y fill para el estado activo.
- La pantalla `/dev/design` es una galeria oculta: no aparece en la navegacion. En web se abre con la ruta `/dev/design`.
- Mientras no existan pantallas de negocio, `/` muestra una pantalla de arranque con el logo y el selector de tema (sistema / claro / oscuro).
- El primario de marca se conserva (`#2F8F83` claro, `#4FB3A5` oscuro). Los botones rellenos usan un tono mas profundo en claro (`#1F6B62`) y texto oscuro sobre el primario en oscuro, para cumplir contraste AA en etiquetas de 16 dp.
- El texto de error, exito y advertencia usa variantes con contraste AA sobre fondo y superficie. Los chips de nivel usan contenedores tenues con texto oscuro o claro segun el tema.
- El modo de tema se persiste en `shared_preferences` con la clave `theme_mode` (`system`, `light`, `dark`). El valor por defecto es `system`.
- Supabase queda como dependencia, pero no se inicializa hasta que existan `SUPABASE_URL` y `SUPABASE_ANON_KEY` por `--dart-define` o `.env`. La `service_role` nunca entra en la app.
- El idioma por defecto de la interfaz es espanol (LatAm). El ingles queda preparado en `lib/l10n/app_en.arb`.
- Plus Jakarta Sans e Inter se empaquetan en `assets/fonts` para que `google_fonts` no dependa de la red en el primer arranque ni en los tests. Inter se incluye como fuente variable copiada a los nombres que espera el paquete (`Inter-Regular`, `Inter-Medium`, `Inter-SemiBold`).
- Las carpetas `features/auth`, `workouts`, `routines`, `meetups` y `admin` quedan creadas para la arquitectura feature-first, sin pantallas de negocio todavia.

## 2026-12-29 — Esquema Supabase multi-gimnasio

- El rol vive en `memberships.role`, no en un unico valor de `app_metadata`, porque un mismo correo puede ser admin en un gimnasio y socio en otro. `app_metadata.must_change_password` se reserva para el primer ingreso.
- `profiles` no guarda correo. Los correos solo salen de `admin_gym_member_emails(gym_id)`, ejecutable por el admin de ese gimnasio.
- `profiles` y el resto de tablas incluyen `updated_at`, aunque el pedido listara solo `created_at` en algunos casos, para cumplir la regla general de marcas de tiempo.
- Las 6 rutinas de gimnasio y las 3 quedadas se siembran **por gimnasio**, para que las pruebas de aislamiento tengan datos en ambos tenants.
- Se agrego una membresia extra: `socio1.norte` tambien pertenece a Espacio Sur, para demostrar que un correo puede estar en varios gimnasios. Las pruebas de aislamiento usan `socio2.norte`, que solo pertenece a Norte.
- El catalogo global de ejercicios es legible por cualquier usuario con al menos una membresia activa. Sigue siendo de solo lectura.
- El admin no lee `workout_logs` ajenos. Usa `gym_workout_metrics(gym_id)`.
- El registro publico queda deshabilitado (`enable_signup: false`): el gimnasio registra al socio.
- Las semillas insertan `auth.users` y `auth.identities` solo en local. En un proyecto hospedado hay que crear usuarios con la API de administracion.
- Las contrasenas de prueba se documentan unicamente en `docs/DESARROLLO.md` y estan marcadas como no productivas.
- El CLI de Supabase se instala como dependencia local de npm (`npx supabase`), porque en esta maquina no habia Scoop ni el binario global.

## 2026-12-29 — Autenticacion y alta de socios

- `must_change_password` vive en `app_metadata`. El cliente no puede editar ese campo, asi que el cambio de contrasena se cierra con la Edge Function `complete-password-change`.
- El rol de navegacion se toma de la membresia del gimnasio activo, no de un unico valor global, porque un correo puede ser admin en un tenant y socio en otro.
- Si el correo ya existe, `admin-create-member` solo agrega la membresia y no toca la contrasena.
- Si un admin pide restablecer la clave de alguien con membresias en varios gimnasios, se envia el correo de recuperacion de Supabase en lugar de imponer una clave temporal.
- El selector de gimnasio recuerda `last_gym_id` en `shared_preferences`. Si solo hay una membresia activa, se entra directo.
- `/dev/design` sigue accesible sin sesion para revisar el sistema de diseno.
- El primer admin de un gimnasio nuevo se crea con `scripts/create_first_admin.mjs` y la service role, fuera de la app.
- Mientras `must_change_password` sea true, `has_app_access()` es falso y las politicas RLS niegan los datos de negocio. El cliente no puede saltarse el cambio de clave llamando a la API.
- La clave inicial minima exige 8 caracteres con letras y numeros. La clave definitiva sigue pidiendo 10 caracteres y una mezcla razonable.
- `complete-password-change` cambia la clave y baja `must_change_password` en un solo `updateUserById`. Si la clave nueva es invalida o igual a la actual, no toca el flag.
- El reset directo de un socio de un solo gimnasio cierra todas sus sesiones con `service_revoke_user_sessions`.
- El proyecto usa `supabase/config.jsonc` (no `config.toml`). `minimum_password_length` queda en 8 y `password_requirements` en `letters_digits`, el piso de Auth. La clave definitiva de 10 caracteres la exige la Edge Function.
- El rate limit de las Edge Functions vive hoy en memoria detras de la interfaz `RateLimiter`. **Pendiente antes de produccion:** cambiarlo por un contador persistente en la base de datos.

## 2026-12-30 — Rutinas del socio

- El nivel del socio se guarda en `profiles.training_level`. No cambia permisos: solo ordena primero las rutinas de ese nivel.
- Los objetivos del filtro son fuerza, hipertrofia, resistencia y perdida de grasa. Las semillas locales tambien usan otros objetivos; esas rutinas aparecen cuando el filtro de objetivo esta en todos.
- La lista se cachea en `shared_preferences` por `gym_id`. Si la red falla y hay cache, se muestra la ultima lista.
- "Empezar entrenamiento" crea un `workout_logs` con la rutina. El registro serie a serie queda para la seccion de entrenamientos.
- "Guardar como mi rutina" copia la rutina y sus ejercicios como rutina personal. La original no se modifica. La copia se puede editar.
- Los ejercicios tienen `video_url` y ahora tambien `image_url` opcional.
