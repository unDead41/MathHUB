-- Run as one statement batch. The subtransaction discards both temporary learners.
do $test$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  attempt uuid := gen_random_uuid();
begin
  if exists (select 1 from pg_trigger where tgrelid in (
    'auth.users'::regclass, 'public.mathhub_profiles'::regclass,
    'public.mathhub_practice'::regclass
  ) and not tgisinternal and tgenabled <> 'D' and (tgtype & 20) <> 0)
    then raise exception 'Review custom triggers first'; end if;
  if has_table_privilege('anon','public.mathhub_profiles','select') or
     has_table_privilege('anon','public.mathhub_practice','select')
    then raise exception 'Unexpected anonymous read grant'; end if;
  begin
    insert into auth.users (id) values (a),(b);
    set local role authenticated;
    perform set_config('request.jwt.claim.sub',a::text,true);
    insert into public.mathhub_profiles values (a,'Alpha',1,0);
    insert into public.mathhub_profiles values (a,'Alpha 2',5,5)
      on conflict (learner_id) do update set learner_id=excluded.learner_id,
      display_name=excluded.display_name, school_form=excluded.school_form, avatar=excluded.avatar;
    if not exists (select 1 from public.mathhub_profiles where learner_id=a and school_form=5)
      then raise exception 'Profile update failed'; end if;
    begin
      update public.mathhub_profiles set school_form=6 where learner_id=a;
      raise exception 'Accepted invalid form';
    exception when check_violation then null; end;
    begin
      update public.mathhub_profiles set learner_id=b where learner_id=a;
      raise exception 'Changed owner';
    exception when insufficient_privilege then null; end;
    insert into public.mathhub_practice (learner_id,course,attempt_id,question_id,choice)
      values (a,'f2-c13-v1',attempt,23,3),(a,'f2-c13-v1',attempt,23,0)
      on conflict (learner_id,course,attempt_id) do nothing;
    if (select count(*) from public.mathhub_practice where learner_id=a and choice=3) <> 1
      then raise exception 'Practice deduplication failed'; end if;
    begin
      update public.mathhub_practice set choice=2 where learner_id=a;
      raise exception 'Practice is mutable';
    exception when insufficient_privilege then null; end;
    begin
      insert into public.mathhub_practice (learner_id,course,attempt_id,question_id,choice)
        values (a,'f2-c13-v1',gen_random_uuid(),24,3);
      raise exception 'Invalid question';
    exception when check_violation then null; end;
    perform set_config('request.jwt.claim.sub',b::text,true);
    if exists (select 1 from public.mathhub_profiles where learner_id=a) or
       exists (select 1 from public.mathhub_practice where learner_id=a)
      then raise exception 'Cross-user read'; end if;
    update public.mathhub_profiles set display_name='Beta' where learner_id=a;
    if found then raise exception 'Cross-user profile update'; end if;
    begin
      insert into public.mathhub_practice (learner_id,course,attempt_id,question_id,choice)
        values (a,'f2-c13-v1',gen_random_uuid(),0,2);
      raise exception 'Cross-user practice write';
    exception when insufficient_privilege then null; end;
    insert into public.mathhub_profiles values (b,'Beta',2,3);
    raise sqlstate 'MH001' using message='Discard fixtures';
  exception when sqlstate 'MH001' then null; end;
  if exists (select 1 from auth.users where id in (a,b)) or
     exists (select 1 from public.mathhub_profiles where learner_id in (a,b)) or
     exists (select 1 from public.mathhub_practice where learner_id in (a,b))
    then raise exception 'Rollback incomplete'; end if;
end $test$;
select 'PASS profile edits, practice, validation, isolation and rollback' as result;
