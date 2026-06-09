USE cazhon
GO

/* this script is prepared to have one time cazhon refund entry for mobile recharge failed txns */

--SELECT * FROM tbllkuplist WHERE lkuplist_code LIKE '@transactiontype%'

	
DECLARE @transactiontype_lkupmdid VARCHAR(100), @transactiontype_name VARCHAR(100)
SELECT @transactiontype_lkupmdid = lkuplist_mdid, @transactiontype_name = lkuplist_name  FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code LIKE '@transactiontype_cazhonrefund'

DROP TABLE IF EXISTS #tmp_t_rec_txn

SELECT
	 recharge_id, user_guid, recharge_amt, createddatetime
INTO #tmp_t_rec_txn
FROM dbo.vw_tblrechargetransaction (NOLOCK)
WHERE 1=1
--and external_amt > 0
--AND ext_api_call_status_message_display NOT IN ( 'Success' )  AND ext_transaction_desc NOT IN ('Success')
--and comment_desc IS NULL
--and user_guid = '19AABB50-10AF-47FD-AAE6-3450DAA820FE'
AND recharge_id = 42262
--and recharge_id IN (

--SELECT RCH.recharge_id
--FROM dbo.vw_tblrechargetransaction RCH
--	LEFT JOIN dbo.vw_tblusertransaction TXN
--		ON TXN.transaction_reference_id = CAST(RCH.recharge_id AS varchar(30))
--		AND TXN.user_guid = RCH.user_guid
--		AND TXN.transactiontype_code = '@transactiontype_cazhonrefund'
--		AND TXN.logged_by_process_nm NOT LIKE '%DTH%'
--WHERE RCH.ext_api_call_status_message = 'Failure' AND RCH.ext_api_call_status_message_display  = 'Failed' AND RCH.ext_transaction_desc = 'Failed'

----AND RCH.recharge_id = 41579
----GROUP BY recharge_id
----HAVING COUNT(1) > 1
--AND TXN.transaction_id is nULL

--)
--AND  createddatetime > '2024-06-29 15:57:27.293' AND ext_api_call_status_message IN ( 'Failed' )
ORDER BY createddatetime desc


--SELECT
--	 recharge_id, user_guid, recharge_amt, createddatetime
--INTO #tmp_t_rec_txn
--FROM dbo.vw_tbldthrechargetransaction (NOLOCK)
--WHERE 1=1
----and external_amt > 0
----AND ext_api_call_status_message_display NOT IN ( 'Success' )  AND ext_transaction_desc NOT IN ('Success')
----and comment_desc IS NULL
----and user_guid = '19AABB50-10AF-47FD-AAE6-3450DAA820FE'
--and recharge_id = 962
--ORDER BY createddatetime desc


--SELECT
--	 recharge_id, user_guid, request_withdrawal_amount - (balance_withdrawal_amount) as recharge_amt, createddatetime
--INTO #tmp_t_rec_txn
--FROM dbo.vw_tblrechargetransaction (NOLOCK)
--WHERE recharge_id = 2660
--ORDER BY createddatetime desc

INSERT INTO dbo.tblusertransaction (user_guid,transaction_date,transactiontype_lkupmdid,transaction_reference_id,transaction_amt,comment_desc,created_by,createddatetime,createddatetimeutc,coupon_code,logged_by_process_nm)

SELECT
	 TMP.user_guid
	,TMP.createddatetime as transaction_date
	,@transactiontype_lkupmdid as transactiontype_lkupmdid
	,TMP.recharge_id as transaction_reference_id
	,TMP.recharge_amt as transaction_amt
	,@transactiontype_name as comment_desc
	,'MANUAL' as created_by
	,DATEADD(SS,3,TMP.createddatetime) AS createddatetime
	,DATEADD(SS,3,TMP.createddatetime) AS createddatetimeutc
	,NULL as coupon_code
	,'MANUAL-SPK' as logged_by_process_nm
FROM #tmp_t_rec_txn TMP
	LEFT JOIN dbo.tblusertransaction TXN (NOLOCK)
		ON TXN.transaction_reference_id = CONVERT(VARCHAR,TMP.recharge_id)
		AND TXN.transactiontype_lkupmdid = @transactiontype_lkupmdid
WHERE TXN.transaction_id IS NULL
ORDER BY TMP.createddatetime ASC

DROP TABLE IF EXISTS #tmp_t_rec_txn


