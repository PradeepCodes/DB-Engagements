
/*
drop table if exists tbluser_arch
go

create table dbo.tbluser_arch
(
	arch_id BIGINT IDENTITY(1,1) NOT NULL
	,user_guid VARCHAR(100)
	,user_email_id VARCHAR(100)
	,phone_number VARCHAR(15)
	,createddatetime	datetime
	,createddatetimeutc	datetime
)
go

select * from tbluser_arch
go
*/

select * from tbluser where user_guid = '56BE9DD8-CFCC-48FA-9B61-C77514E23A4A'
select * from tbluser_arch where user_guid = '56BE9DD8-CFCC-48FA-9B61-C77514E23A4A'

/*
insert into dbo.tbluser_arch (user_guid, user_email_id, phone_number, createddatetime, createddatetimeutc)
select '56BE9DD8-CFCC-48FA-9B61-C77514E23A4A', 'rajjeshsir@gmail.com', NULL, dbo.udf_get_ist_date(), getutcdate()
go

update u set
	u.user_email_id = 'arch_1', u.activeflag = 0, accountactiveflag = 0, updateddatetime = dbo.udf_get_ist_date(), updateddatetimeutc = getutcdate()
from dbo.tbluser u 
where user_guid = '56BE9DD8-CFCC-48FA-9B61-C77514E23A4A'
go
*/