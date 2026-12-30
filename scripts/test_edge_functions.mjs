// Pruebas locales de Edge Functions. No usar en produccion.
// Requiere: npx supabase start && npx supabase functions serve

const supabaseUrl = process.env.SUPABASE_URL ?? 'http://127.0.0.1:54321';
const anonKey = process.env.SUPABASE_ANON_KEY;
const serviceRole = process.env.SUPABASE_SERVICE_ROLE_KEY;
const mailpitUrl = process.env.MAILPIT_URL ?? 'http://127.0.0.1:54324';
const password = 'DevOnly-NuncaProduccion!';

if (!anonKey) {
  console.error('Define SUPABASE_ANON_KEY con la anon key local.');
  process.exit(1);
}

async function signIn(email, userPassword = password) {
  const response = await fetch(`${supabaseUrl}/auth/v1/token?grant_type=password`, {
    method: 'POST',
    headers: {
      apikey: anonKey,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ email, password: userPassword }),
  });
  const data = await response.json();
  return { ok: response.ok, data };
}

async function invoke(token, name, body) {
  const response = await fetch(`${supabaseUrl}/functions/v1/${name}`, {
    method: 'POST',
    headers: {
      apikey: anonKey,
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify(body),
  });
  const data = await response.json().catch(() => ({}));
  return { status: response.status, data };
}

async function rest(token, path) {
  const response = await fetch(`${supabaseUrl}/rest/v1/${path}`, {
    headers: {
      apikey: anonKey,
      Authorization: `Bearer ${token}`,
    },
  });
  const data = await response.json().catch(() => ({}));
  return { status: response.status, data };
}

async function getUser(token) {
  const response = await fetch(`${supabaseUrl}/auth/v1/user`, {
    headers: {
      apikey: anonKey,
      Authorization: `Bearer ${token}`,
    },
  });
  const data = await response.json().catch(() => ({}));
  return { ok: response.ok, status: response.status, data };
}

async function refreshSession(refreshToken) {
  const response = await fetch(`${supabaseUrl}/auth/v1/token?grant_type=refresh_token`, {
    method: 'POST',
    headers: {
      apikey: anonKey,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ refresh_token: refreshToken }),
  });
  const data = await response.json().catch(() => ({}));
  return { ok: response.ok, status: response.status, data };
}

function assert(condition, message) {
  if (!condition) {
    throw new Error(message);
  }
  console.log(`OK  ${message}`);
}

const gymA = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1';
const gymB = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb1';
const stamp = Date.now();
const newEmail = `nuevo.${stamp}@espaciofitness.test`;

const adminALogin = await signIn('admin.norte@espaciofitness.test');
const adminBLogin = await signIn('admin.sur@espaciofitness.test');
const memberALogin = await signIn('socio2.norte@espaciofitness.test');
assert(adminALogin.ok && adminBLogin.ok && memberALogin.ok, 'las cuentas semilla inician sesion');

const adminA = adminALogin.data.access_token;
const adminB = adminBLogin.data.access_token;
const memberA = memberALogin.data.access_token;

const badEmail = await invoke(adminA, 'admin-create-member', {
  gym_id: gymA,
  email: 'correo-invalido',
  display_name: 'Nadie',
});
assert(badEmail.status === 400, 'admin-create-member rechaza un correo con formato invalido');

const weakPassword = await invoke(adminA, 'admin-create-member', {
  gym_id: gymA,
  email: `debil.${stamp}@espaciofitness.test`,
  display_name: 'Debil',
  initial_password: '12345678',
});
assert(weakPassword.status === 400, 'admin-create-member rechaza una clave inicial debil');

const created = await invoke(adminA, 'admin-create-member', {
  gym_id: gymA,
  email: newEmail,
  display_name: 'Socio Nuevo',
  initial_password: 'Inicial123!',
});
assert(created.status === 200, 'admin-create-member crea un socio nuevo');
assert(created.data.already_existed === false, 'el alta nueva no marca already_existed');
assert(created.data.initial_password === 'Inicial123!', 'la clave inicial se devuelve una sola vez');

const newLogin = await signIn(newEmail, 'Inicial123!');
assert(newLogin.ok, 'el socio nuevo entra con la clave inicial');
assert(
  newLogin.data.user?.app_metadata?.must_change_password === true,
  'el usuario nuevo tiene must_change_password = true',
);

const gatedRoutines = await rest(newLogin.data.access_token, 'routines?select=id');
assert(
  Array.isArray(gatedRoutines.data) && gatedRoutines.data.length === 0,
  'con la clave inicial la API no devuelve rutinas',
);
const gatedMeetups = await rest(newLogin.data.access_token, 'meetups?select=id');
assert(
  Array.isArray(gatedMeetups.data) && gatedMeetups.data.length === 0,
  'con la clave inicial la API no devuelve quedadas',
);
const gatedLogs = await rest(newLogin.data.access_token, 'workout_logs?select=id');
assert(
  Array.isArray(gatedLogs.data) && gatedLogs.data.length === 0,
  'con la clave inicial la API no devuelve entrenamientos',
);

