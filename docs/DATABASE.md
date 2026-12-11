# Existing Supabase backend

`assets/config/project.json` is an empty connection template with no API key.
Enter the project URL and public publishable/anon key in the app's connection
screen on first launch. The native host rejects secret and service-role keys.
Keep real keys out of committed configuration and documentation.
User passwords are entered
into the original Supabase sign-in form; they are not embedded in the app.

## What the repository actually contains

The upstream repository includes three Edge Functions (`create-user`,
`update-user`, `delete-user`) and a migration protecting administrator product
edits. These have been copied to the root `supabase/` directory. It does **not**
include a base schema, database dump, existing records, all RLS policies, or the
definitions of its pre-existing inventory/checkout/return functions. Consequently
this project connects to the existing backend; it cannot reconstruct that
backend from GitHub alone.

The preserved client expects these existing tables:

| Table | Purpose |
| --- | --- |
| profiles | Auth user ID, username, active state, admin/employee role |
| products | SKU, name, stock quantity, selling price |
| inventory_movements | Product stock-in and stock-out history |
| sales | Sale number, customer, reference, subtotal, discount and total |
| sale_items | Historical product name, quantity, price, product and sale IDs |
| returns | Sale item, quantity, reason, status and review details |
| deliveries | Buyer, address, contact, order/sale reference and fulfillment |
| suppliers | Contact details and active state |
| categories | Category names |
| audit_logs | Actor, module, action, description and creation time |

It also calls the existing RPCs `record_stock_movement`, `complete_pos_sale`,
`process_pos_return`, `approve_pos_return`, and `admin_update_product_details`.
Their parameter contracts remain exactly as in upstream `web_app/src/main.ts`.
Checkout pricing, stock locking, return limits, and permission enforcement must
be implemented by those existing server functions and RLS, not trusted to UI
visibility alone.

## Verification and deployment

Run `node tool/check_backend.mjs` for a read-only check of public Auth and REST
availability. Table probes use `limit=0` and retrieve no business records. It
does not prove that authenticated roles, policies, RPCs, or
transactions are correctly deployed. Verify admin and cashier workflows against
staging with real accounts before a production release.

If the upstream product-details migration is not already installed, follow its
instructions and review it in staging before applying it to production. Do not
reset the existing database. No SQL has been applied automatically by this app
port. Edge Functions keep their upstream configuration and internal active-admin
checks; service-role credentials belong only in Supabase's server environment.

In Supabase Auth URL Configuration, allow the hosted recovery URL configured in
`assets/config/project.json`. The default is
`https://stock-logger.vercel.app/reset-password.html`. That site must use this
same Supabase project. A production database backup/schema export is needed if
you later want an independently reproducible backend.
