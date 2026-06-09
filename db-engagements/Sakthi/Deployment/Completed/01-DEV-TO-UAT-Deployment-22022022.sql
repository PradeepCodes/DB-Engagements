
/*

	EXEC rdsadmin.dbo.rds_set_database_online cazhon

	EXEC sp_resetstatus 'cazhon';	ALTER DATABASE cazhon SET ONLINE	DBCC checkdb('cazhon')	ALTER DATABASE cazhon SET SINGLE_USER WITH ROLLBACK IMMEDIATE	DBCC CheckDB ('cazhon', REPAIR_ALLOW_DATA_LOSS)	ALTER DATABASE cazhon SET MULTI_USER

*/

DROP TABLE IF EXISTS dbo.[tblmissingcashback]
GO

CREATE TABLE [dbo].[tblmissingcashback] (
    [missingcashback_guid]           VARCHAR (100)   NOT NULL,
    [user_guid]                      VARCHAR (100)   NOT NULL,
    [shoppingtrip_id]                BIGINT          NOT NULL,
    [image_name]                     VARCHAR (500)   NULL,
    [image_url]                      VARCHAR (MAX)   NULL,
    [billing_amt]                    DECIMAL (18, 2) NOT NULL,
    [cashback_amt]                   DECIMAL (18, 2) NOT NULL,
    [user_cmt]                       VARCHAR (2000)  NULL,
    [approved_amt]                   DECIMAL (18, 2) NULL,
    [missingcashbackstatus_lkupmdid] VARCHAR (100)   NOT NULL,
    [admin_cmt]                      VARCHAR (2000)  NULL,
    [createddatetime]                DATETIME        NULL,
    [createddatetimeutc]             DATETIME        NULL,
    [updateddatetime]                DATETIME        NULL,
    [updateddatetimeutc]             DATETIME        NULL,
    [timestamp_cnt]                  INT             CONSTRAINT [df_tblmissingcashback_timestamp_cnt] DEFAULT ((1)) NULL,
    CONSTRAINT [PK_tblmissingcashbackguid] PRIMARY KEY CLUSTERED ([missingcashback_guid] ASC),
    FOREIGN KEY ([shoppingtrip_id]) REFERENCES [dbo].[tblshoppingtrip] ([shoppingtrip_id])
);
GO

SELECT * INTO dbo.tblshoppingtrip_bkp_03022022 FROM dbo.tblshoppingtrip
GO

EXEC sp_rename 'dbo.tblshoppingtrip.cashback','cashback_amt'
GO

--select globalpostbackstatus , shoppingtripstatus, vendorname from tblcashbackstatus order by vendorname, globalpostbackstatus , shoppingtripstatus

--select 
--	* --update s set shoppingtripstatus = 'No Cash Back'
--from tblcashbackstatus s
--where vendorname = 'cuelink'
--and shoppingtripstatus = 'Rejected'

sp_tables 'tblshoppingtrip%'

SELECT 
	DISTINCT 
	CONVERT(VARCHAR,s.cashback_status_id)
	,c.shoppingtripstatus
	,L.lkuplist_mdid
	,ISNULL(l.lkuplist_name,'Pending')--UPDATE S SET S.cashback_status_id = L.lkuplist_mdid
FROM dbo.tblshoppingtrip S
	LEFT JOIN dbo.tblcashbackstatus c
		ON c.id = CONVERT(VARCHAR,s.cashback_status_id)
	LEFT JOIN dbo.tbllkuplist L
		ON l.lkuplist_name = c.shoppingtripstatus
		AND l.lkuplist_code LIKE '@shoppingtripstatus%'
ORDER BY 1
GO

UPDATE S SET cashback_status_id = (SELECT lkuplist_mdid FROM dbo.tbllkuplist WHERE lkuplist_code = '@shoppingtripstatus_pending') 
FROM dbo.tblshoppingtrip S WHERE cashback_status_id IS NULL
GO

SELECT DISTINCT cashback_status_id FROM dbo.tblshoppingtrip
GO

EXEC sp_rename 'dbo.tblshoppingtrip.cashback_status_id','shoppingtripstatus_lkupmdid'
GO

ALTER TABLE dbo.tblshoppingtrip DROP COLUMN [cashback_status]
GO

