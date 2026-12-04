create table if not exists public.lucas_reactions (
 publication_id uuid references public.lucas_public(id) on delete cascade,
 owner_id uuid references auth.users(id) on delete cascade,
 kind text check(kind in ('identify','pray','inspire')),
 primary key(publication_id,owner_id,kind)
);
create table if not exists public.lucas_completed (
 owner_id uuid references auth.users(id) on delete cascade,
 chapter integer check(chapter between 1 and 24),
 primary key(owner_id,chapter)
);
create table if not exists public.lucas_prayers (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references auth.users(id) on delete cascade,
 display_name text not null check(char_length(display_name) between 1 and 60),
 message text not null check(char_length(message) between 1 and 500),
 created_at timestamptz not null default now()
);
alter table public.lucas_reactions enable row level security;
alter table public.lucas_completed enable row level security;
alter table public.lucas_prayers enable row level security;
revoke all on public.lucas_reactions,public.lucas_completed,public.lucas_prayers from public,anon,authenticated;
create or replace function public.lucas_extras(p_completed integer[] default '{}')
returns jsonb language plpgsql security definer set search_path='' as $$
begin
 if auth.uid() is null then raise exception 'Not authenticated'; end if;
 insert into public.lucas_completed(owner_id,chapter)
 select auth.uid(),n from unnest(p_completed) n where n between 1 and 24 on conflict do nothing;
 return jsonb_build_object(
 'completed',coalesce((select jsonb_object_agg(chapter,n) from (select chapter,count(*) n from public.lucas_completed group by chapter)t),'{}'::jsonb),
 'reactions',coalesce((select jsonb_agg(jsonb_build_object('id',publication_id,'kind',kind,'count',n,'mine',mine)) from (select publication_id,kind,count(*) n,bool_or(owner_id=auth.uid()) mine from public.lucas_reactions group by publication_id,kind)t),'[]'::jsonb),
 'prayers',coalesce((select jsonb_agg(jsonb_build_object('id',id,'name',display_name,'message',message,'mine',owner_id=auth.uid()) order by created_at desc) from public.lucas_prayers),'[]'::jsonb));
end; $$;
create or replace function public.lucas_react(p_id uuid,p_kind text,p_active boolean)
returns void language plpgsql security definer set search_path='' as $$
begin
 if auth.uid() is null then raise exception 'Not authenticated'; end if;
 if p_active then insert into public.lucas_reactions values(p_id,auth.uid(),p_kind) on conflict do nothing;
 else delete from public.lucas_reactions where publication_id=p_id and owner_id=auth.uid() and kind=p_kind; end if;
end; $$;
create or replace function public.lucas_prayer(p_message text,p_name text,p_delete uuid default null)
returns void language plpgsql security definer set search_path='' as $$
begin
 if auth.uid() is null then raise exception 'Not authenticated'; end if;
 if p_delete is not null then delete from public.lucas_prayers where id=p_delete and owner_id=auth.uid();
 else insert into public.lucas_prayers(owner_id,display_name,message) values(auth.uid(),p_name,p_message); end if;
end; $$;
revoke all on function public.lucas_extras(integer[]),public.lucas_react(uuid,text,boolean),public.lucas_prayer(text,text,uuid) from public,anon;
grant execute on function public.lucas_extras(integer[]),public.lucas_react(uuid,text,boolean),public.lucas_prayer(text,text,uuid) to authenticated;
