-- Nivel de entrenamiento del socio y medio visual opcional del ejercicio.

alter table public.profiles
  add column if not exists training_level public.routine_level;

comment on column public.profiles.training_level is
  'Nivel declarado por el socio. Ordena las rutinas del gimnasio; no cambia permisos.';

alter table public.exercises
  add column if not exists image_url text;

comment on column public.exercises.image_url is
  'Imagen opcional del ejercicio. El video sigue en video_url.';
