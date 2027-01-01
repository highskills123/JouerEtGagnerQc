-- Isolated CI Postgres fixture. Never run against a real Supabase project.
create role anon nologin;
create role authenticated nologin;
create schema auth;
create table auth.users(id uuid primary key,email text,email_confirmed_at timestamptz,is_anonymous boolean default false,banned_until timestamptz);
create function auth.uid() returns uuid language sql stable as $$select nullif(current_setting('test.uid',true),'')::uuid$$;
create function auth.jwt() returns jsonb language sql stable as $$select jsonb_build_object('is_anonymous',coalesce(nullif(current_setting('test.anonymous',true),'')::boolean,false))$$;
grant usage on schema auth to anon, authenticated;
revoke all on auth.users from public,anon,authenticated;
