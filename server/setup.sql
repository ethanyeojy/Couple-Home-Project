-- Run this ONCE in Supabase: SQL Editor -> New query -> paste -> Run.
-- Everything stored is already encrypted by the app; these functions only let a
-- device read/write the rows for the couple name it knows (nobody can list all couples).
create table if not exists kv(
  space text not null, k text not null, v jsonb not null, rev bigint not null,
  primary key(space,k));
alter table kv enable row level security;   -- no policies: direct table access is denied

create or replace function kv_has(s text) returns boolean
 language sql security definer set search_path=public as
 $$ select exists(select 1 from kv where space=s and k='vault') $$;

create or replace function kv_rev(s text, key text) returns bigint
 language sql security definer set search_path=public as
 $$ select rev from kv where space=s and k=key $$;

create or replace function kv_get(s text, key text) returns table(v jsonb, rev bigint)
 language sql security definer set search_path=public as
 $$ select kv.v, kv.rev from kv where space=s and k=key $$;

create or replace function kv_keys(s text) returns setof text
 language sql security definer set search_path=public as
 $$ select k from kv where space=s $$;

create or replace function kv_del(s text, key text) returns void
 language sql security definer set search_path=public as
 $$ delete from kv where space=s and k=key $$;

-- returns the new rev, or the NEGATIVE current rev if someone else saved first
create or replace function kv_put(s text, key text, val jsonb, base bigint, newrev bigint) returns bigint
 language plpgsql security definer set search_path=public as $$
declare cur bigint;
begin
  select kv.rev into cur from kv where space=s and k=key for update;
  if cur is null then insert into kv values(s,key,val,newrev); return newrev; end if;
  if base is not null and cur<>base then return -cur; end if;
  update kv set v=val, rev=newrev where space=s and k=key;
  return newrev;
end $$;

grant execute on function kv_has(text), kv_rev(text,text), kv_get(text,text), kv_keys(text),
  kv_del(text,text), kv_put(text,text,jsonb,bigint,bigint) to anon;
