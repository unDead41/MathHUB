-- MathHUB | Form 2, Chapter 13. The answer key is versioned with the course.
-- A completion or finished quiz is immutable. Duplicate submissions are idempotent.
create table public.mathhub_results (
  learner_id uuid not null references auth.users(id) on delete cascade,
  course text not null default 'f2-c13-v1' check (course = 'f2-c13-v1'),
  entry_id text not null,
  answers smallint[] not null,
  recorded_at timestamptz not null default now(),
  score smallint generated always as (
    case when cardinality(answers) = 8 then
      (answers[1]=1)::int + (answers[2]=2)::int +
      (answers[3]=0)::int + (answers[4]=3)::int +
      (answers[5]=1)::int + (answers[6]=0)::int +
      (answers[7]=2)::int + (answers[8]=3)::int
    else 1 end
  ) stored,
  primary key (learner_id, course, entry_id),
  constraint valid_choices check (
    array_ndims(answers)=1 and array_lower(answers,1)=1
    and array_position(answers, null) is null
    and answers <@ array[0,1,2,3]::smallint[] and
    ((entry_id ~ '^lesson-[1-4]$' and cardinality(answers)=1
      and answers[1] = case entry_id when 'lesson-1' then 2 when 'lesson-2' then 1
                                    when 'lesson-3' then 3 when 'lesson-4' then 0 end)
     or (entry_id ~ '^quiz-[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$'
         and cardinality(answers)=8)))
);

alter table public.mathhub_results enable row level security;
revoke all on table public.mathhub_results from public, anon, authenticated;
grant select, insert (learner_id, course, entry_id, answers)
  on table public.mathhub_results to authenticated;

create policy "read own mathhub results" on public.mathhub_results
  for select to authenticated using ((select auth.uid()) = learner_id);
create policy "submit own mathhub results" on public.mathhub_results
  for insert to authenticated with check ((select auth.uid()) = learner_id);
