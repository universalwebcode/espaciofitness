import { AuthError, createAdminClient, isAdminOfGym, requireUser } from '../_shared/clients.ts';
import { handleCors, jsonResponse } from '../_shared/cors.ts';
import { generateSecurePassword } from '../_shared/passwords.ts';
import { assertRateLimit } from '../_shared/rate_limit.ts';

type Payload = {
  gym_id?: string;
  user_id?: string;
};

Deno.serve(async (req) => {
  const cors = handleCors(req);
  if (cors) return cors;
  if (req.method !== 'POST') {
    return jsonResponse({ error: 'Metodo no permitido' }, 405);
  }

  try {
    const caller = await requireUser(req);
    assertRateLimit(`reset:${caller.id}`, 20, 10 * 60 * 1000);

    const body = (await req.json()) as Payload;
    const gymId = body.gym_id?.trim() ?? '';
    const userId = body.user_id?.trim() ?? '';
    if (!gymId || !userId) {
      return jsonResponse({ error: 'gym_id y user_id son obligatorios' }, 400);
    }

    const admin = createAdminClient();
    if (!(await isAdminOfGym(admin, caller.id, gymId))) {
      return jsonResponse({ error: 'No autorizado' }, 403);
    }

    const { data: membership } = await admin
      .from('memberships')
      .select('id, role')
      .eq('gym_id', gymId)
      .eq('user_id', userId)
      .maybeSingle();
    if (!membership) {
      return jsonResponse({ error: 'Ese usuario no pertenece a este gimnasio' }, 404);
    }

    const { data: authUser, error: userError } = await admin.auth.admin.getUserById(userId);
    if (userError || !authUser.user?.email) {
      return jsonResponse({ error: 'No se encontro el usuario' }, 404);
    }

    const { count, error: countError } = await admin
      .from('memberships')
      .select('id', { count: 'exact', head: true })
      .eq('user_id', userId)
      .eq('status', 'active');
    if (countError) {
      throw countError;
    }

    const belongsToManyGyms = (count ?? 0) > 1;
    const currentMeta = authUser.user.app_metadata ?? {};

    if (belongsToManyGyms) {
      const redirectTo = Deno.env.get('PASSWORD_RESET_REDIRECT') ?? 'http://127.0.0.1:3000';
      const { error: mailError } = await admin.auth.resetPasswordForEmail(
        authUser.user.email,
        { redirectTo },
      );
      if (mailError) {
        throw mailError;
      }

      await admin.auth.admin.updateUserById(userId, {
        app_metadata: { ...currentMeta, must_change_password: true },
      });

      await admin.from('audit_log').insert({
        gym_id: gymId,
        actor_id: caller.id,
        action: 'send_password_reset',
        target_type: 'user',
        target_id: userId,
        metadata: { reason: 'multi_gym' },
      });

      return jsonResponse({
        reset_via: 'email',
        initial_password: null,
        message:
          'El usuario pertenece a varios gimnasios. Se envio un correo de restablecimiento y debera crear una contrasena nueva.',
      });
    }

    const initialPassword = generateSecurePassword();
    const { error: updateError } = await admin.auth.admin.updateUserById(userId, {
      password: initialPassword,
      app_metadata: { ...currentMeta, must_change_password: true },
    });
    if (updateError) {
      throw updateError;
    }

    const { error: revokeError } = await admin.rpc('service_revoke_user_sessions', {
      p_user_id: userId,
    });
    if (revokeError) {
      throw revokeError;
    }

    await admin.from('audit_log').insert({
      gym_id: gymId,
      actor_id: caller.id,
      action: 'reset_member_password',
      target_type: 'user',
      target_id: userId,
      metadata: {},
    });

    return jsonResponse({
      reset_via: 'temporary_password',
      initial_password: initialPassword,
      message: 'Contrasena temporal generada. Entregala una sola vez.',
    });
  } catch (error) {
    const status = error instanceof AuthError
      ? error.status
      : (error as { status?: number }).status ?? 500;
    const message = error instanceof Error ? error.message : 'Error interno';
    if (status >= 500) {
      console.error('admin-reset-member-password', message);
    }
    return jsonResponse(
      { error: status === 500 ? 'No se pudo restablecer la contrasena' : message },
      status,
    );
  }
});
