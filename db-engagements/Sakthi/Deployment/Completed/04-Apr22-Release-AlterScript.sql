USE cazhon
GO

ALTER TABLE dbo.tblcashbackstatus ADD start_date DATE, end_date DATE
GO

UPDATE dbo.tblcashbackstatus SET start_date = '20210101', end_date = '20221231' WHERE start_date IS NULL
GO

UPDATe dbo.tblcashbackstatus SET shoppingtripstatus_lkupmdid = '397ab385-6ad4-4ac8-933d-509cc6cd9d9a'
GO

ALTER view dbo.vw_cashbackstatus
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
		,cbs.start_date
		,cbs.end_date
	FROM dbo.tblcashbackstatus cbs (NOLOCK)
		INNER JOIN dbo.tbllkuplist gps (NOLOCK)
			ON gps.lkuplist_mdid = cbs.globalpostbackstatus_lkupmdid
		INNER JOIN dbo.tbllkuplist sss (NOLOCK)
			ON sss.lkuplist_mdid = cbs.shoppingtripstatus_lkupmdid
	WHERE cbs.active_flag = 1
	AND GETDATE() BETWEEN cbs.start_date AND cbs.end_date
)
GO


ALTER TABLE dbo.tblsmstemplate ALTER COLUMN smstoken VARCHAR(10) NOT NULL
GO

ALTER TABLE dbo.tblsmstemplate ADD CONSTRAINT PK_tblsmstemplate_smstoken PRIMARY KEY (smstoken)
GO

ALTER TABLE tblshoppingtrip ALTER COLUMN transactiondate VARCHAR(50)
GO
ALTER TABLE tblshoppingtrip ALTER COLUMN transactiontime VARCHAR(50)
GO

ALTER TABLE tblshoppingtriphistory ALTER COLUMN transactiondate VARCHAR(50)
GO
ALTER TABLE tblshoppingtriphistory ALTER COLUMN transactiontime VARCHAR(50)
GO

ALTER TABle tblbanner ADD is_custom_url BIT, open_new_tab BIT
GO

UPDATE tblbanner SET is_custom_url = 0, open_new_tab = 0 WHERE is_custom_url IS NULL
GO

--ALTER TABLE dbo.tbluser ADD is_

--select  object_name(id),* from syscomments where text like '%phone_verified%'

--sp_get_user_profile
--sp_save_user_profile

--sp_save_shoppingtrip

---------------------------------------------------------

EXEC dbo.sp_grant_execute_permission 'P','cazhonbo'
GO

EXEC dbo.sp_grant_execute_permission 'P','cazhonfo'
GO

EXEC dbo.sp_grant_execute_permission 'T','cazhonbo'
GO

EXEC dbo.sp_grant_execute_permission 'T','cazhonfo'
GO

EXEC dbo.sp_allow_deny_delete_to_tables 'cazhonbo','deny'
GO

EXEC dbo.sp_allow_deny_delete_to_tables 'cazhonfo','deny'
GO

GRANT DELETE ON dbo.tblstoretype to cazhonbo
GO
GRANT DELETE ON dbo.tblstorecity to cazhonbo
GO
GRANT DELETE ON dbo.tblcampaigncondition to cazhonbo
GO
GRANT DELETE ON dbo.tblproducttype to cazhonbo
GO

---------------------------------------------------------

/* allow truncate permisison to only specific tables */

GRANT ALTER ON OBJECT::dbo.tbl_stg_store_category_offer_info TO cazhonbo, cazhonfo;
GO

GRANT ALTER ON OBJECT::dbo.tbl_store_category_offer_info TO cazhonbo, cazhonfo;
GO

GRANT ALTER ON OBJECT::dbo.tbl_stg_cashback TO cazhonbo, cazhonfo;
GO

---------------------------------------------------------

--ALTER TABLE tblcontactus ADD CONSTRAINT fk_tblcontactus_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
--GO

DELETE FROM tbluserbank WHERE user_guid NOT IN (SELECT user_guid FROM tbluser)
GO

ALTER TABLE tbluserbank ADD CONSTRAINT fk_tbluserbank_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
GO

ALTER TABLE tblmissingcashback ADD CONSTRAINT fk_tblmissingcashback_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
GO

ALTER TABLE tbluser_history ADD CONSTRAINT fk_tbluser_history_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
GO

DELETE FROM tbluseraddress WHERE user_guid NOT IN (SELECT user_guid FROM tbluser)
GO

ALTER TABLE tbluseraddress ADD CONSTRAINT fk_tbluseraddress_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
GO

