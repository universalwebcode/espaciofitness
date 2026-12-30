import {
  AuthError,
  createAdminClient,
  createAnonClient,
  createUserClient,
  requireUser,
} from '../_shared/clients.ts';
import { handleCors, jsonResponse } from '../_shared/cors.ts';
import { isReasonablePassword } from '../_shared/passwords.ts';
import { assertRateLimit } from '../_shared/rate_limit.ts';

type Payload = {
  new_password?: string;
  current_password?: string;
};

async function passwordMatchesCurrent(
  email: string,
  password: string,
): Promise<boolean> {
  const probe = createAnonClient();
  const { data, error } = await probe.auth.signInWithPassword({
    email,
    password,
  });
  return !error && data.session != null;
}

Deno.serve(async (req) => {
  const cors = handleCors(req);
  if (cors) return cors;
  if (req.method !== 'POST') {
    return jsonResponse({ error: 'Metodo no permitido' }, 405);
  }

  try {
    const caller = await requireUser(req);
    assertRateLimit(`password:${caller.id}`, 10, 10 * 60 * 1000);

    const body = (await req.json()) as Payload;
    const newPassword = body.new_password ?? '';
    const currentPassword = body.current_password ?? '';

    if (!isReasonablePassword(newPassword)) {
      return jsonResponse({
        error: 'Usa al menos 10 caracteres y mezcla letras, numeros o simbolos.',
      }, 400);
    }
    if (!caller.email) {
      return jsonResponse({ error: 'La cuenta no tiene correo.' }, 400);
    }
    if (currentPassword && currentPassword === newPassword) {
      return jsonResponse({ error: 'La nueva contrasena no puede ser igual a la inicial.' }, 400);
    }

    const admin = createAdminClient();
    const { data: authUser, error: userError } = await admin.auth.admin.getUserById(caller.id);
    if (userError || !authUser.user) {
      throw userError ?? new Error('Usuario no encontrado');
    }

    if (currentPassword) {
      const userClient = createUserClient(req);
      const { error: signInError } = await userClient.auth.signInWithPassword({
        email: caller.email,
        password: currentPassword,
      });
      if (signInError) {
        return jsonResponse({ error: 'La contrasena actual no es correcta.' }, 400);
      }
    }

    if (await passwordMatchesCurrent(caller.email, newPassword)) {
      return jsonResponse({
        error: 'La nueva contrasena no puede ser igual a la inicial.',
      }, 400);
    }

    const { error: updateError } = await admin.auth.admin.updateUserById(caller.id, {
      password: newPassword,
      app_metadata: {
        ...(authUser.user.app_metadata ?? {}),
        must_change_password: false,
      },
    });
    if (updateError) {
      throw updateError;
    }

    return jsonResponse({ ok: true });
  } catch (error) {
    const status = error instanceof AuthError
      ? error.status
      : (error as { status?: number }).status ?? 500;
    const message = error instanceof Error ? error.message : 'Error interno';
    if (status >= 500) {
      console.error('complete-password-change', message);
    }
    return jsonResponse(
      { error: status === 500 ? 'No se pudo guardar la contrasena' : message },
      status,
    );
  }
});
