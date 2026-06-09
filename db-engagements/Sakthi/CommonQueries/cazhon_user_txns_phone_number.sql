 /*
	select * from tbluser where user_guid  = '44CC3E17-A3FB-4CBB-9DF7-D4BE1535D097'
	select * from tbluser where user_email_id  = 'sakthiprku@gmail.com'
	select 
		* --update u set u.phone_number = '-7010436988-obs'
	from tbluser u
	where phone_number lIKE '%7010436988%'

	SELECT * FROm vw_tbluserreferral where user_phone_number = '7010436988'

	SELECT * FROM tbluser WHERE CONVERT(date,createddatetime) >= '20240106' order by createddatetime desc

	--SELECT * INTO dbo.tbluser_20240422 FROM tbluser

	sp_sp '%reset%'

	EXEC sp_reset_user_available_balance '7010436988'
*/


SELECT
	'tbluser' 'tbluser', dbo.udf_get_ist_date() as ist_time_now
	,activeflag, createddatetime, user_email_id, phone_number, lifetime_cash_back_amt, available_withdrawl_cash_amt , referral_code, referral_amt, welcomebonus_guid, welcomebonus_amt
	,createddatetime, updateddatetime
	,*--update a set lifetime_cash_back_amt = lifetime_cash_back_amt, available_withdrawl_cash_amt = available_withdrawl_cash_amt - 200.00,  welcomebonus_amt = welcomebonus_amt, referral_amt = referral_amt
	--update a set a.phone_number = concat('obs-',phone_number,'-obs')--update a set a.user_email_id = concat(user_email_id,'-obs')
	--update a set a.phone_number = replace(phone_number,'-obs','')
	--update a set a.activeflag = 1
	--update a set A.user_email_id = 'gayathridevispk@gmail.com'
	--update a set a.wallet_balance_amt = 20
FROM dbo.vw_tbluser a
WHERE a.phone_number LIKE '%7010436988%'
and activeflag = 1

--select 
--	'tblb2bcustomer' 'tblb2bcustomer'
--	, * --update c set activeflag = 0, updateddatetime = getdate(), updateddatetimeutc = getutcdate(), comment_Desc = 'He is a scamming user, Shanawas incorrectly added in B2B'
--from tblb2bcustomer c
--WHERE phone_number LIKE '%7010436988%'

----SELECT
----	'tbluseraddress' 'tbluseraddress'
----	,*
----FROM dbo.tbluseraddress u
----WHERE u.user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')

--SELECT 
--	'tbluserreferral' 'tbluserreferral'
--	,* 
--FROM vw_tbluserreferral 
--where referred_by_user_guid in (SELECT user_guid FROM tbluser WHERE phone_number = '7010436988')
--and is_purchase_completed = 1

--SELECT
--	'tblshoppingtrip' 'tblshoppingtrip'
--	,*--update u set cashback_amt = 54.20
--FROM dbo.vw_tblshoppingtrip u
--WHERE u.user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
----and sub_id = '9563485102'
----and cashback_amt <> 0
----and shoppingtrip_id = '129105'
--ORDER BY createddatetime DESC


--SELECT
--	'txn_summary' 'txn_summary', comment_desc, SUM(transaction_amt) as transaction_amt
--FROM vw_tblusertransaction
--WHERE user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
--GROUP BY comment_desc WITH ROLLUP
--ORDER BY comment_desc


SELECT 
	'tblusertransaction' 'tblusertransaction', createddatetime
	,*--update u set u.transaction_amt = 101.05--update u set createddatetime = '2024-01-21 20:23:03.720', createddatetimeutc = dateadd(mi,330,'2024-01-21 20:23:03.720')
	--update u set u.transaction_amt = 7.47, updated_by = NULL--, updateddatetime = NULL, updateddatetimeutc = NULL --delete u
FROM vw_tblusertransaction u
WHERE u.user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
--and transaction_id = 20089
--and (comment_desc LIKE '%refund%' OR comment_desc LIKE '%UPI%' OR comment_desc LIKE '%give%')
--AND converT(date,createddatetime) IN ( '20231208', '20231207')
--AND converT(date,createddatetime) = '20250208'
--and transaction_reference_id IN ('20089')
--and logged_by_process_nm lIKe '%DTH%' --and comment_Desc nOT IN ( 'UPI Payment', 'DTH Recharge' )
--and transactiontype_code NOT IN ( '@transactiontype_mobilerecharge')
--and coupon_code IN ('1AE88AA9', '4A68E67E')
AND transaction_date >= DATEADD(DD,-10,GETDATE())
ORDER BY u.createddatetime desc

--DELETE FROM tblusertransaction WHERE transaction_id = 40369

----SELECT 
----	'tbluseremailnotification' 'tbluseremailnotification'
----	,* 
----FROM dbo.tbluseremailnotification
----WHERE user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
----ORDER BY emailnotification_id desc

----select * from vw_tblrechargetransaction where recharge_mobileno = '7010436988'