ALTER TABLE tbluserfavoritestore ADD CONSTRAINT fk_tbluserfavoritestore_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
GO

ALTER TABLE tbluserloginhistory ADD CONSTRAINT fk_tbluserloginhistory_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
GO

--ALTER TABLE tbluseremailnotification ADD CONSTRAINT fk_tbluseremailnotification_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
--GO

DELETE FROM tbluserpaymenthistory WHERE user_guid NOT IN (SELECT user_guid FROM tbluser)
GO

ALTER TABLE tbluserpaymenthistory ADD CONSTRAINT fk_tbluserpaymenthistory_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
GO

DELETE FROM tbluserpwdreset WHERE user_guid NOT IN (SELECT user_guid FROM tbluser)
GO

ALTER TABLE tbluserpwdreset ADD CONSTRAINT fk_tbluserpwdreset_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
GO

ALTER TABLE tblusersignupconfirm ADD CONSTRAINT fk_tblusersignupconfirm_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
GO

ALTER TABLE tblshoppingtriphistory ADD CONSTRAINT fk_tblshoppingtriphistory_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
GO

ALTER TABLE tblstoreoffer ADD coupon_label VARCHAR(100)
GO

ALTER TABLE dbo.tbl_stg_globalpostback
ADD CONSTRAINT PK_tbl_stg_globalpostback_stg_globalpostback_id PRIMARY KEY CLUSTERED (stg_globalpostback_id)
GO

CREATE TABLE [dbo].[tbl_raw_globalpostback] (
    [raw_globalpostback_id] BIGINT       IDENTITY (1, 1) NOT NULL,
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
    [jobrundatetime]        DATETIME     NULL,
    CONSTRAINT [PK_tbl_raw_globalpostback] PRIMARY KEY CLUSTERED ([raw_globalpostback_id] ASC)
);
GO

CREATE TABLE [dbo].[tbl_stg_couponfeed] (
    [stg_coupon_id]         BIGINT         IDENTITY (1, 1) NOT NULL,
    [coupon_id]             BIGINT         NOT NULL,
    [coupon_url]            VARCHAR (1000) NOT NULL,
    [coupon_label]          VARCHAR (100)  NULL,
    [offer]                 VARCHAR (256)  NULL,
    [coupon_code]           VARCHAR (50)   NOT NULL,
    [steps]                 NVARCHAR (MAX) NULL,
    [coupon_desc]           NVARCHAR (MAX) NULL,
    [expire_date]           DATE           NOT NULL,
    [external_storelogo_id] BIGINT         NULL,
    [external_category]     VARCHAR (50)   NULL,
    [couponlogo_id]         INT            NULL,
    [store_name]            VARCHAR (500)  NULL,
    [vendor]                VARCHAR (100)  NULL,
    [createdby]             VARCHAR (50)   NULL,
    [createddatetime]       DATETIME       NULL,
    [createddatetimeutc]    DATETIME       NULL,
    [updatedby]             VARCHAR (50)   NULL,
    [updateddatetime]       DATETIME       NULL,
    [updateddatetimeutc]    DATETIME       NULL,
    [is_updated]            BIT            NULL
);
GO

CREATE TABLE [dbo].[tblapirequestresponselogs] (
    [responselog_id]     BIGINT         IDENTITY (1, 1) NOT NULL,
    [start_date]         DATE           NULL,
    [end_date]           DATE           NULL,
    [api_url]            VARCHAR (1000) NULL,
    [url_type]           VARCHAR (50)   NULL,
    [createddatetime]    DATETIME       NULL,
    [createddatetimeutc] DATETIME       NULL,
    [updateddatetime]    DATETIME       NULL,
    [updateddatetimeutc] DATETIME       NULL,
    [api_response]       NVARCHAR (MAX) NULL,
    [status]             VARCHAR (50)   NULL,
    [retry_count]        INT            NULL,
    CONSTRAINT [PK_tblapirequestresponselogs_responselog_id] PRIMARY KEY CLUSTERED ([responselog_id] ASC)
);
GO


