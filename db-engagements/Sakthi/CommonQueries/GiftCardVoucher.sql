DROP TABLE IF EXISTS dbo.tblgiftcardvoucherdtl, dbo.tblgiftcardvoucherhdr
GO

CREATE TABLE dbo.tblgiftcardvoucherhdr
(
	 giftcardvoucherhdr_id BIGINT NOT NULL IDENTITY(1,1)
	,requested_date DATE
	,operator_guid VARCHAR(100) CONSTRAINT FK_tblgiftcardvoucherhdr_operator_guid FOREIGN KEY REFERENCES tblrechargeoperator (operator_guid)
	,denomination_requested DECIMAL(18,2)
	,quantity_requested INT
	,quantity_issued INT
	,external_order_id VARCHAR(30)
	,response_status VARCHAR(240)
	,response_data VARCHAR(240)
	,response_desc VARCHAR(240)
	,response_code VARCHAR(30)
	,activeflag	bit
	,createddatetime	datetime
	,createddatetimeutc	datetime
	,updateddatetime	datetime
	,updateddatetimeutc	datetime
	,CONSTRAINT PK_tblgiftcardvoucherhdr PRIMARY KEY (giftcardvoucherhdr_id)
)
GO

DROP PROC IF EXISTS dbo.sp_save_giftcardvoucherhdr
GO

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
GO

DECLARE @giftcardvoucherhdr_id BIGINT, @status INT
EXEC dbo.sp_save_giftcardvoucherhdr 
	 @operator_value = 'Bata4xfRrUnT46Uv4iol'
	,@denomination = 100
	,@quantity = 2
	,@external_order_id = 'test-01'
	,@giftcardvoucherhdr_id = @giftcardvoucherhdr_id OUTPUT
	,@status = @status OUTPUT

SELECT @giftcardvoucherhdr_id '@giftcardvoucherhdr_id', @status '@status'
GO


DECLARE @giftcardvoucherhdr_id BIGINT, @status INT
EXEC dbo.sp_save_giftcardvoucherhdr 
	 @operator_value = 'Bata4xfRrUnT46Uv4iol'
	,@denomination = 200
	,@quantity = 2
	,@external_order_id = 'test-02'
	,@giftcardvoucherhdr_id = @giftcardvoucherhdr_id OUTPUT
	,@status = @status OUTPUT

SELECT @giftcardvoucherhdr_id '@giftcardvoucherhdr_id', @status '@status'
GO

DROP PROC IF EXISTS dbo.sp_update_giftcardvoucherhdr
GO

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
GO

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

SELECT * FROM dbo.tblgiftcardvoucherhdr
GO

CREATE TABLE dbo.tblgiftcardvoucherdtl
(
	 giftcardvoucher_id BIGINT NOT NULL IDENTITY(1,1)
	,giftcardvoucherhdr_id BIGINT CONSTRAINT FK_tblgiftcardvoucherdtl_giftcardvoucherhdr_id FOREIGN KEY REFERENCES tblgiftcardvoucherhdr (giftcardvoucherhdr_id)
	,product_guid VARCHAR(100)
	,product_name VARCHAR(120)
	,voucher_name VARCHAR(120)
	,voucher_end_date DATE
	,voucher_value DECIMAL(18,2)
	,voucher_gc_code VARCHAR(30)
	,voucher_guid VARCHAR(100)
	,voucher_no VARCHAR(30)
	,voucher_pin VARCHAR(30)
	,voucher_issued INT
	,activeflag	bit
	,createddatetime	datetime
	,createddatetimeutc	datetime
	,updateddatetime	datetime
	,updateddatetimeutc	datetime
	,CONSTRAINT PK_tblgiftcardvoucherdtl_giftcardvoucher_id PRIMARY KEY (giftcardvoucher_id)
)
GO

DROP PROC IF EXISTS dbo.sp_save_giftcardvoucherdtl
GO

DROP TYPE IF EXISTS [typ_giftcard_voucher_list]
GO

