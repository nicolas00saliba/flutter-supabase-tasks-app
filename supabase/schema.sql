-- Demonstration schema for the public Taskboard sample.
-- This is not a client database. Apply it in a throwaway Supabase project.
--
-- Tables: organizations, organization_members, projects, tasks.
-- Membership is the tenant boundary. Row level security uses auth.uid().

create extension if not exists pgcrypto;

create table public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  summary text not null default '',
  detail text not null default '',
  created_at timestamptz not null default now()
);

create table public.organization_members (
  organization_id uuid not null references public.organizations (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  role text not null default 'member' check (role in ('owner', 'member')),
  primary key (organization_id, user_id)
);

create table public.projects (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  name text not null,
  created_at timestamptz not null default now()
);

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations (id) on delete cascade,
  project_id uuid not null references public.projects (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 140),
  description text not null default '',
  status text not null default 'todo' check (status in ('todo', 'in_progress', 'done')),
  priority text not null default 'medium' check (priority in ('low', 'medium', 'high')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index projects_organization_id_idx on public.projects (organization_id);
create index tasks_organization_status_idx on public.tasks (organization_id, status);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = pg_catalog.now();
  return new;
end;
$$;

create trigger tasks_set_updated_at
before update on public.tasks
for each row execute function public.set_updated_at();

-- Project rows must belong to the same organization as the task.
create or replace function public.task_project_matches_org()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if not exists (
    select 1
    from public.projects
    where id = new.project_id
      and organization_id = new.organization_id
  ) then
    raise exception 'project does not belong to this organization';
  end if;
  return new;
end;
$$;

create trigger tasks_project_same_org
before insert or update on public.tasks
for each row execute function public.task_project_matches_org();

create or replace function public.is_org_member(org_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.organization_members
    where organization_id = org_id
      and user_id = auth.uid()
  );
$$;

revoke all on function public.is_org_member(uuid) from public;
grant execute on function public.is_org_member(uuid) to authenticated;

alter table public.organizations enable row level security;
alter table public.organization_members enable row level security;
alter table public.projects enable row level security;
alter table public.tasks enable row level security;

create policy organizations_select_member
on public.organizations
for select
to authenticated
using (public.is_org_member(id));

create policy members_select_self
on public.organization_members
for select
to authenticated
using (user_id = auth.uid());

create policy projects_select_member
on public.projects
for select
to authenticated
using (public.is_org_member(organization_id));

create policy projects_write_member
on public.projects
for all
to authenticated
using (public.is_org_member(organization_id))
with check (public.is_org_member(organization_id));

create policy tasks_select_member
on public.tasks
for select
to authenticated
using (public.is_org_member(organization_id));

create policy tasks_insert_member
on public.tasks
for insert
to authenticated
with check (public.is_org_member(organization_id));

create policy tasks_update_member
on public.tasks
for update
to authenticated
using (public.is_org_member(organization_id))
with check (public.is_org_member(organization_id));

create policy tasks_delete_member
on public.tasks
for delete
to authenticated
using (public.is_org_member(organization_id));

-- Seed from the SQL editor (it bypasses RLS). Replace the user id with
-- auth.users.id for the account you sign in as. Do not commit real ids.
--
-- insert into public.organizations (id, name, summary, detail)
-- values ('00000000-0000-4000-8000-000000000001', 'Northwind Studio', 'Product studio', 'Sample workspace');
--
-- insert into public.organization_members (organization_id, user_id, role)
-- values ('00000000-0000-4000-8000-000000000001', '<auth-user-uuid>', 'owner');
--
-- insert into public.projects (id, organization_id, name)
-- values ('00000000-0000-4000-8000-000000000010', '00000000-0000-4000-8000-000000000001', 'Marketing site');
--
-- insert into public.tasks (organization_id, project_id, title, status, priority)
-- values (
--   '00000000-0000-4000-8000-000000000001',
--   '00000000-0000-4000-8000-000000000010',
--   'Rewrite the homepage hero',
--   'todo',
--   'high'
-- );
