Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/*   
	DECLARE @recharge_id BIGINT, @status INT, @reference_no_out VARCHAR(60), @vendor VARCHAR(100), @customer_type VARCHAR(10)   
	EXEC dbo.sp_initiate_user_recharge_transaction
		 @rechargetype_code = '@rechargetype_fastagrecharge'
		,@user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'   
		,@reference_id = 0   
	    ,@reference_no = 'REF #'   
		,@recharge_amt ='100'   
		,@recharge_customerid ='9789246038'   
		,@ext_operator = 'IND11421'   
	    ,@ext_status_message ='Initiated'   
		,@external_amt = 100   
		,@recharge_id = @recharge_id OUTPUT   
		,@reference_no_out = @reference_no_out OUTPUT   
		,@customer_type = @customer_type OUTPUT   
		,@vendor = @vendor OUTPUT   
		,@status = @status OUTPUT   
		,@debug = 1   
   
	SELECT @status '@status', @recharge_id '@recharge_id', @reference_no_out '@reference_no_out', @vendor '@vendor', @customer_type 'customer_type'   
*/   
CREATE PROC dbo.sp_initiate_user_recharge_transaction
(  
	 @rechargetype_code VARCHAR(100)
	,@user_guid VARCHAR(100)   
	,@reference_id	BIGINT   
	,@reference_no VARCHAR(60)   
	,@recharge_amt DECIMAL(18,2)   
	,@recharge_customerid VARCHAR(30)   
	,@ext_operator VARCHAR(60)   
	,@ext_status_message VARCHAR(120)   
	,@external_amt DECIMAL(18,2)   
	,@recharge_id BIGINT OUTPUT   
	,@reference_no_out VARCHAR(60) OUTPUT   
	,@vendor VARCHAR(100) OUTPUT   
	,@customer_type VARCHAR(10) OUTPUT   
	,@status INT OUTPUT   
	,@debug INT = 0   
)   
AS   
BEGIN   
   
