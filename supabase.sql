-- Ejecutar en SQL Editor. Habilitar Anonymous Sign-ins en Auth antes de usar.
create table if not exists public.lucas_public (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references auth.users(id) on delete cascade,
 chapter integer not null check(chapter between 1 and 24),
 display_name text not null check(char_length(display_name) between 1 and 60),
 answer text not null default '' check(char_length(answer)<=2000),
 reflection text not null default '' check(char_length(reflection)<=500),
 created_at timestamptz not null default now(), unique(owner_id,chapter)
);
alter table public.lucas_public enable row level security;
revoke all on public.lucas_public from anon, authenticated;
grant select(id,chapter,display_name,answer,reflection,created_at) on public.lucas_public to authenticated;
drop policy if exists lucas_read on public.lucas_public;
create policy lucas_read on public.lucas_public for select to authenticated using (true);
create or replace function public.lucas_publish(p_chapter integer,p_name text,p_answer text,p_reflection text,p_publish boolean)
returns void language plpgsql security definer set search_path='' as $$
begin
 if auth.uid() is null then raise exception 'Not authenticated'; end if;
 if p_chapter not between 1 and 24 then raise exception 'Invalid chapter'; end if;
 if p_publish then
  if coalesce(p_answer,'')='' and coalesce(p_reflection,'')='' then raise exception 'Empty publication'; end if;
  insert into public.lucas_public(owner_id,chapter,display_name,answer,reflection) values(auth.uid(),p_chapter,p_name,p_answer,p_reflection)
  on conflict(owner_id,chapter) do update set display_name=excluded.display_name,answer=excluded.answer,reflection=excluded.reflection;
 else delete from public.lucas_public where owner_id=auth.uid() and chapter=p_chapter;
 end if;
end; $$;
revoke all on function public.lucas_publish(integer,text,text,text,boolean) from public, anon;
grant execute on function public.lucas_publish(integer,text,text,text,boolean) to authenticated;
