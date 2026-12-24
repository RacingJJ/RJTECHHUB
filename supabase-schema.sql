-- RJ Tech Hub + RJ Tech Accounts schema
-- Run this in Supabase SQL Editor. Never expose a service_role key in GitHub Pages.

create table if not exists public.rjth_projects (
  id text primary key,
  likes_count integer not null default 0 check (likes_count >= 0),
  downloads_count integer not null default 0 check (downloads_count >= 0)
);

insert into public.rjth_projects (id) values ('aetheros'), ('ghosttab')
on conflict (id) do nothing;

create table if not exists public.rjth_likes (
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id text not null references public.rjth_projects(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, project_id)
);

alter table public.rjth_projects enable row level security;
alter table public.rjth_likes enable row level security;

create policy "Anyone can read project counters"
on public.rjth_projects for select using (true);

create policy "Users can read their own likes"
on public.rjth_likes for select to authenticated using (auth.uid() = user_id);

create policy "Users can like as themselves"
on public.rjth_likes for insert to authenticated with check (auth.uid() = user_id);

create policy "Users can remove their own likes"
on public.rjth_likes for delete to authenticated using (auth.uid() = user_id);

create or replace function public.rjth_update_like_count()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if (tg_op = 'INSERT') then
    update public.rjth_projects set likes_count = likes_count + 1 where id = new.project_id;
    return new;
  else
    update public.rjth_projects set likes_count = greatest(0, likes_count - 1) where id = old.project_id;
    return old;
  end if;
end; $$;

drop trigger if exists rjth_like_counter on public.rjth_likes;
create trigger rjth_like_counter
after insert or delete on public.rjth_likes
for each row execute function public.rjth_update_like_count();

create or replace function public.rjth_record_download(project_key text)
returns void language plpgsql security definer set search_path = public as $$
begin
  update public.rjth_projects set downloads_count = downloads_count + 1 where id = project_key;
end; $$;
grant execute on function public.rjth_record_download(text) to anon, authenticated;
