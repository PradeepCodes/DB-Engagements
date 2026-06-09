	DECLARE
	
	@reference_no VARCHAR(60)
	,@user_guid VARCHAR(100) ='C50FF90E-CB2B-4591-9F9B-1F5F8672CB14'
	,@recharge_amt DECIMAL(18,2) = 179
	,@recharge_mobileNo VARCHAR(15) = '9884673377'
	,@ext_opr_id VARCHAR(60)
	,@ext_status_message VARCHAR(60)
	,@ext_operator VARCHAR(60) = 'AR'
	,@cazhon_balance_amt DECIMAL(18,2) = NULL
	,@recharge_id BIGINT 
	,@status INT 
	,@debug INT = 0

	,@rechargeplandetail_id	BIGINT
	,@upi_id VARCHAR(100)
	,@external_amt DECIMAL(18,2) = 154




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

		SELECT @avail_withdrawal_amount '@avail_withdrawal_amount', @balance_withdrawal_amount '@balance_withdrawal_amount'
		,@recharge_amt '@recharge_amt'
		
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