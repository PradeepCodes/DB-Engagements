select 
	* --update v set v.lkuplist_code = '@transactiontype_mutualfundinvestment', lkuplist_name = 'Mutual Fund Investment'
from dbo.vw_tbllkuplist v
where lkuplist_code like '@transactiontype%' 
order by lkuplist_code


select 
	* --update v set v.lkuplist_code = '@investmenttype_fixeddepositinvestment', lkuplist_name = 'Fixed Deposit Investment'
from dbo.vw_tbllkuplist v
where lkuplist_code like '@investmenttype%' 
order by lkuplist_code


--SELECT COUNT(1), MAX(transaction_id) FROM tblusertransaction ---97126	97231

SELECT TOP 2 * FROM dbo.vw_tblusertransaction --where transactiontype_code = '@transactiontype_goldinvestment'
ORDER BY transaction_id desc

SELECT 
	wallet_balance_amt, * --update u set wallet_balance_amt = null
from dbo.tbluser u
WHERE user_guid = '44CC3E17-A3FB-4CBB-9DF7-D4BE1535D097'

--SELECT COUNT(1) FROM vw_tblusertransaction--97078

--SELECT DISTINCT created_by FROM vw_tblusertransaction

/*
	SELECT TOP 10 * FROM tblusertransaction ORDER BY 1 DESC

	DELETE FROM dbo.tblusertransaction where transaction_id = 97232

	DBCC CHECKIDENT('tblusertransaction','RESEED',97231)
*/

--sp_help 'tblusertransaction'

--select distinct transactiontype_code from vw_tblusertransaction order by 1

--SELECT TOP 10 * FROM dbo.vw_tblusertransaction where transactiontype_code = '@transactiontype_goldinvestment'

--select * from dbo.vw_tbluserinvestmenttransaction order by investmenttxnstatus_code 

--select distinct objecT_name(id) from syscomments 
----where text like '%insert into dbo.tblusertransaction%'
--where text like '%sp_save_user_transaction%'

--sp_helptext 'vw_tblusertransaction'

--sp_sp '%with%'

--sp_helptext sp_validate_user_withdrawal_cashback

--Text
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--/*
--	DECLARE @status INT
--	EXEC dbo.sp_validate_user_withdrawal_cashback '02A16ACC-2379-4820-8A01-5E62066914B7',1533,1600,-67,@status OUTPUT
--	SELECT @status
--*/
--CREATE PROC dbo.sp_validate_user_withdrawal_cashback
--(
--	 @user_guid VARCHAR(100)
--	,@avail_withdrawal_amount DECIMAL(18,2)
--	,@request_withdrawal_amount	DECIMAL(18,2)
--	,@balance_withdrawal_amount DECIMAL(18,2)
--	,@status INT OUTPUT
--)
--AS
--BEGIN

--SET NOCOUNT ON

--	BEGIN TRY

--		SELECT @status = 1--success

--		-- get the current available balance from tbluser 
--		SELECT @avail_withdrawal_amount = available_withdrawl_cash_amt FROM dbo.tbluser (NOLOCK) WHERE user_guid = @user_guid
		
--		--if the requested amount + balance amt is not eqal to available then throw error
--		IF ((@avail_withdrawal_amount <> (@request_withdrawal_amount + @balance_withdrawal_amount)) OR (@avail_withdrawal_amount < 0) 
--			OR (@avail_withdrawal_amount < @request_withdrawal_amount))
--		BEGIN
--			SELECT @status = 0 -- failure
--			RETURN
--		END
		
--		--"available withdrawal balance" must be greater than "balance withdrawal amount"
--		IF EXISTS (SELECT 1 FROM dbo.tbluser (NOLOCK) WHERE user_guid = @user_guid AND ISNULL(available_withdrawl_cash_amt,0) <= @balance_withdrawal_amount) 
--		BEGIN
--			SELECT @status = 0 -- failure
--			RETURN
--		END

--	END TRY
--	BEGIN CATCH

--		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)
--		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
--		RAISERROR('%s',16,1,@error_msg)

--		SELECT @status = 0--failure

--	END CATCH

--SET NOCOUNT OFF

--END

