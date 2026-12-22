ZED GAMER HUB — LIVE SUPABASE CONNECTED WEB APPS

Included:
- user-app/: gamer-facing app (auth, profiles, feed/media, ratings, tournament registration, store catalogue, wallet view, withdrawal requests)
- admin-app/: separate admin console (role-gated, moderation, tournaments, catalogue, reports, withdrawal request review)
- database/production_policies_and_admin.sql: additional RLS/admin policies and security hardening

IMPORTANT CURRENT LIMITATIONS
1. These are real connected web apps, but not a fully launched payments business yet.
2. No payment gateway is integrated. Do not accept deposits or tournament fees through these screens. The store displays items but does not process checkout or deliver purchases.
3. Wallets are read-only to users. No client-side wallet credit/debit is implemented. Real wallet changes must be implemented in trusted server-side functions after verified provider webhooks and ledger checks.
4. Withdrawal review changes request status only; it does not transfer money.
5. Email confirmation may need to be enabled/configured in Supabase Auth.
6. The app uses the public Supabase publishable key in config.js. This is expected. Never expose a secret/service-role key or database password in browser files.
7. Configure Supabase Auth redirect URLs for the final HTTPS deployment domain.

DEPLOYMENT
- Deploy user-app/ and admin-app/ as two separate static sites on HTTPS hosting.
- Both apps point to the same Supabase project.
- Each directory is independently deployable. Do not place the admin app under a publicly browsable folder of the user app if you want separate site URLs; use separate hosting sites/subdomains.
- Add each deployed URL to Supabase Authentication > URL Configuration > Redirect URLs.

SETUP ORDER
A. In Supabase SQL Editor, run database/production_policies_and_admin.sql.
B. Open the normal app on a temporary HTTPS deployment and register your own account.
C. In Supabase SQL Editor, replace YOUR_EMAIL_HERE in the admin-role INSERT statement at the bottom of the SQL file with your exact signup email, uncomment the 3 lines, and run them. This grants the admin role to that account only.
D. Sign in to the admin app with the same account.
E. Test with a separate ordinary gamer account before inviting anyone.

SECURITY / OPERATIONS
- Never share database passwords, secret keys, service-role keys, or one-time login codes.
- The initial database SQL supplied earlier created the base schema. The additional SQL in this package adds admin policies and hardens game delivery URL visibility.
- Review Supabase RLS policy warnings before public launch. Add rate limiting, spam controls, content reporting workflows, backups, and privacy/terms pages before onboarding the public.
- The app is a connected first release foundation; production payment, prize payout, secure game delivery, tournament bracket/results, and admin audit logs still need server-side implementation and provider credentials.
