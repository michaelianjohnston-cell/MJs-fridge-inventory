-- OPTIONAL safety net. Run once in Supabase: SQL Editor → New query → paste → Run.
-- Every time the inventory is saved, the previous version is copied into
-- fridge_state_history (the newest 500 are kept), so lost data can be restored.
-- The history table is not readable from the web page; view it in the
-- Supabase Table Editor.

create table if not exists public.fridge_state_history (
  history_id bigint generated always as identity primary key,
  id text not null,
  data jsonb not null,
  updated_at timestamptz,
  replaced_at timestamptz not null default now()
);
alter table public.fridge_state_history enable row level security; -- no public access

create or replace function public.fridge_keep_history() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into fridge_state_history (id, data, updated_at) values (old.id, old.data, old.updated_at);
  delete from fridge_state_history where history_id in (
    select history_id from fridge_state_history where id = old.id
    order by history_id desc offset 500);
  return new;
end $$;

drop trigger if exists fridge_keep_history on public.fridge_state;
create trigger fridge_keep_history before update on public.fridge_state
  for each row execute function public.fridge_keep_history();

-- To restore an older version: find the row you want in fridge_state_history
-- (look at replaced_at and data), then run, replacing 123 with its history_id:
--   update public.fridge_state set data = (select data from public.fridge_state_history where history_id = 123),
--     updated_at = now() where id = 'main';
