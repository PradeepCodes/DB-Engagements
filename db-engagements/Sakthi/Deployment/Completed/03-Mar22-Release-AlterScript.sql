USE cazhonuat
GO

--Patch script - 04/03/2022

DROP TABLE IF EXISTS dbo.tblwelcomebonus
GO

ALTER TABLE dbo.tbluser DROP CONSTRAINT IF EXISTS fk_tbluser_welcomebonus_guid
GO

DROP TABLE IF EXISTS dbo.tblbonusrewards
GO

CREATE TABLE [dbo].[tblbonusrewards](
	[bonusrewards_guid] [varchar](100) NOT NULL,
	[rewardtype_lkupmdid] [varchar](100) NULL,
	[bonusrewards_name] [varchar](60) NULL,
	[bonusrewards_desc] [varchar](500) NULL,
	[bonus_amt] [decimal](18, 2) NULL,
	[start_date] [date] NULL,
	[end_date] [date] NULL,
	[is_redeemable] INT NULL,
	[active_flag] [bit] NULL,
	[created_by] [varchar](100) NULL,
	[createddatetime] [datetime] NULL,
	[createddatetimeutc] [datetime] NULL,
	[updated_by] [varchar](100) NULL,
	[updateddatetime] [datetime] NULL,
	[updateddatetimeutc] [datetime] NULL,
 CONSTRAINT [pk_tblbonusrewards_bonusrewards_guid] PRIMARY KEY CLUSTERED 
(
	[bonusrewards_guid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [tblbonusrewards] ALTER COLUMN [is_redeemable] INT NULL
GO

alter table dbo.tbluser add referral_amt  DECIMAL(18,2)
GO

alter table dbo.tbluser add welcomebonus_guid varchar(100) 
GO

alter table dbo.tbluser add constraint fk_tbluser_welcomebonus_guid foreign key(welcomebonus_guid) references dbo.tblbonusrewards(bonusrewards_guid)
GO

alter table dbo.tbluser add welcomebonus_amt DECIMAL(18,2)
GO

UPDATE U SET welcomebonus_guid = NULL, welcomebonus_amt = NULL FROM dbo.tbluser U
GO

/*
	alter table tbluser drop constraint fk_tbluser_welcomebonus_guid
	GO
	alter table tbluser drop column welcomebonus_guid
	GO
	alter table tbluser drop column welcomebonus_amt
	GO
	update tbluser set lifetime_cash_back_amt = lifetime_cash_back_amt + 25, available_withdrawl_cash_amt = available_withdrawl_cash_amt + 25 
	GO
*/

select * from tbllkupgroupcode where lkupgroupcode_code = '@rewardtypes'
select * from tbllkuplist where lkupgroupcode_mdid IN (select lkupgroupcode_mdid from tbllkupgroupcode where lkupgroupcode_code = '@rewardtypes')

DECLARE @status INT
EXEC dbo.sp_save_bonus_rewards
	 @rewardtype_lkupmdid = '775e45c3-c93c-4ccf-a13f-be34906da773'
	,@bonusrewards_name = 'Welcome Bonus'
	,@bonusrewards_desc= 'Welcome Bonus'
	,@bonus_amt = 20
	,@start_date = '20210101'
	,@end_date = '20221231'
	,@is_redeemable = 1
	,@status = @status OUTPUT
GO

DECLARE @status INT
EXEC dbo.sp_save_bonus_rewards
	 @rewardtype_lkupmdid = '9953a412-dd47-4c8b-a128-8473b2295987'
	,@bonusrewards_name = 'Referral Bonus'
	,@bonusrewards_desc= 'Referral Bonus'
	,@bonus_amt = 30
	,@start_date = '20210101'
	,@end_date = '20221231'
	,@is_redeemable = 1
	,@status = @status OUTPUT
GO

--select * from dbo.tblbonusrewards


/* one-time welcome bonus for all users */

UPDATE u set 
	 u.welcomebonus_guid = r.bonusrewards_guid
	,u.welcomebonus_amt = ISNULL(r.bonus_amt,0)
	,u.lifetime_cash_back_amt = ISNULL(u.lifetime_cash_back_amt,0) + ISNULL(r.bonus_amt,0)
	,u.available_withdrawl_cash_amt = ISNULL(u.available_withdrawl_cash_amt,0) + CASE WHEN r.is_redeemable = 1 THEN ISNULL(r.bonus_amt,0) ELSE 0 END
from dbo.tbluser u
	INNER JOIN dbo.tblbonusrewards r
		ON u.createddatetime BETWEEN r.start_date AND r.end_date
	INNER JOIn dbo.tbllkuplist l
		ON l.lkuplist_mdid = r.rewardtype_lkupmdid
		AND l.lkuplist_code = '@rewardtypes_welcomebonus'
WHERE u.welcomebonus_guid IS NULL
GO

--/* welcome bonus email notification for all users */
----INSERT INTO dbo.tbluseremailnotification
----( email_date ,user_guid ,user_email_id ,reference_type ,reference_id ,email_template_guid ,email_body ,is_email_sent ,created_by ,createddatetime ,createddatetimeutc )
--SELECT
--	 GETDATE() AS email_date
--	,u.user_guid
--	,u.user_email_id
--	,'Welcome Bonus' as reference_type
--	,'' as reference_id
--	,e.email_template_guid
--	,REPLACE(REPLACE(e.email_template_body,'@@USER_NM',CASE WHEN ISNULL(user_first_name,'') = '' THEN user_email_id ELSE CONCAT(user_first_name,' ', user_last_name) END) 
--		,'@@WELCOME_BONUS_AMT',25.00) as email_body
--	,0 as is_email_sent
--	,'AUTO' as created_by
--	,GETDATE() AS createddatetime
--	,GETUTCDATE() as createddatetimeutc
--FROM dbo.tbluser u
--	INNER JOIN dbo.tbl_email_template e
--		ON e.email_template_nm = 'welcome_bonus'
--WHERE ISNULL(u.user_email_id,'') <> ''
--GO


alter table dbo.tbllkupgroupcode add is_editable INT constraint df_tbllkupgroupcode_is_editable default(1) with values
go

UPDATe l set l.is_editable = 0
FROM dbo.tbllkupgroupcode l
WHERE lkupgroupcode_code IN ('@cashbackstatus','@globalpostbackstatus','@missingcashbackstatus','@shoppingtripstatus')
and is_editable = 1
GO

UPDATE l set l.lkupgroupcode_name = 'Cashback Status'
FROM dbo.tbllkupgroupcode l
WHERE lkupgroupcode_code IN ('@cashbackstatus')
GO

ALTER TABLE dbo.tbluseremailnotification ALTER COLUMn is_email_sent INT
GO

ALTER TABLE dbo.tbluser ALTER COLUMN updateddatetime DATETIME NULL
GO

ALTER TABLE dbo.tbluser ALTER COLUMN updateddatetimeutc DATETIME NULL
GO

ALTER TABLE dbo.tbluseraddress ALTER COLUMN updateddatetime DATETIME NULL
GO

ALTER TABLE dbo.tbluseraddress ALTER COLUMN updateddatetimeutc DATETIME NULL
GO

IF NOT EXISTS (SELECT 1 FROm dbo.tbllkuplist WHERE lkuplist_code = '@shoppingtripstatus_offeractivated')
BEGIN
	INSERT INTO dbo.tbllkuplist ( lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code, active_flag, createddatetime, createddatetimeutc)
	SELECT 'cf1520c2-b6e2-44be-aab7-6fe902d26991','6fae7d92-b787-4f70-982d-bdc9a43528c7','Offer Activated','@shoppingtripstatus_offeractivated',1,GETDATE(),GETUTCDATE()
END
GO

UPDATE l set lkuplist_name = 'Claim Processing' , lkuplist_code= '@shoppingtripstatus_claimprocessing'
FROm dbo.tbllkuplist l
WHERE l.lkuplist_code = '@shoppingtripstatus_processing'
GO

UPDATE l set lkuplist_name = 'Claim Processing' , lkuplist_code= '@missingcashbackstatus_claimprocessing'
FROm dbo.tbllkuplist l
WHERE l.lkuplist_code = '@missingcashbackstatus_processing'
GO

/* change pending status to Offer activated */
update s set s.shoppingtripstatus_lkupmdid = 'cf1520c2-b6e2-44be-aab7-6fe902d26991'
from dbo.tblshoppingtrip s inner join dbo.tbllkuplist l on l.lkuplist_mdid = s.shoppingtripstatus_lkupmdid
WHERE l.lkuplist_name = 'Pending'
AND s.timestamp_cnt = 1
GO

UPDATE S SET
	cashback_amt = 0
FROM dbo.tblshoppingtrip S
WHERE s.cashback_amt IS NULL
GO

ALTER TABLE dbo.tbluserreferral ALTER COLUMN user_guid VARCHAR(100) NOT NULL
GO

ALTER TABLE dbo.tbluserreferral ALTER COLUMN referred_by_user_guid VARCHAR(100) NOT NULL
GO

DROP PROC IF EXISTS dbo.sp_save_welcome_bonus
GO

/*

/* rearrange cashback columns */

SELECT
	*
INTO dbo.tbluser_bkp_07032022
FROM dbo.tbluser
GO

SELECT COUNT(1) FROM dbo.tbluser
SELECT COUNT(1) FROM dbo.tbluser_bkp_07032022
GO

ALTER TABLE dbo.tbluser DROP CONSTRAINT DF_tbluser_available_withdrawl_cash
GO

ALTER TABLE dbo.tbluser DROP CONSTRAINT DF_tbluser_lifetime_cash_back
GO

ALTER TABLE dbo.tbluser DROP CONSTRAINT IF EXISTS fk_tbluser_welcomebonus_guid
GO

ALTER TABLE dbo.tbluser DROP COLUMN available_withdrawl_cash_amt, lifetime_cash_back_amt, referral_code, referral_amt, welcomebonus_guid, welcomebonus_amt
GO

ALTER TABLE dbo.tbluser ADD lifetime_cash_back_amt	decimal(18,2) NOT NULL  CONSTRAINT DF_tbluser_lifetime_cash_back DEFAULT(0.00)
GO
ALTER TABLE dbo.tbluser ADD available_withdrawl_cash_amt decimal(18,2) NOT NULL  CONSTRAINT DF_tbluser_available_withdrawl_cash DEFAULT(0.00)
GO
ALTER TABLE dbo.tbluser ADD referral_code varchar(10)
GO
ALTER TABLE dbo.tbluser ADD referral_amt decimal(18,2)
GO

ALTER TABLE dbo.tbluser ADD welcomebonus_guid varchar(100)
GO
alter table dbo.tbluser add constraint fk_tbluser_welcomebonus_guid foreign key(welcomebonus_guid) references dbo.tblbonusrewards(bonusrewards_guid)
GO
ALTER TABLE dbo.tbluser ADD welcomebonus_amt decimal(18,2)
GO

upDATE u SET
	u.lifetime_cash_back_amt = u1.lifetime_cash_back_amt
	,u.available_withdrawl_cash_amt = u1.available_withdrawl_cash_amt
	,u.referral_code = u1.referral_code
	,u.referral_amt = u1.referral_amt
	,u.welcomebonus_guid = u1.welcomebonus_guid
	,u.welcomebonus_amt = u1.welcomebonus_amt

FROM dbo.tbluser U
	INNER JOIN dbo.tbluser_bkp_07032022 u1
		ON u1.user_guid = u.user_guid		
*/

ALTER TABLE dbo.tblshoppingtrip ALTER COLUMN shoppingtripstatus_lkupmdid VARCHAR(100) NOT NULL
GO

DELETE FROM dbo.tblshoppingtrip WHERE user_guid NOT IN (SELECT user_guid FROM dbo.tbluser)
GO

ALTER TABLE dbo.tblshoppingtrip ADD CONSTRAINT fk_tblshoppingtrip_user_guid FOREIGN KEY (user_guid) REFERENCES tbluser(user_guid)
GO

ALTER TABLE dbo.tblglobalpostback ADD CONSTRAINT PK_tblglobalpostback_globalpostbackid PRIMARY KEY CLUSTERED ([globalpostbackid] ASC)
GO

DROP TABLE IF EXISTS tbluserreferral
GO

CREATE TABLE [dbo].[tbluserreferral] (
    [referral_guid]         VARCHAR (100)   NULL,
    [user_guid]             VARCHAR (100)   NOT NULL,
    [referred_by_user_guid] VARCHAR (100)   NOT NULL,
    [bonusrewards_guid]     VARCHAR (100)   NULL,
    [referral_amt]          DECIMAL (18, 2) NULL,
    [is_purchase_completed] BIT             NULL,
    [active_flag]           BIT             NULL,
    [createddatetime]       DATETIME        NULL,
    [createddatetimeutc]    DATETIME        NULL,
    [updateddatetime]       DATETIME        NULL,
    [updateddatetimeutc]    DATETIME        NULL,
    CONSTRAINT [FK_tbluser_referred_by_user_guid] FOREIGN KEY ([referred_by_user_guid]) REFERENCES [dbo].[tbluser] ([user_guid]),
    CONSTRAINT [FK_tbluser_user_guid] FOREIGN KEY ([user_guid]) REFERENCES [dbo].[tbluser] ([user_guid]),
    CONSTRAINT [fk_tbluserreferral_bonusrewards_guid] FOREIGN KEY ([bonusrewards_guid]) REFERENCES [dbo].[tblbonusrewards] ([bonusrewards_guid])
);
GO


CREATE TABLE [dbo].[tblusertransaction] (
    [transaction_id]           BIGINT          IDENTITY (1, 1) NOT NULL,
    [user_guid]                VARCHAR (100)   NULL,
    [transaction_date]         DATE            NULL,
    [transactiontype_lkupmdid] VARCHAR (100)   NULL,
    [transaction_reference_id] VARCHAR (100)   NULL,
    [transaction_amt]          DECIMAL (18, 2) NULL,
    [comment_desc]             VARCHAR (MAX)   NULL,
    [created_by]               VARCHAR (100)   NULL,
    [createddatetime]          DATETIME        NULL,
    [createddatetimeutc]       DATETIME        NULL,
    [updated_by]               VARCHAR (100)   NULL,
    [updateddatetime]          DATETIME        NULL,
    [updateddatetimeutc]       DATETIME        NULL,
    CONSTRAINT [pk_tblusertransaction_transaction_id] PRIMARY KEY CLUSTERED ([transaction_id] ASC),
    CONSTRAINT [fk_tblusertransaction_transactiontype_lkupmdid] FOREIGN KEY ([transactiontype_lkupmdid]) REFERENCES [dbo].[tbllkuplist] ([lkuplist_mdid])
);
GO

INSERT INTO tbllkupgroupcode
(lkupgroupcode_mdid,lkupgroupcode_mdname,lkupgroupcode_name,lkupgroupcode_code,active_flag,createddatetime,createddatetimeutc,is_editable)
SELECT '44d0e318-7a50-43df-95f9-32932a63ddd1', '@transactiontype','Transaction Type','@transactiontype',1,GETDATE(),GETUTCDATE(),0
GO


INSERT INTO tbllkuplist 
(lkuplist_mdid, lkupgroupcode_mdid, lkuplist_name, lkuplist_code,active_flag,createddatetime,createddatetimeutc)
SELECT '748eff75-0b84-4fe4-b021-ccc605ad7ed9','44d0e318-7a50-43df-95f9-32932a63ddd1','Bonus Rewards','@transactiontype_bonusrewards',1,GETDATE(),GETUTCDATE() UNION ALL
SELECT '8fb8ea38-a8d1-4e0c-b21a-5e6aa40d00e6','44d0e318-7a50-43df-95f9-32932a63ddd1','Shopping Trip','@transactiontype_shoppingtrip',1,GETDATE(),GETUTCDATE() UNION ALL
SELECT 'b3356caa-6685-4ecc-95e0-ae770677bc43','44d0e318-7a50-43df-95f9-32932a63ddd1','Cash Withdraw','@transactiontype_cashwithdraw',1,GETDATE(),GETUTCDATE()
GO

update tblbonusrewards set bonus_amt = 30 where bonusrewards_name = 'Welcome Bonus'
GO
update tblbonusrewards set bonus_amt = 20 where bonusrewards_name = 'Referral Bonus'
GO

CREATE TYPE [dbo].[typ_shoppingtrip_id_list] AS TABLE (
    [shoppingtrip_id] BIGINT NULL);
GO


EXEC sp_rename 'tbl_stg_cashback.cashback','cashback_amt'
GO