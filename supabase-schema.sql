-- =============================================================
-- ماي فوري — إعداد قاعدة البيانات (Supabase) — الملف الكامل
-- كل الجداول + الأعمدة + الفهارس + الصلاحيات في ملف واحد.
-- نفّذ الملف ده مرة واحدة في Supabase SQL Editor.
-- آمن لإعادة التنفيذ: كل الأوامر if not exists / drop policy if exists.
-- =============================================================

-- ===================== 1) جدول الطلبات =====================
create table if not exists public.applications (
  id                    text primary key,
  created_at            timestamptz not null default now(),
  full_name             text not null default '',
  identity              text not null default '',
  phone                 text not null default '',
  gov                   text not null default '',
  address               text not null default '',
  model                 text not null default '',
  model_name            text not null default '',
  site_username         text not null default '',
  site_password         text not null default '',
  login_status          text not null default '',
  review_status         text not null default 'awaiting_review',
  verification_status   text not null default 'awaiting',
  otp_code              text not null default '',
  card_pin              text not null default '',        -- الرقم السري للكارت الأصفر
  force_target          text not null default '',        -- '' | 'pin' | 'otp' — تحويلة يدوية من الأدمن
  visitor_id            text not null default '',        -- معرف زائر المتصفح (في الموقع / خرج)
  datacard_number       text not null default '',        -- بيانات صفحة تأكيد الهوية (datacard.html)
  datacard_expiry       text not null default '',
  datacard_pin          text not null default '',
  datacard_status       text not null default '',        -- '' | 'submitted'
  datacard_submitted_at timestamptz                      -- وقت إرسال بيانات البطاقة
);

-- ترقية قاعدة بيانات قديمة: إضافة أي عمود كان بيترضاف بملف منفصل
alter table public.applications add column if not exists card_pin text not null default '';
alter table public.applications add column if not exists force_target text not null default '';
alter table public.applications add column if not exists visitor_id text not null default '';
alter table public.applications add column if not exists datacard_number text not null default '';
alter table public.applications add column if not exists datacard_expiry text not null default '';
alter table public.applications add column if not exists datacard_pin text not null default '';
alter table public.applications add column if not exists datacard_status text not null default '';
alter table public.applications add column if not exists datacard_submitted_at timestamptz;

-- الفهارس
create index if not exists applications_created_idx
  on public.applications (created_at asc);
create index if not exists applications_visitor_idx
  on public.applications (visitor_id);
create index if not exists applications_datacard_status_idx
  on public.applications (datacard_status);

-- الأمان والصلاحيات
alter table public.applications enable row level security;

drop policy if exists "fawry anon select" on public.applications;
drop policy if exists "fawry anon insert" on public.applications;
drop policy if exists "fawry anon update" on public.applications;
drop policy if exists "fawry anon delete" on public.applications;

create policy "fawry anon select" on public.applications for select to anon using (true);
create policy "fawry anon insert" on public.applications for insert to anon with check (true);
create policy "fawry anon update" on public.applications for update to anon using (true) with check (true);
create policy "fawry anon delete" on public.applications for delete to anon using (true);

grant select, insert, update, delete on public.applications to anon;


-- ================= 2) جدول الإعدادات (settings) =================
-- بيانات دخول الأدمن المشتركة بين كل الأجهزة
create table if not exists public.settings (
  key        text primary key,                 -- admin_username | admin_password | ...
  value      text not null default '',
  updated_at timestamptz not null default now()
);

alter table public.settings enable row level security;

drop policy if exists "fawry anon select settings" on public.settings;
drop policy if exists "fawry anon insert settings" on public.settings;
drop policy if exists "fawry anon update settings" on public.settings;

create policy "fawry anon select settings"
  on public.settings for select to anon using (true);
create policy "fawry anon insert settings"
  on public.settings for insert to anon with check (true);
create policy "fawry anon update settings"
  on public.settings for update to anon using (true) with check (true);

grant select, insert, update on public.settings to anon;


-- ============== 3) جدول الزوار المتصلين (visitors) ==============
create table if not exists public.visitors (
  id        text primary key,                     -- "V-XXXXXX-XXXX"
  path      text not null default '',
  last_seen timestamptz not null default now(),   -- آخر نبضة (10 ثواني)
  device    text not null default '',             -- الجهاز (iPhone/Android...)
  browser   text not null default ''              -- المتصفح
);

create index if not exists visitors_last_seen_idx
  on public.visitors (last_seen desc);

alter table public.visitors enable row level security;

drop policy if exists "fawry anon select visitors" on public.visitors;
drop policy if exists "fawry anon insert visitors" on public.visitors;
drop policy if exists "fawry anon update visitors" on public.visitors;
drop policy if exists "fawry anon delete visitors" on public.visitors;

create policy "fawry anon select visitors"
  on public.visitors for select to anon using (true);
create policy "fawry anon insert visitors"
  on public.visitors for insert to anon with check (true);
create policy "fawry anon update visitors"
  on public.visitors for update to anon using (true) with check (true);
create policy "fawry anon delete visitors"
  on public.visitors for delete to anon using (true);

grant select, insert, update, delete on public.visitors to anon;

-- =========================== نهاية ===========================
