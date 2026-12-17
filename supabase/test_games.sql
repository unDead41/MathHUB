-- Temporary learners, matches and visibility change are discarded together.
do $test$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  m uuid := gen_random_uuid();
  spec jsonb := '{"total":6,"event":[0,2],"options":[1,2,3,4]}';
  rounds jsonb := jsonb_build_array(spec,spec,spec);
  r jsonb;
  h int;
  pick int;
  budget int;
begin
  if exists (select 1 from pg_trigger where tgrelid in (
    'auth.users'::regclass,'public.mathhub_questions'::regclass,'public.mathhub_duels'::regclass
  ) and not tgisinternal and tgenabled <> 'D' and (tgtype & 20) <> 0)
    then raise exception 'Review custom triggers first'; end if;
  if has_table_privilege('anon','public.mathhub_duels','select')
    or has_any_column_privilege('anon','public.mathhub_duels','insert')
    or has_column_privilege('authenticated','public.mathhub_duels','player_score','insert')
    or has_table_privilege('authenticated','public.mathhub_duels','delete')
    or has_any_column_privilege('authenticated','public.mathhub_questions','update')
    then raise exception 'Unexpected grant'; end if;
  if (select count(*) from public.mathhub_questions where course='f2-c13-v1' and published) <> 24
    or exists (select 1 from public.mathhub_questions where course='f2-c13-v1'
               group by module_no,difficulty having count(*) <> 2)
    then raise exception 'Incomplete course'; end if;
  begin
    insert into auth.users(id) values(a),(b);
    update public.mathhub_questions set published=false where course='f2-c13-v1' and question_id=0;
    set local role anon;
    if (select count(*) from public.mathhub_questions where course='f2-c13-v1') <> 23
      then raise exception 'Incorrect guest visibility'; end if;
    begin
      update public.mathhub_questions set published=true;
      raise exception 'Guest edit';
    exception when insufficient_privilege then null; end;
    for lvl in 0..2 loop
      budget := (array[12,100,1200])[lvl+1];
      r := public.mathhub_simulate_duel(lvl,rounds);
      if jsonb_array_length(r) <> 3 then raise exception 'Wrong length'; end if;
      for i in 0..2 loop
        h := (r->i->>'hits')::int;
        pick := (r->i->>'choice')::int;
        if (r->i->>'trials')::int is distinct from budget or h is null or pick is null
          or h not between 0 and budget or pick not between 0 and 3
          or exists (select 1 from generate_series(1,4) v
            where abs(v*budget-h*6) < abs((pick+1)*budget-h*6))
          then raise exception 'Bad Monte Carlo pick'; end if;
      end loop;
    end loop;
    begin
      perform public.mathhub_simulate_duel(3,rounds);
      raise exception 'Invalid level';
    exception when invalid_parameter_value then null; end;
    begin
      perform public.mathhub_simulate_duel(1,rounds||rounds);
      raise exception 'Unbounded round count';
    exception when invalid_parameter_value then null; end;
    begin
      perform public.mathhub_simulate_duel(0,jsonb_set(rounds,'{0,event}','[1,1]'));
      raise exception 'Duplicate outcome';
    exception when invalid_parameter_value then null; end;
    set local role authenticated;
    perform set_config('request.jwt.claim.sub',a::text,true);
    if (select count(*) from public.mathhub_questions where course='f2-c13-v1') <> 23
      then raise exception 'Draft visible'; end if;
    insert into public.mathhub_duels
      (learner_id,course,match_id,played_at,difficulty,cloud_bot,player_choices,bot_choices,answer_keys)
    values (a,'f2-c13-v1',m,now(),1,true,'{0,1,3}','{1,2,2}','{0,1,2}'),
           (a,'f2-c13-v1',m,now(),1,false,'{0,1,2}','{2,2,2}','{0,1,2}')
      on conflict (learner_id,course,match_id) do nothing;
    if (select count(*) from public.mathhub_duels where match_id=m and player_score=2 and bot_score=1) <> 1
      then raise exception 'Scoring or deduplication failed'; end if;
    begin
      insert into public.mathhub_duels values(a,'f2-c13-v1',gen_random_uuid(),now(),0,false,'{1,2}','{1,2,3}','{1,2,3}');
      raise exception 'Bad length';
    exception when check_violation then null; end;
    begin
      insert into public.mathhub_duels values(a,'f2-c13-v1',gen_random_uuid(),now(),0,false,'{1,null,2}','{1,2,3}','{1,2,3}');
      raise exception 'Null answer';
    exception when check_violation then null; end;
    begin
      update public.mathhub_duels set difficulty=2 where match_id=m;
      raise exception 'Match changed';
    exception when insufficient_privilege then null; end;
    perform set_config('request.jwt.claim.sub',b::text,true);
    if exists(select 1 from public.mathhub_duels where learner_id=a)
      then raise exception 'Wrong learner'; end if;
    begin
      insert into public.mathhub_duels values(a,'f2-c13-v1',gen_random_uuid(),now(),0,false,'{1,2,3}','{1,2,3}','{1,2,3}');
      raise exception 'Cross-user write';
    exception when insufficient_privilege then null; end;
    raise sqlstate 'MH001' using message='Discard fixtures';
  exception when sqlstate 'MH001' then null; end;
  if exists(select 1 from auth.users where id in (a,b)) or
     exists(select 1 from public.mathhub_duels where learner_id in (a,b)) or
     not exists(select 1 from public.mathhub_questions where course='f2-c13-v1' and question_id=0 and published)
    then raise exception 'Rollback incomplete'; end if;
end $test$;
select 'PASS catalogue, three bot levels, valid picks, scoring, isolation, retries, rollback' as result;
