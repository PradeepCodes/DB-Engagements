exec sp_tables '%dth%'
exec sp_tables '%fastag%'
exec sp_tables '%giftcard%'

select 'exec sp_helptext ' + name, * from sys.procedures where name like '%fastag%'
select 'exec sp_helptext ' + name, * from sys.procedures where name like '%giftcard%'

SELECT * FROM tbllkuplist WHERE lkuplist_code LIKE '@dthoperatorvendor%'
SELECT * FROM tbllkuplist WHERE lkuplist_code LIKE '@fastagoperatorvendor%'

select top 2 * from tbldthoperator
select top 2 * from tblfastagoperator

select top 2 * from tbldthoperatormargin
select top 2 * from tblfastagoperatormargin

select top 2 * from tbldthoperatorvendor
select top 2 * from tblfastagoperatorvendor

select top 2 * from tbldthrechargetransaction
select top 2 * from tblfastagrechargetransaction

--truncate table tblfastagrechargetransaction


/*
insert into tblfastagoperatormargin (operatormargin_guid, operator_guid, value_from, value_to, margin_value, margin_commission_lkupmdid, start_date, end_date, activeflag, createddatetime, createddatetimeutc)
select newid(),'B187BAA5-57F0-40CF-B82B-5A8CEFD1B04D', 1, 99999,2,'a36b1181-d423-4af3-9b17-5a361a510b61',GETDATE(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE()


INSERT INTO tblfastagoperatorvendor (operator_guid, fastagoperatorvendor_lkupmdid, margin_value,  margin_commission_lkupmdid, start_date, end_date, activeflag, createddatetime, createddatetimeutc)
select 'B187BAA5-57F0-40CF-B82B-5A8CEFD1B04D', 'b3dacf5e-6a55-4c67-bb67-2d018127e26f', 3, 'a36b1181-d423-4af3-9b17-5a361a510b61',GETDATE(),'99991231',1,dbo.udf_get_ist_date(), GETUTCDATE()

*/