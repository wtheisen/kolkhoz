-- Canonical server-owned player profile, social, rating, and progression data.
-- This replaces the historical hosted-database migration replay and is rerunnable on
-- both fresh PostgreSQL databases and databases upgraded from that history.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
    user_id uuid primary key,
    display_name text not null,
    avatar_url text,
    comrade_code text,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint profiles_display_name_not_blank
        check (length(trim(display_name)) > 0),
    constraint profiles_comrade_code_not_blank
        check (comrade_code is null or length(trim(comrade_code)) >= 5)
);
alter table public.profiles
    add column if not exists avatar_url text,
    add column if not exists comrade_code text,
    add column if not exists created_at timestamptz not null default now(),
    add column if not exists updated_at timestamptz not null default now();
alter table public.profiles
    drop constraint if exists profiles_display_name_not_blank,
    drop constraint if exists profiles_comrade_code_not_blank;
alter table public.profiles
    add constraint profiles_display_name_not_blank
        check (length(trim(display_name)) > 0),
    add constraint profiles_comrade_code_not_blank
        check (comrade_code is null or length(trim(comrade_code)) >= 5);
do $$
declare
    pgcrypto_schema text;
begin
    select n.nspname
      into pgcrypto_schema
      from pg_extension e
      join pg_namespace n on n.oid = e.extnamespace
     where e.extname = 'pgcrypto';

    execute format(
        'update public.profiles '
        'set comrade_code = upper(substr(encode(%I.digest(user_id::text, ''sha256''), ''hex''), 1, 5)) '
        'where comrade_code is null',
        pgcrypto_schema
    );
end;
$$;
create unique index if not exists profiles_comrade_code_unique_idx
    on public.profiles (upper(comrade_code)) where comrade_code is not null;

create table if not exists public.profile_stats (
    user_id uuid primary key references public.profiles(user_id) on delete cascade,
    games_played integer not null default 0,
    wins_total integer not null default 0,
    offline_games integer not null default 0,
    offline_wins integer not null default 0,
    online_games integer not null default 0,
    online_wins integer not null default 0,
    casual_games integer not null default 0,
    casual_wins integer not null default 0,
    ranked_games integer not null default 0,
    ranked_wins integer not null default 0,
    rating integer not null default 1000,
    peak_rating integer not null default 1000,
    rating_games integer not null default 0,
    rating_mu double precision not null default 25.0,
    rating_sigma double precision not null default 8.333333333333334,
    rating_version integer not null default 2,
    casual_rating integer not null default 1000,
    casual_peak_rating integer not null default 1000,
    casual_rating_games integer not null default 0,
    casual_rating_mu double precision not null default 25.0,
    casual_rating_sigma double precision not null default 8.333333333333334,
    casual_rating_version integer not null default 2,
    current_win_streak integer not null default 0,
    best_win_streak integer not null default 0,
    online_abandon_strikes integer not null default 0,
    online_banned_until timestamptz,
    updated_at timestamptz not null default now()
);
alter table public.profile_stats
    add column if not exists offline_games integer not null default 0,
    add column if not exists offline_wins integer not null default 0,
    add column if not exists online_games integer not null default 0,
    add column if not exists online_wins integer not null default 0,
    add column if not exists casual_games integer not null default 0,
    add column if not exists casual_wins integer not null default 0,
    add column if not exists ranked_games integer not null default 0,
    add column if not exists ranked_wins integer not null default 0,
    add column if not exists rating integer not null default 1000,
    add column if not exists peak_rating integer not null default 1000,
    add column if not exists rating_games integer not null default 0,
    add column if not exists rating_mu double precision not null default 25.0,
    add column if not exists rating_sigma double precision not null default 8.333333333333334,
    add column if not exists rating_version integer not null default 2,
    add column if not exists casual_rating integer not null default 1000,
    add column if not exists casual_peak_rating integer not null default 1000,
    add column if not exists casual_rating_games integer not null default 0,
    add column if not exists casual_rating_mu double precision not null default 25.0,
    add column if not exists casual_rating_sigma double precision not null default 8.333333333333334,
    add column if not exists casual_rating_version integer not null default 2,
    add column if not exists current_win_streak integer not null default 0,
    add column if not exists best_win_streak integer not null default 0,
    add column if not exists online_abandon_strikes integer not null default 0,
    add column if not exists online_banned_until timestamptz,
    add column if not exists updated_at timestamptz not null default now();
