/*
	select * from tbluser where user_guid = '56BE9DD8-CFCC-48FA-9B61-C77514E23A4A'
	select * from tbluser where user_email_id like '%gmk%'
	select * from tbluser where user_firsT_name like '%vars%'
	select * from tbluser where phone_number = '9566703427'

	SELECT TOP 10 * FROM tblshoppingtrip order by shoppingtrip_id desc

	select * from dbo.tbluser_arch

*/

--tbluser
select 
	'tbluser' 'tbluser',
	lifetime_cash_back_amt, available_withdrawl_cash_amt, referral_code, referral_amt, welcomebonus_guid, welcomebonus_amt
	,createddatetime, updateddatetime
	,* --update u set lifetime_cash_back_amt = 748.14, available_withdrawl_cash_amt = 0.22, welcomebonus_amt = welcomebonus_amt, referral_amt = referral_amt
	--update u set lifetime_cash_back_amt = lifetime_cash_back_amt + 100, available_withdrawl_cash_amt = available_withdrawl_cash_amt + 100
	--update u set createddatetime = '2022-03-10 05:45:15.780', createddatetimeutc = '2022-03-10 05:45:15.780'
	--update u set phone_number = '6385485507'
	--delete u
from tbluser u 
where user_email_id = 'arch_1'

/*
select 
	'tbluserreferral' 'tbluserreferral'
	,* 
from tbluserreferral 
where referred_by_user_guid in (select user_guid from tbluser where user_email_id = 'arch_1')

*/

/*
select 
	'tblshoppingtriphistory' 'tblshoppingtriphistory', createddatetime, updateddatetime
	,* 
from tblshoppingtriphistory 
where user_guid IN (select user_guid from tbluser where user_email_id = 'arch_1')
--and shoppingtrip_id IN ('116059')
ORDER BY shoppingtrip_id DESC
*/

select 
	'tblshoppingtrip' 'tblshoppingtrip', s.createddatetime, s.updateddatetime,
	st.store_name,
	l.lkuplist_code,
	l.lkuplist_name as shp_status, is_Cashback_updated, cashback_amt,
	lg.lkuplist_name as gpb_status,
	 s.* --update s set shoppingtripstatus_lkupmdid = '397ab385-6ad4-4ac8-933d-509cc6cd9d9a'--, cashback_amt = 0, is_Cashback_updated = 0, status_updated_by = NULL
	 --update s set s.createddatetime =dateadd(dd,-3,s.createddatetime), s.createddatetimeutc =dateadd(dd,-3,s.createddatetime)
	--update s set s.updateddatetime =dateadd(dd,2,s.createddatetime), s.updateddatetimeutc =dateadd(dd,2,s.createddatetime)
	--update s set s.cashback_amt = 10, is_Cashback_updated = 1, s.updateddatetime = getdate(), s.updateddatetimeutc = getdate(), s.timestamp_cnt = s.timestamp_cnt + 1
	--UPDATE S SET S.STATUS_UPDATED_BY = 'ADMIN'
	--update s set cashback_amt = '29.25', is_Cashback_updated = 0--delete s
	--update s set shoppingtripstatus_lkupmdid = '01559fc6-3e10-4e40-95fe-d1e3d0e33e9c'--delete s
	--update s set cashback_amt = 0
from vw_tblshoppingtrip s inner join tbllkuplist l on l.lkuplist_mdid = s.shoppingtripstatus_lkupmdid
	inner join dbo.tblstore st on st.store_mdid = s.store_mdid
		left join tbllkuplist lg on lg.lkuplist_mdid = s.globalpostbackstatus_lkupmdid
where user_guid IN (select user_guid from tbluser where user_email_id = 'arch_1')
--and stk.store_name = 'meesho'
--and shoppingtrip_id IN ('128522')
--and sub_id = '6450533404'
--and cashback_amt <> 0
--AND l.lkuplist_code NOT IN ('@shoppingtripstatus_nocashback', '@shoppingtripstatus_approved')
--and l.lkuplist_name = 'Approved'
--and status_updated_by is null
--and st.store_name = 'Amazon India'
order by shoppingtrip_id desc


select 
	'tblusertransaction' 'tblusertransaction',createddatetime, updateddatetime,logged_by_process_nm,* --DELETE t--update t set transaction_amt = 0
	--update t set t.user_guid = '8902123D-F377-4682-B849-EC9766ACB7F1'
from tblusertransaction  t
where user_guid iN (select user_guid from tbluser where user_email_id = 'arch_1') 
--and comment_desc like '%bonus%' or comment_desc like '%give%' or comment_desc like '%coupon%'
--and transaction_amt <> 0
--and transaction_id = 6813
--and transaction_reference_id IN ( '1428', '1427')
--and comment_Desc = 'Shopping Trip'
--and logged_by_procesS_nm = 'sp_update_user_referral_amount_job'
order by transaction_id desc