SELECT 
	DISTINCT 
	s.globalcashbackstatus 
	,l.lkuplist_name--UPDATE S SET S.globalcashbackstatus = L.lkuplist_mdid
FROM dbo.tblshoppingtrip S
	LEFT JOIN dbo.tbllkuplist L
		ON l.lkuplist_name = S.globalcashbackstatus
		AND l.lkuplist_code LIKE '@globalpostbackstatus%'
ORDER BY 1
GO

UPDATE S SET globalcashbackstatus = (SELECT lkuplist_mdid FROM dbo.tbllkuplist WHERE lkuplist_code = '@globalpostbackstatus_pending') 
FROM dbo.tblshoppingtrip S WHERE globalcashbackstatus IS NULL
GO

EXEC sp_rename 'dbo.tblshoppingtrip.globalcashbackstatus','globalpostbackstatus_lkupmdid'
GO

ALTER TABLE dbo.tblshoppingtrip ALTER COLUMN globalpostbackstatus_lkupmdid VARCHAR(100)
GO

EXEC sp_rename 'dbo.tblshoppingtrip.stautus_updated_by','status_updated_by'
GO

ALTER TABLE tblshoppingtrip ADD is_cashback_updated	bit, status_updated_by	varchar(20)
	, updateddatetime	datetime, updateddatetimeutc	datetime
	, timestamp_cnt	int constraint df_tblshoppingtrip_timestamp_cnt default(1) with values
GO

ALTER TABLE dbo.tblshoppingtrip  ADD updateddatetime DATETIME, updateddatetimeutc DATETIME, timestamp_cnt INT CONSTRAINT df_tblshoppingtrip_timestamp_cnt DEFAULT(1)
GO

ALTER TABLE dbo.tblshoppingtrip  
ADD CONSTRAINT [FK_tblshoppingtrip_shoppingtripstatus_lkupmdid] FOREIGN KEY ([shoppingtripstatus_lkupmdid]) REFERENCES [dbo].[tbllkuplist] ([lkuplist_mdid])
GO

SELECT * INTO dbo.tblshoppingtriphistory_bkp_03022022 FROM dbo.tblshoppingtriphistory
GO

DROP TABLE IF EXISTS dbo.tblshoppingtriphistory
GO

CREATE TABLE [dbo].[tblshoppingtriphistory] (
    [shoppingtriphistory_id]        BIGINT          IDENTITY (1, 1) NOT NULL,
    [shoppingtrip_id]               BIGINT          NULL,
    [user_guid]                     VARCHAR (100)   NULL,
    [shoppingtripstatus_lkupmdid]   VARCHAR (100)   NULL,
    [cashback_amt]                  DECIMAL (18, 2) NULL,
    [status_comments]               VARCHAR (50)    NULL,
    [sub_id]                        VARCHAR (100)   NULL,
    [globalpostbackstatus_lkupmdid] VARCHAR (100)   NULL,
    [transactiondate]               DATETIME        NULL,
    [transactiontime]               DATETIME        NULL,
    [createddatetime]               DATETIME        NULL,
    [createddatetimeutc]            DATETIME        NULL,
    [updateddatetime]               DATETIME        NULL,
    [updateddatetimeutc]            DATETIME        NULL,
    [status_updated_by]             VARCHAR (20)    NULL,
    CONSTRAINT [PK_tblshoppingtriphistory_shoppingtriphistory_id] PRIMARY KEY CLUSTERED ([shoppingtriphistory_id] ASC)
);
GO

