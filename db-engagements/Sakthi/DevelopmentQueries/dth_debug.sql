

select * from vw_tbllkuplist where lkupgroupcode_code = '@rechargetxnstatus'

/*
	EXEC dbo.sp_get_dth_recharge_transaction 'CF114844-C6B6-4D2F-880B-2CBA99CF0476'
	exec dbo.sp_get_dth_recharge_retry_transaction
	exec dbo.sp_get_pending_dth_recharge_transaction 
*/

select ext_status_message, rechargetxnstatus_code, rechargetxnstatus_display,  COUNT(1)
from vw_tbldthrechargetransaction
group by ext_status_message, rechargetxnstatus_code, rechargetxnstatus_display
order by ext_status_message, rechargetxnstatus_code, rechargetxnstatus_display

select 
	* 
from tbldthoperatorvendor 
where activeflag = 1

select 
	* 
from vw_tbldthoperatorvendor 
where activeflag = 1


SELECT
	DATEDIFF(MI,createddatetime,dbo.udf_get_ist_date()),
	createddatetime, createddatetimeutc, ext_status_message, rechargetxnstatus_code, rechargetxnstatus_display, reference_no, ext_transaction_id
	,*
FROM vw_tbldthrechargetransaction
--WHERE rechargetxnstatus_code = '@rechargetxnstatus_failed'
--and user_email_id NOT IN ( 'cz.pradeepp@gmail.com', 'cz.thenmozhi@gmail.com')
WHERE recharge_date >= '20240413'
--and rechargetxnstatus_code = '@rechargetxnstatus_initiated'
order by recharge_id desc

select * from vw_vendor_cazhon_recharge_txn_status_mapping
where ext_status_message like '%pending%' or  ext_status_message like '%proc%'
order by 5,4,3,2,1

select * from vw_vendor_cazhon_recharge_txn_status_mapping where ext_status_message = 'Pending'

--update l set l.lkup_value2 = '@rechargetxnstatus_pendingrequestaccepted' from tbllkup l where lkup_value3 = 'Request is processing!'


--select * from vw_vendor_cazhon_recharge_txn_status_mapping where rechargetxnstatus_display_interim = 'Pending'
--AND rechargetxnstatus_code_interim NOT IN ( '@rechargetxnstatus_initiated', '@rechargetxnstatus_retry', '@rechargetxnstatus_refunded' ) --and restrict these status
--order by 5,4,3,2,1

--select * from vw_vendor_cazhon_recharge_txn_status_mapping where rechargetxnstatus_display_interim = 'Pending'
--AND rechargetxnstatus_code_final NOT IN ( '@rechargetxnstatus_initiated', '@rechargetxnstatus_retry', '@rechargetxnstatus_refunded' ) --and restrict these status
--order by 5,4,3,2,1

/*

select * from tbljobeventdtl where job_process_id = 12

--select * from vw_tbljobprocesshdr

select external_amt, timestamp_cnt, comment_desc, logged_by_process_nm, * from vw_tbldthrechargetransaction Where rechargetxnstatus_code = '@rechargetxnstatus_cancelled' and external_amt > 0 order by recharge_id desc

select * from vw_tblusertransaction where transactiontype_code like '%upi%' and logged_by_process_nm like '%dth%' order by convert(int,transaction_reference_id) desc
*/

