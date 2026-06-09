DECLARE @recharge_id BIGINT, @status INT
EXEC dbo.sp_save_dth_recharge_transaction
	 @reference_no = 'REF #'
	,@user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'
	,@recharge_amt ='169'
	,@recharge_customerid ='9789246038'
	,@ext_opr_id = 'OPR # 5'
	,@ext_status_message ='Initiated'
	,@ext_operator = 'TS'
	,@cazhon_balance_amt = 1000
	,@recharge_id = @recharge_id OUTPUT
	,@status = @status OUTPUT
	,@debug = 1

SELECT @recharge_id '@recharge_id', @status '@status'
go
-----

EXEC sp_get_dth_recharge_transaction '02A16ACC-2379-4820-8A01-5E62066914B7'

----

DECLARE @status INT 
EXEC dbo.sp_update_dth_recharge_transaction @recharge_id = 5, @ext_status_message = 'FAILED', @ext_transaction_id = 'TRAN #'
, @ext_transaction_desc = 'FAILED', @status = @status OUTPUT, @debug = 1
SELECT @status
go
----

DECLARE @recharge_transaction_status dbo.typ_recharge_transaction_status, @status INT 

INSERT INTO @recharge_transaction_status (recharge_id, ext_transaction_id, ext_transaction_desc, ext_status_message)
SELECT 5,123,'SUCCESS','SUCCESS'

EXEC dbo.sp_update_dth_recharge_transaction_status 
	 @recharge_transaction_status = @recharge_transaction_status
	,@status = @status OUTPUT
	,@debug = 0
GO
----

/*
SELECT lifetime_cash_back_amt, available_withdrawl_cash_amt, * FROM tbluser WHERE user_email_id = 'sakthiprku@gmail.com'--2489.00	1569.00

SELECT * FROM vw_tbldthrechargetransaction WHERE user_email_id = 'sakthiprku@gmail.com' order by createddatetime desc

SELECT * From vw_tblusertransaction WHERE user_email_id = 'sakthiprku@gmail.com' and comment_desc like '%DTH%' order by createddatetime DESC
*/