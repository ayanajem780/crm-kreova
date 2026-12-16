-- CRM kréova : liste des e-mails autorisés à se connecter.
-- À coller une seule fois dans Supabase > SQL Editor, puis "Run" (après supabase.sql).
-- Ensuite seulement, réactiver les inscriptions (voir README, étape « Accès par e-mail »).

create table if not exists public.crm_acces (
  email  text primary key check (email = lower(email) and email like '%_@_%'),
  admin  boolean not null default false,
  ajoute timestamptz not null default now()
);

-- Les comptes qui existent déjà gardent leur accès. Le plus ancien compte devient administrateur.
insert into public.crm_acces (email, admin)
select lower(u.email), u.id = (select id from auth.users order by created_at limit 1)
from auth.users u where u.email is not null
on conflict (email) do nothing;

-- Fonctions utilisées par les règles d'accès.
create or replace function public.crm_autorise() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.crm_acces where email = lower(auth.jwt() ->> 'email'));
$$;

create or replace function public.crm_est_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.crm_acces where email = lower(auth.jwt() ->> 'email') and admin);
$$;

-- Pour l'administrateur : quels e-mails autorisés ont déjà créé leur mot de passe.
create or replace function public.crm_comptes() returns setof text
language sql stable security definer set search_path = '' as $$
  select lower(u.email) from auth.users u
  where public.crm_est_admin() and lower(u.email) in (select email from public.crm_acces);
$$;

revoke all on function public.crm_comptes() from public, anon;
grant execute on function public.crm_autorise(), public.crm_est_admin(), public.crm_comptes() to authenticated;

-- Règles de la liste : les membres la voient, seul un administrateur la modifie.
alter table public.crm_acces enable row level security;
revoke all on public.crm_acces from anon;
grant select, insert, update, delete on public.crm_acces to authenticated;

drop policy if exists "acces_lecture" on public.crm_acces;
drop policy if exists "acces_ajout" on public.crm_acces;
drop policy if exists "acces_modification" on public.crm_acces;
drop policy if exists "acces_suppression" on public.crm_acces;

create policy "acces_lecture"      on public.crm_acces for select to authenticated using (public.crm_autorise());
create policy "acces_ajout"        on public.crm_acces for insert to authenticated with check (public.crm_est_admin());
create policy "acces_modification" on public.crm_acces for update to authenticated using (public.crm_est_admin()) with check (public.crm_est_admin());
create policy "acces_suppression"  on public.crm_acces for delete to authenticated using (public.crm_est_admin());

-- Les données du CRM ne sont visibles que par les e-mails de la liste.
-- (Retirer quelqu'un de la liste lui coupe l'accès immédiatement.)
drop policy if exists "equipe_lecture" on public.crm_items;
drop policy if exists "equipe_ajout" on public.crm_items;
drop policy if exists "equipe_modification" on public.crm_items;
drop policy if exists "equipe_suppression" on public.crm_items;

create policy "equipe_lecture"      on public.crm_items for select to authenticated using (public.crm_autorise());
create policy "equipe_ajout"        on public.crm_items for insert to authenticated with check (public.crm_autorise());
create policy "equipe_modification" on public.crm_items for update to authenticated using (public.crm_autorise()) with check (public.crm_autorise());
create policy "equipe_suppression"  on public.crm_items for delete to authenticated using (public.crm_autorise());

-- Seuls les e-mails de la liste peuvent créer leur compte (« Première connexion »).
create or replace function public.crm_verifier_inscription() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.email is null or not exists (select 1 from public.crm_acces where email = lower(new.email)) then
    raise exception 'CRM_NON_AUTORISE';
  end if;
  return new;
end $$;

drop trigger if exists crm_verifier_inscription on auth.users;
create trigger crm_verifier_inscription before insert on auth.users
  for each row execute function public.crm_verifier_inscription();