CREATE TABLE [dbo].[tblstoreproduct] (
    [storeproduct_guid]         VARCHAR (100)   NOT NULL,
    [store_mdid]                VARCHAR (100)   NOT NULL,
    [product_title]             VARCHAR (1000)  NULL,
    [product_coupon_code]       VARCHAR (50)    NULL,
    [affiliate_url]             VARCHAR (4000)  NOT NULL,
    [vendor_name_lkupid]        VARCHAR (100)   NOT NULL,
    [record_status_lkupid]      VARCHAR (100)   NULL,
    [comm_payout]               VARCHAR (60)    CONSTRAINT [DF_tblstoreproduct_comm_payout] DEFAULT ((-1)) NULL,
    [comm_calc_type_lkupmdid]   VARCHAR (100)   CONSTRAINT [DF_tblstoreproduct_comm_calc_type_lkupmdid] DEFAULT ((-1)) NULL,
    [comm_type_lkupmdid]        VARCHAR (100)   CONSTRAINT [DF_tblstoreproduct_comm_type_lkupmdid] DEFAULT ((-1)) NULL,
    [product_cazhon_commission] VARCHAR (60)    CONSTRAINT [DF_tblstoreproduct_product_cazhon_commission] DEFAULT ((-1)) NULL,
    [product_user_cashback]     DECIMAL (28, 2) CONSTRAINT [DF_tblstoreproduct_product_user_cashback] DEFAULT ((-1)) NULL,
    [image_url]                 VARCHAR (2500)  NULL,
    [banner_1]                  VARCHAR (250)   NULL,
    [banner_2]                  VARCHAR (250)   NULL,
    [banner_3]                  VARCHAR (250)   NULL,
    [active_flag]               BIT             NULL,
    [createddatetime]           DATETIME        NOT NULL,
    [createddatetimeutc]        DATETIME        NOT NULL,
    [updateddatetime]           DATETIME        NULL,
    [updateddatetimeutc]        DATETIME        NULL,
    CONSTRAINT [PK_tblstoreproduct_storeproduct_guid] PRIMARY KEY CLUSTERED ([storeproduct_guid] ASC),
    CONSTRAINT [tblstoreproduct_fk_storeproduct_mdid] FOREIGN KEY ([store_mdid]) REFERENCES [dbo].[tblstore] ([store_mdid]),
    CONSTRAINT [tblstoreproduct_fk_storeproduct_tbllkuplist] FOREIGN KEY ([record_status_lkupid]) REFERENCES [dbo].[tbllkuplist] ([lkuplist_mdid])
);
GO

ALTER TABLE dbo.tblstoretype ADD [storeproduct_guid]   VARCHAR (100) NULL
CONSTRAINT [tblstoretype_fk_storeproduct_guid] FOREIGN KEY ([storeproduct_guid]) REFERENCES [dbo].[tblstoreproduct] ([storeproduct_guid])
GO

EXEC sp_rename 'dbo.tbluser.available_withdrawl_cash','available_withdrawl_cash_amt'
GO

EXEC sp_rename 'dbo.tbluser.lifetime_cash_back','lifetime_cash_back_amt'
GO

ALTER TABLE dbo.tbluser ADD referral_code VARCHAR(10)
GO

CREATE TABLE [dbo].[tbl_stg_cashback] (
    [user_guid] NVARCHAR (100)  NULL,
    [cashback]  DECIMAL (18, 2) NULL
);
GO

CREATE TABLE [dbo].[tbl_stg_globalpostback] (
    [stg_globalpostback_id] BIGINT       IDENTITY (1, 1) NOT NULL,
    [globalpostbackid]      BIGINT       NOT NULL,
    [transactionid]         VARCHAR (50) NULL,
    [advertisername]        VARCHAR (50) NULL,
    [transactiondate]       VARCHAR (50) NULL,
    [transactiontime]       VARCHAR (50) NULL,
    [saleamount]            VARCHAR (50) NULL,
    [commission]            VARCHAR (50) NULL,
    [ipaddress]             VARCHAR (50) NULL,
    [status]                VARCHAR (50) NULL,
    [subid]                 VARCHAR (50) NULL,
    [source]                VARCHAR (50) NULL,
    [vendor]                VARCHAR (50) NULL,
    [createddatetime]       DATETIME     NULL,
    [updateddatetime]       DATETIME     NULL,
    [cashback_status_id]    INT          NULL,
    [jobrundatetime]        DATETIME     NULL
);
GO