SELECT 
	'tblrechargetransaction' 'tblrechargetransaction', ext_api_call_status_message, ext_transaction_desc_src, createddatetime, createddatetimeutc, updateddatetime, comment_desc, external_amt, ext_api_call_status_message, ext_transaction_desc_code
	,* --update  r set avail_withdrawal_amount = 19, balance_withdrawal_amount = 19
	--update r set r.updateddatetime = '2024-01-21 20:23:03.720', updateddatetimeutc = dateadd(mi,330,'2024-01-21 20:23:03.720') 
	--update r set r.ext_
FROM vw_tblrechargetransaction r
WHERE user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
--and ext_api_call_status_message_display NOT IN ( 'Success' )
--and external_amt > 0
--and recharge_id = 20089
--AND converT(date,createddatetime) IN ( '20231208', '20231207')
--AND converT(date,createddatetime) = '20250208'
--and recharge_mobileno = '7397171029'-- and recharge_Date = '2024-01-18'
--and createddatetime >= '2024-03-29 15:44:37.233'
AND recharge_date >= DATEADD(DD,-10,GETDATE())
--and recharge_amt IN (147,199)
--and recharge_mobileno IN ('9750750745', '9384238045')
--and ext_transaction_desc_src IN ( 'In Process' )
ORDER BY recharge_id desc

SELECT 
	'tbldthrechargetransaction' 'tbldthrechargetransaction',recharge_customerid, logged_by_process_nm, createddatetime, updateddatetime, comment_desc, external_amt, recharge_amt, ext_status_message, rechargetxnstatus_code
	,* --update  r set avail_withdrawal_amount = 19, balance_withdrawal_amount = 19
	--update r set r.updateddatetime = '2024-01-21 20:23:03.720', updateddatetimeutc = dateadd(mi,330,'2024-01-21 20:23:03.720') 
	--update r set r.ext_ --select sum(recharge_amt)
FROM vw_tbldthrechargetransaction r
WHERE 1=1
and user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
--and ext_api_call_status_message_display NOT IN ( 'Success' )
--and external_amt = 0
--and recharge_id = 6009
--AND converT(date,createddatetime) IN ( '20231208', '20231207')
--AND converT(date,createddatetime) = '20250208'
--and recharge_customerid = '75234281378' 
--and recharge_Date >= '20240826'
--AND rechargetxnstatus_code = '@rechargetxnstatus_success'
--AND recharge_date >= DATEADD(DD,-10,GETDATE())
--and recharge_customerid iN ( '7010436988' )
ORDER BY recharge_id desc


SELECT 
	'tblfastagrechargetransaction' 'tblfastagrechargetransaction',logged_by_process_nm, createddatetime, updateddatetime, comment_desc, external_amt, recharge_amt, ext_status_message, rechargetxnstatus_code
	,* --update  r set avail_withdrawal_amount = 19, balance_withdrawal_amount = 19
	--update r set r.updateddatetime = '2024-01-21 20:23:03.720', updateddatetimeutc = dateadd(mi,330,'2024-01-21 20:23:03.720') 
	--update r set r.ext_ --select sum(recharge_amt)
FROM vw_tblfastagrechargetransaction r
WHERE user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
--and ext_api_call_status_message_display NOT IN ( 'Success' )
--and external_amt = 0
--and recharge_id = 6009
--AND converT(date,createddatetime) IN ( '20231208', '20231207')
--AND converT(date,createddatetime) >= '20250208'
--and recharge_customerid = '75234281378' 
--and recharge_Date >= '20240826'
--AND rechargetxnstatus_code = '@rechargetxnstatus_success'
AND recharge_date >= DATEADD(DD,-10,GETDATE())
ORDER BY recharge_id desc

--SELECT 'tbluserrechargetransaction' 'tbluserrechargetransaction', * FROM dbo.vw_tbluserrechargetransaction
--WHERE user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
--and active_flag = 1
--ORDER BY recharge_id DESC

SELECT 'tbluserinvestmenttransaction' 'tbluserinvestmenttransaction', * FROM dbo.vw_tbluserinvestmenttransaction
WHERE user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
and active_flag = 1
ORDER BY investment_id DESC


--SELECT 'tbluserwithdrawaltransaction' 'tbluserwithdrawaltransaction', * FROM dbo.vw_tbluserwithdrawaltransaction
--WHERE user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
--and active_flag = 1
--ORDER BY withdrawal_id DESC

--update r set r.ext_api_call_status_message = 'Failed' from tblrechargetransaction r where r.user_guid = '214F114A-E776-44AC-B9F4-0805C3F4E291' and r.ext_api_call_status_message NOT IN ( 'Failed', 'Success' )

--SELECT 
--	'vw_tblmissingcashback' 'vw_tblmissingcashback'
--	,* 
--FROM dbo.vw_tblmissingcashback 
--WHERE user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
--and active_flag = 1

--SELECT
--	'tbluserbank' 'tbluserbank'
--	,*
--FROM dbo.tbluserbank u
--WHERE u.user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
----AND bank_city = 'SALEM'

