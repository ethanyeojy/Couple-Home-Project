# Couple Home

A private pixel home for two. Everything is encrypted in the browser with your passkeys.

## Share one world across phone and laptop (one-time setup, ~5 minutes)

1. Make a free project at https://supabase.com (any name, any region).
2. Open **SQL Editor → New query**, paste the whole of `server/setup.sql`, press **Run**.
3. Open **Project Settings → API** and copy the **Project URL** and the **anon public** key.
4. On each device, open the site, type your **couple name**, and paste the URL and key in
   "Shared-world connection" (or put them in `config.js` so nobody has to type them).
5. First device: finish the set-up form. Every other device: type the same couple name, then
   your own passkey. You both land in the same house; changes appear within a few seconds.

What the server can see: only encrypted blobs. Pick a couple name that only you two would guess.
