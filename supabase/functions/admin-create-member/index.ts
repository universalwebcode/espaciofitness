import { AuthError, createAdminClient, isAdminOfGym, requireUser } from '../_shared/clients.ts';
import { handleCors, jsonResponse } from '../_shared/cors.ts';
import {
  emailPattern,
  generateSecurePassword,
  isAcceptableInitialPassword,
} from '../_shared/passwords.ts';
import { assertRateLimit } from '../_shared/rate_limit.ts';

type Payload = {
  gym_id?: string;
  email?: string;
  display_name?: string;
  initial_password?: string;
};

Deno.serve(async (req) => {
  const cors = handleCors(req);
  if (cors) return cors;
  if (req.method !== 'POST') {
    return jsonResponse({ error: 'Metodo no permitido' }, 405);
  }

  try {
    const caller = await requireUser(req);
    assertRateLimit(`create:${caller.id}`, 20, 10 * 60 * 1000);

    const body = (await req.json()) as Payload;
    const gymId = body.gym_id?.trim() ?? '';
    const email = body.email?.trim().toLowerCase() ?? '';
    const displayName = body.display_name?.trim() ?? '';
    const providedPassword = body.initial_password?.trim() ?? '';

    if (!gymId || !email || !displayName) {
      return jsonResponse({ error: 'gym_id, email y display_name son obligatorios' }, 400);
    }
    if (!emailPattern.test(email)) {
      return jsonResponse({ error: 'El correo no tiene un formato valido' }, 400);
    }
    if (displayName.length < 1 || displayName.length > 80) {
      return jsonResponse({ error: 'El nombre visible no es valido' }, 400);
    }
    if (providedPassword && !isAcceptableInitialPassword(providedPassword)) {
      return jsonResponse({
        error: 'La contrasena inicial debe tener al menos 8 caracteres, con letras y numeros.',
      }, 400);
    }

    const admin = createAdminClient();
    if (!(await isAdminOfGym(admin, caller.id, gymId))) {
      return jsonResponse({ error: 'No autorizado' }, 403);
    }

    const { data: existingId, error: lookupError } = await admin.rpc(
      'service_user_id_by_email',
      { p_email: email },
    );
    if (lookupError) {
      throw lookupError;
    }

    if (existingId) {
      const { data: existingMembership } = await admin
        .from('memberships')
        .select('id')
        .eq('gym_id', gymId)
        .eq('user_id', existingId)
        .maybeSingle();

      if (existingMembership) {
        return jsonResponse({ error: 'Ese correo ya es socio de este gimnasio' }, 409);
      }

      const { error: membershipError } = await admin.from('memberships').insert({
        gym_id: gymId,
        user_id: existingId,
        role: 'member',
        status: 'active',
        joined_at: new Date().toISOString(),
      });
      if (membershipError) {
        throw membershipError;
      }

      await admin.from('audit_log').insert({
        gym_id: gymId,
        actor_id: caller.id,
        action: 'add_existing_member',
        target_type: 'membership',
        target_id: existingId,
        metadata: { email_domain: email.split('@')[1] ?? null },
      });

      return jsonResponse({
        user_id: existingId,
        email,
        already_existed: true,
        initial_password: null,
        message: 'El usuario ya existia. Se agrego a este gimnasio sin cambiar su contrasena.',
      });
    }

    const initialPassword = providedPassword || generateSecurePassword();
    const { data: created, error: createError } = await admin.auth.admin.createUser({
      email,
      password: initialPassword,
      email_confirm: true,
      app_metadata: { must_change_password: true },
      user_metadata: { display_name: displayName },
    });
    if (createError || !created.user) {
      throw createError ?? new Error('No se pudo crear el usuario');
    }

    await admin
      .from('profiles')
      .update({ display_name: displayName })
      .eq('user_id', created.user.id);

    const { error: membershipError } = await admin.from('memberships').insert({
      gym_id: gymId,
      user_id: created.user.id,
      role: 'member',
      status: 'active',
      joined_at: new Date().toISOString(),
    });
    if (membershipError) {
      throw membershipError;
    }

    await admin.from('audit_log').insert({
      gym_id: gymId,
      actor_id: caller.id,
      action: 'create_member',
      target_type: 'membership',
      target_id: created.user.id,
      metadata: { email_domain: email.split('@')[1] ?? null },
    });

    return jsonResponse({
      user_id: created.user.id,
      email,
      already_existed: false,
      initial_password: initialPassword,
      message: 'Socio creado. Entrega la contrasena inicial una sola vez.',
    });
  } catch (error) {
    const status = error instanceof AuthError
      ? error.status
      : (error as { status?: number }).status ?? 500;
    const message = error instanceof Error ? error.message : 'Error interno';
    if (status >= 500) {
      console.error('admin-create-member', message);
    }
    return jsonResponse({ error: status === 500 ? 'No se pudo crear el socio' : message }, status);
  }
});