CREATE TYPE [dbo].[typ_giftcard_voucher_list] AS TABLE(
	 product_guid VARCHAR(100)
	,product_name VARCHAR(120)
	,voucher_name VARCHAR(120)
	,voucher_end_date DATE
	,voucher_value DECIMAL(18,2)
	,voucher_gc_code VARCHAR(30)
	,voucher_guid VARCHAR(100)
	,voucher_no VARCHAR(30)
	,voucher_pin VARCHAR(30)
)
GO

/*
	DECLARE @giftcard_voucher_list dbo.typ_giftcard_voucher_list, @status INT  
 
	INSERT INTO @giftcard_voucher_list 
	(
		product_guid, product_name, voucher_name, voucher_end_date, voucher_value, voucher_gc_code, voucher_guid, voucher_no, voucher_pin
	)
	SELECT '7b25a807-d54d-4b59-bf33-e225e0586039', 'Baskin Robins', 'BR INR 100', '9999-12-31',100,'1005274099985083', '824cd99b-383b-4b9e-8ba4-580f2ad5d7f2', 'BV694924999941', '123'

	EXEC dbo.sp_save_giftcardvoucherdtl
		 @giftcardvoucherhdr_id = 101
		,@giftcard_voucher_list = @giftcard_voucher_list
		,@status = @status OUTPUT
		,@debug = 1
*/

CREATE PROC dbo.sp_save_giftcardvoucherdtl
(
	 @giftcardvoucherhdr_id BIGINT
	,@giftcard_voucher_list typ_giftcard_voucher_list READONLY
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
GO

DECLARE @giftcard_voucher_list dbo.typ_giftcard_voucher_list, @status INT  
 
INSERT INTO @giftcard_voucher_list 
(
	product_guid, product_name, voucher_name, voucher_end_date, voucher_value, voucher_gc_code, voucher_guid, voucher_no, voucher_pin
)
SELECT '7b25a807-d54d-4b59-bf33-e225e0586039', 'Baskin Robins', 'BR INR 100', '9999-12-31',100,'1005274099985083', '824cd99b-383b-4b9e-8ba4-580f2ad5d7f2', 'BV694924999941', '123' UNION ALL
SELECT '7b25a807-d54d-4b59-bf33-e225e0586039', 'Baskin Robins', 'BR INR 100', '9999-12-31',100,'1005144927654959', '2ee41b09-3d1d-438c-b203-111639c5f4ad', 'BV263435447424', ''


EXEC dbo.sp_save_giftcardvoucherdtl
	 @giftcardvoucherhdr_id = 1
	,@giftcard_voucher_list = @giftcard_voucher_list
	,@status = @status OUTPUT
	,@debug = 1
GO

DECLARE @giftcard_voucher_list dbo.typ_giftcard_voucher_list, @status INT  
 
INSERT INTO @giftcard_voucher_list 
(
	product_guid, product_name, voucher_name, voucher_end_date, voucher_value, voucher_gc_code, voucher_guid, voucher_no, voucher_pin
)
SELECT '7b25a807-d54d-4b59-bf33-e225e0586039', 'Baskin Robins', 'BR INR 200', '9999-12-31',200,'1005274099985083', '124cd99b-383b-4b9e-8ba4-580f2ad5d7f2', 'BV6949249999411', '' UNION ALL
SELECT '7b25a807-d54d-4b59-bf33-e225e0586039', 'Baskin Robins', 'BR INR 200', '9999-12-31',200,'1005144927654959', '1ee41b09-3d1d-438c-b203-111639c5f4ad', 'BV2634354474241', ''


EXEC dbo.sp_save_giftcardvoucherdtl
	 @giftcardvoucherhdr_id = 2
	,@giftcard_voucher_list = @giftcard_voucher_list
	,@status = @status OUTPUT
	,@debug = 1
GO


SELECT * FROM dbo.vw_tblgiftcardvoucherdtl
GO