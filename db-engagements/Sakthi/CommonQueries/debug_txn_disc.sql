SELECT 'Txn Smry', * FROM vw_user_transaction_summary WHERE user_guid IN (SELECT user_guid FROM dbo.vw_tbluser_tblusertransaction_summary_discrepancies)

SELECT
	'txn_summary' 'txn_summary', user_guid, user_email_id, phone_number, comment_desc, SUM(transaction_amt) as transaction_amt
FROM vw_tblusertransaction
WHERE user_guid IN (SELECT user_guid FROM dbo.vw_tbluser_tblusertransaction_summary_discrepancies)
GROUP BY user_guid, user_email_id, phone_number, comment_desc WITH ROLLUP
ORDER BY user_guid, user_email_id, phone_number, comment_desc

SELECT 'Txn vs TblUser Dis',* FROM dbo.vw_tbluser_tblusertransaction_summary_discrepancies
