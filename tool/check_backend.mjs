import { readFile } from 'node:fs/promises';

// Read-only connectivity check. Does not sign in, query business records, invoke
// mutating RPCs, run migrations, or print the public key.
const config = JSON.parse(await readFile(
  new URL('../assets/config/project.json', import.meta.url), 'utf8',
));
config.supabaseUrl = process.env.SUPABASE_URL || config.supabaseUrl;
config.publishableKey = process.env.SUPABASE_PUBLISHABLE_KEY || config.publishableKey;
if (!config.supabaseUrl || !config.publishableKey) {
  console.error('Set SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY in your local environment before running this check.');
  process.exit(1);
}
const tables = ['profiles', 'products', 'inventory_movements', 'sales',
  'sale_items', 'returns', 'deliveries', 'suppliers', 'categories', 'audit_logs'];
// limit=0 validates the relation without retrieving any business records.
for (const path of ['/auth/v1/settings', ...tables.map(
  (table) => `/rest/v1/${table}?select=id&limit=0`,
)]) {
  const response = await fetch(`${config.supabaseUrl}${path}`, {
    headers: { apikey: config.publishableKey },
    signal: AbortSignal.timeout(15000),
  });
  console.log(`${path}: HTTP ${response.status}`);
  if (path.startsWith('/rest/v1/') && [401, 403].includes(response.status)) {
    const body = await response.json();
    console.log('REST requires an authenticated account:', body.message ?? body.error ?? 'access restricted');
    continue;
  }
  if (!response.ok) {
    process.exitCode = 1;
    continue;
  }
  await response.arrayBuffer();
}
