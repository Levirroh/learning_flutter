-- Apenas leitura. Executar no SQL Editor do projeto existente.
select column_name, data_type, is_nullable, column_default
from information_schema.columns where table_schema = 'public' and table_name = 'items';
select conname, pg_get_constraintdef(oid) from pg_constraint
where conrelid = 'public.items'::regclass;
select relrowsecurity from pg_class where oid = 'public.items'::regclass;
select grantee, privilege_type from information_schema.role_table_grants
where table_schema = 'public' and table_name = 'items';
select policyname, permissive, roles, cmd, qual, with_check
from pg_policies where schemaname = 'public' and tablename = 'items';
-- Conferir exatamente as quatro políticas do setup.sql e ausência de políticas
-- permissivas extras; elas podem ampliar acesso por serem combinadas com OR.
