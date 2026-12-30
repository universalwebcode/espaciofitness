-- Mientras app_metadata.must_change_password sea true, no hay acceso a datos de negocio.
-- El cambio de clave ocurre en la Edge Function complete-password-change, no en estas tablas.

create or replace function public.must_change_password()
returns boolean
language sql
stable
set search_path = public
as $$
  select coalesce(
    (auth.jwt() -> 'app_metadata' ->> 'must_change_password')::boolean,
    false
  );
$$;

create or replace function public.has_app_access()
returns boolean
language sql
stable
set search_path = public
as $$
  select auth.uid() is not null and not public.must_change_password();
$$;

revoke all on function public.must_change_password() from public;
revoke all on function public.has_app_access() from public;
grant execute on function public.must_change_password() to authenticated;
grant execute on function public.has_app_access() to authenticated;

alter policy gyms_select_member on public.gyms
  using (public.has_app_access() and (public.is_member_of(id) or public.is_admin_of(id)));
alter policy gyms_update_admin on public.gyms
  using (public.has_app_access() and public.is_admin_of(id))
  with check (public.has_app_access() and public.is_admin_of(id));

alter policy profiles_select_same_gym on public.profiles
  using (public.has_app_access() and (user_id = auth.uid() or public.shares_active_gym_with(user_id)));
alter policy profiles_insert_own on public.profiles
  with check (public.has_app_access() and user_id = auth.uid());
alter policy profiles_update_own on public.profiles
  using (public.has_app_access() and user_id = auth.uid())
  with check (public.has_app_access() and user_id = auth.uid());

alter policy memberships_select_own_or_admin on public.memberships
  using (public.has_app_access() and (user_id = auth.uid() or public.is_admin_of(gym_id)));
alter policy memberships_insert_admin on public.memberships
  with check (public.has_app_access() and public.is_admin_of(gym_id));
alter policy memberships_update_own_or_admin on public.memberships
  using (public.has_app_access() and (user_id = auth.uid() or public.is_admin_of(gym_id)))
  with check (public.has_app_access() and (user_id = auth.uid() or public.is_admin_of(gym_id)));
alter policy memberships_delete_admin on public.memberships
  using (public.has_app_access() and public.is_admin_of(gym_id));

alter policy zones_select_member on public.zones
  using (public.has_app_access() and public.is_member_of(gym_id));
alter policy zones_insert_admin on public.zones
  with check (public.has_app_access() and public.is_admin_of(gym_id));
alter policy zones_update_admin on public.zones
  using (public.has_app_access() and public.is_admin_of(gym_id))
  with check (public.has_app_access() and public.is_admin_of(gym_id));
alter policy zones_delete_admin on public.zones
  using (public.has_app_access() and public.is_admin_of(gym_id));

alter policy exercises_select_visible on public.exercises
  using (
    public.has_app_access()
    and exists (
      select 1
      from public.memberships m
      where m.user_id = auth.uid()
        and m.status = 'active'
    )
    and (
      (is_global = true and gym_id is null)
      or (gym_id is not null and public.is_member_of(gym_id))
    )
  );
alter policy exercises_insert_admin on public.exercises
  with check (
    public.has_app_access()
    and is_global = false
    and gym_id is not null
    and public.is_admin_of(gym_id)
  );
alter policy exercises_update_admin on public.exercises
  using (
    public.has_app_access()
    and is_global = false
    and gym_id is not null
    and public.is_admin_of(gym_id)
  )
  with check (
    public.has_app_access()
    and is_global = false
    and gym_id is not null
    and public.is_admin_of(gym_id)
  );
alter policy exercises_delete_admin on public.exercises
  using (
    public.has_app_access()
    and is_global = false
    and gym_id is not null
    and public.is_admin_of(gym_id)
  );

alter policy routines_select_visible on public.routines
  using (
    public.has_app_access()
    and (
      (is_gym_routine = false and owner_user_id = auth.uid())
      or (is_gym_routine = true and public.is_admin_of(gym_id))
      or (
        is_gym_routine = true
        and is_published = true
        and public.is_member_of(gym_id)
      )
    )
  );
alter policy routines_insert_owner_or_admin on public.routines
  with check (
    public.has_app_access()
    and (
      (
        is_gym_routine = false
        and owner_user_id = auth.uid()
        and public.is_member_of(gym_id)
      )
      or (
        is_gym_routine = true
        and public.is_admin_of(gym_id)
      )
    )
  );
alter policy routines_update_owner_or_admin on public.routines
  using (
    public.has_app_access()
    and (
      (is_gym_routine = false and owner_user_id = auth.uid() and public.is_member_of(gym_id))
      or (is_gym_routine = true and public.is_admin_of(gym_id))
    )
  )
  with check (
    public.has_app_access()
    and (
      (is_gym_routine = false and owner_user_id = auth.uid() and public.is_member_of(gym_id))
      or (is_gym_routine = true and public.is_admin_of(gym_id))
    )
  );