const existingEmail = 'socio2.sur@espaciofitness.test';
const before = await signIn(existingEmail);
assert(before.ok, 'el socio de Sur entra antes de ser agregado a Norte');

const added = await invoke(adminA, 'admin-create-member', {
  gym_id: gymA,
  email: existingEmail,
  display_name: 'Javier Sur',
});
assert(added.status === 200, 'admin-create-member agrega un correo existente');
assert(added.data.already_existed === true, 'avisa que el usuario ya existia');
assert(added.data.initial_password == null, 'no devuelve ni cambia la contrasena existente');

const after = await signIn(existingEmail);
assert(after.ok, 'el correo existente conserva su contrasena');

const memberDenied = await invoke(memberA, 'admin-create-member', {
  gym_id: gymA,
  email: `otro.${stamp}@espaciofitness.test`,
  display_name: 'No deberia',
});
assert(memberDenied.status === 403, 'un socio no puede crear miembros');

const otherAdmin = await invoke(adminB, 'admin-create-member', {
  gym_id: gymA,
  email: `cruzado.${stamp}@espaciofitness.test`,
  display_name: 'No deberia',
});
assert(otherAdmin.status === 403, 'un admin de Sur no puede crear socios en Norte');

const crossGymCreate = await invoke(adminA, 'admin-create-member', {
  gym_id: gymB,
  email: `norte-en-sur.${stamp}@espaciofitness.test`,
  display_name: 'No deberia',
});
assert(crossGymCreate.status === 403, 'un admin de Norte no puede agregar membresias en Sur');

const surOnlyMemberId = 'b0000000-0000-4000-8000-000000000004';
const crossReset = await invoke(adminA, 'admin-reset-member-password', {
  gym_id: gymB,
  user_id: surOnlyMemberId,
});
assert(crossReset.status === 403, 'un admin de Norte no puede resetear claves usando el gym_id de Sur');

const resetForeignUser = await invoke(adminA, 'admin-reset-member-password', {
  gym_id: gymA,
  user_id: surOnlyMemberId,
});
assert(resetForeignUser.status === 404, `un admin de Norte no puede resetear a un usuario que no es de Norte (status ${resetForeignUser.status})`);

const memberReset = await invoke(memberA, 'admin-reset-member-password', {
  gym_id: gymA,
  user_id: 'a0000000-0000-4000-8000-000000000004',
});
assert(memberReset.status === 403, 'un socio no puede resetear claves');

const onlyNorteUser = created.data.user_id;
const resetSingle = await invoke(adminA, 'admin-reset-member-password', {
  gym_id: gymA,
  user_id: onlyNorteUser,
});
assert(resetSingle.status === 200, 'admin-reset-member-password resetea a un socio de un solo gimnasio');
assert(resetSingle.data.reset_via === 'temporary_password', 'el reseteo de un solo gimnasio entrega clave temporal');
assert(typeof resetSingle.data.initial_password === 'string', 'la clave temporal se devuelve una sola vez');

const oldAfterReset = await signIn(newEmail, 'Inicial123!');
assert(!oldAfterReset.ok, 'despues del reset la clave anterior deja de funcionar');

const tempLogin = await signIn(newEmail, resetSingle.data.initial_password);
assert(tempLogin.ok, 'la clave temporal permite entrar');
assert(
  tempLogin.data.user?.app_metadata?.must_change_password === true,
  'el reset marca must_change_password = true',
);

const sessionBeforeSecondReset = {
  access: tempLogin.data.access_token,
  refresh: tempLogin.data.refresh_token,
};
const resetAgain = await invoke(adminA, 'admin-reset-member-password', {
  gym_id: gymA,
  user_id: onlyNorteUser,
});
assert(resetAgain.status === 200, 'un segundo reset directo responde OK');
assert(typeof resetAgain.data.initial_password === 'string', 'el segundo reset entrega otra clave temporal');

const revokedUser = await getUser(sessionBeforeSecondReset.access);
assert(!revokedUser.ok, 'el reset directo cierra la sesion activa del usuario');
const revokedRefresh = await refreshSession(sessionBeforeSecondReset.refresh);
assert(!revokedRefresh.ok, 'el reset directo invalida el refresh token anterior');

const oldTempLogin = await signIn(newEmail, resetSingle.data.initial_password);
assert(!oldTempLogin.ok, 'la clave temporal anterior deja de funcionar tras el segundo reset');