CREATE TABLE [dbo].[tbl_stg_storecampaign] (
    [stg_tblstorecampaign_id] BIGINT          IDENTITY (1, 1) NOT NULL,
    [store_name]              VARCHAR (500)   NOT NULL,
    [store_mdid]              VARCHAR (100)   NULL,
    [store_mdname]            VARCHAR (500)   NULL,
    [store_type]              VARCHAR (500)   NOT NULL,
    [category]                VARCHAR (1500)  NOT NULL,
    [base_url]                VARCHAR (250)   NULL,
    [affiliate_url]           VARCHAR (1000)  NOT NULL,
    [logo_large_url]          VARCHAR (1000)  NULL,
    [logo_medium_url]         VARCHAR (1000)  NULL,
    [logo_small_url]          VARCHAR (1000)  NULL,
    [comm_payout]             DECIMAL (18, 3) NULL,
    [comm_calc_type]          VARCHAR (25)    NOT NULL,
    [comm_calc_type_lkupmdid] VARCHAR (100)   NULL,
    [comm_type]               VARCHAR (10)    NOT NULL,
    [comm_type_lkupmdid]      VARCHAR (100)   NULL,
    [vendor_name_lkupmdid]    VARCHAR (100)   NULL,
    [campaign_terms]          VARCHAR (4000)  NULL,
    [createddatetime]         DATETIME        NOT NULL,
    [createddatetimeutc]      DATETIME        NOT NULL,
    CONSTRAINT [PK_tbl_stg_storecampaign_stg_tblstorecampaign_id] PRIMARY KEY CLUSTERED ([stg_tblstorecampaign_id] ASC)
);
GO

CREATE TABLE [dbo].[tbl_stg_storeoffer] (
    [storeoffer_guid]    BIGINT         IDENTITY (1, 1) NOT NULL,
    [store_mdid]         VARCHAR (100)  NULL,
    [store_name]         VARCHAR (500)  NOT NULL,
    [store_type]         VARCHAR (500)  NOT NULL,
    [offer_id]           INT            NULL,
    [offer_title]        VARCHAR (1000) NULL,
    [offer_start_date]   DATETIME       NULL,
    [offer_end_date]     DATETIME       NULL,
    [offer_added_date]   DATETIME       NULL,
    [offer_terms]        VARCHAR (1000) NULL,
    [offer_desc]         VARCHAR (1000) NULL,
    [offer_coupon_code]  VARCHAR (50)   NULL,
    [affiliate_url]      VARCHAR (4000) NOT NULL,
    [image_url]          VARCHAR (4000) NOT NULL,
    [campaign_id]        INT            NULL,
    [campaign_name]      VARCHAR (250)  NULL,
    [vendor_name_lkupid] VARCHAR (100)  NULL,
    [active_flag]        BIT            NULL,
    [createddatetime]    DATETIME       CONSTRAINT [DF_tbl_stg_storeoffer_createddatetime] DEFAULT (getdate()) NULL,
    [createddatetimeutc] DATETIME       CONSTRAINT [DF_tbl_stg_storeoffer_createddatetimeutc] DEFAULT (getdate()) NULL,
    CONSTRAINT [PK_tbl_stg_storeoffer_storeoffer_guid] PRIMARY KEY CLUSTERED ([storeoffer_guid] ASC)
);
GO

CREATE TABLE [dbo].[tbl_stg_tblstoreoffer] (
    [temp_storeoffer quid] BIGINT       NOT NULL,
    [temp_store mdid]      VARCHAR (45) NULL,
    [temp_store name]      VARCHAR (45) NULL,
    CONSTRAINT [PK_tbl_stg_tblstoreoffer_temp_storeoffer quid] PRIMARY KEY CLUSTERED ([temp_storeoffer quid] ASC)
);
GO

CREATE TABLE [dbo].[tblglobalpostback] (
    [globalpostbackid] BIGINT       IDENTITY (1, 1) NOT NULL,
    [transactionid]    VARCHAR (50) NULL,
    [advertisername]   VARCHAR (50) NULL,
    [transactiondate]  VARCHAR (50) NULL,
    [transactiontime]  VARCHAR (50) NULL,
    [saleamount]       VARCHAR (50) NULL,
    [commission]       VARCHAR (50) NULL,
    [ipaddress]        VARCHAR (50) NULL,
    [status]           VARCHAR (50) NULL,
    [subid]            VARCHAR (50) NULL,
    [source]           VARCHAR (50) NULL,
    [vendor]           VARCHAR (50) NULL,
    [createddate]      DATETIME     NULL,
    [updateddate]      DATETIME     NULL
);
GO

