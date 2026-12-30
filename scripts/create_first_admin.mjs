// Crea el primer admin de un gimnasio. SOLO desarrollo o un operador con service_role.
// Nunca pongas la service_role en la app Flutter.
//
// Uso:
//   $env:SUPABASE_URL="http://127.0.0.1:54321"
//   $env:SUPABASE_SERVICE_ROLE_KEY="..."
//   node scripts/create_first_admin.mjs --gym-name "Mi Gym" --gym-slug mi-gym --email admin@migym.test --name "Admin" --password "Temporal123!"

function arg(name) {
  const index = process.argv.indexOf(`--${name}`);
  return index >= 0 ? process.argv[index + 1] : undefined;
}

const url = process.env.SUPABASE_URL;
const serviceRole = process.env.SUPABASE_SERVICE_ROLE_KEY;
const gymName = arg('gym-name');
const gymSlug = arg('gym-slug');
const email = arg('email');
const displayName = arg('name') ?? 'Administrador';
const password = arg('password');

if (!url || !serviceRole || !gymName || !gymSlug || !email || !password) {
  console.error('Faltan SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY o argumentos.');
  process.exit(1);
}
if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) {
  console.error('El correo no tiene un formato valido.');
  process.exit(1);
}
if (password.length < 8 || !/[A-Za-z]/.test(password) || !/\d/.test(password)) {
  console.error('La contrasena inicial debe tener al menos 8 caracteres, con letras y numeros.');
  process.exit(1);
}

const headers = {
  apikey: serviceRole,
  Authorization: `Bearer ${serviceRole}`,
  'Content-Type': 'application/json',
};

const gymResponse = await fetch(`${url}/rest/v1/gyms`, {
  method: 'POST',
  headers: { ...headers, Prefer: 'return=representation' },
  body: JSON.stringify({ name: gymName, slug: gymSlug, is_active: true }),
});
const gyms = await gymResponse.json();
if (!gymResponse.ok) {
  console.error(gyms);
  process.exit(1);
}
const gymId = gyms[0].id;

const userResponse = await fetch(`${url}/auth/v1/admin/users`, {
  method: 'POST',
  headers,
  body: JSON.stringify({
    email,
    password,
    email_confirm: true,
    app_metadata: { must_change_password: true },
    user_metadata: { display_name: displayName },
  }),
});
const user = await userResponse.json();
if (!userResponse.ok) {
  console.error(user);
  process.exit(1);
}

const membershipResponse = await fetch(`${url}/rest/v1/memberships`, {
  method: 'POST',
  headers: { ...headers, Prefer: 'return=representation' },
  body: JSON.stringify({
    gym_id: gymId,
    user_id: user.id,
    role: 'admin',
    status: 'active',
    joined_at: new Date().toISOString(),
  }),
});
if (!membershipResponse.ok) {
  console.error(await membershipResponse.json());
  process.exit(1);
}

console.log(`Gimnasio ${gymSlug} creado. Admin ${email} debe cambiar la contrasena en el primer ingreso.`);