SET NOCOUNT ON   
	   
	/* this proc helps to initiate the recharge transction before the recharge UPI call */   
   
	SELECT @status = 1 -- success   
   
	BEGIN TRY   

		/* rechargetype_code must be one of these - @rechargetype_mobilerecharge / @rechargetype_dthrecharge / @rechargetype_fastagrecharge / @rechargetype_giftcardrecharge */   
		IF NOT EXISTS ( SELECT 1 FROM dbo.vw_tbllkuplist WHERE lkupgroupcode_code = '@rechargetype' AND lkuplist_code = @rechargetype_code AND active_flag = 1 ) 
		BEGIN   
			RAISERROR('Please pass correct Recharge Type Code',16,1)   
			RETURN   
		END   
   
		DECLARE    
			@avail_withdrawal_amount DECIMAL(18,2),		@balance_withdrawal_amount DECIMAL(18,2),	@user_available INT = 0,			 
			@row_count INT,								@error_cnt INT,								@rec_id INT,						 @operatormargin_guid VARCHAR(100),			
			@phone_number VARCHAR(15),                  @operator_displayname VARCHAR(120),			@operator_value VARCHAR(60),
			@cur_dt DATETIME = dbo.udf_get_ist_date(),	@cur_dt_utc DATETIME = GETUTCDATE()
   
		/* get the current available balance from tbluser and calculate balance */   
		SELECT    
			@user_available =  1, @avail_withdrawal_amount = available_withdrawl_cash_amt, @phone_number = phone_number   
		FROM dbo.vw_tbluser (NOLOCK)   
		WHERE user_guid = @user_guid    
		AND activeflag = 1   
   
		/* calc - balance amt = avl balance - recharge amt */   
		SELECT @balance_withdrawal_amount = ISNULL(@avail_withdrawal_amount,0) + ISNULL(@external_amt,0) - ISNULL(@recharge_amt,0)  
 
        /* get the common name from lookup reference table since each vendor maintain differne operator value */
        SELECT @operator_displayname = operator_name, @operator_value = operator_value FROM dbo.vw_operator_vendor_mapping 
		WHERE rechargetype_code = @rechargetype_code AND operator_lkup_value = @ext_operator

		/* decide the operator based on config table */
		IF @rechargetype_code = '@rechargetype_mobilerecharge'
		BEGIN
			SELECT @vendor = mobileoperatorvendor_code FROM dbo.vw_tbloperatorvendor WHERE activeflag = 1 AND operator_value = @operator_value
		END
		ELSE 
		BEGIN
			SELECT @vendor = operatorvendor_code FROM dbo.vw_tblrechargeoperatorvendor WHERE activeflag = 1 AND rechargetype_code = @rechargetype_code AND operator_value = @operator_value

			/* this is the margin % we give it to the users */
			SELECT @operatormargin_guid = operatormargin_guid FROM dbo.vw_tblrechargeoperatormargin WHERE operator_displayname = @operator_displayname 
		END

		IF @debug = 1   
		BEGIN   
			SELECT    
				@user_guid '@user_guid', @user_available '@user_available', @avail_withdrawal_amount '@avail_withdrawal_amount', @recharge_amt '@recharge_amt'   
				, @balance_withdrawal_amount '@balance_withdrawal_amount'   
		END   
   
		/* check the user is valid */   
		IF @user_available = 0   
		BEGIN   
			RAISERROR('Please register in Cazhon and proceed with the recharge',16,1)   
			RETURN   
		END   
   
		BEGIN TRAN   
   
			/* initiate the txn in recharge txn table*/   
			INSERT INTO dbo.tbluserrechargetransaction   
			(   
				 rechargetype_lkupmdid
				,user_guid 
				,reference_id   
				,operatorvendor_lkupmdid 
				,operatormargin_guid   
				,reference_no   
				,recharge_amt   
				,recharge_customerid   
				,ext_opr_id   
				,ext_status_message   
				,rechargetxnstatus_lkupmdid   
				,avail_withdrawal_amount   
				,request_withdrawal_amount   
				,balance_withdrawal_amount   
				,external_amt   
				,createddatetime   
				,createddatetimeutc   
                ,logged_by_process_nm  
			)   
			SELECT
				 dbo.udf_get_lkuplist_mdid(@rechargetype_code)
				,@user_guid   
				,@reference_id   
				,dbo.udf_get_lkuplist_mdid(@vendor) 
				,@operatormargin_guid   
				,@reference_no   
				,@recharge_amt   
				,@recharge_customerid   
				,@ext_operator   
				,@ext_status_message   
				,dbo.udf_get_lkuplist_mdid('@rechargetxnstatus_initiated')
				,ISNULL(@avail_withdrawal_amount,0)   
				,@recharge_amt   
				,@balance_withdrawal_amount   
				,@external_amt   
				,@cur_dt AS createddatetime   
				,@cur_dt_utc AS createddatetimeutc   
                ,'sp_initiate_user_recharge_transaction'  
   
			SELECT @row_count = @@ROWCOUNT, @error_cnt = @@ERROR, @recharge_id = SCOPE_IDENTITY()   
   
			PRINT 'No: of records inserted into dbo.tbluserrechargetransaction : ' + CONVERT(VARCHAR,@row_count)   
   
			IF @external_amt = 0 
			BEGIN
				--debit the balance from available balance if user going with existing availabel balane
				UPDATE USR SET 
					USR.available_withdrawl_cash_amt = ISNULL(USR.available_withdrawl_cash_amt,0) - ISNULL(@recharge_amt,0) 
				FROM dbo.tbluser USR 
				WHERE USR.user_guid = @user_guid 
			END
   
		COMMIT TRAN   

		/* output param */
		SELECT @reference_no_out = @reference_no--since is required as output for api call   
		SELECT @customer_type = CASE WHEN b2bcustomer_id IS NULL THEN 'B2C' ELSE 'B2B' END FROM dbo.tblb2bcustomer (NOLOCK) WHERE phone_number = @phone_number AND sale_agent <> 'Exclusion'   
		SELECT @customer_type = ISNULL(@customer_type,'B2C')   
   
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

Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/* 
	DECLARE @status INT 
	EXEC dbo.sp_validate_user_recharge_transaction 
		 @recharge_id = 6 
		,@user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7' 
		,@status = @status OUTPUT 
		,@debug = 0 
 
	SELECT @status '@status' 
*/ 
CREATE PROC dbo.sp_validate_user_recharge_transaction 
( 
	 @recharge_id BIGINT 
	,@user_guid VARCHAR(100) 
	,@status INT OUTPUT 
	,@debug INT = 0 
) 
AS 
BEGIN 
 
