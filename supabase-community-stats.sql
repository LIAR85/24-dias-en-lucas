-- Presence: only aggregate counts are exposed to authenticated clients.
create table if not exists public.lucas_presence (
  owner_id uuid primary key references auth.users(id) on delete cascade,
  last_seen timestamptz not null default now()
);
alter table public.lucas_presence enable row level security;
revoke all on public.lucas_presence from public, anon, authenticated;
create index if not exists lucas_presence_last_seen_idx on public.lucas_presence(last_seen);
create or replace function public.lucas_community_stats()
returns jsonb language plpgsql security definer set search_path='' as $$
declare result jsonb;
begin
 if auth.uid() is null then raise exception 'Not authenticated'; end if;
 insert into public.lucas_presence(owner_id,last_seen) values(auth.uid(),now())
 on conflict(owner_id) do update set last_seen=excluded.last_seen;
 select jsonb_build_object(
  'online',(select count(*) from public.lucas_presence where last_seen > now()-interval '90 seconds'),
  'chapters',coalesce((select jsonb_object_agg(chapter,n) from
    (select chapter,count(*) as n from public.lucas_public group by chapter) t),'{}'::jsonb)
 ) into result;
 return result;
end; $$;
revoke all on function public.lucas_community_stats() from public, anon;
grant execute on function public.lucas_community_stats() to authenticated;
