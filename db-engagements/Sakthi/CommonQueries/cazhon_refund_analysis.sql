--select * from tbllkuplist where lkuplist_code LIKE '@transactiontype%' ORDER BY lkuplist_name desc
SELECT
	 recharge_id
	,user_guid, user_email_id, user_mobileno
	,createddatetime
	,recharge_amt
	,ext_api_call_status_message
	,ext_transaction_desc
	,ext_transaction_desc_code
	,avail_withdrawal_amount
	,request_withdrawal_amount
	,balance_withdrawal_amount
	,external_amt

	,recharge_amt - (avail_withdrawal_amount + external_amt)

	,*
FROM dbo.vw_tblrechargetransaction t
WHERE external_amt > 0
--AND ext_transaction_desc_code <> '@rechargetxnstatus_success'
--AND ext_api_call_status_message = 'Failed'
--AND ext_transaction_desc_code = '@rechargetxnstatus_success' and ext_api_call_status_message = 'Success' and recharge_amt <>  (avail_withdrawal_amount + external_amt)
AND ext_transaction_desc_code <> '@rechargetxnstatus_success' and ext_api_call_status_message <> 'Success' and recharge_amt <>  (avail_withdrawal_amount + external_amt)
--and recharge_amt -  (avail_withdrawal_amount + external_amt) > 0
ORDER BY t.createddatetime DESC


select * from tblsmssent where user_guid = '154CD1CD-4719-4A1B-A02E-A3FC9005E72E' order by createddatetime desc

/*
	SELECT * FROM dbo.tblrechargetransaction 
	--WHERE user_Guid = '45C81FDD-E1C1-4F02-B806-7F61B3CA7156' 
	WHERE CONVERT(DATE,createddatetime) >= CONVERT(DATE,GETDATE())
	ORDER By 1 DESC
*/

sp_sp '%save%trans%'

sp_depends 'sp_save_user_transaction'

dbo.sp_save_user_profile


/* call proc sp_save_user_transaction to save the user txns */
			DECLARE @txn_status INT			EXEC dbo.sp_save_user_transaction				 @user_guid = @user_guid
				,@transaction_date = @createddatetime
				,@transaction_type = 'Bonus Rewards'
				,@transaction_reference_id = @welcomebonus_guid
				,@transaction_amt = @welcomebonus_amt
				,@comment_desc = 'Welcome Bonus'
				,@created_by = 'AUTO'
				,@logged_by_process_nm = 'sp_save_user_profile'
				,@status = @txn_status OUTPUT