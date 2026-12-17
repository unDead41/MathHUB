-- One shared spending guard for guest and signed-in requests. No prompt,
-- learner, address, or provider credentials are stored.
create table public.mathhub_luna_budget (
  singleton boolean primary key default true check (singleton),
  day_utc date not null,
  used_today integer not null check (used_today >= 0),
  minute_utc timestamptz not null,
  used_minute integer not null check (used_minute >= 0)
);
alter table public.mathhub_luna_budget enable row level security;
revoke all on public.mathhub_luna_budget from public, anon, authenticated;
grant select, insert, update on public.mathhub_luna_budget to service_role;

create function public.mathhub_reserve_luna(daily_limit integer)
returns boolean language plpgsql security invoker set search_path = '' as $$
declare
  today date := (statement_timestamp() at time zone 'UTC')::date;
  slot timestamptz := date_trunc('minute',statement_timestamp());
begin
  if daily_limit is null or daily_limit not between 1 and 500 then
    return false;
  end if;
  insert into public.mathhub_luna_budget as b
    (singleton,day_utc,used_today,minute_utc,used_minute)
  values (true,today,1,slot,1)
  on conflict (singleton) do update set
    day_utc=today, used_today=case when b.day_utc<today then 1 else b.used_today+1 end,
    minute_utc=slot, used_minute=case when b.minute_utc<slot then 1 else b.used_minute+1 end
  where (b.day_utc<today or b.used_today<daily_limit)
    and (b.minute_utc<slot or b.used_minute<8) and b.minute_utc<=slot;
  return found;
end;
$$;
revoke all on function public.mathhub_reserve_luna(integer) from public, anon, authenticated;
grant execute on function public.mathhub_reserve_luna(integer) to service_role;