const currentTempLogin = await signIn(newEmail, resetAgain.data.initial_password);
assert(currentTempLogin.ok, 'la clave temporal nueva permite entrar');
assert(
  currentTempLogin.data.user?.app_metadata?.must_change_password === true,
  'el segundo reset mantiene must_change_password = true',
);

const multiGymReset = await invoke(adminA, 'admin-reset-member-password', {
  gym_id: gymA,
  user_id: 'a0000000-0000-4000-8000-000000000002',
});
assert(multiGymReset.status === 200, 'el reset de un usuario multi-gimnasio responde OK');
assert(multiGymReset.data.reset_via === 'email', 'si pertenece a varios gimnasios se envia correo');
assert(multiGymReset.data.initial_password == null, 'el reset multi-gimnasio no cambia la clave directamente');

const stillOldPassword = await signIn('socio1.norte@espaciofitness.test');
assert(stillOldPassword.ok, 'el usuario multi-gimnasio conserva su contrasena actual');

const mailResponse = await fetch(`${mailpitUrl}/api/v1/messages`);
const mailData = await mailResponse.json();
const messages = mailData.messages ?? mailData ?? [];
const recoveryMail = Array.isArray(messages)
  ? messages.some((item) =>
    JSON.stringify(item).toLowerCase().includes('socio1.norte@espaciofitness.test'),
  )
  : false;
assert(recoveryMail, 'Mailpit recibio el correo de recuperacion del usuario multi-gimnasio');

const invalidChange = await invoke(currentTempLogin.data.access_token, 'complete-password-change', {
  new_password: 'corta',
});
assert(invalidChange.status === 400, 'complete-password-change rechaza una clave invalida');

const samePasswordChange = await invoke(currentTempLogin.data.access_token, 'complete-password-change', {
  new_password: resetAgain.data.initial_password,
});
assert(samePasswordChange.status === 400, 'complete-password-change rechaza repetir la clave inicial');

const afterInvalid = await signIn(newEmail, resetAgain.data.initial_password);
assert(afterInvalid.ok, 'tras un cambio invalido la clave temporal sigue vigente');
assert(
  afterInvalid.data.user?.app_metadata?.must_change_password === true,
  'una clave invalida no quita must_change_password',
);

const changed = await invoke(afterInvalid.data.access_token, 'complete-password-change', {
  new_password: 'ClaveNueva99',
  current_password: resetAgain.data.initial_password,
});
assert(changed.status === 200, 'complete-password-change guarda la clave nueva en el servidor');

const staleTokenRoutines = await rest(afterInvalid.data.access_token, 'routines?select=id');
assert(
  Array.isArray(staleTokenRoutines.data) && staleTokenRoutines.data.length === 0,
  'el token viejo sigue bloqueado hasta refrescar app_metadata',
);

const oldLogin = await signIn(newEmail, resetAgain.data.initial_password);
assert(!oldLogin.ok, 'la clave inicial/temporal deja de funcionar despues del cambio');

const freshLogin = await signIn(newEmail, 'ClaveNueva99');
assert(freshLogin.ok, 'la clave nueva funciona');
assert(
  freshLogin.data.user?.app_metadata?.must_change_password === false,
  'el token nuevo ya no exige cambiar la contrasena',
);

const openRoutines = await rest(freshLogin.data.access_token, 'routines?select=id');
assert(
  Array.isArray(openRoutines.data) && openRoutines.data.length > 0,
  'despues de cambiar la clave y renovar el token ya se leen rutinas',
);

if (serviceRole) {
  const auditResponse = await fetch(
    `${supabaseUrl}/rest/v1/audit_log?select=action,metadata&order=created_at.desc&limit=30`,
    {
      headers: {
        apikey: serviceRole,
        Authorization: `Bearer ${serviceRole}`,
      },
    },
  );
  const auditRows = await auditResponse.json();
  const auditText = JSON.stringify(auditRows);
  assert(!auditText.includes('Inicial123!'), 'audit_log no contiene la clave inicial');
  assert(
    !auditText.includes(resetSingle.data.initial_password),
    'audit_log no contiene la clave temporal',
  );
  assert(
    !auditText.includes(resetAgain.data.initial_password),
    'audit_log no contiene la segunda clave temporal',
  );
}

let limited = null;
for (let attempt = 1; attempt <= 25; attempt += 1) {
  limited = await invoke(adminA, 'admin-create-member', {
    gym_id: gymA,
    email: 'sin-arroba',
    display_name: 'Limite',
  });
  if (limited.status === 429) {
    break;
  }
}
assert(limited?.status === 429, 'admin-create-member limita intentos repetidos');

console.log('Pruebas de Edge Functions: OK');
