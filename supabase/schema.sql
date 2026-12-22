-- 웍 앤 샷 Supabase 스키마. Supabase 대시보드 → SQL Editor에 붙여 넣어 한 번 실행한다.
-- 모든 테이블은 RLS를 켜고 '내 행만' 읽고 쓴다. 다른 사람 기록은 weekly_ranking 함수로만 본다.

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  nickname text not null check (char_length(btrim(nickname)) between 2 and 12),
  hat text not null default 'tall' check (hat in ('tall', 'bandana', 'cap')),
  coins integer not null default 0 check (coins >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.upgrades (
  user_id uuid not null references public.profiles (id) on delete cascade,
  upgrade_id text not null check (upgrade_id in ('burner', 'spice', 'apron')),
  level integer not null default 0 check (level >= 0),
  primary key (user_id, upgrade_id)
);

create table if not exists public.stage_progress (
  user_id uuid not null references public.profiles (id) on delete cascade,
  stage_id text not null,
  cleared boolean not null default false,
  best_score integer not null default 0 check (best_score >= 0),
  best_grade text check (best_grade in ('S', 'A', 'B', 'C')),
  updated_at timestamptz not null default now(),
  primary key (user_id, stage_id)
);

create table if not exists public.codex_entries (
  user_id uuid not null references public.profiles (id) on delete cascade,
  enemy_id text not null,
  unlocked_at timestamptz not null default now(),
  perfect_count integer not null default 0 check (perfect_count >= 0),
  primary key (user_id, enemy_id)
);

create table if not exists public.runs (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  stage_id text not null,
  score integer not null check (score >= 0),
  max_combo integer not null default 0,
  perfect_harvests integer not null default 0,
  burnt integer not null default 0,
  grade text check (grade in ('S', 'A', 'B', 'C')),
  daily_seed text,
  played_at timestamptz not null default now()
);

create index if not exists runs_played_at_idx on public.runs (played_at);
create index if not exists runs_user_id_idx on public.runs (user_id);

alter table public.profiles enable row level security;
alter table public.upgrades enable row level security;
alter table public.stage_progress enable row level security;
alter table public.codex_entries enable row level security;
alter table public.runs enable row level security;

-- 프로필: 내 것만 읽기·만들기·고치기
create policy "profiles: read own" on public.profiles for select to authenticated using (id = (select auth.uid()));
create policy "profiles: insert own" on public.profiles for insert to authenticated with check (id = (select auth.uid()));
create policy "profiles: update own" on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- 강화·진행·도감: 내 행만 모든 작업
create policy "upgrades: own rows" on public.upgrades for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "stage_progress: own rows" on public.stage_progress for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "codex_entries: own rows" on public.codex_entries for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- 한 판 기록: 내 것만 읽고 추가(수정·삭제 없음)
create policy "runs: read own" on public.runs for select to authenticated using (user_id = (select auth.uid()));
create policy "runs: insert own" on public.runs for insert to authenticated with check (user_id = (select auth.uid()));

-- 로그인한 사용자만 테이블을 쓸 수 있게 명시적으로 권한을 준다(행 단위로는 위 RLS가 다시 막는다).
grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on public.upgrades, public.stage_progress, public.codex_entries to authenticated;
grant select, insert on public.runs to authenticated;

-- 주간 랭킹: 이번 주(월요일 0시, 한국 시간)부터 사람마다 최고 점수 하나. 닉네임·모자·점수만 돌려준다.
create or replace function public.weekly_ranking(lim integer default 50)
returns table (nickname text, hat text, score integer, week_of date)
language sql
stable
security definer
set search_path = ''
as $$
  with week as (
    select date_trunc('week', now() at time zone 'Asia/Seoul') as start_kst
  )
  select p.nickname, p.hat, max(r.score)::integer as score, (select start_kst::date from week) as week_of
  from public.runs r
  join public.profiles p on p.id = r.user_id
  where (r.played_at at time zone 'Asia/Seoul') >= (select start_kst from week)
  group by p.id, p.nickname, p.hat
  order by score desc
  limit least(greatest(lim, 1), 100);
$$;

revoke all on function public.weekly_ranking(integer) from public, anon;
grant execute on function public.weekly_ranking(integer) to authenticated;
