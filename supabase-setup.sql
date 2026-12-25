-- VELTEX database setup for a NEW Supabase project.
-- Run once: Supabase dashboard > SQL Editor > paste everything > Run.

create table if not exists public.records (
  id text primary key,
  kind text not null,
  ua text,
  ub text,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
create index if not exists records_kind_updated on public.records (kind, updated_at);
create index if not exists records_ua on public.records (ua);
create index if not exists records_ub on public.records (ub);

create or replace function public.touch_updated_at() returns trigger
language plpgsql as $$ begin new.updated_at = now(); return new; end $$;
drop trigger if exists records_touch on public.records;
create trigger records_touch before insert or update on public.records
  for each row execute function public.touch_updated_at();

alter table public.records enable row level security;
drop policy if exists "records read" on public.records;
drop policy if exists "records insert" on public.records;
drop policy if exists "records update" on public.records;
drop policy if exists "records delete" on public.records;
create policy "records read" on public.records for select using (true);
create policy "records insert" on public.records for insert with check (true);
create policy "records update" on public.records for update using (true) with check (true);
create policy "records delete" on public.records for delete using (true);

-- storage for photos, videos and voice notes (50 MB per file)
insert into storage.buckets (id, name, public, file_size_limit)
values ('media', 'media', true, 52428800)
on conflict (id) do nothing;
drop policy if exists "media read" on storage.objects;
drop policy if exists "media upload" on storage.objects;
drop policy if exists "media update" on storage.objects;
create policy "media read" on storage.objects for select using (bucket_id = 'media');
create policy "media upload" on storage.objects for insert with check (bucket_id = 'media');
create policy "media update" on storage.objects for update using (bucket_id = 'media');