CREATE TABLE [dbo].[tblcouponfeed] (
    [coupon_id]             BIGINT         IDENTITY (1, 1) NOT NULL,
    [coupon_url]            VARCHAR (1000) NOT NULL,
    [coupon_label]          VARCHAR (100)  NULL,
    [offer]                 VARCHAR (256)  NULL,
    [coupon_code]           VARCHAR (50)   NOT NULL,
    [steps]                 NVARCHAR (MAX) NULL,
    [coupon_desc]           NVARCHAR (MAX) NULL,
    [expire_date]           DATE           NOT NULL,
    [external_storelogo_id] BIGINT         NULL,
    [external_category]     VARCHAR (50)   NULL,
    [couponlogo_id]         INT            NULL,
    [store_name]            VARCHAR (500)  NULL,
    [vendor]                VARCHAR (100)  NULL,
    [createdby]             VARCHAR (50)   NULL,
    [createddatetime]       DATETIME       NULL,
    [createddatetimeutc]    DATETIME       NULL,
    [updatedby]             VARCHAR (50)   NULL,
    [updateddatetime]       DATETIME       NULL,
    [updateddatetimeutc]    DATETIME       NULL,
    CONSTRAINT [pk_tblcouponfeed_coupon_id] PRIMARY KEY CLUSTERED ([coupon_id] ASC)
);
GO


CREATE TABLE [dbo].[tblcouponfeedmissingstore] (
    [missing_store_id]      BIGINT         IDENTITY (1, 1) NOT NULL,
    [coupon_id]             BIGINT         NULL,
    [coupon_url]            VARCHAR (1000) NOT NULL,
    [coupon_label]          VARCHAR (100)  NULL,
    [offer]                 VARCHAR (256)  NULL,
    [coupon_code]           VARCHAR (50)   NOT NULL,
    [steps]                 NVARCHAR (MAX) NULL,
    [coupon_desc]           NVARCHAR (MAX) NULL,
    [expire_date]           DATE           NOT NULL,
    [external_storelogo_id] BIGINT         NULL,
    [external_category]     VARCHAR (50)   NULL,
    [couponlogo_id]         INT            NULL,
    [store_name]            VARCHAR (500)  NULL,
    [vendor]                VARCHAR (100)  NULL,
    [createdby]             VARCHAR (50)   NULL,
    [createddatetime]       DATETIME       NULL,
    [createddatetimeutc]    DATETIME       NULL,
    [updatedby]             VARCHAR (50)   NULL,
    [updateddatetime]       DATETIME       NULL,
    [updateddatetimeutc]    DATETIME       NULL,
    [is_updated]            BIT            NULL
);
GO


CREATE TABLE [dbo].[tblsmssent] (
    [smssent_id]         BIGINT        IDENTITY (1, 1) NOT NULL,
    [phone_number]       VARCHAR (15)  NULL,
    [smstemplate_guid]   VARCHAR (100) NULL,
    [sms_desc]           VARCHAR (MAX) NULL,
    [sent_desc]          VARCHAR (MAX) NULL,
    [created_by]         VARCHAR (30)  NULL,
    [createddatetime]    DATETIME      NULL,
    [createddatetimeutc] DATETIME      NULL
);
GO

CREATE TABLE [dbo].[tblvendorstoremapping] (
    [store_mapping_id]   INT           IDENTITY (1, 1) NOT NULL,
    [store_mdid]         VARCHAR (200) NULL,
    [store_name]         VARCHAR (500) NULL,
    [vendor_store_name]  VARCHAR (500) NULL,
    [vendorname]         VARCHAR (100) NULL,
    [vendorname_guid]    VARCHAR (100) NULL,
    [active_flag]        BIT           NULL,
    [createddatetime]    DATETIME      NULL,
    [createddatetimeutc] DATETIME      NULL,
    [updateddatetime]    DATETIME      NULL,
    [updateddatetimeutc] DATETIME      NULL,
    PRIMARY KEY CLUSTERED ([store_mapping_id] ASC)
);
GO

/*
set identity_insert tblvendorstoremapping on

insert into tblvendorstoremapping 
(store_mapping_id, store_mdid, store_name, vendor_store_name, vendorname, vendorname_guid, active_flag, createddatetime, createddatetimeutc)

select 
store_mapping_id, store_mdid, store_name, vendor_store_name, vendorname, vendorname_guid, active_flag, createddatetime, createddatetimeutc 
from cazhondev.dbo.tblvendorstoremapping

set identity_insert tblvendorstoremapping off
*/

IF EXISTS (SELECT 1 FROM sys.columns WHERE NAME = 'is_redeemable' AND OBJECT_NAME(OBJECT_ID) = 'tblbonusrewards')
BEGIN
	EXEC sp_rename 'tblbonusrewards.is_redeemable','redeemtype_lkupmdid'
END
GO

ALTER TABLE dbo.tblbonusrewards ALTER COLUMN redeemtype_lkupmdid VARCHAR(100)
GO


--update vendor naem from tblcouponfeed