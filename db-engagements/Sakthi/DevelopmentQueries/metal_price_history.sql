/*{
    "statusCode": 200,
    "message": "Rates retrieved successfully.",
    "result": {
        "data": {
            "rates": {
                "gBuy": "14634.98",
                "gSell": "14067.10",
                "sBuy": "269.42",
                "sSell": "268.12",
                "gBuyGst": "439.05",
                "sBuyGst": "8.08"
            },
            "taxes": [
                {
                    "type": "CGSST",
                    "taxPerc": "1.50"
                },
                {
                    "type": "SGST",
                    "taxPerc": "1.50"
                },
                {
                    "type": "IGST",
                    "taxPerc": "3.00"
                }
            ],
            "blockId": "726V2zd7"
        }
    }
}

*/

DROP TABLE IF EXISTS dbo.tbl_metal_price_history
GO

CREATE TABLE dbo.tbl_metal_price_history
(
	 history_id BIGINT IDENTITY(1,1)
	,gold_buy_rate DECIMAL(18,2)
	,gold_sell_rate DECIMAL(18,2)
	,gold_buy_gst_rate DECIMAL(18,2)
	,silver_buy_rate DECIMAL(18,2)
	,silver_sell_rate DECIMAL(18,2)
	,silver_buy_gst_rate DECIMAL(18,2)
	,cgst_tax_perc DECIMAL(18,2)
	,sgst_tax_perc DECIMAL(18,2)
	,igst_tax_perc DECIMAL(18,2)
	,block_id VARCHAR(30)
	,active_flag BIT
	,createddatetime datetime
	,createddatetimeutc	datetime
	,updateddatetime datetime
	,updateddatetimeutc	datetime
	,comment_desc VARCHAR(2000)
)
GO

SELECT * FROM dbo.tbl_metal_price_history
GO

DROP PROC IF EXISTS dbo.sp_save_metal_price
GO

/*
	DECLARE @status INT
	EXEC dbo.sp_save_metal_price
		@gold_buy_rate = '14634.98'
		,@gold_sell_rate = '14067.10'
		,@gold_buy_gst_rate = '439.05'
		,@silver_buy_rate = '269.42'
		,@silver_sell_rate = '268.12'
		,@silver_buy_gst_rate = '8.08'
		,@cgst_tax_perc = '1.5'
		,@sgst_tax_perc = '1.5'
		,@igst_tax_perc = '3.0'
		,@block_id = '726V2zd7'
		,@status = @status OUTPUT

	SELECT @status '@status'
*/
CREATE PROC dbo.sp_save_metal_price
(
	 @gold_buy_rate DECIMAL(18,2)
	,@gold_sell_rate DECIMAL(18,2)
	,@gold_buy_gst_rate DECIMAL(18,2)
	,@silver_buy_rate DECIMAL(18,2)
	,@silver_sell_rate DECIMAL(18,2)
	,@silver_buy_gst_rate DECIMAL(18,2)
	,@cgst_tax_perc DECIMAL(18,2)
	,@sgst_tax_perc DECIMAL(18,2)
	,@igst_tax_perc DECIMAL(18,2)
	,@block_id VARCHAR(30)
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is called in regular intervals (every 5 mins) from API call to store metal price per block id */

	SELECT @status = 1 -- success

	BEGIN TRY

		BEGIN TRAN

			DECLARE 
				 @current_dt DATETIME = GETDATE()
				,@current_dt_ist DATETIME = dbo.udf_get_ist_date()

			-- deactive the existing current active one and insert new price 
			UPDATE HST SET
				 HST.active_flag = 0
				,HST.createddatetime = @current_dt_ist
				,HST.createddatetimeutc = @current_dt
			FROM dbo.tbl_metal_price_history HST
			WHERE HST.active_flag = 1

			PRINT 'No: of record(s) updated in dbo.tbl_metal_price_history : ' + CAST(@@ROWCOUNT AS VARCHAR)

			-- insert new record
			INSERT INTO dbo.tbl_metal_price_history
			(
				 gold_buy_rate
				,gold_sell_rate
				,gold_buy_gst_rate
				,silver_buy_rate
				,silver_sell_rate
				,silver_buy_gst_rate
				,cgst_tax_perc
				,sgst_tax_perc
				,igst_tax_perc
				,block_id
				,active_flag
				,createddatetime
				,createddatetimeutc
			)
			SELECT
				@gold_buy_rate
				,@gold_sell_rate
				,@gold_buy_gst_rate
				,@silver_buy_rate
				,@silver_sell_rate
				,@silver_buy_gst_rate
				,@cgst_tax_perc
				,@sgst_tax_perc
				,@igst_tax_perc
				,@block_id
				,1 AS active_flag
				,@current_dt_ist createddatetime
				,@current_dt createddatetimeutc

			PRINT 'No: of record(s) inserted into dbo.tbl_metal_price_history : ' + CAST(@@ROWCOUNT AS VARCHAR)

		COMMIT TRAN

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

DROP VIEW IF EXISTS dbo.vw_tbl_metal_price_history
GO

CREATE VIEW dbo.vw_tbl_metal_price_history
AS
(
	SELECT
		history_id
		,gold_buy_rate
		,gold_sell_rate
		,gold_buy_gst_rate
		,silver_buy_rate
		,silver_sell_rate
		,silver_buy_gst_rate
		,cgst_tax_perc
		,sgst_tax_perc
		,igst_tax_perc
		,block_id
		,active_flag
		,createddatetime
		,createddatetimeutc
		,updateddatetime
		,updateddatetimeutc
	FROM dbo.tbl_metal_price_history (NOLOCK)
	WHERE active_flag = 1
)
GO

SELECT * FROM dbo.vw_tbl_metal_price_history
GO