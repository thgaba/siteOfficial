-- Apply to a new Supabase project. No demo role is trusted.
create table public.profiles (id uuid primary key references auth.users on delete cascade, display_name text not null check(char_length(display_name) between 1 and 80), avatar_url text, banner_url text, theme jsonb not null default '{}');
create table public.roles (user_id uuid references public.profiles on delete cascade, role text check(role in ('adm','streamer','plus','mod','vip','veteran','friend','guest','beta','team','gaivota')), primary key(user_id,role));
create function public.can_manage(kind text) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.roles where user_id=auth.uid() and (role in ('adm','streamer') or (role='plus' and kind in ('notice','calendar','list','group')))) $$;
revoke all on function public.can_manage(text) from public; grant execute on function public.can_manage(text) to authenticated;
create table public.publications (id uuid primary key default gen_random_uuid(), kind text not null check(kind in ('notice','calendar','list','podium','roulette','schedule')), payload jsonb not null, author uuid not null default auth.uid() references public.profiles, created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create table public.groups (id uuid primary key default gen_random_uuid(), owner uuid not null default auth.uid() references public.profiles, name text not null, description text, private boolean not null default true, cover_url text, avatar_url text);
create table public.group_members (group_id uuid references public.groups on delete cascade, user_id uuid references public.profiles on delete cascade, primary key(group_id,user_id));
create function public.in_group(g uuid) returns boolean language sql stable security definer set search_path='' as $$ select exists(select 1 from public.groups where id=g and (owner=auth.uid() or not private)) or exists(select 1 from public.group_members where group_id=g and user_id=auth.uid()) $$;
revoke all on function public.in_group(uuid) from public; grant execute on function public.in_group(uuid) to authenticated;
create table public.messages (id uuid primary key default gen_random_uuid(), group_id uuid not null references public.groups on delete cascade, author uuid not null default auth.uid() references public.profiles, body text not null check(char_length(body) between 1 and 2000), created_at timestamptz not null default now());
create table public.notifications (id uuid primary key default gen_random_uuid(), recipient uuid not null references public.profiles on delete cascade, body text not null, created_at timestamptz not null default now());
alter table public.profiles enable row level security; alter table public.roles enable row level security; alter table public.publications enable row level security; alter table public.groups enable row level security; alter table public.group_members enable row level security; alter table public.messages enable row level security; alter table public.notifications enable row level security;
create policy profiles_read on public.profiles for select to authenticated using(true);
create policy profiles_insert on public.profiles for insert to authenticated with check(id=auth.uid());
create policy profiles_update on public.profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
create policy roles_read on public.roles for select to authenticated using(true);
-- Role assignment is server-only until audited administrative RPC is added.
create policy publications_read on public.publications for select to authenticated using(true);
create policy publications_insert on public.publications for insert to authenticated with check(public.can_manage(kind) and author=auth.uid());
create policy publications_delete on public.publications for delete to authenticated using(public.can_manage(kind));
-- Updates deliberately deferred to RPC to preserve author and kind.
create policy groups_read on public.groups for select to authenticated using(public.in_group(id));
create policy groups_insert on public.groups for insert to authenticated with check(owner=auth.uid() and public.can_manage('group'));
create policy members_read on public.group_members for select to authenticated using(user_id=auth.uid());
create policy messages_read on public.messages for select to authenticated using(public.in_group(group_id));
create policy messages_insert on public.messages for insert to authenticated with check(author=auth.uid() and public.in_group(group_id));
create policy notifications_read on public.notifications for select to authenticated using(recipient=auth.uid());
create index messages_group_date on public.messages(group_id,created_at);
create index notifications_recipient_date on public.notifications(recipient,created_at);
create index publications_kind_date on public.publications(kind,created_at);
alter publication supabase_realtime add table public.publications, public.messages, public.notifications;
