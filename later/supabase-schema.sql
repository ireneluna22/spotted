-- Outfit Finder database. Paste this whole file into Supabase > SQL Editor > New query > Run.
-- Safe to run once on a fresh project.

-- ============ Tables ============

create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  username text unique not null check (username ~ '^[a-z0-9_]{3,30}$'),
  display_name text,
  bio text,
  created_at timestamptz not null default now()
);

create table public.albums (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles on delete cascade,
  name text not null check (char_length(name) between 1 and 80),
  is_public boolean not null default true,
  created_at timestamptz not null default now()
);

-- A "find" is one saved photo you want to identify
create table public.finds (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles on delete cascade,
  album_id uuid references public.albums on delete set null,
  image_url text not null,
  image_path text,                 -- path in the "finds" storage bucket, if uploaded
  caption text,
  status text not null default 'searching'
    check (status in ('searching', 'found', 'not_found', 'no_key', 'error')),
  is_public boolean not null default true,
  created_at timestamptz not null default now()
);

-- Where the photo search says the item is listed
create table public.matches (
  id uuid primary key default gen_random_uuid(),
  find_id uuid not null references public.finds on delete cascade,
  title text,
  link text not null,
  source text,
  price_text text,
  price_value numeric,
  thumbnail text,
  position int,
  created_at timestamptz not null default now()
);

-- Community answers: "this is Zara, AW24 collection"
create table public.comments (
  id uuid primary key default gen_random_uuid(),
  find_id uuid not null references public.finds on delete cascade,
  user_id uuid not null references public.profiles on delete cascade,
  body text not null check (char_length(body) between 1 and 1000),
  link text,
  created_at timestamptz not null default now()
);

-- "Tell me when this shows up on eBay / Vinted / Google Shopping"
create table public.watches (
  id uuid primary key default gen_random_uuid(),
  find_id uuid not null references public.finds on delete cascade,
  user_id uuid not null references public.profiles on delete cascade,
  query text not null check (char_length(query) between 2 and 200),
  sources text[] not null default '{ebay,vinted,shopping}',
  max_price numeric,
  active boolean not null default true,
  last_checked_at timestamptz,
  created_at timestamptz not null default now()
);

-- Listings a watch has already seen, so you only get alerted about new ones
create table public.watch_seen (
  watch_id uuid not null references public.watches on delete cascade,
  key text not null,
  created_at timestamptz not null default now(),
  primary key (watch_id, key)
);

create table public.alerts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles on delete cascade,
  watch_id uuid references public.watches on delete cascade,
  find_id uuid references public.finds on delete cascade,
  title text,
  link text not null,
  source text,
  price_text text,
  thumbnail text,
  read boolean not null default false,
  created_at timestamptz not null default now()
);

create index on public.finds (user_id, created_at desc);
create index on public.finds (album_id);
create index on public.finds (created_at desc) where is_public;
create index on public.matches (find_id);
create index on public.comments (find_id, created_at);
create index on public.watches (active);
create index on public.alerts (user_id, read, created_at desc);

-- ============ New user -> profile ============

create function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, username)
  values (new.id, 'user_' || substr(replace(new.id::text, '-', ''), 1, 8));
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ============ Row level security ============

alter table public.profiles enable row level security;
alter table public.albums enable row level security;
alter table public.finds enable row level security;
alter table public.matches enable row level security;
alter table public.comments enable row level security;
alter table public.watches enable row level security;
alter table public.watch_seen enable row level security;
alter table public.alerts enable row level security;

-- profiles: everyone can see, you edit your own
create policy "profiles readable" on public.profiles for select using (true);
create policy "edit own profile" on public.profiles for update using (auth.uid() = id);

-- albums
create policy "see public or own albums" on public.albums for select
  using (is_public or auth.uid() = user_id);
create policy "manage own albums" on public.albums for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- finds
create policy "see public or own finds" on public.finds for select
  using (is_public or auth.uid() = user_id);
create policy "manage own finds" on public.finds for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- matches follow their find
create policy "see matches of visible finds" on public.matches for select
  using (exists (select 1 from public.finds f where f.id = find_id and (f.is_public or f.user_id = auth.uid())));
create policy "owner adds matches" on public.matches for insert
  with check (exists (select 1 from public.finds f where f.id = find_id and f.user_id = auth.uid()));
create policy "owner deletes matches" on public.matches for delete
  using (exists (select 1 from public.finds f where f.id = find_id and f.user_id = auth.uid()));

-- comments: anyone signed in can comment on a find they can see
create policy "see comments of visible finds" on public.comments for select
  using (exists (select 1 from public.finds f where f.id = find_id and (f.is_public or f.user_id = auth.uid())));
create policy "comment as yourself" on public.comments for insert
  with check (auth.uid() = user_id and exists (
    select 1 from public.finds f where f.id = find_id and (f.is_public or f.user_id = auth.uid())));
create policy "delete own comments" on public.comments for delete using (auth.uid() = user_id);

-- watches, seen listings and alerts are private to you
create policy "own watches" on public.watches for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own watch_seen" on public.watch_seen for select
  using (exists (select 1 from public.watches w where w.id = watch_id and w.user_id = auth.uid()));
create policy "read own alerts" on public.alerts for select using (auth.uid() = user_id);
create policy "update own alerts" on public.alerts for update using (auth.uid() = user_id);
create policy "delete own alerts" on public.alerts for delete using (auth.uid() = user_id);
-- (alerts and watch_seen rows are written by the server with the service role key)

-- ============ Photo storage ============

insert into storage.buckets (id, name, public)
values ('finds', 'finds', true)
on conflict (id) do nothing;

create policy "upload to own folder" on storage.objects for insert to authenticated
  with check (bucket_id = 'finds' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "delete own photos" on storage.objects for delete to authenticated
  using (bucket_id = 'finds' and (storage.foldername(name))[1] = auth.uid()::text);
