USE CazhOn
GO

---------------------------------------------------
--Step 1

--this proc updates "dbo.tblstoreoffer" table based on the data from API call - "dbo.tbl_stg_couponfeed"
DECLARE @cp_status INT
EXEC dbo.sp_update_couponfeed_job
	 @days = 1
	,@status = @cp_status OUTPUT
	,@debug = 0
GO

---------------------------------------------------
--Step 2

--this proc updates the missing globalpostback entires in "dbo.tbl_raw_globalpostback" table based on the data from API call
DECLARE @gpbr_status INT 
EXEC dbo.sp_update_globalpostback_from_apidata_job 
	 @status = @gpbr_status OUTPUT
	,@debug = 0
GO

---------------------------------------------------
--Step 3

--this proc updates "dbo.tblshoppingtrip" table based on the data from "dbo.tblglobalpostback"s table
DECLARE @gpb_status INT
EXEC dbo.sp_update_shoppingtrip_status_job
	 @days = 1
	,@status = @gpb_status OUTPUT
	,@debug = 0
GO

---------------------------------------------------
--Step 4

--this proc updates the shopping trip as "No Cash Back" on 6th day when there is no data received from globalpostback in last 5 days
DECLARE @ncb_status INT
EXEC dbo.sp_update_pending_shoppingtrip_job
	 @days = 6
	,@status = @ncb_status OUTPUT
GO

---------------------------------------------------
--Step 5

--this proc updates the referral bonus amount to the referred by user when the referral user completes their first succesful txn
DECLARE @ref_status INT
EXEC dbo.sp_update_user_referral_amount_job 
	 @status = @ref_status OUTPUT
	,@debug = 0
GO

---------------------------------------------------
--Step 6
DECLARE @cr_date DATE = GETDATE(), @coa_status INT
EXEC dbo.sp_save_user_email_notification_cashback_offer_activated_job	
	 @date = @cr_date
	,@status = @coa_status OUTPUT
	,@debug = 0
GO
---------------------------------------------------

--SELECT @@TRANCOUNT