update public.profile_stats
   set rating_mu = 25.0 + ((rating - 1000)::double precision / 32.0),
       rating_sigma = 8.333333333333334,
       rating_version = 2
 where rating_version < 2;
alter table public.profile_stats
    alter column rating_version set default 2,
    drop constraint if exists profile_stats_non_negative_check,
    drop constraint if exists profile_stats_wins_bounds_check,
    drop constraint if exists profile_stats_peak_rating_check,
    drop constraint if exists profile_stats_rating_distribution_check,
    drop constraint if exists profile_stats_split_online_non_negative_check,
    drop constraint if exists profile_stats_split_online_bounds_check,
    drop constraint if exists profile_stats_casual_rating_check,
    drop constraint if exists profile_stats_online_discipline_check;
alter table public.profile_stats
    add constraint profile_stats_non_negative_check check (
        games_played >= 0 and wins_total >= 0 and offline_games >= 0
        and offline_wins >= 0 and online_games >= 0 and online_wins >= 0
        and rating_games >= 0 and current_win_streak >= 0
        and best_win_streak >= 0
    ),
    add constraint profile_stats_wins_bounds_check check (
        wins_total <= games_played and offline_wins <= offline_games
        and online_wins <= online_games
        and offline_games + online_games <= games_played
        and offline_wins + online_wins <= wins_total
    ),
    add constraint profile_stats_peak_rating_check check (peak_rating >= rating),
    add constraint profile_stats_rating_distribution_check check (
        rating between 100 and 3000 and peak_rating >= rating
        and rating_mu > 0 and rating_sigma between 2.0 and 8.333333333333334
        and rating_version >= 2
    ),
    add constraint profile_stats_split_online_non_negative_check check (
        casual_games >= 0 and casual_wins >= 0
        and ranked_games >= 0 and ranked_wins >= 0
    ),
    add constraint profile_stats_split_online_bounds_check check (
        casual_wins <= casual_games and ranked_wins <= ranked_games
        and casual_games + ranked_games <= online_games
        and casual_wins + ranked_wins <= online_wins
    ),
    add constraint profile_stats_casual_rating_check check (
        casual_rating between 100 and 3000
        and casual_peak_rating >= casual_rating
        and casual_rating_games between 0 and casual_games
        and casual_rating_mu > 0
        and casual_rating_sigma between 2.0 and 8.333333333333334
        and casual_rating_version >= 2
    ),
    add constraint profile_stats_online_discipline_check
        check (online_abandon_strikes >= 0);

create or replace function public.create_profile_stats()
returns trigger language plpgsql set search_path = public as $$
begin
    insert into public.profile_stats (user_id) values (new.user_id)
    on conflict (user_id) do nothing;
    return new;
end;
$$;
drop trigger if exists profiles_create_stats on public.profiles;
create trigger profiles_create_stats after insert on public.profiles
    for each row execute function public.create_profile_stats();

create table if not exists public.ai_profile_stats (
    ai_key text primary key,
    display_name text not null,
    games_played integer not null default 0,
    wins_total integer not null default 0,
    online_games integer not null default 0,
    online_wins integer not null default 0,
    casual_games integer not null default 0,
    casual_wins integer not null default 0,
    ranked_games integer not null default 0,
    ranked_wins integer not null default 0,
    rating integer not null default 1000,
    peak_rating integer not null default 1000,
    rating_games integer not null default 0,
    rating_mu double precision not null default 25.0,
    rating_sigma double precision not null default 8.333333333333334,
    rating_version integer not null default 2,
    casual_rating integer not null default 1000,
    casual_peak_rating integer not null default 1000,
    casual_rating_games integer not null default 0,
    casual_rating_mu double precision not null default 25.0,
    casual_rating_sigma double precision not null default 8.333333333333334,
    casual_rating_version integer not null default 2,
    updated_at timestamptz not null default now()
);
alter table public.ai_profile_stats
    add column if not exists casual_games integer not null default 0,
    add column if not exists casual_wins integer not null default 0,
    add column if not exists ranked_games integer not null default 0,
    add column if not exists ranked_wins integer not null default 0,
    add column if not exists casual_rating integer not null default 1000,
    add column if not exists casual_peak_rating integer not null default 1000,
    add column if not exists casual_rating_games integer not null default 0,
    add column if not exists casual_rating_mu double precision not null default 25.0,
    add column if not exists casual_rating_sigma double precision not null default 8.333333333333334,
    add column if not exists casual_rating_version integer not null default 2;