SET NOCOUNT ON 
	 
	/* this validate proc (if external_amt >0) is called followed by init txn stored proc & after UPI payment - this proc is used to validate the user balance & other validations */ 
 
	SELECT @status = 1 -- success 
 
	BEGIN TRY 
 
		DECLARE  
			@avail_withdrawal_amount DECIMAL(18,2),		@balance_withdrawal_amount DECIMAL(18,2),	@user_available INT = 0,			
			@row_count INT,								@error_cnt INT,								@rec_id INT,						@operatormargin_guid VARCHAR(100), 
			@recharge_amt DECIMAL(18,2),				@external_amt DECIMAL(18,2),				@createddatetime DATETIME,			@createddatetimeutc DATETIME
 
		/* get the current available balance from tbluser and calculate balance */ 
		SELECT  
			@user_available =  1, @avail_withdrawal_amount = available_withdrawl_cash_amt 
		FROM dbo.tbluser (NOLOCK) 
		WHERE user_guid = @user_guid  
		AND activeflag = 1 
		 
		/* get data from previous saved recharge txn details */ 
		SELECT 
			 @avail_withdrawal_amount = avail_withdrawal_amount 
			,@balance_withdrawal_amount = balance_withdrawal_amount 
			,@operatormargin_guid= operatormargin_guid 
			,@recharge_amt = recharge_amt 
			,@external_amt = external_amt 
			,@createddatetime = createddatetime
			,@createddatetimeutc = createddatetimeutc
		FROM dbo.tbluserrechargetransaction REC (NOLOCK) 
		WHERE REC.recharge_id = @recharge_id 

		/* get recharge status "processing" status lkupid */ 
		UPDATE REC SET 
			 REC.ext_status_message = 'In Process'
			,REC.rechargetxnstatus_lkupmdid = dbo.udf_get_lkuplist_mdid('@rechargetxnstatus_inprocess') 
			,REC.comment_desc = NULL 
			,REC.updateddatetime = dbo.udf_get_ist_date() 
			,REC.updateddatetimeutc = GETUTCDATE() 
			,REC.timestamp_cnt =  REC.timestamp_cnt + 1 
            ,REC.logged_by_process_nm = CONCAT(REC.logged_by_process_nm,';sp_validate_user_recharge_transaction')
		FROM dbo.tbluserrechargetransaction REC  
		WHERE recharge_id = @recharge_id 

		/* have an UPI Payment Txn entry in ledger table */ 
		IF @external_amt > 0   
		BEGIN   
			/* call proc sp_save_user_transaction to save the user txns */   
			DECLARE @txn_status INT, @transactiontype_lkupmdid VARCHAR(100), @transactiontype_name VARCHAR(100), @cr_date DATE = dbo.udf_get_ist_date(), @transaction_id BIGINT   
			   
			SELECT @transactiontype_lkupmdid = lkuplist_mdid, @transactiontype_name = lkuplist_name  FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code LIKE '@transactiontype_upipayment'   
   
			EXEC dbo.sp_save_user_transaction   
				 @user_guid = @user_guid   
				,@transaction_date = @cr_date   
				,@transaction_type = @transactiontype_name   
				,@transaction_reference_id = @recharge_id   
				,@transaction_amt = @external_amt   
				,@comment_desc = @transactiontype_name   
				,@created_by = 'AUTO'   
				,@logged_by_process_nm = 'sp_validate_user_recharge_transaction'   
				,@status = @txn_status OUTPUT   
   
			/* BELOW UPDATE IS DONE TO SORT THE TXN IN ORDER IN MY EARNINGS STORED PROC ==> ORDER 1) UPI PAYMENT 2) RECHARGE 3) CAZHON REFUND */   
			SELECT @transaction_id = transaction_id FROM dbo.tblusertransaction (NOLOCK)    
			WHERE user_guid = @user_guid AND transaction_reference_id = @recharge_id AND transactiontype_lkupmdid = @transactiontype_lkupmdid   
   
			--add 5 seconds before to the tbluserrechargetransaction   
			UPDATE TXN SET 
				 TXN.createddatetime = DATEADD(SS,-5, @createddatetime)
				,TXN.createddatetimeutc = DATEADD(SS,-5,@createddatetimeutc)    
			FROM dbo.tblusertransaction TXN 
			WHERE transaction_id = @transaction_id   
   
			PRINT 'No: of records updated in dbo.tblusertransaction : ' + CONVERT(VARCHAR,@@ROWCOUNT)   
		END
 
		IF @debug = 1 
		BEGIN 
			SELECT  
				@user_guid '@user_guid', @user_available '@user_available' 
				, @avail_withdrawal_amount '@avail_withdrawal_amount', @recharge_amt '@recharge_amt', @balance_withdrawal_amount '@balance_withdrawal_amount' 
		END 
 
		/* check the user is valid */ 
		IF @user_available = 0 
		BEGIN 
			RAISERROR('Please register in Cazhon and proceed with the recharge',16,1) 
			RETURN 
		END 
 
		/* check the txn exists in recharge table */ 
		IF ISNULL(@recharge_amt,0) = 0 
		BEGIN 
			RAISERROR('Invalid recharge amt',16,1) 
			RETURN 
		END 
 
		/* cazhon refund for validation ERROR THROW CASES */ 
		IF (ISNULL(@recharge_amt,0) < 10)  
			OR ((ISNULL(@avail_withdrawal_amount,0) + ISNULL(@external_amt,0)) < 0) OR ((ISNULL(@avail_withdrawal_amount,0) + ISNULL(@external_amt,0)) < ISNULL(@recharge_amt,0)) 
			OR (ISNULL(@operatormargin_guid,'') = '') 
		BEGIN 
			DECLARE @txn_status_cz INT, @transactiontype_lkupmdid_cz VARCHAR(100), @transactiontype_name_cz VARCHAR(100), @cr_date_cz DATE = dbo.udf_get_ist_date(), @refund_amt DECIMAL(18,2) 
			 
			SELECT @transactiontype_lkupmdid_cz = lkuplist_mdid, @transactiontype_name_cz = lkuplist_name FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code LIKE '@transactiontype_cazhonrefund' 
 
			SELECT @refund_amt = CASE  
									WHEN ISNULL(@avail_withdrawal_amount,0) + ISNULL(@external_amt,0) > ISNULL(@recharge_amt,0)  
									THEN ISNULL(@recharge_amt,0)  
									ELSE ISNULL(@avail_withdrawal_amount,0) + ISNULL(@external_amt,0)  
								 END 
 
			EXEC dbo.sp_save_user_transaction 
				 @user_guid = @user_guid 
				,@transaction_date = @cr_date_cz 
				,@transaction_type = @transactiontype_name_cz 
				,@transaction_reference_id = @recharge_id 
				,@transaction_amt = @refund_amt 
				,@comment_desc = @transactiontype_name_cz 
				,@created_by = 'AUTO' 
				,@logged_by_process_nm = 'sp_validate_user_recharge_transaction' 
				,@status = @txn_status_cz OUTPUT 

			--CREDIT BACK THE AMOUNT TO USER IF VALIDATION FAILS
			UPDATE USR SET 
				USR.available_withdrawl_cash_amt = ISNULL(USR.available_withdrawl_cash_amt,0) + ISNULL(@refund_amt,0)
			FROM dbo.tbluser USR 
			WHERE USR.user_guid = @user_guid 
		END 
		/* cazhon refund for validation error cases */ 
 
		/* recharge amt must be greater than Rs. 0 */ 
		IF ISNULL(@recharge_amt,0) < 10 
		BEGIN 
			UPDATE REC SET  
				REC.comment_desc = 'Recharge amount must be greater than or equal Rs.10', REC.updateddatetime = dbo.udf_get_ist_date(), REC.updateddatetimeutc = GETUTCDATE() 
			FROM dbo.tbluserrechargetransaction REC WHERE recharge_id = @recharge_id 
 
			RAISERROR('Recharge amount must be greater than or equal Rs.10',16,1) 
			RETURN 
		END 
 
		/* if the requested amount + balance amt is not eqal to available then throw error "available withdrawal balance" must be greater than "balance withdrawal amount" */  
		IF ((ISNULL(@avail_withdrawal_amount,0) + ISNULL(@external_amt,0)) < 0) OR ((ISNULL(@avail_withdrawal_amount,0) + ISNULL(@external_amt,0)) < ISNULL(@recharge_amt,0)) 
		BEGIN 
			UPDATE REC SET  
				REC.comment_desc = 'Invalid balance to do the recharge', REC.updateddatetime = dbo.udf_get_ist_date(), REC.updateddatetimeutc = GETUTCDATE() 
			FROM dbo.tbluserrechargetransaction REC WHERE recharge_id = @recharge_id 
			 
			RAISERROR('Invalid balance to do the recharge',16,1) 
			RETURN 
		END 
 
		IF ISNULL(@operatormargin_guid,'') = '' 
		BEGIN 
			UPDATE REC SET  
				REC.comment_desc = 'Invalid Operator. Please choose the right one', REC.updateddatetime = dbo.udf_get_ist_date(), REC.updateddatetimeutc = GETUTCDATE() 
			FROM dbo.tbluserrechargetransaction REC WHERE recharge_id = @recharge_id 
 
			RAISERROR('Invalid Operator. Please choose the right one',16,1) 
			RETURN 
		END 

		BEGIN TRAN 
 
			--debit the balance from available balance 
			UPDATE USR SET 
				USR.available_withdrawl_cash_amt = ISNULL(USR.available_withdrawl_cash_amt,0) + ISNULL(@external_amt,0) - ISNULL(@recharge_amt,0) 
			FROM dbo.tbluser USR 
			WHERE USR.user_guid = @user_guid 
 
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

Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/*
	DECLARE @giftcardvoucherhdr_id BIGINT, @status INT
	EXEC dbo.sp_save_giftcardvoucherhdr 
		 @operator_value = 'Bata4xfRrUnT46Uv4iol'
		,@denomination = 100
		,@quantity = 5
		,@external_order_id = 'test-01'
		,@giftcardvoucherhdr_id = @giftcardvoucherhdr_id OUTPUT
		,@status = @status OUTPUT

	SELECT @giftcardvoucherhdr_id '@giftcardvoucherhdr_id', @status '@status'
	GO
*/
CREATE PROC dbo.sp_save_giftcardvoucherhdr
(
	 @operator_value VARCHAR(60)
	,@denomination DECIMAL(18,2)
	,@quantity INT
	,@external_order_id VARCHAR(30)
	,@giftcardvoucherhdr_id BIGINT OUTPUT
	,@status INT OUTPUT

)
AS
BEGIN

