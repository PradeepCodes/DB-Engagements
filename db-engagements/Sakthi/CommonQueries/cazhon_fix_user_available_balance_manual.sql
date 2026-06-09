SELECT
	 USR.user_guid
	,USR.customer_type
	,USR.user_email_id
	,USR.phone_number
	,USR.activeflag
	,USR.lifetime_cash_back_amt
	,USR.available_withdrawl_cash_amt
	,TMP.transaction_amt--UPDATE USR SET USR.available_withdrawl_cash_amt = ISNULL(USR.available_withdrawl_cash_amt,0) - ISNULL(TMP.transaction_amt,0)
FROM dbo.vw_tbluser USR
INNER JOIN
(
	SELECT
		 DTH.user_email_id
		,DTH.user_mobileno
		,DTH.rechargetxnstatus_code
		,TXN.transactiontype_code
		,COUNT(1) AS rec_count
		,SUM(recharge_amt) as recharge_amt
		,SUM(transaction_amt) as transaction_amt--update txn set txn.transaction_amt = 0, updated_by = 'MANUAL-SPK'--SELECT TXN.*
	FROM dbo.vw_tbldthrechargetransaction DTH
		INNER JOIN dbo.vw_tblusertransaction TXN
			ON TXN.transaction_reference_id = CONVERT(VARCHAR,DTH.recharge_id)
			AND TXN.logged_by_process_nm LIKE '%DTH%'
			AND TXN.transactiontype_code = '@transactiontype_cazhonrefund'
	WHERE 1 = 1
	AND DTH.external_amt = 0
	and DTH.rechargetxnstatus_code NOT IN ( '@rechargetxnstatus_success', '@rechargetxnstatus_cancelled' )
	GROUP BY DTH.user_email_id, DTh.user_mobileno,DTH.rechargetxnstatus_code, TXN.transactiontype_code
)TMP
ON TMP.user_mobileno = USR.phone_number
ORDER BY USR.customer_type, USR.available_withdrawl_cash_amt DESC

RETURN

-----------------------------------------------------------------------------------------------------------------------------------------------------------------

--check user who has -ve balance
SELECT 
	USR.user_guid, USR.customer_type, USR.user_email_id, USR.phone_number, USR.activeflag, USR.lifetime_cash_back_amt, USR.available_withdrawl_cash_amt, MOB.mobile_recharge_date, DTH.dth_recharge_date
FROM dbo.vw_tbluser USR
	OUTER APPLY ( SELECT MAX(recharge_date) as mobile_recharge_date FROM dbo.vw_tblrechargetransaction MOB WHERE MOB.user_guid = USR.user_guid) MOB
	OUTER APPLY ( SELECT MAX(recharge_date) as dth_recharge_date FROM dbo.vw_tbldthrechargetransaction DTH WHERE DTH.user_guid = USR.user_guid) DTH
WHERE USR.available_withdrawl_cash_amt < 0
ORDER BY USR.available_withdrawl_cash_amt--11 - 04/23/2024

SELECT
	 recharge_id
	,user_mobileno
	,customer_type
	,recharge_date
	,recharge_customerid
	,operator_displayname
	,rechargetxnstatus_code
	,recharge_amt--SELECT SUM(recharge_amt) as recharge_amt
	,external_amt
FROM dbo.vw_tbldthrechargetransaction
WHERE 1=1
--WHERE external_amt = 0
AND rechargetxnstatus_code IN ( '@rechargetxnstatus_success',  '@rechargetxnstatus_failed')
AND user_mobileno IN ( SELECT phone_number FROM dbo.vw_tbluser WHERE available_withdrawl_cash_amt < 0 )
--AND user_mobileno IN ( '9952203394' )
ORDER BY user_mobileno desc, recharge_date desc

--select top 10 createddatetime,* from vw_tbldthrechargetransaction order by recharge_id desc
--select top 10 createddatetime,* from vw_tblrechargetransaction where recharge_Date >= '20240422' order by recharge_id desc


