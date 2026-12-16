-- =====================================================================
-- LUMA STUDIO — Supabase Setup
-- =====================================================================
-- এই ফাইলটি Supabase Dashboard -> SQL Editor-এ পুরোটা paste করে Run করুন।
-- Run this whole file once in: Supabase Dashboard -> SQL Editor -> Run.
-- এটি আবার Run করলেও সমস্যা হবে না (idempotent — আগের ডেটা মুছবে না)।
--
-- নিরাপত্তার মূল কথা / Security idea:
--   * Visitor (anon) শুধু SELECT (দেখতে) পারবে। কিছু বদলাতে পারবে না।
--   * শুধু Login করা user (authenticated) INSERT / UPDATE / DELETE পারবে।
--   * তাই Supabase Auth-এ PUBLIC SIGN-UPS অবশ্যই বন্ধ (disable) রাখতে হবে,
--     এবং শুধুমাত্র একজন Admin user তৈরি করতে হবে।
--     তাহলে "authenticated" মানেই হবে "Admin"।
--   * You MUST disable public sign-ups in Supabase Auth and create ONLY
--     the one admin user, so that "authenticated" always means "admin".
--     (Dashboard -> Authentication -> Sign In / Providers -> Email ->
--      turn OFF "Allow new users to sign up".)
--   * Secret key / service_role key কখনো ওয়েবসাইটের কোডে রাখবেন না।
--     Never put the secret / service_role key in website code.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1) Team Members টেবিল: employees
-- ---------------------------------------------------------------------
create table if not exists public.employees (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  photo_url   text,
  role        text not null default '',
  bio         text not null default '',
  experience  text not null default '',
  created_at  timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 2) Announcements টেবিল: announcements
-- ---------------------------------------------------------------------
create table if not exists public.announcements (
  id          uuid primary key default gen_random_uuid(),
  title       text not null,
  body        text not null default '',
  created_at  timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- 3) Row Level Security (RLS) চালু করা
--    RLS চালু না থাকলে Publishable key দিয়ে সবাই সবকিছু বদলাতে পারত।
-- ---------------------------------------------------------------------
alter table public.employees     enable row level security;
alter table public.announcements enable row level security;

-- ---------------------------------------------------------------------
-- 4) employees-এর Policies
--    - Public (anon + authenticated): শুধু SELECT
--    - Authenticated (Admin): INSERT, UPDATE, DELETE
-- ---------------------------------------------------------------------
drop policy if exists "employees_public_select"       on public.employees;
drop policy if exists "employees_admin_insert"        on public.employees;
drop policy if exists "employees_admin_update"        on public.employees;
drop policy if exists "employees_admin_delete"        on public.employees;

create policy "employees_public_select"
  on public.employees
  for select
  to anon, authenticated
  using (true);

create policy "employees_admin_insert"
  on public.employees
  for insert
  to authenticated
  with check (true);

create policy "employees_admin_update"
  on public.employees
  for update
  to authenticated
  using (true)
  with check (true);

create policy "employees_admin_delete"
  on public.employees
  for delete
  to authenticated
  using (true);

-- ---------------------------------------------------------------------
-- 5) announcements-এর Policies (একই নিয়ম)
-- ---------------------------------------------------------------------
drop policy if exists "announcements_public_select"   on public.announcements;
drop policy if exists "announcements_admin_insert"    on public.announcements;
drop policy if exists "announcements_admin_update"    on public.announcements;
drop policy if exists "announcements_admin_delete"    on public.announcements;

create policy "announcements_public_select"
  on public.announcements
  for select
  to anon, authenticated
  using (true);

create policy "announcements_admin_insert"
  on public.announcements
  for insert
  to authenticated
  with check (true);

create policy "announcements_admin_update"
  on public.announcements
  for update
  to authenticated
  using (true)
  with check (true);

create policy "announcements_admin_delete"
  on public.announcements
  for delete
  to authenticated
  using (true);

-- ---------------------------------------------------------------------
-- 6) ছবির Storage Bucket: member-photos (public read)
--    Public bucket মানে ছবির link যার কাছে আছে সে ছবি দেখতে পারবে —
--    Team Member-দের Profile Photo-র জন্য এটাই দরকার।
--    কিন্তু Upload / Delete শুধু Admin (authenticated) পারবে (নিচের policy)।
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values ('member-photos', 'member-photos', true)
on conflict (id) do update set public = true;

-- ---------------------------------------------------------------------
-- 7) Storage Policies (শুধু member-photos bucket-এর জন্য)
--    - Public: ছবি দেখা (SELECT)
--    - Authenticated (Admin): Upload (INSERT), বদলানো (UPDATE), মোছা (DELETE)
-- ---------------------------------------------------------------------
drop policy if exists "member_photos_public_read"    on storage.objects;
drop policy if exists "member_photos_admin_insert"   on storage.objects;
drop policy if exists "member_photos_admin_update"   on storage.objects;
drop policy if exists "member_photos_admin_delete"   on storage.objects;

create policy "member_photos_public_read"
  on storage.objects
  for select
  to anon, authenticated
  using (bucket_id = 'member-photos');

create policy "member_photos_admin_insert"
  on storage.objects
  for insert
  to authenticated
  with check (bucket_id = 'member-photos');

create policy "member_photos_admin_update"
  on storage.objects
  for update
  to authenticated
  using (bucket_id = 'member-photos')
  with check (bucket_id = 'member-photos');

create policy "member_photos_admin_delete"
  on storage.objects
  for delete
  to authenticated
  using (bucket_id = 'member-photos');

-- Announcement photo (Admin Announce-এ ছবিও পোস্ট করতে পারবে):
alter table public.announcements add column if not exists image_url text;
insert into storage.buckets (id, name, public) values ('announcement-photos','announcement-photos', true)
on conflict (id) do update set public = true;
drop policy if exists "Public can view announcement photos" on storage.objects;
create policy "Public can view announcement photos" on storage.objects for select to anon, authenticated using (bucket_id = 'announcement-photos');
drop policy if exists "Admin can upload announcement photos" on storage.objects;
create policy "Admin can upload announcement photos" on storage.objects for insert to authenticated with check (bucket_id = 'announcement-photos');
drop policy if exists "Admin can update announcement photos" on storage.objects;
create policy "Admin can update announcement photos" on storage.objects for update to authenticated using (bucket_id = 'announcement-photos') with check (bucket_id = 'announcement-photos');
drop policy if exists "Admin can delete announcement photos" on storage.objects;
create policy "Admin can delete announcement photos" on storage.objects for delete to authenticated using (bucket_id = 'announcement-photos');

-- Table privileges (RLS policies-এর পাশাপাশি এগুলোও লাগবে,
-- নইলে Publishable key দিয়ে পড়া যাবে না):
grant usage on schema public to anon, authenticated;
grant select on public.employees, public.announcements to anon, authenticated;
grant insert, update, delete on public.employees, public.announcements to authenticated;

-- =====================================================================
-- শেষ / Done.
-- এরপরের কাজ (README.md-তে ধাপে ধাপে লেখা আছে):
--   1. Authentication-এ public sign-ups বন্ধ করুন।
--   2. Authentication -> Users -> Add user দিয়ে শুধু Admin user তৈরি করুন।
--   3. index.html-এর CONFIG-এ Project URL + Publishable key বসান।
--      Secret key কখনো বসাবেন না।
-- =====================================================================