--SELECT
--	'tbluserpayment' 'tbluserpayment'
--	,* --update u set avail_withdrawal_amount = 21.60, request_withdrawal_amount = 21.60, balance_withdrawal_amount = 0.0
--	-- update u set payment_status_lkupid = 'a3b31ddf-2a43-4c0e-9107-724ce2da8e48'
--FROM dbo.vw_tbluserpayment u
--WHERE u.user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '7010436988')
----and user_payment_guid  = '37354DDD-5744-49DA-9DD4-2EF1D0708D6A'
--ORDER BY createddatetime desc


declare @user_guid varchar(100)
select @user_guid = user_guid from tbluser where phone_number = '7010436988'

exec sp_get_user_myearnings @user_Guid

EXEC dbo.sp_get_user_mytransactions @user_Guid

exec sp_get_user_cashback_amt @user_Guid

/*
	EXEC sp_helptext vw_user_transaction_summary
	GO
	EXEC sp_helptext vw_tbluser_tblusertransaction_summary_discrepancies
	GO
*/

/*
DECLARE @status INT 
EXEC sp_save_user_bank_details
	 @user_guid = 'A9180AC5-CE78-4AC4-A4E4-9C3547A516BE'
	,@ifsc_code = '123'
	,@bank_name = 'Dummy-Bank'
	,@account_number = 'Dummy-ACC-3'
	,@beneficiary_name = 'Dummy-Bene'
	,@bank_state = 'Dummy-State'
	,@bank_city = 'Dummy-City'
	,@bank_addresss = 'Dummy-Add'
	,@bank_district = 'Dummy-Dist'
	,@bank_branch = 'Dummy-Bran'
	,@bank_center = 'Dummy-Cent'
	,@bank_json = 'Dummy-Json'
	,@status = @status OUTPUT
*/

/*

	DECLARE @status INT 
	EXEC sp_save_user_payment_request
		@user_guid = 'A9180AC5-CE78-4AC4-A4E4-9C3547A516BE'
		,@user_bank_guid = 'F20665E6-6334-424C-A5F9-889A119F418A'
		,@ifsc_code = '123'
		,@bank_name = 'Dummy-Bank'
		,@account_number = 'Dummy-ACC-3'
		,@beneficiary_name = 'Dummy-Bene'
		,@bank_state = 'Dummy-State'
		,@bank_city = 'Dummy-City'
		,@bank_addresss = 'Dummy-Add'
		,@bank_district = 'Dummy-Dist'
		,@bank_branch = 'Dummy-Bran'
		,@bank_center = 'Dummy-Cent'
		,@avail_withdrawal_amount = 219.00
		,@request_withdrawal_amount = 219.00
		,@balance_withdrawal_amount = 0
		,@status = @status OUTPUT

	SELECT @status '@status'
*/

/*
DECLARE @status INT 
EXEC dbo.sp_update_user_payment_request_status

	 @user_payment_guid = '59A54EF9-6B81-44A2-ABF1-FF9593C89D5F'
	,@payment_status_lkupid = 'afdae0e7-53c2-44c1-9530-e6e28757a173'
	,@utr_number = 'SPK'
	,@status = @status OUTPUT
*/

--SELECT comment_desc,* FROM vw_tblrechargetransaction WHERE CONVERT(DATE,createddatetime)>= '20240105' ORDER BY createddatetime DESC

--SELECT * FROM vw_user_transaction_summary WHERE user_guid = '487D8139-3CDE-4961-AA15-4FEB04B4F3C1'

--SELECT * FROM vw_tblrechargetransaction WHERE recharge_id = 4598

/*    
	DECLARE @status INT 
	EXEC dbo.sp_update_dth_recharge_transaction_status    
		@recharge_id = 722, @ext_status_message = 'Failed', @status = @status OUTPUT, @debug = 1    
	SELECT @status '@status'  
*/   


/*

--mobile recharge

DECLARE @recharge_id BIGINT, @status INT 
EXEC dbo.sp_save_recharge_transaction_v1 
		@reference_no = 'REF #' 
	,@user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7' 
	,@recharge_amt ='299' 
	,@recharge_mobileno ='7010436988' 
	,@ext_opr_id = 'OPR # 1' 
	,@ext_status_message ='Initiated' 
	,@ext_operator = 'RJ' 
	,@cazhon_balance_amt = 0.00 
	,@rechargeplandetail_id = 804113 
	,@upi_id = NULL 
	,@external_amt = 0 
	,@recharge_id = @recharge_id OUTPUT 
	,@status = @status OUTPUT 
	,@debug = 1 
 
SELECT @recharge_id '@recharge_id', @status '@status' 
GO


DECLARE @status INT 
EXEC dbo.sp_update_recharge_transaction @recharge_id = 34289, @ext_status_message = 'Failed', @ext_transaction_id = 'TRAN #', @ext_transaction_desc = 'Failed', @debug = 1, @status = @status OUTPUT
SELECT @status


*/