SET NOCOUNT ON

	SELECT @status = 1 --success

	BEGIN TRY

		DECLARE @operator_guid VARCHAR(100), @cur_dt DATETIME = dbo.udf_get_ist_date(), @cur_dt_utc DATETIME = GETUTCDATE()

		SELECT @operator_guid = operator_guid FROM dbo.vw_tblrechargeoperator WHERE operator_value = @operator_value AND activeflag = 1

		INSERT INTO dbo.tblgiftcardvoucherhdr
		(
			 requested_date
			,operator_guid
			,denomination_requested
			,quantity_requested
			,quantity_issued
			,external_order_id
			,activeflag
			,createddatetime
			,createddatetimeutc
		)
		SELECT
			 @cur_dt
			,@operator_guid
			,@denomination
			,@quantity
			,0
			,@external_order_id
			,1
			,@cur_dt
			,@cur_dt_utc

		SELECT @giftcardvoucherhdr_id = SCOPE_IDENTITY()

		PRINT 'No: of records inserted into dbo.tblgiftcardvoucherhdr - ' + CONVERT(VARCHAR,@@ROWCOUNT)
	
		IF @@ERROR = 0
			SELECT @status = 1 --success
		ELSE
			SELECT @status = 0 --failure

	END TRY 
	BEGIN CATCH 
 
		IF @@TRANCOUNT > 0 
			ROLLBACK 
 
		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)   
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()   
		RAISERROR('%s',16,1,@error_msg) 
 
		SELECT @status = 0--failure 
 
	END CATCH