--select 'exec sp_helptext ' + name,* from sys.objects order by modify_date desc


--select * from vw_user_transaction_summary where phone_number = '7373874343'



-----------------------------------------------------------------------------------------------------------------------------------------------------------------

select * from vw_user_transaction_summary where phone_number = '7010436988'
GO

--mobile recharge
SELECT 'Mobile Recharge',ext_transaction_desc_code, SUM(recharge_amt)	as recharge_amt 
FROM dbo.vw_tblrechargetransaction
WHERE user_mobileNO = '7010436988'
GROUP BY ext_transaction_desc_code

SELECT 'Mobile Recharge - Txn',
	TXN.transactiontype_code, SUM(TXN.transaction_amt) as transaction_amt
FROM dbo.vw_tblusertransaction TXN
	INNER JOIN dbo.vw_tblrechargetransaction REC 
		ON REC.user_guid = TXN.user_guid 
		AND CONVERT(VARCHAR,REC.recharge_id) = TXN.transaction_reference_id
		AND TXN.logged_by_process_nm NOT LIKE '%DTH%'
WHERE TXN.phone_number = '7010436988'
GROUP BY TXN.transactiontype_code

---------

--dth recharge
SELECT 'DTH Recharge',rechargetxnstatus_code, SUM(recharge_amt)	as recharge_amt 
FROM dbo.vw_tbldthrechargetransaction
WHERE user_mobileNO = '7010436988'
GROUP BY rechargetxnstatus_code

SELECT 'DTH Recharge - Txn',
	TXN.transactiontype_code, SUM(TXN.transaction_amt) as transaction_amt
FROM dbo.vw_tblusertransaction TXN
	INNER JOIN dbo.vw_tbldthrechargetransaction REC 
		ON REC.user_guid = TXN.user_guid 
		AND CONVERT(VARCHAR,REC.recharge_id) = TXN.transaction_reference_id
		AND TXN.logged_by_process_nm LIKE '%DTH%'
WHERE TXN.phone_number = '7010436988'
GROUP BY TXN.transactiontype_code

---------

--SELECT 
--	createddatetime, logged_by_process_nm, ext_status_message, rechargetxnstatus_code, external_amt, recharge_amt, avail_withdrawal_amount, request_withdrawal_amount, balance_withdrawal_amount
--	,* --update  v set ext_status_message = 'Initiated', rechargetxnstatus_lkupmdid ='19066956-277a-452f-9107-449f8bcc400d', loggeD_by_process_nm = 'sp_initiate_dth_recharge_transaction'
--FROM vw_tbldthrechargetransaction v
--WHERE user_mobileno = '9488386332' 
----and rechargetxnstatus_code = '@rechargetxnstatus_initiated'
----and recharge_date = '2024-04-24'
--order by recharge_id desc


-----------------------------------------------------------------------------------------------------------------------------------------------------------------


/*
	SELECT
		*
	FROM
	(
		SELECT 
			'MOB' as type, recharge_id, createddatetime, updateddatetime, external_amt, recharge_amt, ext_api_call_status_message, ext_transaction_desc_code, avail_withdrawal_amount, request_withdrawal_amount, balance_withdrawal_amount
			, timestamp_cnt, logged_by_process_nm, comment_desc
		FROM vw_tblrechargetransaction r
		WHERE user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '9942633757')
		AND converT(date,createddatetime) >= '2024-04-26'

		union all

		SELECT 
			'DTH' as type, recharge_id, createddatetime, updateddatetime, external_amt, recharge_amt, ext_status_message, rechargetxnstatus_code, avail_withdrawal_amount, request_withdrawal_amount, balance_withdrawal_amount
			, timestamp_cnt, logged_by_process_nm, comment_desc
		FROM vw_tbldthrechargetransaction r
		WHERE user_guid IN (SELECT user_guid FROM dbo.tbluser WHERE phone_number = '9942633757')
		AND converT(date,createddatetime) >= '2024-04-26'
	)A
	ORDER BY createddatetime desc

*/