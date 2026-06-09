USE cazhondev
GO

IF NOT EXISTS (SELECT 1 FROM SYSCOLUMNS WHERE NAME = 'store_display_order' AND OBJECT_NAME(id) = 'tblstore')
BEGIN
	ALTER TABLE dbo.tblstore ADD store_display_order INT NULL
END
GO

ALTER TABLE dbo.tblrechargetransaction ALTER COLUMN ext_opr_id  VARCHAR(60) NOT NULL
GO


IF NOT EXISTS (SELECT 1 FROM SYSCOLUMNS WHERE NAME = 'topcashbackdeals_orderby' AND OBJECT_NAME(id) = 'tblstoremeta')
BEGIN
	ALTER TABLE dbo.tblstoremeta ADD topcashbackdeals_orderby INT NULL
	ALTER TABLE dbo.tblstoremeta ADD todayspopulardeals_orderby INT NULL
	ALTER TABLE dbo.tblstoremeta ADD foodcategory_orderby INT NULL
	ALTER TABLE dbo.tblstoremeta ADD dailydeals_orderby INT NULL
	ALTER TABLE dbo.tblstoremeta ADD travelcategory_orderby INT NULL
	ALTER TABLE dbo.tblstoremeta ADD dealsoftheweek_orderby INT NULL
	ALTER TABLE dbo.tblstoremeta ADD topstoresearch_orderby INT NULL
END
GO

IF NOT EXISTS (SELECT 1 FROM SYSCOLUMNS WHERE NAME = 'image_url' AND OBJECT_NAME(id) = 'tbloperator')
BEGIN
	ALTER TABLE dbo.tbloperator ADD image_url VARCHAR(1000), image_name VARCHAR(50)
END
GO

IF NOT EXISTS ( SELECT 1 FROM SYSOBJECTS WHERE NAME = 'PK_tbloperator' AND XTYPE = 'PK' )
BEGIN
	ALTER TABLE dbo.tbloperator ALTER COLUMN operator_value VARCHAR(60) NOT NULL

	ALTER TABLE dbo.tbloperator ADD CONSTRAINT PK_tbloperator PRIMARY KEY (operator_value)
END
GO