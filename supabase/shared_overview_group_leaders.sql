-- Спільне налаштування прив’язки керівників до груп в Огляді змін.
-- Користувачі читають налаштування, адміністратори можуть їх змінювати.

create table if not exists public.shared_overview_group_leaders (
  group_key text primary key,
  group_name text not null,
  leader_name text not null,
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now()
);

alter table public.shared_overview_group_leaders enable row level security;
grant select, insert, update, delete on public.shared_overview_group_leaders to authenticated;

drop policy if exists "overview group leaders: authenticated read" on public.shared_overview_group_leaders;
create policy "overview group leaders: authenticated read" on public.shared_overview_group_leaders
  for select to authenticated using (true);

drop policy if exists "overview group leaders: admin insert" on public.shared_overview_group_leaders;
create policy "overview group leaders: admin insert" on public.shared_overview_group_leaders
  for insert to authenticated with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

drop policy if exists "overview group leaders: admin update" on public.shared_overview_group_leaders;
create policy "overview group leaders: admin update" on public.shared_overview_group_leaders
  for update to authenticated using (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'))
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

drop policy if exists "overview group leaders: admin delete" on public.shared_overview_group_leaders;
create policy "overview group leaders: admin delete" on public.shared_overview_group_leaders
  for delete to authenticated using (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));
