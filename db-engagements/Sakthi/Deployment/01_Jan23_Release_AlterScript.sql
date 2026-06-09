ALTER TABLE tbloperatormargin ADD start_date DATE, end_date DATE
GO

UPDATE T SET
	start_date = createddatetime, end_date = '9999-12-31'
FROM tbloperatormargin T
WHERE T.start_date IS NULL
GO

ALTER TABLE tblseocontent ADD CONSTRAINT [PK_tblseocontent_contentid] PRIMARY KEY CLUSTERED ([seocontentbypage_id] ASC)
GO

--ALTER TABLE dbo.tbluser ADD country_id INT CONSTRAINT FK_tbluser_country_id FOREIGN KEY REFERENCES dbo.tblcountry(country_id)
--GO

--UPDATE dbo.tbluser SET country_id = 1 WHERE country_id IS NULL
--GO

--ALTER TABLE dbo.tbluser ALTER COLUMN country_id INT NOT NULL
--GO

ALTER VIEW dbo.vw_tbloperatormargin
AS
(
	SELECT
		 MAR.operatormargin_guid
		,MAR.operator_guid
		,OPR.operator_displayname
		,OPR.operator_value
		,MAR.operatortype_guid
		,TYP.operatortype
		,MAR.value_from
		,MAR.value_to
		,MAR.margin_value
		,MAR.margin_commission_lkupmdid
		,LKP.lkuplist_name as margin_commission
		,MAR.comments
		,MAR.activeflag
		,MAR.createddatetime
		,MAR.createddatetimeutc
		,MAR.updateddatetime
		,MAR.updateddatetimeutc
		,MAR.start_date
		,MAR.end_date
	FROM dbo.tbloperatormargin MAR (NOLOCK)
		INNER JOIN dbo.tbloperator OPR (NOLOCK)
			ON OPR.operator_guid = MAR.operator_guid
			AND MAR.activeflag = 1
		INNER JOIN dbo.tbloperatortype TYP (NOLOCK)
			ON TYP.operatortype_guid = MAR.operatortype_guid
		INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
			ON LKP.lkuplist_mdid = MAR.margin_commission_lkupmdid
)
GO

ALTER TABLE dbo.c ADD store_type VARCHAR(30) NULL
GO

UPDATE STO SET STO.store_type = 'ONLINE'  FROM dbo.tblstore STO WHERE STO.store_Type IS NULL
GO