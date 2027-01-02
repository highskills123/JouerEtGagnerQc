-- Isolated CI Postgres fixture. Never run against a real Supabase project.
create role anon nologin;
create role authenticated nologin;
create schema auth;
create table auth.users(id uuid primary key,email text,email_confirmed_at timestamptz,is_anonymous boolean default false,banned_until timestamptz);
create table auth.sessions(id uuid primary key,user_id uuid not null references auth.users(id));
revoke all on auth.sessions from public,anon,authenticated;
create function auth.uid() returns uuid language sql stable as $$select nullif(current_setting('test.uid',true),'')::uuid$$;
create function auth.jwt() returns jsonb language sql stable as $$select jsonb_build_object('session_id',nullif(current_setting('test.session_id',true),''),'is_anonymous',coalesce(nullif(current_setting('test.anonymous',true),'')::boolean,false))$$;
grant usage on schema auth to anon, authenticated;
revoke all on auth.users from public,anon,authenticated;
