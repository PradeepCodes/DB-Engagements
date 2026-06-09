select top 2 * from tblrechargetransaction
select top 2 * from tbldthrechargetransaction
select top 2 * from tblfastagrechargetransaction
select top 2 * from vw_tbluserrechargetransaction--truncate table tbluserrechargetransaction

--select * from vw_tbllkuplist where lkupgroupcode_code like '%rech%type%'

--select * from dbo.vw_tboperatorvendor
select TOP 2 * from dbo.vw_tbldthoperatorvendor
select TOP 2 * from dbo.vw_tblfastagoperatorvendor
select TOP 2 * from dbo.vw_tblgiftcardoperatorvendor


select TOP 2 * from dbo.vw_tbldthoperatormargin
select TOP 2 * from dbo.vw_tblfastagoperatormargin
select TOP 2 * from dbo.vw_tblgiftcardoperatormargin


SELECT dbo.udf_get_lkuplist_mdid('@rechargetype_dthrecharge')

--exec sp_tables '%opera%vendor%'

/*
exec sp_tables '%recharge%tran%'

exec sp_sp '%initia%rech%'
*/