SET NOCOUNT OFF

END

Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

/*
	DECLARE @status INT 
	EXEC dbo.sp_update_giftcardvoucherhdr
		 @giftcardvoucherhdr_id = 1
		,@response_status = 'completed'
		,@response_data = ''
		,@response_desc = 'success'
		,@response_code = 'S01'
		,@status = @status OUTPUT

	SELECT @status '@status'
	GO
*/
CREATE PROC dbo.sp_update_giftcardvoucherhdr
(
	 @giftcardvoucherhdr_id BIGINT
	,@response_status VARCHAR(240)
	,@response_data VARCHAR(240)
	,@response_desc VARCHAR(240)
	,@response_code VARCHAR(30)
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	SELECT @status = 1 --success

	--update api response to the hdr table to keep track of the request 
	UPDATE HDR SET
		 HDR.response_status = @response_status
		,HDR.response_data = @response_data
		,HDR.response_desc = @response_desc
		,HDR.response_code = @response_code
		,HDR.updateddatetime = dbo.udf_get_ist_date()
		,HDR.updateddatetimeutc = GETUTCDATE()

	FROM dbo.tblgiftcardvoucherhdr HDR
	WHERE HDR.giftcardvoucherhdr_id = @giftcardvoucherhdr_id

	IF @@ERROR = 0
		SELECT @status = 1 --success
	ELSE
		SELECT @status = 0 --failure

SET NOCOUNT OFF

END

Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/*
	DECLARE @giftcard_voucher_list dbo.typ_giftcard_voucher_list, @status INT, @giftcardvoucher_id VARCHAR(30)
 
	INSERT INTO @giftcard_voucher_list 
	(
		product_guid, product_name, voucher_name, voucher_end_date, voucher_value, voucher_gc_code, voucher_guid, voucher_no, voucher_pin
	)
	SELECT '7b25a807-d54d-4b59-bf33-e225e0586039', 'Baskin Robins', 'BR INR 100', '9999-12-31',100,'1005274099985081', '824cd99b-383b-4b9e-8ba4-580f2ad5d7f2', 'BV694924999941', '123' UNION ALL
	SELECT '7b25a807-d54d-4b59-bf33-e225e0586039', 'Baskin Robins', 'BR INR 100', '9999-12-31',100,'1005274099985082', '824cd99b-383b-4b9e-8ba4-580f2ad5d7f2', 'BV694924999941', '123' UNION ALL
	SELECT '7b25a807-d54d-4b59-bf33-e225e0586039', 'Baskin Robins', 'BR INR 100', '9999-12-31',100,'1005274099985083', '824cd99b-383b-4b9e-8ba4-580f2ad5d7f2', 'BV694924999941', '123'

	EXEC dbo.sp_save_giftcardvoucherdtl
		 @giftcardvoucherhdr_id = 3
		,@giftcard_voucher_list = @giftcard_voucher_list
		,@giftcardvoucher_id = @giftcardvoucher_id OUTPUT
		,@status = @status OUTPUT
		,@debug = 1

	SELECT @giftcardvoucher_id '@giftcardvoucher_id', @status '@status'
*/

CREATE PROC dbo.sp_save_giftcardvoucherdtl
(
	 @giftcardvoucherhdr_id BIGINT
	,@giftcard_voucher_list typ_giftcard_voucher_list READONLY
	,@giftcardvoucher_id VARCHAR(30) OUTPUT
	,@status INT OUTPUT 
	,@debug INT = 0 
)
AS
BEGIN

SET NOCOUNT ON

	SELECT @status = 1 --success

	DECLARE @cur_dt DATETIME = dbo.udf_get_ist_date(), @cur_dt_utc DATETIME = GETUTCDATE()
	
	BEGIN TRY

		BEGIN TRAN

			INSERT INTO dbo.tblgiftcardvoucherdtl
			(
				 giftcardvoucherhdr_id
				,product_guid
				,product_name
				,voucher_name
				,voucher_end_date
				,voucher_value
				,voucher_gc_code
				,voucher_guid
				,voucher_no
				,voucher_pin
				,voucher_issued
				,activeflag
				,createddatetime
				,createddatetimeutc
			)
			SELECT 
				 @giftcardvoucherhdr_id
				,product_guid
				,product_name
				,voucher_name
				,voucher_end_date
				,voucher_value
				,voucher_gc_code
				,voucher_guid
				,voucher_no
				,voucher_pin
				,0
				,1 AS activeflag
				,@cur_dt AS createddatetime
				,@cur_dt_utc AS createddatetimeutc
			FROM @giftcard_voucher_list	

			PRINT 'No: of records inserted into dbo.tbllkup - ' + CONVERT(VARCHAR,@@ROWCOUNT)

			SELECT
				@giftcardvoucher_id = SUBSTRING(STRING_AGG(CONCAT(giftcardvoucher_id,','),''),1,LEN(STRING_AGG(CONCAT(giftcardvoucher_id,','),''))-1)
			FROM dbo.tblgiftcardvoucherdtl (NOLOCK)
			WHERE giftcardvoucherhdr_id = @giftcardvoucherhdr_id

		COMMIT TRAN

		IF @@ERROR = 0
			SELECT @status = 1 --success
		ELSE
			SELECT @status = 0 --failure

	END TRY 
	BEGIN CATCH 
 
		IF @@TRANCOUNT > 0 
			ROLLBACK 
 
		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)   
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()   
		RAISERROR('%s',16,1,@error_msg) 
 
		SELECT @status = 0--failure 
 
	END CATCH

