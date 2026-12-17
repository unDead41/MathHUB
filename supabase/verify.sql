-- Read-only verification for the MathHUB table in Project1.
select c.relrowsecurity as rls_enabled,
       has_table_privilege('anon', c.oid, 'select') as anon_read_should_be_false,
       has_table_privilege('authenticated', c.oid, 'select') as member_read,
       has_column_privilege('authenticated', c.oid, 'answers','insert') as member_submit,
       has_table_privilege('authenticated', c.oid, 'update') as member_update_should_be_false,
       has_table_privilege('authenticated', c.oid, 'delete') as member_delete_should_be_false
from pg_class c where c.oid = 'public.mathhub_results'::regclass;

select policyname, cmd, roles, qual, with_check
from pg_policies
where schemaname = 'public' and tablename = 'mathhub_results';
