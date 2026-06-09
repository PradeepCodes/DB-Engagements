/*
	DECLARE @recharge_id BIGINT, @status INT
	EXEC dbo.sp_save_recharge_transaction_v1
		 @reference_no = 'REF #'
	    ,@user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'
		,@recharge_amt ='100'
	    ,@recharge_mobileno ='9789246038'
		,@ext_opr_id = 'OPR # 1'
	    ,@ext_status_message ='Initiated'
		,@ext_operator = 'AR'
		,@cazhon_balance_amt = 1000
		,@recharge_id = @recharge_id OUTPUT
		,@status = @status OUTPUT
		,@debug = 1

	SELECT @recharge_id '@recharge_id', @status '@status'
*/
CREATE PROC dbo.sp_save_recharge_transaction_v1_prod
(
	 @reference_no VARCHAR(60)
	,@user_guid VARCHAR(100)
	,@recharge_amt DECIMAL(18,2)
	,@recharge_mobileNo VARCHAR(15)
	,@ext_opr_id VARCHAR(60)
	,@ext_status_message VARCHAR(60)
	,@ext_operator VARCHAR(60)
	,@cazhon_balance_amt DECIMAL(18,2) = NULL
	,@rechargeplandetail_id	BIGINT
	,@upi_id VARCHAR(100)
	,@external_amt DECIMAL(18,2)
	,@recharge_id BIGINT OUTPUT
	,@status INT OUTPUT
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON
	
	/* this proc helps to save the recharge transction before the recharge api call */

	SELECT @status = 1 -- success

	BEGIN TRY

		DECLARE 
			@avail_withdrawal_amount DECIMAL(18,2),		@balance_withdrawal_amount DECIMAL(18,2),	@user_available INT = 0,			@rechargetxnstatus_lkupmdid VARCHAR(100),	
			@row_count INT,								@error_cnt INT,								@rec_id INT,						@ext_operator_guid VARCHAR(100)

		/* get the current available balance from tbluser and calculate balance */
		SELECT 
			@user_available =  1, @avail_withdrawal_amount = available_withdrawl_cash_amt
		FROM dbo.tbluser (NOLOCK)
		WHERE user_guid = @user_guid 
		AND activeflag = 1

		SELECT @avail_withdrawal_amount = ISNULL(@avail_withdrawal_amount,0) + ISNULL(@external_amt,0) -- @external_amt comes from UPI payment

		/* check the user is valid */
		IF @user_available = 0
		BEGIN
			RAISERROR('Please register in Cazhon and proceed with the recharge',16,1)
			SELECT @status = 0 -- failure
			RETURN
		END

		/* calculate balance amt from available - recharge amt */
		SELECT @balance_withdrawal_amount = ISNULL(@avail_withdrawal_amount,0) - ISNULL(@recharge_amt,0)

		IF @debug = 1
		BEGIN
			SELECT @user_guid '@user_guid', @user_available '@user_available', @avail_withdrawal_amount '@avail_withdrawal_amount'
				, @recharge_amt '@recharge_amt', @balance_withdrawal_amount '@balance_withdrawal_amount'
		END

		/* recharge amt must be greater than Rs. 0 */
		IF @recharge_amt < 10
		BEGIN
			RAISERROR('Recharge amount must be greater than or equal Rs.10',16,1)
			SELECT @status = 0 -- failure
			RETURN
		END

		
		/* if the requested amount + balance amt is not eqal to available then throw error
		  "available withdrawal balance" must be greater than "balance withdrawal amount" */ 
		--IF EXISTS (SELECT 1 FROM dbo.tbluser (NOLOCK) WHERE user_guid = @user_guid 
		--	AND ISNULL(available_withdrawl_cash_amt,0) <= @balance_withdrawal_amount) OR 

		IF ((@avail_withdrawal_amount <> (@recharge_amt + @balance_withdrawal_amount)) 
			OR (@avail_withdrawal_amount < 0) 
			OR (@avail_withdrawal_amount < @recharge_amt))
		BEGIN
			RAISERROR('Invalid balance to do the recharge',16,1)
			SELECT @status = 0 -- failure
			RETURN
		END

		/* get recharge status "processing" status lkupid */
		SELECT @rechargetxnstatus_lkupmdid = lkuplist_mdid FROM dbo.tbllkuplist LKP (NOLOCK) WHERE LKP.lkuplist_code = '@rechargetxnstatus_inprocess'

		/* get the operator_guid based on code from tbloperator */
		SELECT @ext_operator_guid = operator_guid FROM dbo.tbloperator (NOLOCK) WHERE operator_value = @ext_operator

		IF ISNULL(@ext_operator_guid,'') = ''
		BEGIN
			RAISERROR('Invalid Operator(%s). Please choose the right one',16,1,@ext_operator)
			SELECT @status = 0 -- failure
			RETURN
		END

		/* User must have done atleast 1 shopping trip with APPROVED status 
		IF (SELECT COUNT(1) FROM dbo.vw_tblshoppingtrip WHERE shoppingtripstatus_code = '@shoppingtripstatus_approved' AND user_guid = @user_guid) = 0
		BEGIN
			RAISERROR('You must have done atleast 1 successful shopping trip transaction',16,1)
			SELECT @status = 0 -- failure
			RETURN
		END*/

		BEGIN TRAN 

			/* initiate the txn in recharge txn table*/
			INSERT INTO dbo.tblrechargetransaction
			(
				 user_guid
				,reference_no
				,recharge_amt
				,recharge_mobileno
				,ext_operator_guid
				,ext_opr_id
				,ext_api_call_status_message
				,ext_transaction_desc_lkupmdid
				,avail_withdrawal_amount
				,request_withdrawal_amount
				,balance_withdrawal_amount
				,cazhon_balance_amt
				,createddatetime
				,createddatetimeutc	
				,rechargeplandetail_id
				,upi_id
				,external_amt
			)
			SELECT
				 @user_guid
				,@reference_no
				,@recharge_amt
				,@recharge_mobileNo
				,@ext_operator_guid
				,@ext_opr_id
				,@ext_status_message
				,@rechargetxnstatus_lkupmdid
				,ISNULL(@avail_withdrawal_amount,0) - ISNULL(@external_amt,0)
				,@recharge_amt
				,@balance_withdrawal_amount
				,@cazhon_balance_amt
				,GETDATE() AS createddatetime
				,GETUTCDATE() AS createddatetimeutc
				,@rechargeplandetail_id
				,@upi_id
				,@external_amt

			SELECT @row_count = @@ROWCOUNT, @error_cnt = @@ERROR, @recharge_id = SCOPE_IDENTITY()

			PRINT 'No: of records inserted into dbo.tblrechargetransaction : ' + CONVERT(VARCHAR,@row_count)

			--debit the balance from available balance
			UPDATE USR SET
				USR.available_withdrawl_cash_amt = USR.available_withdrawl_cash_amt + ISNULL(@external_amt,0) - ISNULL(@recharge_amt,0)
			FROM dbo.tbluser USR
			WHERE USR.user_guid = @user_guid

			IF @error_cnt =  0 
				SELECT @status= 1
			ELSE 
				SELECT @status = 0 -- failure

		COMMIT TRAN
	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		
		SELECT @status = 0--failure

		RAISERROR('%s',16,1,@error_msg)
		RETURN

	END CATCH

SET NOCOUNT OFF

END