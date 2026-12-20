-- 근무현황판 기기 간 원본 데이터 동기화 테이블
-- 기존 가족 공유 테이블과 함수는 변경하지 않습니다.
-- 이 테이블은 로그인한 소유자 본인만 읽고 쓸 수 있습니다.

create table if not exists public.shift_dashboard_master (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null,
  revision bigint not null default 1,
  updated_at timestamptz not null default now()
);

-- 공개(비로그인) 사용자는 접근할 수 없도록 RLS를 켭니다.
alter table public.shift_dashboard_master enable row level security;

-- 기존 정책이 있더라도 이 이름의 정책은 안전한 소유자 정책으로 교체합니다.
drop policy if exists "shift_dashboard_master_select_own" on public.shift_dashboard_master;
drop policy if exists "shift_dashboard_master_insert_own" on public.shift_dashboard_master;
drop policy if exists "shift_dashboard_master_update_own" on public.shift_dashboard_master;

create policy "shift_dashboard_master_select_own"
on public.shift_dashboard_master
for select
to authenticated
using (auth.uid() = user_id);

create policy "shift_dashboard_master_insert_own"
on public.shift_dashboard_master
for insert
to authenticated
with check (auth.uid() = user_id);

create policy "shift_dashboard_master_update_own"
on public.shift_dashboard_master
for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

-- 로그인 사용자에게 필요한 권한만 부여합니다. 삭제 권한은 주지 않습니다.
revoke all on table public.shift_dashboard_master from anon;
revoke all on table public.shift_dashboard_master from authenticated;
grant select, insert, update on table public.shift_dashboard_master to authenticated;

-- anon에는 어떤 정책이나 권한도 부여하지 않습니다.
