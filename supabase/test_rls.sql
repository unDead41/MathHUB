-- Run the whole file as a single request. The inner block rolls back even if
-- the SQL client automatically commits the surrounding statement.
do $test$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  q text := 'quiz-' || gen_random_uuid()::text;
  actual_score integer;
begin
  if exists (
    select 1 from pg_trigger
    where tgrelid in ('auth.users'::regclass, 'public.mathhub_results'::regclass)
      and not tgisinternal and tgenabled <> 'D' and (tgtype & 4) = 4
  ) then
    raise exception 'Review custom insert triggers before running this test';
  end if;
  begin
    insert into auth.users (id) values (a), (b);
    set local role authenticated;
    perform set_config('request.jwt.claim.sub', a::text, true);
    if auth.uid() is distinct from a then raise exception 'Incorrect learner A'; end if;
    insert into public.mathhub_results (learner_id, course, entry_id, answers)
    values (a, 'f2-c13-v1', q, '{1,2,0,3,1,0,2,3}'),
           (a, 'f2-c13-v1', 'lesson-1', '{2}')
    on conflict (learner_id, course, entry_id) do nothing;
    insert into public.mathhub_results (learner_id, course, entry_id, answers)
    values (a, 'f2-c13-v1', q, '{0,0,0,0,0,0,0,0}')
    on conflict (learner_id, course, entry_id) do nothing;
    select score into strict actual_score from public.mathhub_results
      where learner_id = a and entry_id = q;
    if actual_score <> 8 or (select count(*) from public.mathhub_results where learner_id=a) <> 2
      then raise exception 'Incorrect score or duplicate results'; end if;
    perform set_config('request.jwt.claim.sub', b::text, true);
    if auth.uid() is distinct from b then raise exception 'Incorrect learner B'; end if;
    if exists(select 1 from public.mathhub_results where learner_id=a)
      then raise exception 'Learner B could read A'; end if;
    begin
      insert into public.mathhub_results (learner_id, entry_id, answers)
      values (a, 'lesson-2', '{1}');
      raise exception 'Learner B could insert for A';
    exception when insufficient_privilege then null;
    end;
    insert into public.mathhub_results (learner_id, entry_id, answers)
    values (b, 'lesson-2', '{1}');
    if (select count(*) from public.mathhub_results where learner_id=b) <> 1
      then raise exception 'Learner B cannot read own result'; end if;
    raise sqlstate 'MH001' using message = 'Rollback test records';
  exception when sqlstate 'MH001' then null;
  end;
  if exists(select 1 from auth.users where id in (a,b))
     or exists(select 1 from public.mathhub_results where learner_id in (a,b))
     then raise exception 'Unexpected test data after rollback'; end if;
end $test$;
select 'PASS - two isolated learners, score, duplicate protection and rollback' as mathhub_test;
