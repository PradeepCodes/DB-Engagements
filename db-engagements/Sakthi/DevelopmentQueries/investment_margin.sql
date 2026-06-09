DROP TABLE IF EXISTS dbo.tblinvestmentvendor
GO

CREATE TABLE dbo.tblinvestmentvendor
(
	investmentvendor_id BIGINT NOT NULL IDENTITY(1,1)
	,investmenttype_lkupmdid VARCHAR(100) CONSTRAINT FK_tblinvestmentvendor_investmenttype_lkupmdid FOREIGN KEY REFERENCES dbo.tbllkuplist (lkuplist_mdid)
	,investmentvendor_lkupmdid VARCHAR(100) CONSTRAINT FK_tblinvestmentvendor_investmentvendor_lkupmdid FOREIGN KEY REFERENCES dbo.tbllkuplist (lkuplist_mdid)
	,margin_value DECIMAL(18,2)
	,margin_commission_lkupmdid	varchar(100)
	,start_date	date
	,end_date	date
	,comment_desc	varchar
	,activeflag	bit
	,createddatetime	datetime
	,createddatetimeutc	datetime
	,updateddatetime	datetime
	,updateddatetimeutc	datetime
)
GO

INSERT INTO dbo.tblinvestmentvendor  ( investmenttype_lkupmdid, investmentvendor_lkupmdid, margin_value, margin_commission_lkupmdid, start_date, end_date, activeflag, createddatetime, createddatetimeutc)

SELECT 
	LKP.lkuplist_mdid, VEN.lkuplist_mdid, 2 AS margin_value, dbo.udf_get_lkuplist_mdid ('@commissioncalctype_Percent'), GETDATE(), '9999-12-31', 1, dbo.udf_get_ist_date(), GETUTCDATE()
FROM dbo.vw_tbllkuplist LKP
	INNER JOIN dbo.vw_tbllkuplist VEN
		ON VEN.lkupgroupcode_code LIKE '%' + LKP.lkuplist_name + '%'
		AND VEN.lkupgroupcode_code LIKE '@%investmentvendor'
	LEFT JOIN dbo.tblinvestmentvendor BAS
		ON BAS.investmenttype_lkupmdid = LKP.lkuplist_mdid
		AND BAS.investmentvendor_lkupmdid = VEN.lkuplist_mdid
WHERE LKP.lkupgroupcode_code = '@investmenttype'
AND BAS.investmentvendor_id IS NULL
GO

DROP VIEW IF EXISTS dbo.vw_tblinvestmentvendor
GO

CREATE VIEW dbo.vw_tblinvestmentvendor
AS
(
	SELECT
		 VEN.investmentvendor_id
		,VEN.investmenttype_lkupmdid
		,dbo.udf_get_lkuplist_code(VEN.investmenttype_lkupmdid) AS investmenttype_code
		,VEN.investmentvendor_lkupmdid
		,dbo.udf_get_lkuplist_code(VEN.investmentvendor_lkupmdid) AS investmentvendor_code
		,VEN.margin_value
		,VEN.margin_commission_lkupmdid
		,VEN.start_date
		,VEN.end_date
		,VEN.comment_desc
		,VEN.activeflag
		,VEN.createddatetime
		,VEN.createddatetimeutc
		,VEN.updateddatetime
		,VEN.updateddatetimeutc
	FROM dbo.tblinvestmentvendor VEN(NOLOCK)
)
GO

SELECT * FROM dbo.vw_tblinvestmentvendor
GO

DROP TABLE IF EXISTS dbo.tblinvestmentmargin
GO

CREATE TABLE dbo.tblinvestmentmargin
(
	investmentmargin_guid VARCHAR(100)
	,investmenttype_lkupmdid VARCHAR(100) CONSTRAINT FK_tblinvestmentmargin_investmenttype_lkupmdid FOREIGN KEY REFERENCES dbo.tbllkuplist (lkuplist_mdid)
	,value_from	decimal(18,2)
	,value_to	decimal(18,2)
	,margin_value	decimal(18,2)
	,margin_commission_lkupmdid	varchar(100)
	,start_date	date
	,end_date	date
	,comments	varchar(2000)
	,activeflag	bit
	,createddatetime	datetime
	,createddatetimeutc	datetime
	,updateddatetime	datetime
	,updateddatetimeutc	datetime
)
GO

INSERT INTO dbo.tblinvestmentmargin 
(investmentmargin_guid, investmenttype_lkupmdid, value_from, value_to, margin_value, margin_commission_lkupmdid, start_date, end_date, activeflag, createddatetime, createddatetimeutc)
SELECT '8D251383-3CB2-4527-8605-632A2EB596C5', '16eb95e6-20f5-40ce-9bd0-71dc0c0c7614', 1, 999999, 0.5, dbo.udf_get_lkuplist_mdid('@commissioncalctype_Percent'), dbo.udf_get_ist_date(), '99991231', 1, dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
SELECT '50B18334-6436-4A43-BCED-00FB9E51302E', '26379b1a-7244-4954-9716-a1a468332a88', 1, 999999, 0.5, dbo.udf_get_lkuplist_mdid('@commissioncalctype_Percent'), dbo.udf_get_ist_date(), '99991231', 1, dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
SELECT '922FF117-2121-4BB0-8B5A-75DE50F72E4D', '4508cf69-8a8a-4ae9-89b9-10e9b1ea8d4a', 1, 999999, 0.5, dbo.udf_get_lkuplist_mdid('@commissioncalctype_Percent'), dbo.udf_get_ist_date(), '99991231', 1, dbo.udf_get_ist_date(), GETUTCDATE() UNION ALL
SELECT '1064CB99-4E96-4A76-BBFA-31C8FB10BE6A', '6f7aa233-7bf3-4e63-bc5d-d60415c3e086', 1, 999999, 0.5, dbo.udf_get_lkuplist_mdid('@commissioncalctype_Percent'), dbo.udf_get_ist_date(), '99991231', 1, dbo.udf_get_ist_date(), GETUTCDATE()
GO

DROP VIEW IF EXISTS dbo.vw_tblinvestmentmargin
GO

CREATE VIEW dbo.vw_tblinvestmentmargin
AS
(
	SELECT
		 investmentmargin_guid
		,investmenttype_lkupmdid
		,dbo.udf_get_lkuplist_code(investmenttype_lkupmdid) AS investmenttype_code
		,value_from
		,value_to
		,margin_value
		,margin_commission_lkupmdid
		,dbo.udf_get_lkuplist_code(margin_commission_lkupmdid) AS margin_commission_code
		,start_date
		,end_date
		,comments
		,activeflag
		,createddatetime
		,createddatetimeutc
		,updateddatetime
		,updateddatetimeutc
	FROM dbo.tblinvestmentmargin MAR (NOLOCK)
	WHERE MAR.activeflag = 1
)
GO

SELECT * FROM dbo.vw_tblinvestmentmargin
GO