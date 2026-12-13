# CommissionHub

CommissionHub is a Flutter campus marketplace for student gigs, client proposals, direct project chat, and post-project reviews. Supabase provides email/password authentication, PostgreSQL, row-level security, and Realtime.

## Supabase setup

1. Open the Supabase project already configured in `lib/main.dart`.
2. In **SQL Editor**, run [`supabase/schema.sql`](./supabase/schema.sql) once. It creates the profile, task, bid, conversation, message, review, and private identity tables, their access policies, and the Realtime publication entries.
3. In **Authentication → Providers**, enable Email and Phone. Supabase supports SMS delivery providers including Twilio, Vonage, and MessageBird (TextLocal is community-supported). A provider account and its credentials are required for real SMS:
   - Create an account with the provider and provision a sender/service that can deliver to your users' countries.
   - In Supabase **Authentication → Providers → Phone**, select that provider and enter its credentials directly in Supabase. Never put them in Flutter, this repository, or chat.
   - Set the SMS template to something like `Your CommissionHub verification code is {{ .Code }}`.
   - Check the provider's pricing, destination-country rules, and trial-account restrictions. Configure Supabase rate limits/CAPTCHA to prevent OTP abuse.
4. In **Authentication → URL Configuration → Redirect URLs**, allow:
   - `commissionhub://auth-callback`
   - `commissionhub://reset-password`
5. The SQL setup creates a private `commissionhub-id-documents` bucket with user-scoped policies. Student ID images upload only after authentication; never expose a Supabase `service_role` key in this app.

Email confirmation is compatible with the onboarding flow: the profile row is created by a database trigger, then the user returns to the app through the configured callback. SMS signup verifies a phone with a one-time code, and SMS sign-in is passwordless. Enter phone numbers in international format (for example, `+639171234567`). A reset email opens the in-app password update screen. For development, Supabase also supports fixed test phone numbers/codes; these do **not** send SMS and are not for production. See the [Supabase phone sign-in guide](https://supabase.com/docs/guides/auth/phone-login) and [test auth flows guide](https://supabase.com/docs/guides/auth/testing-auth-flows).

## Run

```shell
flutter pub get
flutter run
```

The configured project URL and publishable key are in `lib/main.dart`. For a different Supabase project, replace those values with that project's URL and publishable/anon key.

## Marketplace flows

- **Authentication:** email/password sign-up and sign-in, persisted Supabase sessions, email recovery, and password update.
- **SMS authentication:** phone signup and passwordless phone sign-in using Supabase SMS one-time codes.
- **Tasks:** tasks are stored in `commission_tasks` and streamed to authenticated clients. Search, category, and campus filters operate on current task data.
- **Proposals:** talent proposals are stored in `bids`; clients can accept or decline. Acceptance creates a task conversation through a database RPC.
- **Chat:** clients can start direct chats from talent cards; conversation messages are stored and streamed from `messages` using Supabase Realtime.
- **Reputation:** clients can mark an accepted project complete and submit a 1–5 star review. A database trigger maintains the talent's verified-project rating and review count.

Email addresses and student identity details are not part of the public profile query. The database stores identity details in `private_identity` with owner-only RLS.
