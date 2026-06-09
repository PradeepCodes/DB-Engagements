
--grant execution on stored proc, functions
EXEC dbo.sp_grant_execute_permission 'P','cazhonfo'
EXEC dbo.sp_grant_execute_permission 'P','cazhonbo'
EXEC dbo.sp_grant_execute_permission 'P','cazhonro'
EXEC dbo.sp_grant_execute_permission 'FN','cazhonfo'
EXEC dbo.sp_grant_execute_permission 'FN','cazhonbo'
EXEC dbo.sp_grant_execute_permission 'FN','cazhonro'

--grant select on tables & views
EXEC dbo.sp_grant_execute_permission 'U','cazhonfo'
EXEC dbo.sp_grant_execute_permission 'U','cazhonbo'
EXEC dbo.sp_grant_execute_permission 'U','cazhonro'
EXEC dbo.sp_grant_execute_permission 'V','cazhonfo'
EXEC dbo.sp_grant_execute_permission 'V','cazhonbo'
EXEC dbo.sp_grant_execute_permission 'V','cazhonro'

--grant execute on table types
EXEC dbo.sp_grant_execute_permission 'T','cazhonfo'
EXEC dbo.sp_grant_execute_permission 'T','cazhonbo'
EXEC dbo.sp_grant_execute_permission 'T','cazhonro'

------------------------

--deny alter tables
EXEC dbo.sp_allow_deny_alter_to_tables 'cazhonfo','deny'
EXEC dbo.sp_allow_deny_alter_to_tables 'cazhonbo','deny'
EXEC dbo.sp_allow_deny_alter_to_tables 'cazhonro','deny'

------------------------

--allow delete
EXEC dbo.sp_allow_deny_delete_to_tables 'cazhonfo','allow'
EXEC dbo.sp_allow_deny_delete_to_tables 'cazhonbo','allow'
EXEC dbo.sp_allow_deny_delete_to_tables 'cazhonro','allow'

------------------------

--allow truncate

EXEC dbo.sp_allow_truncate_tables @username = 'cazhonfo'
EXEC dbo.sp_allow_truncate_tables @username = 'cazhonbo'
EXEC dbo.sp_allow_truncate_tables @username = 'cazhonro'

------------------------

/*
SELEcT GETDATE(),* FROM vw_tbljobprocesshdr

SELECT * FROM tbljobprocessdtl

SELECT * FROM tbljobeventdtl WHERE job_process_id =3 
ORDER BY createddatetime desc

*/