SELECT
	'txn_summary' 'txn_summary', comment_desc, SUM(transaction_amt) as transaction_amt
FROM vw_tblusertransaction
WHERE user_guid IN (select user_guid from tbluser where user_email_id = 'arch_1') 
GROUP BY comment_desc WITH ROLLUP
ORDER BY comment_desc

/*
	select 'tbluseremailnotification' 'tbluseremailnotification', createddatetime, updateddatetime,* from tbluseremailnotification
	where 1=1
	and user_guid iN (select user_guid from tbluser where user_email_id = 'arch_1') 
	--and reference_id IN ('116059')
	and reference_type = 'Shopping Trip'
	order by emailnotification_id desc
*/

select 'tblrechargetransaction' 'tblrechargetransaction'
,*, DATEADD(MI,330,createddatetime) as IST --update r set ext_api_call_status_message = 'Success', ext_transaction_desc_lkupmdid = '31702223-ba91-4220-9ce8-f97acbb37716'
--SELECT DISTINCT ext_api_call_status_message, ext_transaction_desc
--update r set ext_api_call_status_message = 'Failure', ext_transaction_desc_lkupmdid = '1c794ecc-5d2e-4663-bdeb-d0b3546d3d71'
--update r set r.user_guid = '8902123D-F377-4682-B849-EC9766ACB7F1'
from vw_tblrechargetransaction  r
where 1=1 
and user_guid IN (select user_guid from tbluser where user_email_id = 'arch_1') 
--and ext_api_call_status_message = 'Initiated'
--and recharge_id IN ( 1428, 1427)
--AND CONVERT(DATe,createddatetime) = '20230619'
order by recharge_id desc

/*
select
	'tblmissingcashback' 'tblmissingcashback',
	l.lkuplist_name as missingcashbackstatus
	,billing_amt, cashback_amt, approved_amt
	,m.* --update m set missingcashbackstatus_lkupmdid = 'a5673190-c18f-4a09-9e96-717ac53aa7c9', approved_amt = 0--delete m
from tblmissingcashback m inner join tbllkuplist l on l.lkuplist_mdid = m.missingcashbackstatus_lkupmdid
where user_guid IN (select user_guid from tbluser where user_email_id = 'arch_1')
--and shoppingtrip_id IN ('116059')
order by shoppingtrip_id DESC
*/

select 
	'tbluserpayment' 'tbluserpayment',
	l.lkuplist_name, b.* --update b set b.updateddatetime = NULL, updateddatetimeutc = NULL , payment_status_lkupid = '2D51284F-E1DB-45D3-9120-83151C596BA3'--delete b	
	--update b set b.avail_withdrawal_amount =68.48, request_withdrawal_amount = 68.48
from tbluserpayment b inner join tbllkuplist l on l.lkuplist_mdid = b.payment_status_lkupid
where user_guid IN (select user_guid from tbluser where user_email_id = 'arch_1')
--AND l.lkuplist_name = 'Approved'
ORDER BY createddatetime DESC
--and user_payment_guid = '581580BB-51BD-44C9-ABA5-B156EEBC250B'

/*
	--SELECT LOWER(lkupgroupcode_mdid),* FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code IN ('@shoppingtripstatus','@globalpostbackstatus','@missingcashbackstatus','@cashbackstatus')

	--SELECT * FROM tbllkuplist WHERE lkuplist_code like '%shoppingtripstatus%'

	--SELECT * FROM tbllkuplist WHERE lkuplist_code like '%globalpostbackstatus%'

	--SELECT * FROM tbllkuplist WHERE lkuplist_code like '%missingcashback%'

	--SELECT * FROM tbllkuplist WHERE lkuplist_code like '%transactiontype%'

	--SELECT * FROM tbllkuplist WHERE lkuplist_code like '%@cashbackstatus%'
	
	--SELECT * FROM tbllkuplist WHERE lkupgroupcode_mdid = '0xED18166E811798CFC0786CEFC445595D'

	--SELECT * FROM tbllkuplist WHERE lkuplist_mdid = '85F94373-B59C-4AE7-A88E-B7A7C95B05BC'

	--SELECT * FROM tbllkuplist WHERE lkupgroupcode_mdid IN (SELECT lkupgroupcode_mdid FROM dbo.tbllkupgroupcode WHERE lkupgroupcode_code IN ('@shoppingtripstatus','@globalpostbackstatus','@missingcashbackstatus'))
*/
