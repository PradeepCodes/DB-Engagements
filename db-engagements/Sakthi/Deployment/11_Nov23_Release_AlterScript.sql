
IF NOT EXISTS ( SELECT 1 FROM sys.columns WHERE name = 'circle_guid' AND objecT_name(object_id) = 'tbluser' )
BEGIN
	ALTER TABLE tbluser ADD circle_guid VARCHAR(100)
END
GO

IF NOT EXISTS ( SELECT 1 FROM sys.columns WHERE name = 'cashback_applied' AND objecT_name(object_id) = 'tblrechargetransaction' )
BEGIN

	ALTER TABLE dbo.tblrechargetransaction 
	ADD 
		cashback_applied INT
		,upi_response_code VARCHAR(60)
		,upi_reference_id VARCHAR(60)
		,upi_status VARCHAR(60)
		,upi_approval_no VARCHAR(60)
END
GO

IF NOT EXISTS ( SELECT 1 FROM sys.columns WHERE name = 'comment_desc' AND objecT_name(object_id) = 'tblrechargetransaction' )
BEGIN
	ALTER TABLE dbo.tblrechargetransaction ADD comment_desc VARCHAR(2000)
END
GO


IF NOT EXISTS ( SELECT 1 FROM sys.columns WHERE name = 'cashback_applied' AND objecT_name(object_id) = 'tbldthrechargetransaction' )
BEGIN

	ALTER TABLE dbo.tbldthrechargetransaction 
	ADD 
		cashback_applied INT
		,upi_response_code VARCHAR(60)
		,upi_reference_id VARCHAR(60)
		,upi_status VARCHAR(60)
		,upi_approval_no VARCHAR(60)
END
GO

IF NOT EXISTS ( SELECT 1 FROM sys.columns WHERE name = 'comment_desc' AND objecT_name(object_id) = 'tbldthrechargetransaction' )
BEGIN
	ALTER TABLE dbo.tbldthrechargetransaction ADD comment_desc VARCHAR(2000)
END
GO

IF NOT EXISTS ( SELECT 1 FROM sys.objects WHERE type = 'U' AND name = 'tblusermoney')
BEGIN

	--DROP TABLE dbo.tblusermoney
	CREATE TABLE dbo.tblusermoney
	(
		usermoney_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblusermoney PRIMARY KEY
		,user_guid VARCHAR (100) CONSTRAINT FK_tblusermoney_user_guid FOREIGN KEY REFERENCES dbo.tbluser (user_guid)

		,avail_withdrawal_amount DECIMAL(18,2)
		,added_amt  DECIMAL(18,2)
		,ext_api_call_status_message VARCHAR(60)
		,ext_transaction_id VARCHAR(60)
		,transaction_status_lkupmdid VARCHAR(100)  CONSTRAINT FK_tblusermoney_transaction_status_lkupmdid FOREIGN KEY REFERENCES dbo.tbllkuplist (lkuplist_mdid)
		,upi_transaction_id VARCHAR(100)
		,upi_response_code VARCHAR(60)
		,upi_reference_id VARCHAR(60)
		,upi_status VARCHAR(60)
		,upi_approval_no VARCHAR(60)

		,comment_desc VARCHAR(2000)
		,timestamp_cnt	int CONSTRAINT DF_tblusermoney_timestamp_cnt DEFAULT(1)
		,createddatetime	datetime
		,createddatetimeutc	datetime
		,updateddatetime	datetime
		,updateddatetimeutc	datetime
	
	)
END
GO


