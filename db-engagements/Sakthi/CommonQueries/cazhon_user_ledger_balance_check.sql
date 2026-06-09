--DELETE FROM dbo.tblapirequestresponselogs WHERE cast(createddatetime as date) <= CAST(DATEADD(DD,-30,GETDATE()) AS DATE)

SET NOCOUNT ON

SELECT 'Txn vs TblUser Dis',* FROM dbo.vw_tbluser_tblusertransaction_summary_discrepancies--22 
--WHERE phone_number = '9031207397'
ORDER BY txn_available_withdrawl_cash_amt
GO

----846.75

DECLARE @run INT = 1, @user_guid VARCHAR(100) 

DROP TABLE IF EXISTS #tbluser_check, #running_total

SELECT ROW_NUMBER() OVER ( ORDER BY createddatetime DESC) as r_no, user_guid, available_withdrawl_cash_amt, customer_type
INTO #tbluser_check
FROM dbo.vw_tbluser (NOLOCK)
WHERE activeflag = 1
AND lifetime_cash_back_amt <> 0
--WHERE user_email_id IN ( 'sakthiprku@gmail.com', 'girikodumudi@gmail.com' )

CREATE TABLE #running_total
(
	 s_no	INT					,user_guid	VARCHAR(100),			 user_email_id	 VARCHAR(60),			phone_number	VARCHAR(60)					,transaction_type	VARCHAR(100)			,transaction_value	VARCHAR(100)
	,transaction_dt DATETIME	,transaction_date DATE				,transaction_amt	DECIMAL(18,2)		,available_withdrawl_cash_amt VARCHAR(100)	,image_url VARCHAR(500)						,image_name VARCHAR(100)
	,display_1 VARCHAR(100),display_2 VARCHAR(100),display_3 VARCHAR(100),display_4 VARCHAR(100)
)

