USE cazhon
GO

EXEC dbo.sp_allow_deny_alter_to_tables 'cazhonsupport','deny'
EXEC dbo.sp_allow_deny_delete_to_tables 'cazhonsupport','deny'

-------------


DECLARE @STRSQL NVARCHAR(MAX), @USERNAME VARCHAR(30)

SET @USERNAME='[cazhonsupport] '
SET @STRSQL=''

--stored proc, functions
select @STRSQL+=CHAR(13)+'DENY EXECUTE ON ['+ s.name+'].['+obj.name+'] TO '+@USERNAME+';'
from
sys.all_objects as obj
inner join
sys.schemas s ON obj.schema_id = s.schema_id
where obj.type in ('P', 'FN', 'TN')
AND s.NAME NOT IN ('SYS','INFORMATION_SCHEMA')

select @STRSQL

EXEC SP_EXECUTESQL @STRSQL

--table, view
select @STRSQL = ''
select @STRSQL+=CHAR(13)+'DENY SELECT ON ['+ s.name+'].['+obj.name+'] TO'+@USERNAME+';'
from
sys.all_objects as obj
inner join
sys.schemas s ON obj.schema_id = s.schema_id
where obj.type in ('U', 'V')
AND s.NAME NOT IN ('SYS','INFORMATION_SCHEMA')

select @STRSQL

EXEC SP_EXECUTESQL @STRSQL

--Type
select @STRSQL = ''
select @STRSQL+=CHAR(13)+'DENY EXECUTE ON TYPE:: dbo.['+ name+'] TO'+@USERNAME+';'
from
systypes
where NAME LIKE 'typ%'

select @STRSQL

EXEC SP_EXECUTESQL @STRSQL



-------------

--provide permission to only specific objects

GRANT SELECT ON [dbo].[vw_tbluserreferral] TO [cazhonsupport]
GRANT SELECT ON [dbo].[vw_tblrechargetransaction] TO [cazhonsupport]


GRANT EXECUTE ON [dbo].sp_get_daily_report TO [cazhonsupport]
GRANT EXECUTE ON [dbo].sp_get_daily_b2bcustomers TO [cazhonsupport]