CREATE TABLE [dbo].[tblproducttype] (
    [producttype_mdid]     VARCHAR (100) NOT NULL,
    [producttype_mdname]   VARCHAR (100) NOT NULL,
    [store_mdid]           VARCHAR (100) NOT NULL,
    [producttype_lkupmdid] VARCHAR (500) NOT NULL,
    [active_flag]          BIT           NOT NULL,
    [createddatetime]      DATETIME      NOT NULL,
    [createddatetimeutc]   DATETIME      NOT NULL,
    [updateddatetime]      DATETIME      NULL,
    [updateddatetimeutc]   DATETIME      NULL,
    [storecampaign_guid]   VARCHAR (100) NULL,
    [storeoffer_guid]      VARCHAR (100) NULL,
    [storeproduct_guid]    VARCHAR (100) NULL,
    [page_type]            VARCHAR (10)  CONSTRAINT [DF_tblproducttype_page_type] DEFAULT ('store') NOT NULL,
    CONSTRAINT [PK_tblproducttype_producttype_mdid] PRIMARY KEY CLUSTERED ([producttype_mdid] ASC),
    CONSTRAINT [tblproducttype_fk_store_mdid] FOREIGN KEY ([store_mdid]) REFERENCES [dbo].[tblstore] ([store_mdid]),
    CONSTRAINT [tblproducttype_fk_storecampaign_guid] FOREIGN KEY ([storecampaign_guid]) REFERENCES [dbo].[tblstorecampaign] ([storecampaign_guid]),
    CONSTRAINT [tblproducttype_fk_storeoffer_guid] FOREIGN KEY ([storeoffer_guid]) REFERENCES [dbo].[tblstoreoffer] ([storeoffer_guid]),
    CONSTRAINT [tblproducttype_fk_storeproduct_guid] FOREIGN KEY ([storeproduct_guid]) REFERENCES [dbo].[tblstoreproduct] ([storeproduct_guid])
);
GO

sp_tables '%globalpostback%'

/*

SELECT * INTO dbo.globalpostback_bkp_03022022 FROM dbo.globalpostback
GO

DROP TABLE IF EXISTS dbo.globalpostback
GO

DROP TABLE IF EXISTS dbo.stg_tblstorecampaign
GO

DROP TABLE IF EXISTS dbo.stg_tblstoreoffer
GO

DROP TABLE IF EXISTS dbo.tablefestive_prod
GO

DROP TABLE IF EXISTS dbo.tblclaimticketdetails
GO

DROP TABLE IF EXISTS dbo.tbllkuplist_bkp_18012022
GO

DROP TABLE IF EXISTS dbo.tblstg_globalpostback
GO

DROP TABLE IF EXISTS dbo.tblstore_bkp_01152022
GO

DROP TABLE IF EXISTS dbo.tblstorecampaign_bkp_01152022
GO

DROP TABLE IF EXISTS dbo.tblstoreoffer_bkp_01152022
GO

DROP TABLE IF EXISTS dbo.tempstg_cashback
GO

DROP TABLE IF EXISTS dbo.tempstg_globalpostback
GO

DROP TABLE IF EXISTS dbo.tempstg_tblstoreoffer
GO

DROP TABLE IF EXISTS dbo.[tblcashbackstatus]
GO

CREATE TABLE [dbo].[tblcashbackstatus] (
    [cashback_status_id]            BIGINT        IDENTITY (1, 1) NOT NULL,
    [globalpostbackstatus_lkupmdid] VARCHAR (100) NOT NULL,
    [shoppingtripstatus_lkupmdid]   VARCHAR (100) NOT NULL,
    [active_flag]                   BIT           NOT NULL,
    [createddatetime]               DATETIME      NULL,
    [updateddatetime]               DATETIME      NULL,
    [vendorname]                    VARCHAR (100) NULL,
    [vendorname_guid]               VARCHAR (100) NULL
);
GO


update tblcashbackstatus set createddatetime = getdate(), updateddatetime = null

*/

CREATE view dbo.vw_cashbackstatus
AS
(
	SELECT
		 cbs.cashback_status_id
		,cbs.globalpostbackstatus_lkupmdid
		,gps.lkuplist_name as globalpostbackstatus
		,cbs.shoppingtripstatus_lkupmdid
		,sss.lkuplist_name as shoppingtripstatus
		,cbs.active_flag
		,cbs.createddatetime
		,cbs.updateddatetime
		,cbs.vendorname
		,cbs.vendorname_guid
	FROM dbo.tblcashbackstatus cbs (NOLOCK)
		INNER JOIN dbo.tbllkuplist gps (NOLOCK)
			ON gps.lkuplist_mdid = cbs.globalpostbackstatus_lkupmdid
		INNER JOIN dbo.tbllkuplist sss (NOLOCK)
			ON sss.lkuplist_mdid = cbs.shoppingtripstatus_lkupmdid
)
GO

