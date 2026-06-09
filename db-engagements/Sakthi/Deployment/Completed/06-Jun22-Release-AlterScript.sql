USE cazhon
GO

ALTER TABLE dbo.tblusertransaction ADD CONSTRAINT FK_tblusertransaction_user_guid FOREIGN KEY(user_guid) REFERENCES tbluser(user_guid)
GO

ALTER TABLE dbo.tblusernotification ADD CONSTRAINT FK_tblusernotification_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser (user_guid)
GO

IF NOT EXISTS( SELECT 1 FROM sys.columns WHERE name = 'logged_by_process_nm' AND OBJECT_NAME(object_id) = 'tblusertransaction')
BEGIN
	ALTER TABLE dbo.tblusertransaction ADD logged_by_process_nm VARCHAR(120)
END
GO

IF NOT EXISTS( SELECT 1 FROM sys.columns WHERE name = 'external_id' AND OBJECT_NAME(object_id) = 'tbl_raw_globalpostback')
BEGIN
	ALTER TABLE dbo.tbl_raw_globalpostback ADD external_id VARCHAR(30), external_clickid VARCHAR(30), external_updatedate DATETIME, external_referralurl VARCHAR(1000)
END
GO

IF NOT EXISTS( SELECT 1 FROM sys.columns WHERE name = 'external_id' AND OBJECT_NAME(object_id) = 'tblglobalpostback')
BEGIN
	ALTER TABLE dbo.tblglobalpostback ADD external_id VARCHAR(30), external_clickid VARCHAR(30), external_updatedate DATETIME, external_referralurl VARCHAR(1000)
END
GO

IF EXISTS ( SELECT 1 FROM sys.columns where name = 'ext_operator' and OBJECT_NAME(object_id) = 'tblrechargetransaction' )
BEGIN
	EXEC sp_rename 'tblrechargetransaction.ext_operator','ext_operator_guid'
END
GO

ALTER TABLE dbo.tblrechargetransaction ALTER COLUMN balance_withdrawal_amount DECIMAL(18,2) NOT NULL
GO

IF OBJECT_ID('tblnotificationlist') IS NULL
BEGIN

	CREATE TABLE [dbo].[tblnotificationlist] (
		[notification_list_mdid]         VARCHAR (100) NOT NULL,
		[notification_type_mdid]         VARCHAR (100) NOT NULL,
		[notification_title]             VARCHAR (200) NOT NULL,
		[notification_description]       VARCHAR (MAX) NOT NULL,
		[open_new_tab]                   BIT           NOT NULL,
		[redirect_url]                   VARCHAR (MAX) NULL,
		[image_url]                      VARCHAR (MAX) NULL,
		[image_name]                     VARCHAR (255) NULL,
		[start_date]                     DATE          NOT NULL,
		[end_date]                       DATE          NOT NULL,
		[notification_publish_type_mdid] VARCHAR (100) NOT NULL,
		[active_flag]                    BIT           NOT NULL,
		[created_by]                     VARCHAR (100) NULL,
		[createddatetime]                DATETIME      NULL,
		[createddatetimeutc]             DATETIME      NULL,
		[updated_by]                     VARCHAR (100) NULL,
		[updateddatetime]                DATETIME      NULL,
		[updateddatetimeutc]             DATETIME      NULL,
		CONSTRAINT [pk_tblnotificationtype_notification_type_mdid] PRIMARY KEY CLUSTERED ([notification_list_mdid] ASC),
		CONSTRAINT [FK_tblnotificationlist_notification_publish_type_mdid] FOREIGN KEY ([notification_publish_type_mdid]) REFERENCES [dbo].[tbllkuplist] ([lkuplist_mdid]),
		CONSTRAINT [FK_tblnotificationlist_notification_type_mdid] FOREIGN KEY ([notification_type_mdid]) REFERENCES [dbo].[tbllkuplist] ([lkuplist_mdid])
	);
END
GO

