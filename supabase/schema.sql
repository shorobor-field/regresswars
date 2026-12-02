-- regresswars: paste this whole file into supabase → sql editor → run.
-- games are world-readable by id; nobody writes directly. all writes go through
-- the three functions below, which check a per-seat secret token.

create table if not exists public.games (
  id text primary key,
  state jsonb not null,
  turn int not null default 0,
  version int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.game_seats (
  game_id text not null references public.games(id) on delete cascade,
  seat int not null check (seat in (0, 1)),
  token text not null,
  primary key (game_id, seat)
);

alter table public.games enable row level security;
alter table public.game_seats enable row level security;

drop policy if exists "games are readable" on public.games;
create policy "games are readable" on public.games for select to anon, authenticated using (true);

grant usage on schema public to anon, authenticated;
grant select on public.games to anon, authenticated;
revoke insert, update, delete on public.games from anon, authenticated;
revoke all on public.game_seats from anon, authenticated;

create or replace function public.create_game(p_state jsonb)
returns json language plpgsql security definer set search_path = public as $$
declare
  v_id text;
  v_t0 text := md5(random()::text || clock_timestamp()::text);
  v_t1 text := md5(clock_timestamp()::text || random()::text);
begin
  loop
    v_id := substr(md5(random()::text || clock_timestamp()::text), 1, 6);
    exit when not exists (select 1 from games where id = v_id);
  end loop;
  insert into games (id, state, turn, version) values (v_id, p_state, 0, 0);
  insert into game_seats values (v_id, 0, v_t0), (v_id, 1, v_t1);
  return json_build_object('id', v_id, 'token', v_t0, 't1', v_t1);
end $$;

create or replace function public.join_game(p_id text)
returns json language plpgsql security definer set search_path = public as $$
declare
  v_tok text := md5(random()::text || clock_timestamp()::text);
begin
  if not exists (select 1 from games where id = p_id) then return null; end if;
  insert into game_seats values (p_id, 1, v_tok) on conflict do nothing;
  if found then return json_build_object('seat', 1, 'token', v_tok); end if;
  return null;
end $$;

create or replace function public.submit_turn(p_id text, p_token text, p_state jsonb, p_version int)
returns int language plpgsql security definer set search_path = public as $$
declare
  g games%rowtype;
begin
  select * into g from games where id = p_id for update;
  if not found then raise exception 'no such game'; end if;
  if not exists (select 1 from game_seats where game_id = p_id and seat = g.turn and token = p_token) then
    raise exception 'not your turn';
  end if;
  if g.version <> p_version then raise exception 'stale version'; end if;
  update games
     set state = p_state,
         turn = coalesce((p_state->>'c')::int, g.turn),
         version = g.version + 1,
         updated_at = now()
   where id = p_id;
  return g.version + 1;
end $$;

revoke all on function public.create_game(jsonb) from public;
revoke all on function public.join_game(text) from public;
revoke all on function public.submit_turn(text, text, jsonb, int) from public;
grant execute on function public.create_game(jsonb) to anon, authenticated;
grant execute on function public.join_game(text) to anon, authenticated;
grant execute on function public.submit_turn(text, text, jsonb, int) to anon, authenticated;

-- live updates
do $$ begin
  alter publication supabase_realtime add table public.games;
exception when duplicate_object then null; end $$;
