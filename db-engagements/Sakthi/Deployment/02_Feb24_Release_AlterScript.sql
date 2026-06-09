USE cazhon
GO

exec sp_sp 'sp_get_store%'
exec sp_sp 'sp_get_dynamic_banners%'


exec sp_rename 'sp_get_store','sp_get_store_obs'
GO
exec sp_rename 'sp_get_store_v2','sp_get_store'
GO

exec sp_rename 'sp_get_dynamic_banners_v2','sp_get_dynamic_banners_v2_obs'
GO
exec sp_rename 'sp_get_dynamic_banners_new','sp_get_dynamic_banners_new_obs'
GO

exec sp_rename 'sp_get_missing_cashback','sp_get_missing_cashback_webversion'
GO
exec sp_rename 'sp_get_missing_cashback_v1','sp_get_missing_cashback'
GO

exec sp_rename 'sp_submit_missing_cashback','sp_submit_missing_cashback_webversion'
GO
exec sp_rename 'sp_submit_missing_cashback_v1','sp_submit_missing_cashback'
GO


ALTER TABLE dbo.tblrechargetransaction ADD recharge_date DATE CONSTRAINT DF_tblrechargetransaction_recharge_date DEFAULT(dbo.udf_get_ist_date())
GO

UPDATE dbo.tblrechargetransaction SET recharge_date = createddatetime
GO

ALTER TABLE dbo.tblcircle ADD is_mobile_recharge_applicable INT
GO

ALTER TABLE dbo.tblcircle ADD is_dth_recharge_applicable INT
GO

DROP VIEW IF EXISTS dbo.vw_tblcircle_mobile
GO

CREATE VIEW dbo.vw_tblcircle_mobile
AS
(
	SELECT
		 circle_guid
		,circle_displayname
		,circle_value
		,activeflag
		,createddatetime
		,createddatetimeutc
		,updateddatetime
		,updateddatetimeutc
	FROM dbo.tblcircle (NOLOCk)
	WHERE activeflag = 1
	AND ISNULL(is_mobile_recharge_applicable,0) = 1
)
GO


DROP VIEW IF EXISTS dbo.vw_tblcircle_dth
GO

CREATE VIEW dbo.vw_tblcircle_dth
AS
(
	SELECT
		 circle_guid
		,circle_displayname
		,circle_value
		,activeflag
		,createddatetime
		,createddatetimeutc
		,updateddatetime
		,updateddatetimeutc
	FROM dbo.tblcircle (NOLOCk)
	WHERE activeflag = 1
	AND ISNULL(is_dth_recharge_applicable,0) = 1
)
GO

DROP TABLE IF EXISTS dbo.tbllkup
GO

CREATE TABLE dbo.tbllkup
(
	 lkup_id BIGINT IDENTITY(1,1)
	,lkup_column VARCHAR(30)
	,lkup_name VARCHAR(60)
	,lkup_value VARCHAR(60)
	,createddatetime DATETIME
	,createddatetimeutc DATETIME
)
GO

INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value, createddatetime, createddatetimeutc)
SELECT 
	'CIRCLE', CIR.circle_displayname,  CIR.circle_displayname, dbo.udf_get_ist_date(), GETUTCDATE()
FROM dbo.tblcircle CIR
	LEFT JOIN dbo.tbllkup LKP
		ON LKP.lkup_name = CIR.circle_displayname
		AND LKP.lkup_value = CIR.circle_displayname
WHERE LKP.lkup_id IS NULL
GO

INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value, createddatetime, createddatetimeutc)
SELECT 
	'CIRCLE', CIR.circle_displayname,  CIR.circle_value, dbo.udf_get_ist_date(), GETUTCDATE()
FROM dbo.tblcircle CIR
	LEFT JOIN dbo.tbllkup LKP
		ON LKP.lkup_name = CIR.circle_displayname
		AND LKP.lkup_value = CIR.circle_value
WHERE LKP.lkup_id IS NULL
GO


INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value, createddatetime, createddatetimeutc)
SELECT 'CIRCLE', 'Kolkata', 'KOLKATTA', dbo.udf_get_ist_date(), GETUTCDATE()
GO

INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value, createddatetime, createddatetimeutc)
SELECT 'CIRCLE', 'Delhi NCR', 'DELHI', dbo.udf_get_ist_date(), GETUTCDATE()
GO


INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value, createddatetime, createddatetimeutc)
SELECT 'CIRCLE', 'Jammu Kashmir', 'J&K', dbo.udf_get_ist_date(), GETUTCDATE()
GO

INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value, createddatetime, createddatetimeutc)
SELECT 'CIRCLE', 'Odisha', 'ORISSA', dbo.udf_get_ist_date(), GETUTCDATE()
GO

INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value, createddatetime, createddatetimeutc)
SELECT 'CIRCLE', 'UP East', 'UP(East)', dbo.udf_get_ist_date(), GETUTCDATE()
GO

INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value, createddatetime, createddatetimeutc)
SELECT 'CIRCLE', 'UP West', 'UP(West)', dbo.udf_get_ist_date(), GETUTCDATE()
GO

INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value, createddatetime, createddatetimeutc)
SELECT 'CIRCLE', 'Meghalaya', 'Meghalay', dbo.udf_get_ist_date(), GETUTCDATE()
GO

INSERT INTO dbo.tbllkup (lkup_column, lkup_name, lkup_value, createddatetime, createddatetimeutc)
SELECT 'CIRCLE', 'Bihar Jharkhand', 'Bihar', dbo.udf_get_ist_date(), GETUTCDATE()
GO

ALTER TABLE dbo.tbldthoperatormargin ALTER COLUMN operatormargin_guid VARCHAR(100) NOT NULL 
GO
ALTER TABLE dbo.tbldthoperatormargin ADD CONSTRAINT PK_tbldthoperatormargin PRIMARY KEY (operatormargin_guid)
GO