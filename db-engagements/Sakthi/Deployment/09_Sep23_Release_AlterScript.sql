ALTER TABLE dbo.tblrechargeplandetail DROP CONSTRAINT IF EXISTS PK__tblrecha__B0D4C464517D28F9
GO

ALTER TABLE dbo.tblrechargeplandetail DROP CONSTRAINT IF EXISTS PK_tblrechargeplandetail_rechargeplandetail_id
GO

ALTER TABLE dbo.tblrechargeplandetail ALTER COLUMN rechargeplandetail_id BIGINT
GO

ALTER TABLE dbo.tblrechargeplandetail ADD CONSTRAINT PK_tblrechargeplandetail_rechargeplandetail_id PRIMARY KEY (rechargeplandetail_id)
GO


IF NOT EXISTS ( SELECT 1 from sys.columns where name = 'rechargeplandetail_id' AND object_id = object_id('tblrechargetransaction') )
BEGIN
	ALTER TABLE dbo.tblrechargetransaction ADD rechargeplandetail_id BIGINT CONSTRAINT FK_tblrechargetransaction_rechargeplandetail_id REFERENCES tblrechargeplandetail(rechargeplandetail_id)
END
GO

IF NOT EXISTS ( SELECT 1 from sys.columns where name = 'upi_id' AND object_id = object_id('tblrechargetransaction') )
BEGIN
	ALTER TABLE dbo.tblrechargetransaction ADD upi_id VARCHAR(100)
END
GO

IF NOT EXISTS ( SELECT 1 from sys.columns where name = 'external_amt' AND object_id = object_id('tblrechargetransaction') )
BEGIN
	ALTER TABLE dbo.tblrechargetransaction ADD external_amt DECIMAL(18,2)
END
GO


DROP TYPE IF EXISTS dbo.typ_recharge_plan_detail_list
GO

CREATE TYPE dbo.typ_recharge_plan_detail_list AS TABLE
(
	 vendor_generated_id	varchar(100)
	,operator_guid	varchar(100)
	,circle_guid	varchar(100)
	,recharge_amount	decimal(18,2)
	,recharge_talktime	varchar(100)
	,recharge_validity	varchar(100)
	,recharge_short_desc	varchar(500)
	,recharge_long_desc	varchar(1000)
	,recharge_type	varchar(50)
	,vendor_updated_datetime	varchar(50)
	,batchid	int
	,vendorname	varchar(50)
	,extrainfo1	varchar(100)
	,extrainfo2	varchar(100)
	,extrainfo3	varchar(100)
	,margin_amount	decimal(18,2)
	,margin_percentage	decimal(18,2)
)
GO


CREATE UNIQUE NONCLUSTERED INDEX idx_uc_tblcouponcode_coupon_code ON dbo.tblcouponcode (coupon_code, active_flag)
GO

ALTER TABLE dbo.tbloperator DROP CONSTRAINT PK_tbloperator
GO
ALTER TABLE dbo.tbloperator ALTER COLUMN operator_guid VARCHAR(100) NOT NULL 
GO

ALTER TABLE dbo.tbloperator ADD CONSTRAINT PK_tbloperator_operator_guid PRIMARY KEY (operator_guid)
GO

CREATE UNIQUE NONCLUSTERED INDEX idx_uc_tbloperator_operator_value ON dbo.tbloperator (operator_value)
GO



ALTER TABLE dbo.tblcircle ALTER COLUMN circle_guid VARCHAR(100) NOT NULL 
GO

ALTER TABLE dbo.tblcircle ADD CONSTRAINT PK_tblcircle_circle_guid PRIMARY KEY (circle_guid)
GO

CREATE UNIQUE NONCLUSTERED INDEX idx_uc_tblcircle_circle_value ON dbo.tblcircle (circle_value)
GO

ALTER TABLE dbo.tblrechargeplandetail ADD CONSTRAINT FK_tblrechargeplandetail_operator_guid FOREIGN KEY (operator_guid) REFERENCES dbo.tbloperator (operator_guid)
GO

ALTER TABLE dbo.tblrechargeplandetail ADD CONSTRAINT FK_tblrechargeplandetail_circle_guid FOREIGN KEY (circle_guid) REFERENCES dbo.tblcircle (circle_guid)
GO

ALTER TABLE dbo.tblmissingcashback ADD store_name_adhoc VARCHAR(120), purchased_on_adhoc DATE, order_number_adhoc VARCHAR(30)
GO


ALTER TABLE dbo.tblmissingcashback DROP CONSTRAINT FK__tblmissin__shopp__55BFB948
GO

ALTER TABLE dbo.tblmissingcashback  ALTER COLUMN shoppingtrip_id BIGINT NULL
GO