alter table public.ai_profile_stats
    drop constraint if exists ai_profile_stats_non_negative_check,
    drop constraint if exists ai_profile_stats_wins_bounds_check,
    drop constraint if exists ai_profile_stats_rating_check,
    drop constraint if exists ai_profile_stats_split_online_non_negative_check,
    drop constraint if exists ai_profile_stats_split_online_bounds_check,
    drop constraint if exists ai_profile_stats_casual_rating_check;
alter table public.ai_profile_stats
    add constraint ai_profile_stats_non_negative_check check (
        games_played >= 0 and wins_total >= 0 and online_games >= 0
        and online_wins >= 0 and rating_games >= 0
    ),
    add constraint ai_profile_stats_wins_bounds_check check (
        wins_total <= games_played and online_wins <= online_games
    ),
    add constraint ai_profile_stats_rating_check check (
        rating between 100 and 3000 and peak_rating >= rating
        and rating_mu > 0 and rating_sigma between 2.0 and 8.333333333333334
        and rating_version >= 2
    ),
    add constraint ai_profile_stats_split_online_non_negative_check check (
        casual_games >= 0 and casual_wins >= 0
        and ranked_games >= 0 and ranked_wins >= 0
    ),
    add constraint ai_profile_stats_split_online_bounds_check check (
        casual_wins <= casual_games and ranked_wins <= ranked_games
        and casual_games + ranked_games <= online_games
        and casual_wins + ranked_wins <= online_wins
    ),
    add constraint ai_profile_stats_casual_rating_check check (
        casual_rating between 100 and 3000
        and casual_peak_rating >= casual_rating
        and casual_rating_games between 0 and casual_games
        and casual_rating_mu > 0
        and casual_rating_sigma between 2.0 and 8.333333333333334
        and casual_rating_version >= 2
    );
insert into public.ai_profile_stats (ai_key, display_name) values
    ('heuristicAI', 'Easy AI'), ('mediumAI', 'Medium AI'), ('neuralAI', 'Hard AI')
on conflict (ai_key) do update set display_name = excluded.display_name;

create table if not exists public.user_comrades (
    user_id uuid not null references public.profiles(user_id) on delete cascade,
    comrade_user_id uuid not null references public.profiles(user_id) on delete cascade,
    created_at timestamptz not null default now(),
    primary key (user_id, comrade_user_id),
    constraint user_comrades_not_self_check check (user_id <> comrade_user_id)
);
create index if not exists user_comrades_comrade_idx
    on public.user_comrades (comrade_user_id);

create table if not exists public.user_comrade_requests (
    requester_user_id uuid not null references public.profiles(user_id) on delete cascade,
    addressee_user_id uuid not null references public.profiles(user_id) on delete cascade,
    created_at timestamptz not null default now(),
    primary key (requester_user_id, addressee_user_id),
    constraint user_comrade_requests_not_self_check
        check (requester_user_id <> addressee_user_id)
);
create index if not exists user_comrade_requests_addressee_idx
    on public.user_comrade_requests (addressee_user_id, created_at desc);

create table if not exists public.server_bot_profiles (
    user_id uuid primary key references public.profiles(user_id) on delete cascade,
    controller text not null,
    slot integer not null,
    active boolean not null default true,
    use_count bigint not null default 0,
    last_used_at timestamptz,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint server_bot_profiles_controller_check
        check (controller in ('heuristicAI', 'mediumAI', 'neuralAI')),
    constraint server_bot_profiles_slot_check check (slot >= 1),
    constraint server_bot_profiles_controller_slot_unique unique (controller, slot)
);
alter table public.server_bot_profiles
    add column if not exists use_count bigint not null default 0,
    add column if not exists last_used_at timestamptz;
alter table public.server_bot_profiles
    drop constraint if exists server_bot_profiles_slot_check;
alter table public.server_bot_profiles
    add constraint server_bot_profiles_slot_check check (slot >= 1);
create index if not exists server_bot_profiles_population_idx
    on public.server_bot_profiles (use_count, user_id) where active;

create table if not exists public.profile_progression (
    user_id uuid primary key references public.profiles(user_id) on delete cascade,
    progress jsonb not null default '{}'::jsonb,
    completed text[] not null default '{}',
    unlocks text[] not null default '{}',
    updated_at timestamptz not null default now()
);