alter policy routines_delete_owner_or_admin on public.routines
  using (
    public.has_app_access()
    and (
      (is_gym_routine = false and owner_user_id = auth.uid() and public.is_member_of(gym_id))
      or (is_gym_routine = true and public.is_admin_of(gym_id))
    )
  );

alter policy routine_exercises_select on public.routine_exercises
  using (public.has_app_access() and public.can_read_routine(routine_id));
alter policy routine_exercises_insert on public.routine_exercises
  with check (public.has_app_access() and public.can_write_routine(routine_id));
alter policy routine_exercises_update on public.routine_exercises
  using (public.has_app_access() and public.can_write_routine(routine_id))
  with check (public.has_app_access() and public.can_write_routine(routine_id));
alter policy routine_exercises_delete on public.routine_exercises
  using (public.has_app_access() and public.can_write_routine(routine_id));

alter policy workout_logs_select_own on public.workout_logs
  using (public.has_app_access() and user_id = auth.uid() and public.is_member_of(gym_id));
alter policy workout_logs_insert_own on public.workout_logs
  with check (public.has_app_access() and user_id = auth.uid() and public.is_member_of(gym_id));
alter policy workout_logs_update_own on public.workout_logs
  using (public.has_app_access() and user_id = auth.uid() and public.is_member_of(gym_id))
  with check (public.has_app_access() and user_id = auth.uid() and public.is_member_of(gym_id));
alter policy workout_logs_delete_own on public.workout_logs
  using (public.has_app_access() and user_id = auth.uid() and public.is_member_of(gym_id));

alter policy workout_log_sets_select_own on public.workout_log_sets
  using (public.has_app_access() and public.owns_workout_log(workout_log_id));
alter policy workout_log_sets_insert_own on public.workout_log_sets
  with check (public.has_app_access() and public.owns_workout_log(workout_log_id));
alter policy workout_log_sets_update_own on public.workout_log_sets
  using (public.has_app_access() and public.owns_workout_log(workout_log_id))
  with check (public.has_app_access() and public.owns_workout_log(workout_log_id));
alter policy workout_log_sets_delete_own on public.workout_log_sets
  using (public.has_app_access() and public.owns_workout_log(workout_log_id));

alter policy meetups_select_member on public.meetups
  using (public.has_app_access() and public.is_member_of(gym_id));
alter policy meetups_insert_member on public.meetups
  with check (
    public.has_app_access()
    and public.is_member_of(gym_id)
    and creator_id = auth.uid()
  );
alter policy meetups_update_creator_or_admin on public.meetups
  using (
    public.has_app_access()
    and public.is_member_of(gym_id)
    and (creator_id = auth.uid() or public.is_admin_of(gym_id))
  )
  with check (
    public.has_app_access()
    and public.is_member_of(gym_id)
    and (creator_id = auth.uid() or public.is_admin_of(gym_id))
  );
alter policy meetups_delete_creator_or_admin on public.meetups
  using (
    public.has_app_access()
    and public.is_member_of(gym_id)
    and (creator_id = auth.uid() or public.is_admin_of(gym_id))
  );

alter policy meetup_participants_select_member on public.meetup_participants
  using (public.has_app_access() and public.is_member_of(public.meetup_gym_id(meetup_id)));
alter policy meetup_participants_insert_self on public.meetup_participants
  with check (
    public.has_app_access()
    and user_id = auth.uid()
    and public.is_member_of(public.meetup_gym_id(meetup_id))
  );
alter policy meetup_participants_delete_self_or_moderator on public.meetup_participants
  using (
    public.has_app_access()
    and (
      user_id = auth.uid()
      or exists (
        select 1
        from public.meetups m
        where m.id = meetup_id
          and (m.creator_id = auth.uid() or public.is_admin_of(m.gym_id))
      )
    )
  );

alter policy announcements_select_member on public.announcements
  using (public.has_app_access() and public.is_member_of(gym_id));
alter policy announcements_insert_admin on public.announcements
  with check (public.has_app_access() and public.is_admin_of(gym_id) and author_id = auth.uid());
alter policy announcements_update_admin on public.announcements
  using (public.has_app_access() and public.is_admin_of(gym_id))
  with check (public.has_app_access() and public.is_admin_of(gym_id));
alter policy announcements_delete_admin on public.announcements
  using (public.has_app_access() and public.is_admin_of(gym_id));

alter policy audit_log_select_admin on public.audit_log
  using (public.has_app_access() and public.is_admin_of(gym_id));
