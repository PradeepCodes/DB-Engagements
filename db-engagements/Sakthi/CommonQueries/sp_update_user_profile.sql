/*
	DECLARE @status BIT

	EXEC dbo.sp_update_user_profile
		@user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'
		,@user_email_id = 'sakthiprku@gmail.com'
		,@phone_number = '9789246038'
		,@user_first_name = 'Sakthi Prasanna Kumar'
		,@user_last_name = 'Gnanasekaran'
		,@dob = '1988-08-23'
		,@gender = 1
		,@status = @status OUTPUT

	SELECT @status '@status'

	SELECT * FROM dbo.tbluser WHERE user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'

*/
ALTER PROC dbo.sp_update_user_profile
(
	 @user_guid VARCHAR(100)
	,@user_email_id VARCHAR(100)
	,@phone_number VARCHAR(15)
	,@user_first_name VARCHAR(100)
	,@user_last_name VARCHAR(100)
	,@dob DATE
	,@gender INT
	,@status BIT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is being called from "Join now" button in Registration page */

	BEGIN TRY

		DECLARE
			 @cr_datetime		DATETIME = dbo.udf_get_ist_date()
			,@cr_datetime_utc	DATETIME = GETUTCDATE()

		/* check if the emailid is already exists */
		IF ISNULL(@user_guid,'') = ''
		BEGIN
			RAISERROR('User_Guid cannot be null',16,1)
			RETURN
		END

		IF ISNULL(@user_email_id,'') = '' AND ISNULL(@phone_number,'') = ''
		BEGIN
			--RAISERROR('Both Email_ID & Phone_Number cannot be null',16,1)
			RAISERROR('Email_ID cannot be empty',16,1)
			RETURN
		END
			
		/* check if the emailid is already exists */
		IF EXISTS(SELECT 1 FROM dbo.tbluser (NOLOCK) WHERE user_email_id = @user_email_id AND user_guid <> @user_guid)
		BEGIN
			RAISERROR('Email(%s) already exists',16,1,@user_email_id)
			RETURN
		END

		/* check if the phone_num is already exists */
		IF EXISTS(SELECT 1 FROM dbo.tbluser (NOLOCK) WHERE phone_number LIKE '%' + REPLACE(@phone_number,'+91','') + '%' and activeflag = 1 AND user_guid <> @user_guid)
		BEGIN
			RAISERROR('Phone Number(%s) already exists',16,1,@phone_number)
			RETURN
		END

		/* update the details in dbo.tbluser based on the inputs from UI */
		UPDATE USR SET
			 USR.user_email_id = @user_email_id
			--,USR.phone_number = @phone_number
			,USR.user_first_name = @user_first_name
			,USR.user_last_name = @user_last_name
			,USR.dob = @dob
			,USR.gender = @gender
			,USR.updateddatetime = @cr_datetime
			,USR.updateddatetimeutc = @cr_datetime_utc
			,USR.timestamp_cnt = ISNULL(USR.timestamp_cnt,0) + 1
		FROM dbo.tbluser USR
		WHERE USR.user_guid = @user_guid
		AND USR.phone_number = @phone_number

		PRINT 'No: of records updated into dbo.tbluser : ' + CONVERT(VARCHAR,@@ROWCOUNT)

		IF @@ERROR =  0 
			SET @status = 1--success
		ELSE 
			SET @status = 0--failure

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