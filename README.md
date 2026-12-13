# CommissionHub

CommissionHub is a Flutter campus marketplace for student gigs, client proposals, direct project chat, and post-project reviews. Supabase provides email/password authentication, PostgreSQL, row-level security, and Realtime.

## Supabase setup

1. Open the Supabase project already configured in `lib/main.dart`.
2. In **SQL Editor**, run [`supabase/schema.sql`](./supabase/schema.sql). Re-run the full script after app updates; it is written to be repeatable. It creates the profile, task, bid, commission schedule, conversation, message, review, and private identity tables; image and private conversation-media storage buckets and access policies; and Realtime publication entries.
   - If the app reports that `profiles.skill_tags` or `public.messages` is missing, the SQL was not run against the same project URL configured in `lib/main.dart`. Run the full schema there; creating only the missing table/column will leave other features broken.
3. In **Authentication → Providers**, enable Email. Configure email confirmation and password-reset URLs in the Supabase dashboard.
4. In **Authentication → URL Configuration → Redirect URLs**, allow:
   - `commissionhub://auth-callback`
   - `commissionhub://reset-password`
5. The SQL setup creates a private `commissionhub-id-documents` bucket with user-scoped policies. Student ID images upload only after authentication; never expose a Supabase `service_role` key in this app.

Email confirmation is compatible with the onboarding flow: the profile row is created by a database trigger, then the user returns to the app through the configured callback. A reset email opens the in-app password update screen.

## Run

```shell
flutter pub get
flutter run
```

The configured project URL and publishable key are in `lib/main.dart`. For a different Supabase project, replace those values with that project's URL and publishable/anon key.

## Marketplace flows

- **Authentication:** email/password sign-up and sign-in, persisted Supabase sessions, email recovery, and password update.
- **Tasks:** tasks are stored in `commission_tasks` and streamed to authenticated clients. Search, category, and campus filters operate on current task data.
- **Proposals:** talent proposals are stored in `bids`; clients can accept or decline. Acceptance creates a task conversation through a database RPC.
- **Chat:** clients can start direct chats from talent cards; text and arbitrary file attachments are stored and streamed from `messages` using Supabase Realtime. Private media links are shared only with conversation participants.
- **Profiles and reputation:** users can open public profiles from talent cards, commission owners, proposals, and chats to review verification, skills, portfolio, ratings, and comments. Clients can end an accepted commission and rate the talent; a database trigger maintains the talent's verified-project rating and review count.
- **Local demo accounts:** use **Talent demo** or **Client demo** on the sign-in screen to explore sample profiles, tasks, bids, and chat without a Supabase account. Demo changes are in-memory only and do not sync to Supabase.

Email addresses and student identity details are not part of the public profile query. The database stores identity details in `private_identity` with owner-only RLS.
