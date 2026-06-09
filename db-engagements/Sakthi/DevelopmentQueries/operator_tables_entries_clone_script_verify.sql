select * from tbllkupgroupcode where lkupgroupcode_code like '%dth%'
select * from tbllkupgroupcode where lkupgroupcode_code like '%fast%'

select * from tbllkuplist where lkuplist_code like '%@dth%' ORDER BY lkuplist_name
select * from tbllkuplist where lkuplist_code like '%@fast%' ORDER BY lkuplist_name




SELECT lower(NEWID())

--sp_help 'tbldthrechargetransaction'

select * from tbldthoperator order by 2
select * from tblfastagoperator order by 2 --truncate table tblfastagoperator--delete from tblfastagoperator


select * from vw_tbldthoperatormargin ORDER BY 3
select * from tblfastagoperatormargin ORDER BY 3--truncate table tblfastagoperatormargin

select * from vw_tbldthoperatorvendor order by 3,6
select * from vw_tblfastagoperatorvendor ORDER BY 3,6--truncate table tblfastagoperatorvendor


select * from tbldthrechargeplandetail
select * from tblfastagrechargeplandetail

select * from vw_tbldthrechargetransaction
select * from vw_tblfastagrechargetransaction--truncate table tblfastagrechargetransaction



