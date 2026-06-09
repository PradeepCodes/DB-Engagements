--delete FROM dbo.vw_tblusertransaction where transaction_reference_id = '-1'

--44CC3E17-A3FB-4CBB-9DF7-D4BE1535D097

--select distinct objecT_name(id) from syscomments where text like '%transaction_Value%' and objecT_name(id) NOT LIKE '%2024%'

--vw_tblusertransaction
--sp_get_user_cashback_amt
--sp_get_user_mytransactions
--sp_save_user_transaction
--sp_save_user_investment_withdrawal
--sp_validate_user_investment_withdrawal

--ALTER TABLE tblusertransaction DROP COLUMN transaction_Value

SELECT 
	wallet_balance_amt
	,* --update u set wallet_balance_amt = NULL
FROM dbo.tbluser u 
WHERE user_guid = '44CC3E17-A3FB-4CBB-9DF7-D4BE1535D097' 

SELECT TOP 5 * FROM vw_tbluserinvestmenttransaction  WHERE user_guid = '44CC3E17-A3FB-4CBB-9DF7-D4BE1535D097' and investment_id = 161 ORDER BY 1 DESC
SELECT * FROM dbo.vw_tblusertransaction where transaction_reference_id = '161' and transactiontype_code like '%gold%inv%'

SELECT TOP 5 * FROM vw_tbluserwithdrawaltransaction  WHERE user_guid = '44CC3E17-A3FB-4CBB-9DF7-D4BE1535D097' ORDER BY 1 DESC --TRUNCATE TABLE tbluserwithdrawaltransaction
SELECT * FROM dbo.vw_tblusertransaction where transaction_reference_id = '1' and transactiontype_code like '%gold%with%'

SELECT TOP 5 * FROM dbo.vw_tblusertransaction oRDER BY 1 DESC

--DELETE FROM tblusertransaction where transaction_id = 97812
--dbcc checkident('tblusertransaction',reseed,97811)

--sp_rename 'tbluserwithdrawaltransaction.balance_withdrawal_amount','wallet_balance_amt'

--update tblusertransaction set transaction_reference_id = 1 where transaction_id = 97812

--SELECT * FROM dbo.vw_tbllkuplist WHERE lkuplist_code LIKE '%investmenttype%' order by lkuplist_name
--SELECT * FROM dbo.vw_tbllkuplist WHERE lkuplist_code LIKE '%investmentvendor%' order by lkuplist_name
--SELECT * FROM dbo.vw_tbllkuplist WHERE lkuplist_code LIKE '%investmenttxnstatus%' order by lkuplist_name

--SELECT * FROM dbo.vw_tbllkuplist WHERE lkuplist_code LIKE '%withdrawaltype%' order by lkuplist_name
----SELECT * FROM dbo.vw_tbllkuplist WHERE lkuplist_code LIKE '%withdrawalvendor%' order by lkuplist_name
--SELECT * FROM dbo.vw_tbllkuplist WHERE lkuplist_code LIKE '%withdrawaltxnstatus%' order by lkuplist_name


--SELECT * FROM dbo.vw_tblrechargevendor

--sP_tables '%vendor%'

--select * from vw_tblinvestmentvendor

--sp_helptext vw_tblinvestmentvendor