CREATE VIEW dbo.vw_get_random_value
AS
(
	SELECT RAND() AS random_value
)
GO

CREATE TYPE [dbo].[typ_shopping_cashback_list] AS TABLE (
    [shoppingtrip_id]             BIGINT          NULL,
    [shoppingtripstatus_lkupmdid] VARCHAR (100)   NULL,
    [cashback_amt]                DECIMAL (18, 2) NULL);
GO


ALTER TABLE tbl_email_template add CONSTRAINT [PK_tbl_email_template] PRIMARY KEY CLUSTERED ([email_template_guid] ASC)
GO

ALTER TABLE dbo.tbluserbank ALTER COLUMN [activeflag] BIT NOT NULL
GO

ALTER TABLE dbo.tbluserbank ALTER COLUMN updateddatetime DATETIME NULL
GO

ALTER TABLE dbo.tbluserbank ALTER COLUMN updateddatetimeutc DATETIME NULL
GO

ALTER TABLE [tbluserpayment] ALTER COLUMN [payment_status_lkupid]     VARCHAR (100)   NULL
GO

ALTER TABLE dbo.[tbluserpayment] ALTER COLUMN updateddatetime DATETIME NULL
GO

ALTER TABLE dbo.[tbluserpayment] ALTER COLUMN updateddatetimeutc DATETIME NULL
GO

ALTER TABLE [tbluserbank] ADD CONSTRAINT [pk_tbluserbank_user_bank_guid] PRIMARY KEY CLUSTERED ([user_bank_guid] ASC)
GO

UPDATE P SET
	P.payment_status_lkupid = (SELECT lkuplist_mdid from tbllkuplist where lkuplist_code = '@cashbackstatus_processing')
FROm tbluserpayment P
WHERE ISNULL(payment_status_lkupid,'1') = '1'
GO

ALTER TABLE dbo.[tbluserpayment] ADD CONSTRAINT [fk_tbluserpayment_payment_status_lkupid] FOREIGN KEY ([payment_status_lkupid]) REFERENCES [dbo].[tbllkuplist] ([lkuplist_mdid])
GO

ALTER TABLE dbo.[tbluserpayment] ADD CONSTRAINT [fk_tbluserpayment_user_bank_guid] FOREIGN KEY ([user_bank_guid]) REFERENCES [dbo].[tbluserbank] ([user_bank_guid])
GO

ALTER TABLE dbo.[tbluserpayment] ADD CONSTRAINT [fk_tbluserpayment_user_guid] FOREIGN KEY ([user_guid]) REFERENCES [dbo].[tbluser] ([user_guid])
GO

ALTER TABLE dbo.tbluserpayment add timestamp_cnt INT CONSTRAINT df_tbluserpayment_timestamp_cnt DEFAULT(1) WITH VALUES
GO

EXEC sp_rename 'DF__tbluser__lifetim__24285DB4','DF_tbluser_lifetime_cash_back'
GO

EXEC sp_rename 'DF__tbluser__availab__2334397B','DF_tbluser_available_withdrawl_cash'
GO

ALTER TABLE tbluserpayment ADD [UTR_Number] vARCHAR(50) NULL
GO




globaclpost
casjbackhour
shoppingtrip
triphistory

select
	c.*
	,s.store_name
from tblcashback_trackhour  c 
	left join tblstore s
		on s.store_mdid = c.store_mdid
WHERE isnull(c.store_name,'') <> isnull(s.store_name,'') 

select * from tblstore where store_name IN ('wwwadssW','Tea Trunk')
select * from tblstore where store_mdid = '0x313C3763DBDE58F7AF34370658BE03CF'

update b set store_name = 'Tata Soulfull' from tblcashback_trackhour b where store_mdid = '04eab7b17c5678acbe803b8b71ae4ac7'

sp_refresh_master_data