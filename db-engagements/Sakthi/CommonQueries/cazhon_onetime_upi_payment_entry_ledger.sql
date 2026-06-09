USE cazhon
GO

/* this script has been created to have a ONETIME entry for the user who have done external payment using UPI */


DECLARE @transactiontype_lkupmdid VARCHAR(100), @transactiontype_name VARCHAR(100)
SELECT @transactiontype_lkupmdid = lkuplist_mdid, @transactiontype_name = lkuplist_name  FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code LIKE '@transactiontype_upipayment' ORDER BY createddatetime desc

DROP TABLE IF EXISTS #tmp_t_rec_txn

SELECT
	 recharge_id, user_guid, external_amt, createddatetime
INTO #tmp_t_rec_txn
FROM dbo.tblrechargetransaction (NOLOCK)
WHERE external_amt > 0
ORDER BY createddatetime desc

--INSERT INTO dbo.tblusertransaction (user_guid,transaction_date,transactiontype_lkupmdid,transaction_reference_id,transaction_amt,comment_desc,created_by,createddatetime,createddatetimeutc,coupon_code,logged_by_process_nm)

SELECT
	 TMP.user_guid
	,TMP.createddatetime as transaction_date
	,@transactiontype_lkupmdid as transactiontype_lkupmdid
	,TMP.recharge_id as transaction_reference_id
	,TMP.external_amt as transaction_amt
	,@transactiontype_name as comment_desc
	,'MANUAL' as created_by
	,DATEADD(SS,-3,TMP.createddatetime) AS createddatetime
	,DATEADD(SS,-3,TMP.createddatetime) AS createddatetimeutc
	,NULL as coupon_code
	,'MANUAL-SPK' as logged_by_process_nm
FROM #tmp_t_rec_txn TMP
	LEFT JOIN dbo.tblusertransaction TXN (NOLOCK)
		ON TXN.transaction_reference_id = CONVERT(VARCHAR,TMP.recharge_id)
		AND TXN.transactiontype_lkupmdid = @transactiontype_lkupmdid
WHERE TXN.transaction_id IS NULL
ORDER BY TMP.createddatetime ASC

DROP TABLE IF EXISTS #tmp_t_rec_txn

--select * from tbllkuplist where lkuplist_code LIKE '@transactiontype%' ORDER BY lkuplist_name desc