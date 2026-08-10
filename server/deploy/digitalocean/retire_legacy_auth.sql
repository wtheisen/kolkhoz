-- Production-only retirement of imported legacy database objects.
-- identity_schema.sql must run first so verified email addresses and canonical
-- player UUIDs are preserved before this legacy storage is removed.
begin;

drop table if exists public.game_reactions;
drop table if exists public.game_updates;
drop table if exists public.game_actions;
drop table if exists public.profile_progression_events;
drop table if exists public.game_seats;
drop table if exists public.game_sessions;

drop function if exists public.is_game_session_player(uuid);
drop function if exists public.record_offline_result(boolean);

drop schema if exists auth cascade;

commit;
