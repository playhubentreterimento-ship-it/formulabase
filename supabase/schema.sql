-- Schema para o projeto Supabase: formulabase
-- Cole no SQL Editor do Supabase se precisar recriar ou atualizar

create extension if not exists pgcrypto with schema extensions;

create table if not exists campaigns (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  title text not null,
  description text,
  fields jsonb not null,
  admin_user text not null,
  admin_hash text not null,
  created_at timestamptz default now()
);

create table if not exists submissions (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references campaigns(id) on delete cascade,
  cpf text not null,
  data jsonb not null,
  created_at timestamptz default now(),
  unique (campaign_id, cpf)
);

alter table campaigns enable row level security;
alter table submissions enable row level security;

create or replace function public._auth(p_slug text, p_user text, p_pass text)
returns uuid language plpgsql security definer set search_path = public, extensions as $$
declare c campaigns;
begin
  select * into c from campaigns where slug = p_slug;
  if not found or c.admin_user <> lower(coalesce(p_user,'')) or c.admin_hash <> crypt(coalesce(p_pass,''), c.admin_hash) then
    raise exception 'AUTH';
  end if;
  return c.id;
end $$;
revoke all on function public._auth(text,text,text) from public, anon, authenticated;

create or replace function public.create_campaign(p_title text, p_desc text, p_fields jsonb, p_user text, p_pass text)
returns text language plpgsql security definer set search_path = public, extensions as $$
declare s text;
begin
  if length(btrim(coalesce(p_title,''))) < 3 or length(btrim(coalesce(p_user,''))) < 3 or length(coalesce(p_pass,'')) < 6 then
    raise exception 'INVALID';
  end if;
  s := substr(md5(gen_random_uuid()::text), 1, 8);
  insert into campaigns(slug, title, description, fields, admin_user, admin_hash)
  values (s, btrim(p_title), p_desc, p_fields, lower(btrim(p_user)), crypt(p_pass, gen_salt('bf')));
  return s;
end $$;

create or replace function public.get_campaign(p_slug text)
returns jsonb language sql security definer set search_path = public as $$
  select jsonb_build_object('title', title, 'description', description, 'fields', fields)
  from campaigns where slug = p_slug;
$$;

create or replace function public.check_cpf(p_slug text, p_cpf text)
returns boolean language sql security definer set search_path = public as $$
  select exists (
    select 1 from submissions s join campaigns c on c.id = s.campaign_id
    where c.slug = p_slug and s.cpf = regexp_replace(coalesce(p_cpf,''), '\D', '', 'g')
  );
$$;

create or replace function public.submit_form(p_slug text, p_data jsonb)
returns text language plpgsql security definer set search_path = public as $$
declare c campaigns; f jsonb; d text;
begin
  select * into c from campaigns where slug = p_slug;
  if not found then raise exception 'NOT_FOUND'; end if;
  if length(p_data::text) > 30000 then raise exception 'INVALID'; end if;
  d := regexp_replace(coalesce(p_data->>'cpf',''), '\D', '', 'g');
  if length(d) <> 11 then raise exception 'CPF_INVALID'; end if;
  for f in select * from jsonb_array_elements(c.fields) loop
    if (f->>'r') = '1' and btrim(coalesce(p_data->>(f->>'id'),'')) = '' then
      raise exception 'REQUIRED: %', f->>'t';
    end if;
  end loop;
  insert into submissions(campaign_id, cpf, data) values (c.id, d, p_data);
  return 'ok';
exception when unique_violation then
  return 'duplicate';
end $$;

create or replace function public.admin_list(p_slug text, p_user text, p_pass text)
returns jsonb language plpgsql security definer set search_path = public, extensions as $$
declare v uuid; c campaigns;
begin
  v := _auth(p_slug, p_user, p_pass);
  select * into c from campaigns where id = v;
  return jsonb_build_object('title', c.title, 'fields', c.fields,
    'rows', coalesce((select jsonb_agg(jsonb_build_object('id', s.id, 'at', s.created_at, 'data', s.data) order by s.created_at desc)
                      from submissions s where s.campaign_id = v), '[]'::jsonb));
end $$;

create or replace function public.admin_delete(p_slug text, p_user text, p_pass text, p_id uuid)
returns void language plpgsql security definer set search_path = public, extensions as $$
declare v uuid;
begin
  v := _auth(p_slug, p_user, p_pass);
  delete from submissions where id = p_id and campaign_id = v;
end $$;

grant execute on function public.create_campaign(text,text,jsonb,text,text) to anon;
grant execute on function public.get_campaign(text) to anon;
grant execute on function public.check_cpf(text,text) to anon;
grant execute on function public.submit_form(text,jsonb) to anon;
grant execute on function public.admin_list(text,text,text) to anon;
grant execute on function public.admin_delete(text,text,text,uuid) to anon;