-- Seed the durable profile-bot pool without manufacturing local auth users.
create temporary table kolkhoz_server_bot_seed (
    user_id uuid primary key,
    controller text not null,
    slot integer not null,
    display_name text not null,
    avatar_url text not null
);
insert into kolkhoz_server_bot_seed values
    ('00000000-0000-4000-8000-000000000101', 'heuristicAI', 1, 'mossy7', 'worker1'),
    ('00000000-0000-4000-8000-000000000102', 'heuristicAI', 2, 'turnip99', 'worker2'),
    ('00000000-0000-4000-8000-000000000103', 'heuristicAI', 3, 'crabcake', 'worker3'),
    ('00000000-0000-4000-8000-000000000104', 'heuristicAI', 4, 'zimbo', 'worker4'),
    ('00000000-0000-4000-8000-000000000105', 'heuristicAI', 5, 'redkip', 'worker1'),
    ('00000000-0000-4000-8000-000000000201', 'mediumAI', 1, 'noodle44', 'worker1'),
    ('00000000-0000-4000-8000-000000000202', 'mediumAI', 2, 'lilspud', 'worker2'),
    ('00000000-0000-4000-8000-000000000203', 'mediumAI', 3, 'wallywest', 'worker3'),
    ('00000000-0000-4000-8000-000000000204', 'mediumAI', 4, 'beepboop8', 'worker4'),
    ('00000000-0000-4000-8000-000000000205', 'mediumAI', 5, 'grumble', 'worker1'),
    ('00000000-0000-4000-8000-000000000301', 'neuralAI', 1, 'toastman', 'worker1'),
    ('00000000-0000-4000-8000-000000000302', 'neuralAI', 2, 'juno13', 'worker2'),
    ('00000000-0000-4000-8000-000000000303', 'neuralAI', 3, 'bogfrog', 'worker3'),
    ('00000000-0000-4000-8000-000000000304', 'neuralAI', 4, 'pickles2', 'worker4'),
    ('00000000-0000-4000-8000-000000000305', 'neuralAI', 5, 'dingo77', 'worker1');
do $$
begin
    if to_regclass('public.server_players') is not null then
        insert into public.server_players (id)
        select user_id from kolkhoz_server_bot_seed
        on conflict (id) do nothing;
    end if;
    insert into public.profiles (user_id, display_name, avatar_url)
    select user_id, display_name, avatar_url from kolkhoz_server_bot_seed
    on conflict (user_id) do update set
        display_name = excluded.display_name,
        avatar_url = excluded.avatar_url,
        updated_at = now();
end;
$$;
insert into public.profile_stats (user_id)
select user_id from kolkhoz_server_bot_seed on conflict (user_id) do nothing;
insert into public.server_bot_profiles (user_id, controller, slot, active)
select user_id, controller, slot, true from kolkhoz_server_bot_seed
on conflict (user_id) do update set
    controller = excluded.controller,
    slot = excluded.slot,
    active = excluded.active,
    updated_at = now();
drop table kolkhoz_server_bot_seed;

-- These tables are reached only through the server repository. Remove the old
-- direct-client policy layer; the server is the only data-access authority.
drop policy if exists "authenticated users can see profiles" on public.profiles;
drop policy if exists "users can create their profile" on public.profiles;
drop policy if exists "users can update their profile" on public.profiles;
drop policy if exists "authenticated users can see profile stats" on public.profile_stats;
drop policy if exists "authenticated users can see ai profile stats" on public.ai_profile_stats;
drop policy if exists "users can see their comrades" on public.user_comrades;
drop policy if exists "users can add their comrades" on public.user_comrades;
drop policy if exists "users can remove their comrades" on public.user_comrades;
drop policy if exists "users can see their comrade requests" on public.user_comrade_requests;
drop policy if exists "users can send comrade requests" on public.user_comrade_requests;
drop policy if exists "users can update their sent comrade requests" on public.user_comrade_requests;
drop policy if exists "users can delete their comrade requests" on public.user_comrade_requests;
drop policy if exists "users can read their progression" on public.profile_progression;
alter table public.profiles disable row level security;
alter table public.profile_stats disable row level security;
alter table public.ai_profile_stats disable row level security;
alter table public.user_comrades disable row level security;
alter table public.user_comrade_requests disable row level security;
alter table public.server_bot_profiles disable row level security;
alter table public.profile_progression disable row level security;
