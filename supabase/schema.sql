-- Run this once in Supabase Dashboard > SQL Editor.
-- Never put the Supabase service_role key in the Flutter app.

create extension if not exists pgcrypto;

insert into storage.buckets (id, name, public)
values
  ('avatars', 'avatars', true),
  ('portfolio', 'portfolio', true),
  ('commissions', 'commissions', true)
on conflict (id) do update set public = true;

drop policy if exists "Public can view CommissionHub images" on storage.objects;
create policy "Public can view CommissionHub images" on storage.objects
for select to public using (
  bucket_id in ('avatars', 'portfolio', 'commissions')
);

drop policy if exists "Users upload their CommissionHub images" on storage.objects;
create policy "Users upload their CommissionHub images" on storage.objects
for insert to authenticated with check (
  bucket_id in ('avatars', 'portfolio', 'commissions')
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Users update their CommissionHub images" on storage.objects;
create policy "Users update their CommissionHub images" on storage.objects
for update to authenticated using (
  bucket_id in ('avatars', 'portfolio', 'commissions')
  and (storage.foldername(name))[1] = auth.uid()::text
) with check (
  bucket_id in ('avatars', 'portfolio', 'commissions')
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Users delete their CommissionHub images" on storage.objects;
create policy "Users delete their CommissionHub images" on storage.objects
for delete to authenticated using (
  bucket_id in ('avatars', 'portfolio', 'commissions')
  and (storage.foldername(name))[1] = auth.uid()::text
);

insert into storage.buckets (id, name, public)
values ('messages', 'messages', false)
on conflict (id) do update set public = false;

insert into storage.buckets (id, name, public)
values ('commissionhub-id-documents', 'commissionhub-id-documents', false)
on conflict (id) do update set public = false;

drop policy if exists "Users upload own CommissionHub identity documents" on storage.objects;
create policy "Users upload own CommissionHub identity documents" on storage.objects
for insert to authenticated
with check (
  bucket_id = 'commissionhub-id-documents'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Users read own CommissionHub identity documents" on storage.objects;
create policy "Users read own CommissionHub identity documents" on storage.objects
for select to authenticated
using (
  bucket_id = 'commissionhub-id-documents'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "Users update own CommissionHub identity documents" on storage.objects;
create policy "Users update own CommissionHub identity documents" on storage.objects
for update to authenticated
using (
  bucket_id = 'commissionhub-id-documents'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'commissionhub-id-documents'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  age integer not null default 18,
  birthday text not null default '',
  role text not null default 'talent' check (role in ('talent', 'client')),
  avatar_url text not null default '',
  school_level text not null default '',
  school_name text not null default '',
  employment_status text not null default '',
  title text not null default '',
  bio text not null default '',
  rate_or_budget text not null default '',
  about_me_interests text[] not null default '{}',
  skill_tags text[] not null default '{}',
  portfolio_urls text[] not null default '{}',
  portfolio_captions text[] not null default '{}',
  is_verified boolean not null default false,
  rating numeric(3,2) not null default 0,
  reviews_count integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.profiles add column if not exists birthday text not null default '';
alter table public.profiles add column if not exists school_level text not null default '';
alter table public.profiles add column if not exists school_name text not null default '';
alter table public.profiles add column if not exists employment_status text not null default '';
alter table public.profiles add column if not exists title text not null default '';
alter table public.profiles add column if not exists bio text not null default '';
alter table public.profiles add column if not exists rate_or_budget text not null default '';
alter table public.profiles add column if not exists about_me_interests text[] not null default '{}';
alter table public.profiles add column if not exists skill_tags text[] not null default '{}';
alter table public.profiles add column if not exists portfolio_urls text[] not null default '{}';
alter table public.profiles add column if not exists portfolio_captions text[] not null default '{}';
alter table public.profiles add column if not exists is_verified boolean not null default false;
alter table public.profiles add column if not exists rating numeric(3,2) not null default 0;
alter table public.profiles add column if not exists reviews_count integer not null default 0;
alter table public.profiles add column if not exists created_at timestamptz not null default now();

create or replace function public.update_own_profile(p_profile_data jsonb)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'Sign in before saving a profile';
  end if;
  if p_profile_data is null or jsonb_typeof(p_profile_data) <> 'object' then
    raise exception 'Profile data must be a JSON object';
  end if;

  update public.profiles
  set full_name = coalesce(p_profile_data->>'full_name', full_name),
      avatar_url = coalesce(p_profile_data->>'avatar_url', avatar_url),
      school_level = coalesce(p_profile_data->>'school_level', school_level),
      school_name = coalesce(p_profile_data->>'school_name', school_name),
      employment_status = coalesce(p_profile_data->>'employment_status', employment_status),
      title = coalesce(p_profile_data->>'title', title),
      bio = coalesce(p_profile_data->>'bio', bio),
      rate_or_budget = coalesce(p_profile_data->>'rate_or_budget', rate_or_budget),
      about_me_interests = case
        when p_profile_data ? 'about_me_interests'
        then array(select jsonb_array_elements_text(p_profile_data->'about_me_interests'))
        else about_me_interests
      end,
      portfolio_urls = case
        when p_profile_data ? 'portfolio_urls'
        then array(select jsonb_array_elements_text(p_profile_data->'portfolio_urls'))
        else portfolio_urls
      end,
      portfolio_captions = case
        when p_profile_data ? 'portfolio_captions'
        then array(select jsonb_array_elements_text(p_profile_data->'portfolio_captions'))
        else portfolio_captions
      end
  where id = auth.uid();

  if not found then
    raise exception 'Profile not found for the signed-in user';
  end if;
end;
$$;

revoke all on function public.update_own_profile(jsonb) from public;
grant execute on function public.update_own_profile(jsonb) to authenticated;

create table if not exists public.commission_tasks (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  description text not null default '',
  category text not null,
  budget numeric(12,2) not null check (budget > 0),
  budget_type text not null default 'Fixed Rate (₱)',
  deadline date,
  cover_image_url text not null default '',
  location text not null default 'Remote',
  skill_tags text[] not null default '{}',
  client_name text not null,
  client_avatar text not null default '',
  campus_name text not null default 'Campus not specified',
  is_photo_verified boolean not null default false,
  is_campus_verified boolean not null default false,
  status text not null default 'open' check (status in ('open', 'in_progress', 'completed', 'cancelled')),
  created_at timestamptz not null default now()
);

create table if not exists public.private_identity (
  user_id uuid primary key references auth.users(id) on delete cascade,
  id_type text not null default '',
  id_number text not null default '',
  id_front_url text not null default '',
  id_back_url text not null default '',
  updated_at timestamptz not null default now()
);

create table if not exists public.bids (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.commission_tasks(id) on delete cascade,
  talent_id uuid not null references public.profiles(id) on delete cascade,
  proposal text not null,
  proposed_budget numeric(12,2) not null check (proposed_budget > 0),
  talent_name text not null,
  campus_name text not null default 'Campus not specified',
  status text not null default 'pending' check (status in ('pending', 'accepted', 'declined', 'completed')),
  created_at timestamptz not null default now(),
  unique (task_id, talent_id)
);

create table if not exists public.commission_schedules (
  id uuid primary key default gen_random_uuid(),
  bid_id uuid not null references public.bids(id) on delete cascade,
  task_id uuid not null references public.commission_tasks(id) on delete cascade,
  scheduled_by uuid not null references public.profiles(id) on delete cascade,
  scheduled_at timestamptz not null,
  duration_minutes integer not null check (duration_minutes between 15 and 480),
  created_at timestamptz not null default now()
);

create index if not exists commission_schedules_task_time_idx
  on public.commission_schedules(task_id, scheduled_at);

create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  task_id uuid references public.commission_tasks(id) on delete cascade,
  client_id uuid not null references public.profiles(id) on delete cascade,
  talent_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (task_id, talent_id)
);

alter table public.conversations
  add column if not exists client_hidden boolean not null default false;
alter table public.conversations
  add column if not exists talent_hidden boolean not null default false;

drop policy if exists "Conversation participants can upload message media" on storage.objects;
create policy "Conversation participants can upload message media" on storage.objects
for insert to authenticated with check (
  bucket_id = 'messages'
  and (storage.foldername(name))[2] = auth.uid()::text
  and exists (
    select 1
    from public.conversations c
    where c.id::text = (storage.foldername(name))[1]
      and (c.client_id = auth.uid() or c.talent_id = auth.uid())
  )
);

drop policy if exists "Conversation participants can read message media" on storage.objects;
create policy "Conversation participants can read message media" on storage.objects
for select to authenticated using (
  bucket_id = 'messages'
  and exists (
    select 1
    from public.conversations c
    where c.id::text = (storage.foldername(name))[1]
      and (c.client_id = auth.uid() or c.talent_id = auth.uid())
  )
);

drop policy if exists "Senders can remove their uploaded message media" on storage.objects;
create policy "Senders can remove their uploaded message media" on storage.objects
for delete to authenticated using (
  bucket_id = 'messages'
  and (storage.foldername(name))[2] = auth.uid()::text
  and exists (
    select 1
    from public.conversations c
    where c.id::text = (storage.foldername(name))[1]
      and (c.client_id = auth.uid() or c.talent_id = auth.uid())
  )
);

alter table public.conversations alter column task_id drop not null;
create unique index if not exists conversations_direct_pair_idx
  on public.conversations(client_id, talent_id) where task_id is null;

alter table public.bids add column if not exists conversation_id uuid references public.conversations(id) on delete set null;

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (length(trim(body)) > 0 and length(body) <= 5000),
  attachment_path text,
  attachment_name text,
  attachment_content_type text,
  attachment_size bigint,
  created_at timestamptz not null default now()
);

alter table public.messages add column if not exists attachment_path text;
alter table public.messages add column if not exists attachment_name text;
alter table public.messages add column if not exists attachment_content_type text;
alter table public.messages add column if not exists attachment_size bigint;

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.commission_tasks(id) on delete cascade,
  reviewer_id uuid not null references public.profiles(id) on delete cascade,
  reviewee_id uuid not null references public.profiles(id) on delete cascade,
  rating integer not null check (rating between 1 and 5),
  comment text not null default '',
  created_at timestamptz not null default now(),
  unique (task_id, reviewer_id)
);

alter table public.reviews add column if not exists comment text not null default '';
create unique index if not exists reviews_one_per_task_reviewer_idx
  on public.reviews(task_id, reviewer_id);

create index if not exists commission_tasks_status_created_idx on public.commission_tasks(status, created_at desc);
create index if not exists commission_tasks_campus_idx on public.commission_tasks(campus_name);
create index if not exists bids_task_created_idx on public.bids(task_id, created_at desc);
create unique index if not exists bids_one_active_talent_per_task_idx
  on public.bids(task_id) where status in ('accepted', 'completed');
create index if not exists messages_conversation_created_idx on public.messages(conversation_id, created_at);

create or replace function public.set_task_client_snapshot()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  select p.full_name, p.avatar_url, p.school_name, p.is_verified
  into new.client_name, new.client_avatar, new.campus_name, new.is_campus_verified
  from public.profiles p where p.id = new.client_id;
  new.is_photo_verified := new.is_campus_verified;
  return new;
end;
$$;

drop trigger if exists commission_task_client_snapshot on public.commission_tasks;
create trigger commission_task_client_snapshot
before insert on public.commission_tasks
for each row execute procedure public.set_task_client_snapshot();

create or replace function public.set_bid_talent_snapshot()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  select p.full_name, p.school_name
  into new.talent_name, new.campus_name
  from public.profiles p where p.id = new.talent_id;
  return new;
end;
$$;

drop trigger if exists commission_bid_talent_snapshot on public.bids;
create trigger commission_bid_talent_snapshot
before insert on public.bids
for each row execute procedure public.set_bid_talent_snapshot();

create or replace function public.create_profile_for_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  metadata jsonb := new.raw_user_meta_data;
begin
  insert into public.profiles (
    id, full_name, age, birthday, role, avatar_url, school_level, school_name,
    employment_status, title, bio, rate_or_budget, about_me_interests, skill_tags,
    portfolio_urls, portfolio_captions
  ) values (
    new.id, coalesce(metadata->>'full_name', ''),
    coalesce((metadata->>'age')::integer, 18), coalesce(metadata->>'birthday', ''),
    coalesce(metadata->>'role', 'talent'), coalesce(metadata->>'avatar_url', ''),
    coalesce(metadata->>'school_level', ''),
    coalesce(metadata->>'school_name', ''), coalesce(metadata->>'employment_status', ''),
    coalesce(metadata->>'title', ''), coalesce(metadata->>'bio', ''),
    coalesce(metadata->>'rate_or_budget', ''),
    coalesce(array(select jsonb_array_elements_text(metadata->'about_me_interests')), '{}'),
    coalesce(array(select jsonb_array_elements_text(metadata->'skill_tags')), '{}'),
    coalesce(array(select jsonb_array_elements_text(metadata->'portfolio_urls')), '{}'),
    coalesce(array(select jsonb_array_elements_text(metadata->'portfolio_captions')), '{}')
  ) on conflict (id) do nothing;
  insert into public.private_identity (user_id, id_type, id_number, id_front_url, id_back_url)
  values (
    new.id, coalesce(metadata->>'id_type', ''), coalesce(metadata->>'id_number', ''),
    coalesce(metadata->>'id_front_url', ''), coalesce(metadata->>'id_back_url', '')
  ) on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_commissionhub on auth.users;
create trigger on_auth_user_created_commissionhub
after insert on auth.users
for each row execute procedure public.create_profile_for_new_user();

create or replace function public.refresh_profile_rating()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.profiles
  set rating = (select round(avg(rating)::numeric, 2) from public.reviews where reviewee_id = new.reviewee_id),
      reviews_count = (select count(*) from public.reviews where reviewee_id = new.reviewee_id)
  where id = new.reviewee_id;
  return new;
end;
$$;

drop trigger if exists reviews_refresh_profile_rating on public.reviews;
create trigger reviews_refresh_profile_rating
after insert on public.reviews
for each row execute procedure public.refresh_profile_rating();

create or replace function public.has_accepted_commission_bid(p_task_id uuid, p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.bids b
    where b.task_id = p_task_id
      and b.talent_id = p_user_id
      and b.status in ('accepted', 'completed')
  );
$$;

create or replace function public.is_commission_task_client(p_task_id uuid, p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.commission_tasks t
    where t.id = p_task_id and t.client_id = p_user_id
  );
$$;

create or replace function public.is_open_commission_task(p_task_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.commission_tasks t
    where t.id = p_task_id and t.status = 'open'
  );
$$;

create or replace function public.can_review_completed_commission(
  p_task_id uuid, p_reviewer_id uuid, p_reviewee_id uuid
)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.bids b
    join public.commission_tasks t on t.id = b.task_id
    where b.task_id = p_task_id
      and b.status = 'completed'
      and (
        (b.talent_id = p_reviewer_id and t.client_id = p_reviewee_id)
        or (t.client_id = p_reviewer_id and b.talent_id = p_reviewee_id)
      )
  );
$$;

revoke all on function public.has_accepted_commission_bid(uuid, uuid) from public;
revoke all on function public.is_commission_task_client(uuid, uuid) from public;
revoke all on function public.is_open_commission_task(uuid) from public;
revoke all on function public.can_review_completed_commission(uuid, uuid, uuid) from public;
grant execute on function public.has_accepted_commission_bid(uuid, uuid) to authenticated;
grant execute on function public.is_commission_task_client(uuid, uuid) to authenticated;
grant execute on function public.is_open_commission_task(uuid) to authenticated;
grant execute on function public.can_review_completed_commission(uuid, uuid, uuid) to authenticated;

create or replace function public.accept_commission_bid(p_bid_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  selected_bid public.bids%rowtype;
  selected_client_id uuid;
  selected_conversation_id uuid;
begin
  select b.* into selected_bid
  from public.bids b where b.id = p_bid_id for update;
  select t.client_id into selected_client_id
  from public.commission_tasks t where t.id = selected_bid.task_id for update;

  if selected_bid.id is null or selected_client_id <> auth.uid() then
    raise exception 'Bid not found or you are not allowed to accept it';
  end if;
  if selected_bid.status not in ('pending', 'accepted') then
    raise exception 'This bid can no longer be accepted';
  end if;

  insert into public.conversations (task_id, client_id, talent_id)
  values (selected_bid.task_id, selected_client_id, selected_bid.talent_id)
  on conflict (task_id, talent_id) do update
    set client_id = excluded.client_id,
        client_hidden = false,
        talent_hidden = false
  returning id into selected_conversation_id;

  update public.bids
  set status = 'accepted', conversation_id = selected_conversation_id
  where id = p_bid_id;
  update public.commission_tasks set status = 'in_progress' where id = selected_bid.task_id;
  return selected_conversation_id;
end;
$$;

revoke all on function public.accept_commission_bid(uuid) from public;
grant execute on function public.accept_commission_bid(uuid) to authenticated;

create or replace function public.complete_commission_project(p_bid_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  selected_bid public.bids%rowtype;
  selected_client_id uuid;
begin
  select b.* into selected_bid
  from public.bids b where b.id = p_bid_id for update;
  select t.client_id into selected_client_id
  from public.commission_tasks t where t.id = selected_bid.task_id for update;

  if selected_bid.id is null or selected_client_id <> auth.uid() then
    raise exception 'Bid not found or you are not allowed to complete it';
  end if;
  if selected_bid.status not in ('accepted', 'completed') then
    raise exception 'Only an accepted project can be completed';
  end if;

  update public.bids set status = 'completed' where id = p_bid_id;
  update public.commission_tasks set status = 'completed' where id = selected_bid.task_id;
end;
$$;

revoke all on function public.complete_commission_project(uuid) from public;
grant execute on function public.complete_commission_project(uuid) to authenticated;

create or replace function public.create_direct_conversation(p_talent_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  selected_conversation_id uuid;
begin
  if auth.uid() is null or auth.uid() = p_talent_id then
    raise exception 'Sign in as a different user to start a conversation';
  end if;
  if not exists (select 1 from public.profiles p where p.id = p_talent_id and p.role = 'talent') then
    raise exception 'This campus talent was not found';
  end if;

  insert into public.conversations (client_id, talent_id)
  values (auth.uid(), p_talent_id)
  on conflict (client_id, talent_id) where task_id is null do update
    set client_hidden = false,
        talent_hidden = false
  returning id into selected_conversation_id;

  if selected_conversation_id is null then
    select c.id into selected_conversation_id
    from public.conversations c
    where c.client_id = auth.uid() and c.talent_id = p_talent_id and c.task_id is null;
  end if;
  return selected_conversation_id;
end;
$$;

revoke all on function public.create_direct_conversation(uuid) from public;
grant execute on function public.create_direct_conversation(uuid) to authenticated;

create or replace function public.hide_commission_conversation(
  p_conversation_id uuid
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  selected_conversation public.conversations%rowtype;
begin
  select * into selected_conversation
  from public.conversations
  where id = p_conversation_id
  for update;

  if selected_conversation.id is null then
    raise exception 'Conversation not found';
  elsif selected_conversation.client_id = auth.uid() then
    update public.conversations
      set client_hidden = true
      where id = p_conversation_id;
  elsif selected_conversation.talent_id = auth.uid() then
    update public.conversations
      set talent_hidden = true
      where id = p_conversation_id;
  else
    raise exception 'You are not allowed to remove this conversation';
  end if;
end;
$$;

revoke all on function public.hide_commission_conversation(uuid) from public;
grant execute on function public.hide_commission_conversation(uuid) to authenticated;

alter table public.profiles enable row level security;
alter table public.commission_tasks enable row level security;
alter table public.bids enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;
alter table public.reviews enable row level security;
alter table public.commission_schedules enable row level security;
alter table public.private_identity enable row level security;

revoke all on public.profiles, public.commission_tasks, public.bids,
  public.conversations, public.messages, public.reviews,
  public.commission_schedules, public.private_identity
  from public, anon, authenticated;

grant select (
  id, full_name, age, birthday, role, avatar_url, school_level, school_name,
  employment_status, title, bio, rate_or_budget, about_me_interests, skill_tags,
  portfolio_urls, portfolio_captions, is_verified, rating, reviews_count, created_at
) on public.profiles to authenticated;
grant insert (
  id, full_name, age, birthday, role, avatar_url, school_level, school_name,
  employment_status, title, bio, rate_or_budget, about_me_interests, skill_tags,
  portfolio_urls, portfolio_captions
) on public.profiles to authenticated;
revoke update (
  full_name, age, birthday, role, avatar_url, school_level, school_name,
  employment_status, title, bio, rate_or_budget, about_me_interests, skill_tags,
  portfolio_urls, portfolio_captions
) on public.profiles from authenticated;
grant select on public.commission_tasks to authenticated;
grant insert (
  client_id, title, description, category, budget, budget_type, deadline,
  cover_image_url, location, skill_tags
) on public.commission_tasks to authenticated;
grant update (status) on public.commission_tasks to authenticated;
grant select on public.bids to authenticated;
grant insert (task_id, talent_id, proposal, proposed_budget)
  on public.bids to authenticated;
grant update (status, conversation_id) on public.bids to authenticated;
grant select on public.conversations to authenticated;
grant select on public.messages to authenticated;
grant insert (
  conversation_id, sender_id, body, attachment_path, attachment_name,
  attachment_content_type, attachment_size
) on public.messages to authenticated;
grant select on public.reviews to authenticated;
grant insert (task_id, reviewer_id, reviewee_id, rating, comment) on public.reviews to authenticated;
grant select on public.commission_schedules to authenticated;
grant insert (bid_id, task_id, scheduled_by, scheduled_at, duration_minutes)
  on public.commission_schedules to authenticated;
grant delete on public.commission_schedules to authenticated;
grant select on public.private_identity to authenticated;
grant insert (user_id, id_type, id_number, id_front_url, id_back_url)
  on public.private_identity to authenticated;
grant update (id_type, id_number, id_front_url, id_back_url, updated_at)
  on public.private_identity to authenticated;

drop policy if exists "Authenticated users can view profiles" on public.profiles;
create policy "Authenticated users can view profiles" on public.profiles
for select to authenticated using (true);
drop policy if exists "Users can update their profile" on public.profiles;
create policy "Users can update their profile" on public.profiles
for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
drop policy if exists "Users can insert their profile" on public.profiles;
create policy "Users can insert their profile" on public.profiles
for insert to authenticated with check (id = auth.uid());

drop policy if exists "Users can view their private identity" on public.private_identity;
create policy "Users can view their private identity" on public.private_identity
for select to authenticated using (user_id = auth.uid());
drop policy if exists "Users can maintain their private identity" on public.private_identity;
create policy "Users can maintain their private identity" on public.private_identity
for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "Users can update their private identity" on public.private_identity;
create policy "Users can update their private identity" on public.private_identity
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists "Authenticated users can view open tasks" on public.commission_tasks;
create policy "Authenticated users can view open tasks" on public.commission_tasks
for select to authenticated using (
  status = 'open'
  or client_id = auth.uid()
  or public.has_accepted_commission_bid(id, auth.uid())
);
drop policy if exists "Clients can create tasks" on public.commission_tasks;
create policy "Clients can create tasks" on public.commission_tasks
for insert to authenticated with check (client_id = auth.uid());
drop policy if exists "Clients can update their tasks" on public.commission_tasks;
create policy "Clients can update their tasks" on public.commission_tasks
for update to authenticated using (client_id = auth.uid()) with check (client_id = auth.uid());

drop policy if exists "Participants can view bids" on public.bids;
create policy "Participants can view bids" on public.bids for select to authenticated
using (talent_id = auth.uid() or public.is_commission_task_client(task_id, auth.uid()));
drop policy if exists "Talents can submit bids" on public.bids;
create policy "Talents can submit bids" on public.bids for insert to authenticated
with check (talent_id = auth.uid() and public.is_open_commission_task(task_id));
drop policy if exists "Task clients can manage bids" on public.bids;
create policy "Task clients can manage bids" on public.bids for update to authenticated
using (public.is_commission_task_client(task_id, auth.uid()))
with check (public.is_commission_task_client(task_id, auth.uid()));

drop policy if exists "Conversation participants can view conversations" on public.conversations;
create policy "Conversation participants can view conversations" on public.conversations
for select to authenticated using (client_id = auth.uid() or talent_id = auth.uid());
drop policy if exists "Conversation participants can create conversations" on public.conversations;
drop policy if exists "Participants can view messages" on public.messages;
create policy "Participants can view messages" on public.messages for select to authenticated
using (exists (select 1 from public.conversations c where c.id = conversation_id
  and (c.client_id = auth.uid() or c.talent_id = auth.uid())));
drop policy if exists "Participants can send messages" on public.messages;
create policy "Participants can send messages" on public.messages for insert to authenticated
with check (sender_id = auth.uid() and exists (
  select 1 from public.conversations c where c.id = conversation_id
  and (c.client_id = auth.uid() or c.talent_id = auth.uid())
));

drop policy if exists "Authenticated users can view reviews" on public.reviews;
create policy "Authenticated users can view reviews" on public.reviews
for select to authenticated using (true);
drop policy if exists "Completed project participants can review" on public.reviews;
create policy "Completed project participants can review" on public.reviews
for insert to authenticated with check (
  reviewer_id = auth.uid()
  and reviewer_id <> reviewee_id
  and public.can_review_completed_commission(task_id, reviewer_id, reviewee_id)
);

drop policy if exists "Commission participants can view schedules" on public.commission_schedules;
create policy "Commission participants can view schedules" on public.commission_schedules
for select to authenticated using (
  exists (
    select 1
    from public.bids b
    join public.commission_tasks t on t.id = b.task_id
    where b.id = bid_id
      and b.task_id = commission_schedules.task_id
      and b.status in ('accepted', 'completed')
      and (b.talent_id = auth.uid() or t.client_id = auth.uid())
  )
);

drop policy if exists "Commission participants can schedule accepted work" on public.commission_schedules;
create policy "Commission participants can schedule accepted work" on public.commission_schedules
for insert to authenticated with check (
  scheduled_by = auth.uid()
  and exists (
    select 1
    from public.bids b
    join public.commission_tasks t on t.id = b.task_id
    where b.id = bid_id
      and b.task_id = commission_schedules.task_id
      and b.status = 'accepted'
      and (b.talent_id = auth.uid() or t.client_id = auth.uid())
  )
);

drop policy if exists "Schedulers can remove their schedules" on public.commission_schedules;
create policy "Schedulers can remove their schedules" on public.commission_schedules
for delete to authenticated using (scheduled_by = auth.uid());

do $$
declare
  table_name text;
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    foreach table_name in array array['profiles', 'commission_tasks', 'bids', 'conversations', 'messages', 'commission_schedules'] loop
      if not exists (
        select 1 from pg_publication_tables
        where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = table_name
      ) then
        execute format('alter publication supabase_realtime add table public.%I', table_name);
      end if;
    end loop;
  end if;
end;
$$;
