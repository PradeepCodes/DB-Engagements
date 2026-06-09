--select max(createddate) from dev_dthplandata

/*
	select top 2 * from vw_tbloperator
	select top 2 * from vw_tbloperatormargin
	select top 2 * from vw_tblrechargeplandetail
	select top 2 * from tblrechargetransaction
*/

----
--select * from tbllkuplist WHERE lkuplist_code LIKE '@dthoperatorvendor%' 
select * from vw_tbldthoperator order by operator_guid
select * from vw_tbldthoperatormargin order by operatorvendor_lkupmdid, operator_guid-- add vendor specific
--select top 2 * from tbl_stg_dthrechargeplandetail--
select top 2 * from tbldthrechargeplandetail
select top 2 * from tbldthrechargetransaction_20240214
select * from vw_tbldthrechargetransaction -- operatir & plan, stored proced has to give which vendor is going to be recharge vendor

--truncate table tbldthrechargetransaction

--select * into dbo.tbl_stg_dthrechargeplandetail_20240215 from dbo.tbl_stg_dthrechargeplandetail

select count(1), max(createddatetime) from dbo.tbl_stg_dthrechargeplandetail_20240214
select count(1), max(createddatetime) from dbo.tbl_stg_dthrechargeplandetail_20240215
select count(1), max(createddatetime) from dbo.tbl_stg_dthrechargeplandetail 
select count(1), max(createddatetime) from dbo.tbldthrechargeplandetail_20240214
select count(1), max(createddatetime) from dbo.tbldthrechargeplandetail

/*
	truncate table tbldthrechargeplandetail
	truncate table tbl_stg_dthrechargeplandetail 
	insert into tbl_stg_dthrechargeplandetail (plan_operator,plan_circle,plan_name,plan_price,plan_validity,plan_desc,plan_type,createddatetime,createddatetimeutc)
	select plan_operator,plan_circle,plan_name,plan_price,plan_validity,plan_desc,plan_type,createddatetime,createddatetimeutc from tbl_stg_dthrechargeplandetail_20240214
*/

select top 5 * from dbo.tbl_stg_dthrechargeplandetail
select top 5 * from dbo.tbldthrechargeplandetail_20240214
select top 5 * from dbo.tbldthrechargeplandetail



select distinct plan_circle from tbl_stg_dthrechargeplandetail where comment_desc is not null order by 1 
select distinct circle_displayname from vw_tblcircle_dth order by 1 

