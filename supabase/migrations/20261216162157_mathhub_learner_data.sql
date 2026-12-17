-- Profiles span courses. Practice IDs identify individual submissions, including retries.
create table public.mathhub_profiles (
  learner_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (
    char_length(display_name) between 1 and 32
    and display_name = btrim(display_name)
    and display_name !~ '[[:cntrl:]]'
    and display_name ~ '[^[:space:]]'
  ),
  school_form smallint not null check (school_form between 1 and 5),
  avatar smallint not null check (avatar between 0 and 5)
);

create table public.mathhub_practice (
  learner_id uuid not null references auth.users(id) on delete cascade,
  course text not null check (course = 'f2-c13-v1'),
  attempt_id uuid not null,
  question_id smallint not null check (question_id between 0 and 23),
  choice smallint not null check (choice between 0 and 3),
  recorded_at timestamptz not null default now(),
  primary key (learner_id, course, attempt_id)
);

alter table public.mathhub_profiles enable row level security;
alter table public.mathhub_practice enable row level security;
revoke all on public.mathhub_profiles, public.mathhub_practice from public, anon, authenticated;
grant select, insert, update on public.mathhub_profiles to authenticated;
grant select, insert (learner_id, course, attempt_id, question_id, choice)
  on public.mathhub_practice to authenticated;

create policy "Read own profile" on public.mathhub_profiles
  for select to authenticated using ((select auth.uid()) = learner_id);
create policy "Create own profile" on public.mathhub_profiles
  for insert to authenticated with check ((select auth.uid()) = learner_id);
create policy "Edit own profile" on public.mathhub_profiles
  for update to authenticated using ((select auth.uid()) = learner_id)
  with check ((select auth.uid()) = learner_id);
create policy "Read own practice" on public.mathhub_practice
  for select to authenticated using ((select auth.uid()) = learner_id);
create policy "Submit own practice" on public.mathhub_practice
  for insert to authenticated with check ((select auth.uid()) = learner_id);
