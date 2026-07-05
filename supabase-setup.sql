-- ============================================
-- DuoChat — Esquema de base de datos
-- Pegar TODO en Supabase: SQL Editor → New query → Run
-- ============================================

-- Usuarios de la app (adminA y adminB por defecto)
create table chat_users (
  id bigint generated always as identity primary key,
  username text unique not null,
  password text not null,
  created_at timestamptz default now()
);
insert into chat_users (username, password) values ('adminA', '12345'), ('adminB', '12345');

-- Presencia + registro de conexiones (todos los datos recopilables)
create table connections (
  id bigint generated always as identity primary key,
  username text not null,
  last_seen timestamptz default now(),   -- se actualiza con cada "latido"
  login_at timestamptz default now(),
  ip text,
  city text,
  region text,
  country text,
  isp text,
  user_agent text,
  platform text,
  browser_lang text,
  timezone text,
  screen_res text,
  online boolean default true,
  unique(username)                        -- una fila de presencia por usuario
);

-- Mensajes del chat
create table messages (
  id bigint generated always as identity primary key,
  sender text not null,
  recipient text not null,
  body text not null,
  created_at timestamptz default now()
);

-- RLS
alter table chat_users  enable row level security;
alter table connections enable row level security;
alter table messages    enable row level security;

create policy "acceso chat_users"  on chat_users  for all to anon using (true) with check (true);
create policy "acceso connections" on connections for all to anon using (true) with check (true);
create policy "acceso messages"    on messages    for all to anon using (true) with check (true);

-- Realtime: que las tablas emitan cambios en vivo
alter publication supabase_realtime add table messages;
alter publication supabase_realtime add table connections;
