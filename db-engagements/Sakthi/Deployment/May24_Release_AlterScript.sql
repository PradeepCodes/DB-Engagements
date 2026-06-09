ALTER TABLE dbo.tblusertransaction ADD active_flag BIT CONSTRAINT DF_tblusertransaction_active_flag DEFAULT(1) WITH VALUES
GO

ALTER TABLE dbo.tblrechargetransaction ADD active_flag BIT CONSTRAINT DF_tblrechargetransaction_active_flag DEFAULT(1) WITH VALUES
GO

ALTER TABLE dbo.tbldthrechargetransaction ADD active_flag BIT CONSTRAINT DF_tbldthrechargetransaction_active_flag DEFAULT(1) WITH VALUES
GO

ALTER TABLE dbo.tblfastagrechargetransaction ADD active_flag BIT CONSTRAINT DF_tblfastagrechargetransaction_active_flag DEFAULT(1) WITH VALUES
GO

----------------------------------------

DROP TABLE IF EXISTS dbo.tblpushnotificationtemplate
GO

CREATE TABLE [dbo].[tblpushnotificationtemplate]
(
	[template_id] INT NOT NULL IDENTITY(1,1),
	[template_token] [varchar](10) NOT NULL,
	[template_desc] [varchar](max) NULL,
	[active_flag] [bit] NULL,
	[created_by] [varchar](100) NULL,
	[createddatetime] [datetime] NULL,
	[createddatetimeutc] [datetime] NULL,
	[updated_by] [varchar](100) NULL,
	[updateddatetime] [datetime] NULL,
	[updateddatetimeutc] [datetime] NULL,
	CONSTRAINT [PK_tblpushnotificationtemplate] PRIMARY KEY CLUSTERED ( [template_id] ASC )
)
GO

CREATE UNIQUE NONCLUSTERED INDEX Idx_tblpushnotificationtemplate_1 ON dbo.tblpushnotificationtemplate ( template_token )
GO

----------------------------------------

DROP TABLE IF EXISTS dbo.tblpushnotification
GO

CREATE TABLE dbo.tblpushnotification
(
	 pushnotification_id BIGINT NOT NULL IDENTITY(1,1) CONSTRAINT PK_tblpushnotification PRIMARY KEY 
	,user_guid VARCHAR(100) CONSTRAINT FK_tblpushnotification_user_guid FOREIGN KEY REFERENCES dbo.tbluser ( user_guid )
	,phone_number VARCHAR(15)
	,template_id INT  CONSTRAINT FK_tblpushnotificationtemplate_template_id FOREIGN KEY REFERENCES dbo.tblpushnotificationtemplate ( template_id )
	,notification_desc VARCHAR(MAX)
	,is_sent INT
	,created_by VARCHAR(30)
	,createddatetime DATETIME
	,createddatetimeutc	DATETIME
	,updated_by VARCHAR(30)
	,updateddatetime DATETIME
	,updateddatetimeutc	DATETIME
	,logged_by_process_nm VARCHAR(120)
)
GO


ALTER TABLE dbo.tblpushnotification ADD CONSTRAINT DF_tblpushnotification_is_sent DEFAULT(0) FOR is_sent
GO

----------------------------------------