SET NOCOUNT OFF

END

Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
/*
	DECLARE @status INT , @cashback_amt DECIMAL(18,2), @rechargetxnstatus_desc VARCHAR(60)
	EXEC dbo.sp_update_user_recharge_transaction
		 @recharge_id = 1, @ext_status_message = 'Failed', @ext_transaction_id = '58', @comment_desc_json = 'test:{test1: {}}'
		, @cashback_amt = @cashback_amt OUTPUT, @rechargetxnstatus_desc = @rechargetxnstatus_desc OUTPUT, @status = @status OUTPUT, @debug = 1

	SELECT @cashback_amt '@cashback_amt', @status '@status', @rechargetxnstatus_desc '@rechargetxnstatus_desc'
*/
CREATE PROC dbo.sp_update_user_recharge_transaction
(
	 @recharge_id BIGINT
	,@ext_status_message VARCHAR(120)
	,@ext_transaction_id VARCHAR(60)   
	,@comment_desc_json VARCHAR(2000)   
	,@cashback_amt DECIMAL(18,2) OUTPUT   
	,@rechargetxnstatus_desc VARCHAR(60) OUTPUT   
	,@status INT OUTPUT
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is called INSTANTLY after the api call response from user recharge vendor to update user_guid recharge status  */

	SELECT @status = 1 -- success

	BEGIN TRY

		DECLARE 
			  @user_guid VARCHAR(100), @rechargetype_code VARCHAR(150), @recharge_amt DECIMAL(18,2), @external_amt DECIMAL(18,2)   
			, @rechargetxnstatus_code VARCHAR(120), @rechargetxnstatus_lkupmdid VARCHAR(100)   
			, @rechargetxnstatus_retry_lkupmdid VARCHAR(100)

		/* get the recharge details from rechargetxn and tbluser */
		SELECT 
			 @user_guid = user_guid
			,@rechargetype_code = rechargetype_code
			,@recharge_amt = recharge_amt
			,@external_amt = external_amt
		FROM dbo.vw_tbluserrechargetransaction (NOLOCK) 
		WHERE recharge_id = @recharge_id

		/* recharge txn status - failed, retry and actual status (based on input parameter ext_status_message) */
		SELECT @rechargetxnstatus_retry_lkupmdid = dbo.udf_get_lkuplist_mdid ('@rechargetxnstatus_retry')

		SELECT 
			 @rechargetxnstatus_lkupmdid = dbo.udf_get_lkuplist_mdid(rechargetxnstatus_code_interim)
			,@rechargetxnstatus_code = rechargetxnstatus_code_interim
		FROM dbo.vw_vendor_cazhon_recharge_txn_status_mapping 
		WHERE ext_status_message = @ext_status_message
		
		IF @debug = 1
		BEGIN
			SELECT 
				 @recharge_id '@recharge_id', @user_guid '@user_guid', @rechargetype_code '@rechargetype_code', @recharge_amt '@recharge_amt'
				 ,@ext_status_message '@ext_status_message', @rechargetxnstatus_code '@rechargetxnstatus_code'
				,@rechargetxnstatus_lkupmdid '@rechargetxnstatus_lkupmdid',@rechargetxnstatus_retry_lkupmdid '@rechargetxnstatus_retry_lkupmdid'  
		END

		BEGIN TRAN

			/* update the available withdrawal amt in dbo.tbluser */
			UPDATE USR SET
				USR.available_withdrawl_cash_amt = CASE 
														WHEN ISNULL(@ext_status_message,'') <> 'Success' AND ISNULL(@rechargetxnstatus_code,'') IN ( '@rechargetxnstatus_failed', 'rechargetxnstatus_failure' )
														THEN USR.available_withdrawl_cash_amt + ISNULL(@recharge_amt,0) -- REFUND THE FULL RECHARGE AMOUNT SINCE this will be handled in CAZHON REFUND
														ELSE USR.available_withdrawl_cash_amt
													END
			FROM dbo.tbluser USR 
			WHERE USR.user_guid = @user_guid

			PRINT 'No: of records updated in dbo.tbluser with available_withdrawl_cash_amt : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			/* update recharge txn */
			UPDATE REC SET
				 REC.ext_status_message = @ext_status_message--api vendor status
				,REC.ext_transaction_id = @ext_transaction_id   
				,REC.rechargetxnstatus_lkupmdid = ISNULL(@rechargetxnstatus_lkupmdid, @rechargetxnstatus_retry_lkupmdid) --just in case if the rechargetxnstatus is not available in tbllkuplist, then set status as *RETRY*  
				,REC.updateddatetime = dbo.udf_get_ist_date()
				,REC.updateddatetimeutc = GETUTCDATE()
				,REC.timestamp_cnt = REC.timestamp_cnt + 1
				,REC.logged_by_process_nm = CONCAT(logged_by_process_nm,';sp_update_user_recharge_transaction')   
				,REC.comment_desc_json = @comment_desc_json   
			FROM dbo.tbluserrechargetransaction REC
			WHERE REC.recharge_id = @recharge_id

			PRINT 'No: of records updated in dbo.tbluserrechargetransaction with status & balance : ' + CONVERT(VARCHAR,@@ROWCOUNT)

		COMMIT TRAN

		--Cazhon Refund
		IF ISNULL(@ext_status_message,'') <> 'Success' AND ISNULL(@rechargetxnstatus_code,'') IN ( '@rechargetxnstatus_failed', 'rechargetxnstatus_failure' )
		BEGIN
			DECLARE @txn_status INT, @transactiontype_lkupmdid VARCHAR(100), @transactiontype_name VARCHAR(100), @cr_date DATE = dbo.udf_get_ist_date()
			
			SELECT @transactiontype_lkupmdid = lkuplist_mdid, @transactiontype_name = lkuplist_name  FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code LIKE '@transactiontype_cazhonrefund'

			EXEC dbo.sp_save_user_transaction
				 @user_guid = @user_guid
				,@transaction_date = @cr_date
				,@transaction_type = @transactiontype_name
				,@transaction_reference_id = @recharge_id
				,@transaction_amt = @recharge_amt
				,@comment_desc = @transactiontype_name
				,@created_by = 'AUTO'
				,@logged_by_process_nm = 'sp_update_user_recharge_transaction'
				,@status = @txn_status OUTPUT
		END
   
		--get cashback_amt
		SELECT @cashback_amt = recharge_cashback_amt FROM dbo.vw_tbluserrechargetransaction WHERE recharge_id = @recharge_id   
		   
		SELECT @cashback_amt = ISNULL(@cashback_amt,0)   
   
		--output param   
		SELECT @rechargetxnstatus_desc = lkuplist_name FROM dbo.vw_tbllkuplist WHERE lkuplist_mdid = ISNULL(@rechargetxnstatus_lkupmdid, @rechargetxnstatus_retry_lkupmdid)   

		/* call user recharge txn cashback job */
		DECLARE @job_status INT
		EXEC dbo.sp_update_user_recharge_transaction_cashback_job @days = 5, @status = @job_status OUTPUT, @debug = 0
   
	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

	END CATCH

SET NOCOUNT OFF

END

Text
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROC dbo.sp_update_giftcardvoucherdtl
(	
	 @recharge_id BIGINT
	,@giftcardvoucher_id VARCHAR(30)
	,@status INT OUTPUT 
	,@debug INT = 0 
)
AS
BEGIN

SET NOCOUNT ON

	SELECT @status = 1 --success

	DECLARE @cur_dt DATETIME = dbo.udf_get_ist_date(), @cur_dt_utc DATETIME = GETUTCDATE()
	
	BEGIN TRY

		BEGIN TRAN

			UPDATE VOC SET
				 VOC.voucher_issued = 1
				,VOC.recharge_id = @recharge_id
				,VOC.updateddatetime = @cur_dt
				,VOC.updateddatetimeutc = @cur_dt_utc
				
			FROM dbo.tblgiftcardvoucherdtl VOC 
			WHERE VOC.giftcardvoucher_id IN ( SELECT value FROM String_Split(@giftcardvoucher_id,',') )
			AND VOC.recharge_id IS NULL

			PRINT 'No: of records updated into dbo.tblgiftcardvoucherdtl - ' + CONVERT(VARCHAR,@@ROWCOUNT)

		COMMIT TRAN

		IF @@ERROR = 0
			SELECT @status = 1 --success
		ELSE
			SELECT @status = 0 --failure

	END TRY 
	BEGIN CATCH 
 
		IF @@TRANCOUNT > 0 
			ROLLBACK 
 
		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)   
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()   
		RAISERROR('%s',16,1,@error_msg) 
 
		SELECT @status = 0--failure 
 
	END CATCH
	
SET NOCOUNT OFF

END