WHILE @run <= ( SELECT COUNT(1) FROM #tbluser_check )
BEGIN

	SELECT @user_guid = user_Guid FROM  #tbluser_check WHERE r_no = @run

	INSERT INTO #running_total
	EXEC dbo.sp_get_user_mytransactions @user_guid

	DELETE FROM #running_total WHERE s_no <> 1

	SELECT @run = @run + 1

END

--SELECT * FROM #tbluser_check
--SELECT * FROM #running_total

SELECT b.*, a.customer_type, a.available_withdrawl_cash_amt as tbluser_available_withdrawl_cash_amt 
FROM #tbluser_check a inner join #running_total b on b.user_guid = a.user_guid 
WHERE ISNULL(a.available_withdrawl_cash_amt,0)  <> ISNULL(b.available_withdrawl_cash_amt,0)
AND phone_number NOT IN ( '7604879345', '9080474341', '7708127508', '9159976443', '9566703427', '9566703427', '9787185224', '7604879345' )

SET NOCOUNT OFF

/*

	select ext_transaction_Desc_src, * from dbo.vw_tblrechargetransaction where recharge_date >= '2024-09-23'
	and ext_transaction_desc_code <> '@rechargetxnstatus_success'
	order by recharge_id desc

	SELECT
		RCH.ext_api_call_status_message, RCH.ext_api_call_status_message_display, RCH.ext_transaction_desc, COUNT(RCH.recharge_id) AS rch_cnt, COUNT(TXN.transaction_id) AS txn_cnt
	FROM dbo.vw_tblrechargetransaction RCH
		LEFT JOIN dbo.vw_tblusertransaction TXN
			ON TXN.user_guid = RCH.user_guid
			AND TXN.transaction_reference_id = CAST(RCH.recharge_id AS VARCHAR(10))
			AND TXN.transactiontype_code = '@transactiontype_cazhonrefund'
			AND TXN.comment_desc NOT LIKE '%dth%' AND TXN.comment_desc NOT LIKE '%fastag%'
			AND TXN.logged_by_process_nm NOT LIKE '%dth%' AND TXN.logged_by_process_nm NOT LIKE '%fastag%'
	GROUP BY RCH.ext_api_call_status_message, RCH.ext_api_call_status_message_display, RCH.ext_transaction_desc
	HAVING COUNT(RCH.recharge_id) <> COUNT(TXN.transaction_id)
	ORDER BY 3,2,1


	SELECT
		TXN.*
	FROM dbo.vw_tblrechargetransaction RCH
		INNER JOIN dbo.vw_tblusertransaction TXN
			ON TXN.user_guid = RCH.user_guid
			AND TXN.transaction_reference_id = CAST(RCH.recharge_id AS VARCHAR(10))
			AND TXN.transactiontype_code = '@transactiontype_cazhonrefund'
			AND TXN.comment_desc NOT LIKE '%dth%' AND TXN.comment_desc NOT LIKE '%fastag%'
			AND TXN.logged_by_process_nm NOT LIKE '%dth%' AND TXN.logged_by_process_nm NOT LIKE '%fastag%'
	WHERE RCH.ext_api_call_status_message = 'Success' AND RCH.ext_api_call_status_message_display = 'Success' AND RCH.ext_transaction_desc = 'Success'

*/


	/*

	SELECT
		ext_api_call_status_message, ext_transaction_desc_code, COUNT(1), min(createddatetime), max(createddatetime)
	FROM dbo.vw_tblrechargetransaction
	GROUP BY ext_api_call_status_message, ext_transaction_desc_code

	SELECT
		ext_status_message, rechargetxnstatus_code, COUNT(1), min(createddatetime), max(createddatetime)
	FROM dbo.vw_tbldthrechargetransaction
	GROUP BY ext_status_message, rechargetxnstatus_code--should be always either of these 3 - success/failure/cancelled

	SELECT
		ext_status_message, rechargetxnstatus_code, COUNT(1), min(createddatetime), max(createddatetime)
	FROM dbo.vw_tblfastagrechargetransaction
	GROUP BY ext_status_message, rechargetxnstatus_code--should be always either of these 3 - success/failure/cancelled


	SELECT DISTINCT ext_api_call_status_message FROM dbo.vw_tblrechargetransaction WHERE ext_api_call_status_message NOT IN ( SELECT ext_status_message FROM dbo.vw_vendor_cazhon_recharge_txn_status_mapping )
	SELECT DISTINCT ext_status_message FROM dbo.vw_tbldthrechargetransaction WHERE ext_status_message NOT IN ( SELECT ext_status_message FROM dbo.vw_vendor_cazhon_recharge_txn_status_mapping )
	SELECT DISTINCT ext_status_message FROM dbo.vw_tblfastagrechargetransaction WHERE ext_status_message NOT IN ( SELECT ext_status_message FROM dbo.vw_vendor_cazhon_recharge_txn_status_mapping )


	/*

	update  RCH SET ext_transaction_desc_lkupmdid = [dbo].[udf_get_lkuplist_mdid] ('@rechargetxnstatus_failed'), comment_desc = 'Updated by SPK', ext_api_call_status_message  = 'Failed'
	from dbo.tblrechargetransaction RCH
	WHERE RCH.recharge_id IN ( SELECT recharge_id FROM dbo.vw_tblrechargetransaction WHERE ext_transaction_desc_code = '@rechargetxnstatus_pendingrequestaccepted' )


	--update  RCH SET rechargetxnstatus_lkupmdid = [dbo].[udf_get_lkuplist_mdid] ('@rechargetxnstatus_failed'), comment_desc = 'Updated by SPK'
	--from dbo.tblfastagrechargetransaction RCH
	--WHERE RCH.recharge_id IN ( SELECT recharge_id FROM dbo.vw_tblfastagrechargetransaction WHERE rechargetxnstatus_code = '@rechargetxnstatus_retry' )

	*/

*/

/*
	SELECT
		recharge_id, customer_type, user_mobileno, recharge_amt, external_amt, avail_withdrawal_amount, request_withdrawal_amount, balance_withdrawal_amount
		,SUM(recharge_amt) OVER (ORDER BY recharge_id)
	FROM dbo.vw_tblrechargetransaction
	WHERE recharge_date = '20240924'
	AND ext_api_call_status_message = 'Success' AND ext_transaction_desc = 'Success'
	AND user_mobileno = '9597399931'
	ORDER BY customer_type, user_mobileno, recharge_id
*/