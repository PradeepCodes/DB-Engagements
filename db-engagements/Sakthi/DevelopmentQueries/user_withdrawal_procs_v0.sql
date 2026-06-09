Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/*
	DECLARE @investment_id BIGINT, @status INT
	EXEC dbo.sp_save_user_investment_withdrawal '44CC3E17-A3FB-4CBB-9DF7-D4BE1535D097','@investmenttype_goldinvestment',0.01, 100,@status = @status OUTPUT
	GO
*/
CREATE PROC dbo.sp_save_user_investment_withdrawal
(
	 @user_guid VARCHAR(100)
	,@investmenttype_code VARCHAR(100)
	,@withdrawal_value DECIMAL(18,4)
	,@withdrawal_amt DECIMAL(18,2)
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used to have an "user investment withdrawal" entry in user ledger table - dbo.tblusertransaction */

	BEGIN TRY

		SELECT @status = 1--success

		DECLARE @cur_dt DATE = dbo.udf_get_ist_date(), @txn_status INT, @noti_status INT, @investmenttype_name VARCHAR(150), @email_template_nm VARCHAR(150)

		BEGIN TRAN

			/* update wallet balance amt in tbluser table */
			UPDATE USR SET
				 USR.wallet_balance_amt = ISNULL(USR.wallet_balance_amt,0) + ISNULL(@withdrawal_amt, 0)
			FROM dbo.tbluser USR
			WHERE USR.user_guid = @user_guid

			PRINT 'No: of records updated with wallet balance amt in dbo.tbluser  : ' + CAST(@@ROWCOUNT AS VARCHAR(10))

			/* get transactiontype name */
			SELECT @investmenttype_name = dbo.udf_get_lkuplist_name(REPLACE(REPLACE(@investmenttype_code, '@investmenttype', '@transactiontype'), 'investment', 'withdrawal'))

			/* get email_template_nm */
			SELECT @email_template_nm = REPLACE(@investmenttype_name,' ','_')

			--SELECT @user_guid '@user_guid', @investmenttype_code '@investmenttype_code', @cur_dt '@cur_dt', @investmenttype_name '@investmenttype_name'

			/* user txns */
			EXEC dbo.sp_save_user_transaction
				 @user_guid = @user_guid
				,@transaction_date = @cur_dt
				,@transaction_type = @investmenttype_name
				,@transaction_reference_id = -1
				,@transaction_amt = @withdrawal_amt
				,@comment_desc = @investmenttype_name
				,@created_by = 'MANUAL'
				,@logged_by_process_nm = 'sp_save_user_investment_withdrawal'
				,@transaction_value = @withdrawal_value
				,@status = @txn_status OUTPUT

			/* user email notification */
			EXEC dbo.sp_save_user_email_notification
				 @user_guid = @user_guid
				,@reference_type = @investmenttype_name
				,@reference_id = -1
				,@email_template_nm = @email_template_nm
				,@status = @noti_status OUTPUT

			SELECT @status = 1--success

		COMMIT TRAN

	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

		--EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_user_investment_transaction_cashback_job', @event_dt = @event_dt, @refresh_status = 'Error' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END CATCH

SET NOCOUNT OFF

END

Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROC dbo.sp_validate_user_investment_withdrawal
(
	 @user_guid VARCHAR(100)
	,@investmenttype_code VARCHAR(100)
	,@withdrawal_value DECIMAL(18,4)
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	BEGIN TRY

		SELECT @status = 1--success
		
		/* declare variable(s) */
		DECLARE @total_investment_value DECIMAL(18,4), @total_withdrawal_value DECIMAL(18,4), @total_balance_value DECIMAL(18,4)

		/* get total investment value */
		SELECT 
			@total_investment_value = SUM(investment_value) 
		FROM dbo.vw_tbluserinvestmenttransaction
		WHERE active_flag = 1
		AND investmenttxnstatus_code = '@investmenttxnstatus_success'
		AND user_guid = @user_guid
		AND investmenttype_code = @investmenttype_code

		/* get total withdrawal value */
		SELECT 
			@total_withdrawal_value = SUM(transaction_value) 
		FROM dbo.vw_tblusertransaction 
		WHERE user_guid = @user_guid 
		AND transactiontype_code = REPLACE(REPLACE(@investmenttype_code, '@investmenttype', '@transactiontype'), 'investment', 'withdrawal')

		/* calculate balance value */
		SELECT @total_balance_value = ISNULL(@total_investment_value ,0) - ISNULL(@total_withdrawal_value, 0)

		/* user can request only balance available */
		IF @withdrawal_value > @total_balance_value
		BEGIN
			SELECT @status = 0 -- failure
			RETURN
		END

		--SELECT 
		--	@investmenttype_code '@investmenttype_code', @withdrawal_value '@withdrawal_value', @total_investment_value '@total_investment_value', @total_withdrawal_value '@total_withdrawal_value', @total_balance_value '@total_balance_value'

	END TRY
	BEGIN CATCH

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

	END CATCH

SET NOCOUNT OFF

END

