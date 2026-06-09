DROP TABLE dbo.tblcolorcode
GO

ALTER TABLE [tblstore] ADD [store_display_order] INT NULL
GO

CREATE TYPE [dbo].[typ_recharge_transaction_status] AS TABLE (
    [recharge_id]          BIGINT        NOT NULL,
    [ext_transaction_id]   VARCHAR (50)  NOT NULL,
    [ext_transaction_desc] VARCHAR (MAX) NOT NULL,
    [ext_status_message]   VARCHAR (60)  NOT NULL);
GO

CREATE TYPE [dbo].[typ_sectionstore_orderby_list] AS TABLE (
    [store_mdid] VARCHAR (100) NULL,
    [order_by]   INT           NULL);
GO

ALTER TABLE dbo.tbloperator ALTER COLUMN operator_value	VARCHAR(60) NOT NULL
GO

ALTER TABLE dbo.tbloperator ADD CONSTRAINT [PK_tbloperator] PRIMARY KEY CLUSTERED ([operator_value] ASC)
GO

DROP TABLE IF EXISTS dbo.tblrechargetransaction
GO

CREATE TABLE [dbo].[tblrechargetransaction] 
(
    [recharge_id]                   BIGINT          IDENTITY (1, 1) NOT NULL,
    [user_guid]                     VARCHAR (100)   NOT NULL,
    [reference_no]                  VARCHAR (60)    NOT NULL,
    [recharge_amt]                  DECIMAL (18, 2) NOT NULL,
    [recharge_mobileno]             VARCHAR (15)    NOT NULL,
    [ext_operator_guid]             VARCHAR (60)    NULL,
    [ext_opr_id]                    VARCHAR (60)    NOT NULL,
    [ext_api_call_status_message]   VARCHAR (60)    NULL,
    [ext_transaction_id]            VARCHAR (60)    NULL,
    [ext_transaction_desc_lkupmdid] VARCHAR (100)   NULL,
    [avail_withdrawal_amount]       DECIMAL (18, 2) NOT NULL,
    [request_withdrawal_amount]     DECIMAL (18, 2) NOT NULL,
    [balance_withdrawal_amount]     DECIMAL (18, 2) NOT NULL,
    [cazhon_balance_amt]            DECIMAL (18, 2) NULL,
    [createddatetime]               DATETIME        NULL,
    [createddatetimeutc]            DATETIME        NULL,
    [updateddatetime]               DATETIME        NULL,
    [updateddatetimeutc]            DATETIME        NULL,
    [timestamp_cnt]                 INT             CONSTRAINT [DF_tblrechargetransaction_timestamp_cnt] DEFAULT ((1)) NOT NULL,
    CONSTRAINT [PK_tblrechargetransaction] PRIMARY KEY CLUSTERED ([recharge_id] ASC),
    CONSTRAINT [fk_tblrechargetransaction_ext_transaction_desc_lkupmdid] FOREIGN KEY ([ext_transaction_desc_lkupmdid]) REFERENCES [dbo].[tbllkuplist] ([lkuplist_mdid]),
    CONSTRAINT [FK_tblrechargetransaction_user_guid] FOREIGN KEY ([user_guid]) REFERENCES [dbo].[tbluser] ([user_guid])
);
GO


ALTER TABLE dbo.tblstoremeta ADD
[topcashbackdeals_orderby]   INT           NULL,
[todayspopulardeals_orderby] INT           NULL,
[foodcategory_orderby]       INT           NULL,
[dailydeals_orderby]         INT           NULL,
[travelcategory_orderby]     INT           NULL,
[dealsoftheweek_orderby]     INT           NULL,
[topstoresearch_orderby]     INT           NULL
GO

ALTER VIEW dbo.vw_merge_user_shoppintrip
AS
SELECT			USR.lifetime_cash_back_amt,
				USR.available_withdrawl_cash_amt,
				USR.referral_amt,
				USR.welcomebonus_amt,
				USR.createddatetime as joined_date,
				USR.user_email_id,USR.phone_number, STR.store_mdname,
STR.store_name, TRP.*
FROM			DBO.tblshoppingtrip TRP
LEFT JOIN 		DBO.tbluser			USR
ON				TRP.user_guid = USR.user_guid
LEFT JOIN		DBO.tblstore STR
ON				TRP.store_mdid	 = STR.store_mdid ;
GO

CREATE VIEW dbo.vw_get_valid_globalpostback
AS
	WITH gbp_status (order_by, gbp_status)
	AS
	(
		SELECT 1,'Pending'		UNION ALL 
		SELECT 2,'Validated'	UNION ALL 
		SELECT 2,'Verified'		UNION ALL 
		SELECT 3,'Inprogress'	UNION ALL 
		SELECT 4,'Payable'		UNION ALL 
		SELECT 5,'Claimed'		UNION ALL 
		SELECT 5,'Approved'		UNION ALL 
		SELECT 5,'Rejected'
	)
	SELECT
		 order_by_rnk, globalpostbackid, transactionid, advertisername, store_mdid, store_mdname, store_name, transactiondate, transactiontime, saleamount, commission, status as globalpostbackstatus
		,subid, source, vendor, createddate_dt, createddate, updateddate, shoppingtripstatus, user_guid, user_email_id
	FROM
	(
		SELECT
			 DENSE_RANK() OVER (PARTITION BY GPB.subid /*, GPB.transactionid*/ ORDER BY STS.order_by DESC, CONVERT(DATE,GPB.createddate) desc) as order_by_rnk
			,GPB.globalpostbackid
			,GPB.transactionid
			,GPB.advertisername
			,STO.store_mdid
			,STO.store_mdname
			,STO.store_name
			,GPB.transactiondate
			,GPB.transactiontime
			,CASE WHEN ISNULL(GPB.saleamount,'') = '' THEN CONVERT(DECIMAL(28,2),0.00) ELSE CONVERT(DECIMAL(28,2), GPB.saleamount) END as saleamount
			,CASE WHEN ISNULL(GPB.commission,'') = '' THEN CONVERT(DECIMAL(28,2),0.00) ELSE CONVERT(DECIMAL(28,2), GPB.commission) END as commission
			,GPB.status
			,GPB.subid
			,GPB.source
			,GPB.vendor
			,GPB.createddate
			,GPB.updateddate
			,CONVERT(DATE,GPB.createddate) as createddate_dt
			,CBS.shoppingtripstatus
			,USR.user_guid
			,USR.user_email_id
		FROM dbo.tblglobalpostback GPB (NOLOCK)
			LEFT JOIN gbp_status STS 
				ON STS.gbp_status = GPB.status
			LEFT JOIN dbo.vw_cashbackstatus CBS
				ON CBS.globalpostbackstatus = GPB.status
				AND CBS.vendorname = GPB.vendor
			LEFT JOIN dbo.tblshoppingtrip SHP (NOLOCK)
				ON SHP.sub_id = GPB.subid
			LEFT JOIN dbo.tblstore STO (NOLOCK)
				ON STO.store_mdid = SHP.store_mdid
			LEFT JOIN dbo.tbluser USR (NOLOCK)
				ON USR.user_guid = SHP.user_guid
		WHERE ISNUMERIC(GPB.commission) <> 0
	)GPB
	WHERE GPB.order_by_rnk = 1
GO

ALTER VIEW dbo.vw_user_transaction_summary
AS
(
	SELECT
		 TXN.user_guid
		,TXN.user_email_id
		,TXN.lifetime_cashback_amt
		,TXN.available_withdrawal_cash_amt
		,TXN.welcomebonus_amt
		,TXN.referral_amt
		,ISNULL(GPB.sales_amt,0) as sales_amt
		,TXN.shoppingtrip_earning_amt
		,TXN.cash_withdrawn_approved_amt
		,TXN.cash_withdrawn_processing_amt
	FROM
	(
		SELECT
			user_guid, user_email_id
			,ISNULL([Welcome Bonus],0) + ISNULL([Refer-a-friend],0) + ISNULL([Shopping Trip],0) 
				+ ISNULL([Giveaway],0) + ISNULL([Gift Card Cashback],0) + ISNULL([Cashback],0) as lifetime_cashback_amt
			,(ISNULL([Welcome Bonus],0) + ISNULL([Refer-a-friend],0) + ISNULL([Shopping Trip],0) + ISNULL([Giveaway],0)) 
				- (ISNULL([Cash Withdraw Approved],0) + ISNULL([Cash Withdraw Processing],0)) as available_withdrawal_cash_amt
			,ISNULL([Welcome Bonus],0) as welcomebonus_amt
			,ISNULL([Refer-a-friend],0) as referral_amt
			,ISNULL([Shopping Trip],0) as shoppingtrip_earning_amt
			,ISNULL([Cash Withdraw Approved],0) as cash_withdrawn_approved_amt
			,ISNULL([Cash Withdraw Processing],0) as cash_withdrawn_processing_amt
		FROM
		(
			SELECT
				TXN.user_guid, USR.user_email_id
				,COALESCE(LKPR.lkuplist_name, LKPW.lkuplist_name, TXNT.lkuplist_name) as transaction_type
				,SUM(TXN.transaction_amt) as transaction_amt
			FROM dbo.tblusertransaction TXN (NOLOCK)
				INNER JOIN dbo.tbluser USR (NOLOCK)
					ON USR.user_guid = TXN.user_guid
				INNER JOIN dbo.tbllkuplist TXNT (NOLOCK)
					ON TXNT.lkuplist_mdid = TXN.transactiontype_lkupmdid --txn type
				LEFT JOIN dbo.tblbonusrewards WEL (NOLOCK)
					ON WEL.bonusrewards_guid = TXN.transaction_reference_id
				LEFT JOIN dbo.tbllkuplist LKPW (NOLOCK)
					ON LKPW.lkuplist_mdid = WEL.rewardtype_lkupmdid --welcome bonus
				LEFT JOIN dbo.tbluserreferral REF (NOLOCK)
					ON REF.referral_guid = TXN.transaction_reference_id
				LEFT JOIN dbo.tblbonusrewards REFB (NOLOCK)
					ON REFB.bonusrewards_guid = REF.bonusrewards_guid --referral bonus
				LEFT JOIN dbo.tbllkuplist LKPR (NOLOCK)
					ON LKPR.lkuplist_mdid = REFB.rewardtype_lkupmdid
			GROUP BY TXN.user_guid, USR.user_email_id, TXNT.lkuplist_name, LKPW.lkuplist_name, LKPR.lkuplist_name
		)A
		OUTER APPLY 
		(
			SELECT 
				SUM(request_withdrawal_amount) as [Cash Withdraw Approved] 
			FROM dbo.tbluserpayment PAY (NOLOCK) 
				INNER JOIN dbo.tbllkuplist LKP (NOLOCK) 
					ON LKP.lkuplist_mdid = PAY.payment_status_lkupid 
					AND LKP.lkuplist_code = '@cashbackstatus_approved' 
			WHERE PAY.user_guid = A.user_guid
		)B
		OUTER APPLY 
		(
			SELECT 
				SUM(request_withdrawal_amount) as [Cash Withdraw Processing] 
			FROM dbo.tbluserpayment PAY (NOLOCK) 
				INNER JOIN dbo.tbllkuplist LKP (NOLOCK) 
					ON LKP.lkuplist_mdid = PAY.payment_status_lkupid 
					AND LKP.lkuplist_code = '@cashbackstatus_processing' 
			WHERE PAY.user_guid = A.user_guid
		)C
		PIVOT
		(
			SUM(transaction_amt) FOR transaction_type IN ([Welcome Bonus],[Refer-a-friend],[Shopping Trip], [Giveaway],[Gift Card Cashback],[Cashback])
		)B
	)TXN
	LEFT JOIN 
	(
		SELECT user_guid, SUM(saleamount)as sales_amt, SUM(commission) as cashback_amt FROM dbo.vw_get_valid_globalpostback WHERE shoppingtripstatus = 'Approved' GROUP BY user_guid
	)GPB
	ON GPB.user_guid = TXN.user_guid
)
GO

/* 
	EXEC sp_get_cashback_cash_deals 'rs_50_cashback_deals,rs_100_cashback_deals,rs_150_cashback_deals,rs_200_cashback_deals,rs_250_cashback_deals,rs_300_cashback_deals' 
*/
ALTER PROC dbo.sp_get_cashback_cash_deals
(
	@cashback_deals_code VARCHAR(200)
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc gets us the list of deals in specific amount range for flash deals display */

	SELECT
		 cashback_deals_code
		,cashback_deals
		,cashback_deals_order
		,cashback_amt
		,sgk_key_id
		,store_mdid
		,store_mdname
		,store_name
		,base_url
		,image_url
		,logo_large_name
		,logo_medium_name
		,logo_small_name
		,storetype_mdid
		,storetype_mdname
		,store_type_lkupmdid
		,storetype
		,storetype_image_url
		,storetype_image_name
		,storetype_icon_url
		,storetype_icon_name
		,affiliate_url
	FROM dbo.vw_store_cashback_cash_deals
	WHERE cashback_deals_code IN ( SELECT TRIM(Data) FROM dbo.Split (@cashback_deals_code,','))
	ORDER BY cashback_deals_code

SET NOCOUNT OFF

END
GO

/* EXEC dbo.sp_get_cashback_percentage_deals 'upto_10_per' */
ALTER PROC dbo.sp_get_cashback_percentage_deals
(
	@percentage_deals_code VARCHAR(200)
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc gets us the list of deals in specific percentage range for flash deals display */

	SELECT
		 cashback_deals_code
		,cashback_deals
		,cashback_deals_order
		,cashback_amt
		,sgk_key_id
		,store_mdid
		,store_mdname
		,store_name
		,base_url
		,image_url
		,logo_large_name
		,logo_medium_name
		,logo_small_name
		,storetype_mdid
		,storetype_mdname
		,store_type_lkupmdid
		,storetype
		,storetype_image_url
		,storetype_image_name
		,storetype_icon_url
		,storetype_icon_name
		,affiliate_url
		,store_max_cash_back_desc
	FROM dbo.vw_store_cashback_percentage_deals
	WHERE cashback_deals_code IN ( SELECT TRIM(Data) FROM dbo.Split (@percentage_deals_code,','))
	ORDER BY cashback_deals_code

SET NOCOUNT OFF

END
GO

ALTER PROC dbo.sp_get_festivals
AS
BEGIN

SET NOCOUNT ON

	/*
	SELECT 
		 season_guid AS festival_id
		,season_name AS festival_name
		,CASE WHEN ROW_NUMBER() OVER (ORDER BY season_date) = 1 THEN 'Y' ELSE 'N' END AS default_festival
		,season_date
		,season_location AS festival_location
	FROM dbo.tblfestival (NOLOCK)
	WHERE season_date >= CONVERT(DATE,GETDATE())
	ORDER BY season_date
	*/

	SELECT 
		 LST.lkuplist_mdid AS festival_id
		,LST.lkuplist_display_name AS festival_name
		,CASE WHEN ROW_NUMBER() OVER (ORDER BY LST.start_date, LST.end_date, LST.createddatetime) = 1 THEN 'Y' ELSE 'N' END AS default_festival
		,LST.start_date 
		,LST.end_date
	FROM dbo.tbllkuplist LST (NOLOCK)
		INNER JOIN dbo.tbllkupgroupcode GRP (NOLOCK)
			ON GRP.lkupgroupcode_mdid = LST.lkupgroupcode_mdid
			AND GRP.lkupgroupcode_code = '@campaigncondition'
			AND LST.lkuplist_name LIKE '%FESTIVAL%'
			AND CONVERT(DATE,GETDATE()) BETWEEN LST.start_date AND LST.end_date
			AND LST.active_flag = 1

SET NOCOUNT OFF

END
GO

--sp_get_globalpostback_shoppingtrip_cashback_mismatch '3324620476'
ALTER PROC dbo.sp_get_globalpostback_shoppingtrip_cashback_mismatch
(
	 @subid	VARCHAR(50) = NULL
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	SELECT @subid = CASE WHEN ISNULL(@subid,'') = '' THEN NULL ELSE @subid END

	IF @debug = 1
	BEGIN
		SELECT
			'@debug' '@debug',
			GPB.subid, COUNT(1) as rec_cnt, SUM(CONVERT(DECIMAL(28,2),GPB.commission)) as cashback_amt
		FROM dbo.vw_get_valid_globalpostback GPB
		WHERE GPB.subid = ISNULL(@subid,GPB.subid)
		GROUP BY GPB.subid
		HAVING SUM(CONVERT(DECIMAL(28,2),GPB.commission)) <> 0
		ORDER BY 3 DESC
	END

	SELECT
		 gpb.subid as gpb_subid
		,gpb.rec_cnt as gpb_rec_cnt
		,gpb.cashback_amt as gpb_cashback_amt
		,shp.shoppingtrip_id st_shoppingtrip_id
		,sto.store_name as st_store_name
		,shp.cashback_amt as st_cashback_amt
		,lkp.lkuplist_name as st_shoppingtripstatus
		,shp.createddatetime as st_createddatetime
		,shp.status_updated_by as st_status_updated_by
		,usr.user_email_id as usr_user_email_id
	FROM
	(
		SELECT
			GPB.subid, COUNT(1) as rec_cnt, SUM(GPB.commission) as cashback_amt
		FROM dbo.vw_get_valid_globalpostback GPB
		WHERE GPB.subid = ISNULL(@subid,GPB.subid)
		GROUP BY GPB.subid
		HAVING SUM(GPB.commission) <> 0
	)gpb
	INNER JOIN dbo.tblshoppingtrip shp (NOLOCK)
		ON shp.sub_id = gpb.subid
	INNER JOIN dbo.tbllkuplist lkp (NOLOCK)
		ON lkp.lkuplist_mdid = shp.shoppingtripstatus_lkupmdid
		AND lkp.lkuplist_name <> 'No Cash Back'
	INNER JOIN dbo.tblstore sto (NOLOCK)
		ON sto.store_mdid = shp.store_mdid
	INNER JOIN dbo.tbluser usr (NOLOCK)
		ON usr.user_guid = shp.user_guid
		AND usr.user_email_id <> 'dummy@cazhon.com'
	WHERE 1 = 1 
	AND shp.status_updated_by <> 'ADMIN'
	AND sto.store_name NOT IN ( 'Tata Neu' )
	AND gpb.cashback_amt <> ISNULL(shp.cashback_amt,0)
	ORDER BY shp.shoppingtrip_id desc

SET NOCOUNT OFF

END
GO

ALTER PROC dbo.sp_get_search_topstores
AS
BEGIN

SET NOCOUNT ON

	/* this proc display TOP 3 STORES underneath the SERACH BOX */

	SELECT
		 STO.store_mdid, STO.store_name, STO.store_mdname, STO.image_url, STO.image_name, STO.storetype, STO.cash_back_desc, STO.total_offers, STO.color_code
		--,STO.topstoresearch_orderby as order_by
	FROM 
	(
		SELECT 
			 DISTINCT
			 STO.store_mdid
			,STO.store_name
			,STO.store_mdname
			,STO.image_url as image_url
			,STO.logo_medium_name as image_name
			,STO.storetype
			,CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back' ELSE STO.store_max_cash_back_desc END as cash_back_desc
			,CONCAT(STO.store_total_active_campaign, ' Offers') as total_offers
			,COL.color_code
			,COL.topstoresearch_orderby
			,CASE WHEN COL.topstoresearch_orderby IS NULL THEN 0 ELSE 1 END is_order_by_available
		FROM dbo.vw_store_category_offer_info STO
			LEFT JOIN (SELECT DISTINCT store_mdid, color_code, topstoresearch_orderby FROM dbo.tblstoremeta (NOLOCK)) COL ON COL.store_mdid = STO.store_mdid
		WHERE STO.store_unique_row = 1
		AND	STO.campaign_active_flag = 1
		AND STO.store_mdname IN ('amazonindia', 'boat','flipkart','freshtohome','lakme','licious','mamaearth','meesho','myntra','wow')
	) STO 
	
	ORDER BY STO.is_order_by_available DESC, STO.topstoresearch_orderby

SET NOCOUNT OFF  
  
END
GO


/*
	--SELECT * FROM vw_store_category_offer_info where store_offer_unique_row = 1
	--SELECT * FROM vw_store_category_offer_info where store_campaign_unique_row = 1 and store_mdname = 'amazonindia'
	EXEC dbo.sp_get_store @store_mdid = '0x83FF7FA9E72AFE5C4B49ACC94354147E',@dealtype_guid = 'FE713510-EE52-4B31-BF88-8A5B47F57B1A',@dealtype = 'offer',@user_guid = ''
	
	EXEC dbo.sp_get_store @store_mdid = '0x8AE279C0CF469EA2294751131577F5CD',@dealtype_guid = '85aec001-9f52-46df-9f85-88a2d6e6b3eb',@dealtype = 'campaign',@user_guid = ''
	EXEC dbo.sp_get_store @store_mdid = '0x8AE279C0CF469EA2294751131577F5CD',@dealtype_guid = '85aec001-9f52-46df-9f85-88a2d6e6b3eb',@dealtype = 'campaign',@user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'
GO
*/
ALTER PROCEDURE dbo.sp_get_store
(
	 @store_mdid VARCHAR(100)
	,@dealtype_guid VARCHAR(100) -- this could be either offer or campaign
    ,@dealtype VARCHAR(10) --value should be campaign or offer
	,@user_guid VARCHAR(100) = NULL
)
AS
BEGIN

SET NOCOUNT ON

	IF @dealtype = 'campaign'
	BEGIN
		SELECT
			 CAP.store_mdid	AS store_mdid
			,CAP.storecampaign_guid	AS dealtype_guid
			,CAP.store_name	AS store_name
			,CAP.store_mdname AS store_mdname
			,CAP.image_url AS image_url
			,CAP.logo_small_name AS image_name
			,CAP.campaign_max_cash_cashback AS cash_back_desc
			--,CAP.affiliate_url AS affiliate_url
			,CASE 
				WHEN CAP.store_mdname = 'amazonindia' AND ISNULL(@user_guid,'') <> '' 
				THEN REPLACE(CAP.affiliate_url,'tag=cazhon07-21',CONCAT('tag=',@user_guid))
				ELSE CAP.affiliate_url
			 END AS affiliate_url
		FROM dbo.vw_store_category_offer_info CAP
		WHERE CAP.store_mdid = @store_mdid
		AND	CAP.storecampaign_guid = @dealtype_guid
		AND	CAP.store_campaign_unique_row = 1
	END
	ELSE
	BEGIN
		SELECT	
			 CAP.store_mdid	AS store_mdid
			,CAP.storeoffer_guid AS dealtype_guid
			,CAP.store_name	AS store_name
			,CAP.store_mdname AS store_mdname
			,CAP.image_url AS image_url
			,CAP.logo_small_name AS image_name
			,COALESCE(CAP.store_offer_max_cash_back_desc ,CAP.store_max_cash_back_desc)	AS cash_back_desc
			,COALESCE(CAP.offer_affiliate_url,CAP.affiliate_url) AS affiliate_url
		FROM dbo.vw_store_category_offer_info CAP
		WHERE CAP.store_mdid = @store_mdid
		AND CAP.storeoffer_guid = @dealtype_guid
		AND	CAP.store_offer_unique_row = 1
	END 

SET NOCOUNT OFF
 
END
GO

--exec dbo.sp_get_store_offer '0xDE5B499FB4CA0AD1656BD410F189818C'
ALTER PROC dbo.sp_get_store_offer
(
	@store_mdid VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON
	
	/* this proc helps to get the list of active offers based on store */

	DROP TABLE IF EXISTS #t_tmp_store_offer

	SELECT
		 store_mdid as store_mdid
		,store_mdname as store_mdname
		,store_name as store_name
		,COALESCE(offer_image_url, offer_image_url, image_url) as image_url
		,COALESCE(offer_banner_2, offer_banner_1, logo_small_name) as image_name
		,storetype_mdid
		,storetype_mdname
		,store_type_lkupmdid
		,storetype
		,storecampaign_guid
		,category
		,CASE WHEN store_max_cash_back_desc IS NULL THEN 'No Cash Back' ELSE store_max_cash_back_desc END as cash_back_desc
		,storeoffer_guid
		,CONCAT(offer_title , ' + ' , COALESCE(store_offer_max_cash_back_desc, store_max_cash_back_desc)) as offer_title
		,CONVERT(VARCHAR(10),offer_start_date,105) as offer_start_date
		,CONVERT(VARCHAR(10),offer_end_date,105) as offer_end_date
		,offer_coupon_code
	INTO #t_tmp_store_offer 
	FROM dbo.vw_store_category_offer_info (NOLOCK)
	WHERE active_flag = 1
	AND campaign_active_flag = 1 
	AND	store_campaign_unique_row = 1
	AND store_mdid = @store_mdid
	
	/*
	SELECT 
		 store_mdid, store_mdname, store_name, image_url, image_name, storetype_mdid, storetype_mdname, store_type_lkupmdid, storetype
		,storecampaign_guid, category, cash_back_desc, storeoffer_guid, offer_title, offer_start_date, offer_end_date, offer_coupon_code
	FROM #t_tmp_store_offer
	+ ']}'*/

	SELECT
		DISTINCT
		STO.store_mdid
		,STO.store_mdname
		,STO.store_name,
		+ CONCAT('{"store_mdid":"',STO.store_mdid,'","store_name":"',STO.store_name,'","store_description":"',STO.store_name,'","Store_Details":'
		,( SELECT storecampaign_guid, image_url, image_name, storetype, offer_title,cash_back_desc FROM #t_tmp_store_offer TMP WHERE TMP.store_mdid = STO.store_mdid FOR JSON PATH)
		,'}')  as store_json
	FROM #t_tmp_store_offer STO

SET NOCOUNT OFF

END
GO

ALTER PROCEDURE dbo.sp_get_storebysegmenttype
AS
BEGIN

SET NOCOUNT ON

	/* this procs helps to display the differnet segment data in Home page */

	SELECT
		 design_type, segment_type, category_type, category_desc, store_mdid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_offers, color_code
	FROM
	(
		SELECT
			 'design-1' as design_type
			,'foodcategory' as segment_type
			,'Food Category' as  category_type
			,'Get the best offers on food, groceries and kitchen needs on big brands.' as category_desc
			,STO.store_mdid as store_mdid
			,STO.store_name as store_name
			,STO.store_mdname as store_mdname
			,STO.campaign_image_url as image_url
			,STO.campaign_banner_1 as image_name
			,STO.storetype as store_type
			,CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back' ELSE STO.store_max_cash_back_desc END as cash_back_desc
			,CONCAT(STO.store_total_active_campaign, ' Offers') as total_offers
			,NULL as color_code
			,COL.foodcategory_orderby as order_by
			,CASE WHEN COL.foodcategory_orderby IS NULL THEN 0 ELSE 1 END is_order_by_available
		FROM dbo.vw_store_category_offer_info STO
			LEFT JOIN (SELECT DISTINCT store_mdid, color_code, foodcategory_orderby FROM dbo.tblstoremeta (NOLOCK)) COL ON COL.store_mdid = STO.store_mdid
		WHERE STO.store_store_type_unique_row = 1
		AND STO.campaign_banner_1 IS NOT NULL
		AND STO.storetype = 'Food'

		UNION ALL

		SELECT
			 'design-2' as design_type
			,'travelcategory' as segment_type
			,'Travel Category' as category_type
			,'Get offers and cashback on flight and hotel bookings with renowned travel sites.' as category_desc
			,STO.store_mdid as store_mdid
			,STO.store_name as store_name
			,STO.store_mdname as store_mdname
			,STO.campaign_image_url as image_url
			,STO.campaign_banner_1 as image_name
			,STO.storetype as store_type
			,CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back' ELSE STO.store_max_cash_back_desc END as cash_back_desc
			,CONCAT(STO.store_total_active_campaign, ' Offers') as total_offers
			,NULL as color_code
			,COL.travelcategory_orderby
			,CASE WHEN COL.travelcategory_orderby IS NULL THEN 0 ELSE 1 END is_order_by_available
		FROM dbo.vw_store_category_offer_info STO
			LEFT JOIN (SELECT DISTINCT store_mdid, color_code, travelcategory_orderby FROM dbo.tblstoremeta (NOLOCK)) COL ON COL.store_mdid = STO.store_mdid
		WHERE STO.store_store_type_unique_row = 1
		AND STO.campaign_banner_1 IS NOT NULL
		AND STO.storetype = 'Travel'
  
		UNION ALL
  
		SELECT
			 TOP 12
			 'design-3' as design_type
			,'dailydeals' as segment_type
			,'Daily deals' as category_type
			,'Check out the daily deals to get amazing discounts & cashbacks.' as category_desc
			,STO.store_mdid as store_mdid
			,STO.store_name as store_name
			,STO.store_mdname as store_mdname
			,STO.image_url as image_url
			,STO.logo_small_name as image_name
			,STO.storetype as store_type
			,CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back' ELSE STO.store_max_cash_back_desc END as cash_back_desc
			,CONCAT(STO.store_total_active_campaign, ' Offers') as total_offers
			,NULL as color_code
			,COL.dailydeals_orderby
			,CASE WHEN COL.dailydeals_orderby IS NULL THEN 0 ELSE 1 END is_order_by_available
		FROM dbo.vw_store_category_offer_info STO
			LEFT JOIN (SELECT DISTINCT store_mdid, color_code, dailydeals_orderby FROM dbo.tblstoremeta (NOLOCK)) COL ON COL.store_mdid = STO.store_mdid
		WHERE STO.store_unique_row = 1
		AND STO.campaign_active_flag = 1
		AND STO.store_mdname IN 
		(
			SELECT DISTINCT lkuplist_name FROM dbo.tbllkuplist LKP (NOLOCK) JOIN dbo.tbllkupgroupcode LGC (NOLOCK) ON LKP.lkupgroupcode_mdid = LGC.lkupgroupcode_mdid
			WHERE LGC.lkupgroupcode_code = '@dailydeals' AND LKP.active_flag = 1
		)
   
		UNION ALL
  
		SELECT
			 TOP 12
			 'design-4' as design_type
			,'dealsoftheweek' as segment_type
			,'Deals of the week' as category_type
			,'Grab the exciting coupons and cashback from the best deals of this week.' as category_desc
			,STO.store_mdid as store_mdid
			,STO.store_name as store_name
			,STO.store_mdname as store_mdname
			,STO.image_url as image_url
			,STO.logo_medium_name as image_name
			,STO.storetype as store_type
			,CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back' ELSE STO.store_max_cash_back_desc END as cash_back_desc
			,CONCAT(STO.store_total_active_campaign, ' Offers') as total_offers
			,COL.color_code
			,COL.dealsoftheweek_orderby
			,CASE WHEN COL.dealsoftheweek_orderby IS NULL THEN 0 ELSE 1 END is_order_by_available
		FROM dbo.vw_store_category_offer_info STO
			LEFT JOIN (SELECT DISTINCT store_mdid, color_code, dealsoftheweek_orderby FROM dbo.tblstoremeta (NOLOCK)) COL ON COL.store_mdid = STO.store_mdid
		WHERE STO.store_unique_row = 1
		AND	STO.campaign_active_flag = 1
		AND	STO.store_mdname IN
		(
			SELECT DISTINCT lkuplist_name FROM dbo.tbllkuplist LKP (NOLOCK) JOIN dbo.tbllkupgroupcode LGC (NOLOCK) ON LKP.lkupgroupcode_mdid = LGC.lkupgroupcode_mdid
			WHERE LGC.lkupgroupcode_code = '@dealsoftheweek' AND LKP.active_flag = 1
		)
	)STO
	ORDER BY STO.design_type, STO.is_order_by_available DESC, STO.order_by

SET NOCOUNT OFF
    
END
GO

ALTER PROCEDURE dbo.sp_get_todayspopulardeals
(
	@top_records INT = 6
)
AS
BEGIN

SET NOCOUNT ON
	
	SELECT
		 store_mdid, storecampaign_guid, store_name, store_mdname, storeoffer_guid, dealtype_guid, dealtype, offer_title
		,cash_back_desc, offer_end_date, offer_coupon_code, image_url, image_name, banner_small_name
	FROM
	(
		SELECT
			 ROW_NUMBER() OVER (ORDER BY offer_end_date) as row_no
			,STO.store_mdid as store_mdid
			,STO.store_mdid as storecampaign_guid
			,STO.store_name as store_name
			,STO.store_mdname as store_mdname
			,STO.storeoffer_guid as	storeoffer_guid
			,STO.storeoffer_guid as dealtype_guid
			,'offer' as dealtype
			,CONCAT(STO.offer_title , ' + ' , COALESCE(STO.store_offer_max_cash_back_desc, STO.store_max_cash_back_desc)) as offer_title
			,store_max_cash_back_desc as cash_back_desc
			,CONVERT(VARCHAR(10),STO.offer_end_date,105) as	offer_end_date
			,STO.offer_coupon_code as offer_coupon_code
			,COALESCE(STO.offer_image_url, STO.offer_image_url, STO.image_url) as image_url
			,COALESCE(STO.offer_banner_2,STO.offer_banner_1, STO.logo_small_name) as image_name
			,STO.logo_large_name as banner_small_name
			,COL.todayspopulardeals_orderby
			,CASE WHEN COL.todayspopulardeals_orderby IS NULL THEN 0 ELSE 1 END is_order_by_available

		FROM dbo.vw_store_category_offer_info STO
			LEFT JOIN (SELECT DISTINCT store_mdid, color_code, todayspopulardeals_orderby FROM dbo.tblstoremeta (NOLOCK)) COL ON COL.store_mdid = STO.store_mdid
		WHERE store_offer_unique_row = 1
		AND ISNULL(COALESCE(STO.offer_banner_2,STO.offer_banner_1),'') <> ''
	)STO
	WHERE STO.row_no <= @top_records
	ORDER BY STO.is_order_by_available DESC, STO.todayspopulardeals_orderby

SET NOCOUNT OFF

END
GO

ALTER PROCEDURE dbo.sp_get_topcashbackdeals
AS
BEGIN

SET NOCOUNT ON

	SELECT
		store_mdid, storecampaign_guid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_coupons, total_offers
	FROM
	(
		SELECT  
			 STO.store_mdid	as store_mdid
			,STO.store_mdid	as storecampaign_guid
			,STO.store_name	as store_name
			,STO.store_mdname as store_mdname
			,STO.image_url as image_url
			,STO.logo_small_name as image_name
			,STO.storetype as store_type
			,CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS cash_back_desc
			,STO.store_max_cash_back_desc as total_coupons
			,CONCAT(STO.store_total_active_campaign, ' Offers')	AS total_offers
			,COL.topcashbackdeals_orderby
			,CASE WHEN COL.topcashbackdeals_orderby IS NULL THEN 0 ELSE 1 END is_order_by_available
		FROM dbo.vw_store_category_offer_info STO
			LEFT JOIN (SELECT DISTINCT store_mdid, color_code, topcashbackdeals_orderby FROM dbo.tblstoremeta (NOLOCK)) COL ON COL.store_mdid = STO.store_mdid
		WHERE STO.store_unique_row = 1
		AND STO.store_mdname IN (SELECT DISTINCT lkuplist_name FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code LIKE '@topcashbackdeals%' AND active_flag = 1)
	)STO
	ORDER BY STO.is_order_by_available DESC, STO.topcashbackdeals_orderby

		 		
	--		SELECT  store_mdid				,
	--				storecampaign_guid		,
	--				store_name				,
	--				store_mdname			,
	--				image_url				,
	--				image_name				,	
	--				store_type				,
	--				cash_back_desc			,
	--				total_coupons			,
	--				total_offers
	--		FROM 
	--		(
	--			SELECT  TOP 7
	--					STO.store_mdid					AS 	store_mdid				,
	--					STO.store_mdid					AS 	storecampaign_guid		,
	--					STO.store_name					AS	store_name				,
	--					STO.store_mdname				AS	store_mdname			,
	--					STO.image_url					AS	image_url				,
	--					STO.logo_small_name				AS	image_name				,	
	--					STO.storetype					AS	store_type				,
	--					CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
	--					STO.store_max_cash_back_desc  AS total_coupons	,
	--					CONCAT(STO.store_total_active_campaign, ' Offers')	AS total_offers
	--			FROM	dbo.vw_store_category_offer_info STO
	--			WHERE	STO.store_unique_row		= 1
	----			AND		STO.is_top_brand			= 1
	--			AND		STO.campaign_active_flag	= 1
	--			AND		campaign_max_cash_cashback_sorted IS NOT NULL
	--			ORDER BY campaign_max_cash_cashback_sorted ASC ---- Cashback in Percentage here
	--		) A

	--		UNION

	--		SELECT  store_mdid				,
	--				storecampaign_guid		,
	--				store_name				,
	--				store_mdname			,
	--				image_url				,
	--				image_name				,	
	--				store_type				,
	--				cash_back_desc			,
	--				total_coupons			,
	--				total_offers
	--		FROM 
	--		(
	--			SELECT  TOP 7
	--					STO.store_mdid					AS 	store_mdid				,
	--					STO.store_mdid					AS 	storecampaign_guid		,
	--					STO.store_name					AS	store_name				,
	--					STO.store_mdname				AS	store_mdname			,
	--					STO.image_url					AS	image_url				,
	--					STO.logo_small_name				AS	image_name				,	
	--					STO.storetype					AS	store_type				,
	--					CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
	--					STO.store_max_cash_back_desc  AS total_coupons	,
	--					CONCAT(STO.store_total_active_campaign, ' Offers')	AS total_offers
	--			FROM	dbo.vw_store_category_offer_info STO
	--			WHERE	STO.store_unique_row		= 1
	----			AND		STO.is_top_brand			= 1
	--			AND		STO.campaign_active_flag	= 1
	--			AND		campaign_max_percent_cashback_sorted IS NOT NULL
	--			ORDER BY campaign_max_percent_cashback_sorted ASC ---- Cashback in cash here
	--		) B

SET NOCOUNT OFF
END
GO

/*
	EXEC dbo.sp_get_user_cashback_amt 'B1C39037-0DC3-4B34-8F9B-A6946C227217'
	EXEC dbo.sp_get_user_cashback_amt '02A16ACC-2379-4820-8A01-5E62066914B7'
*/
ALTER PROC dbo.sp_get_user_cashback_amt
(
	@user_guid VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	SELECT
		 DISTINCT
		 USR.user_guid
		,USR.user_email_id
		,ISNULL(USR.lifetime_cash_back_amt,0) AS lifetime_cash_back_amt
		,ISNULL(USR.available_withdrawl_cash_amt,0) AS available_withdrawl_cash_amt
		,ISNULL(SHP.pending_cashback_amt,0) as pending_cashback_amt
		,CASE WHEN ISNULL(phone_number,'') = '' THEN 'NO' ELSE 'YES' END as mobile_number_available
		,CASE WHEN ISNULL(approved_cashback_amt,0) = 0 THEN 'NO' ELSE 'YES' END as first_purchase_completed
	FROM dbo.tbluser USR (NOLOCK)
		LEFT JOIN 
		(
			SELECT
				SHP.user_guid, SUM(cashback_amt) as pending_cashback_amt
			FROM dbo.tblshoppingtrip SHP (NOLOCK) 
				INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
					ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
					AND LKP.lkuplist_code = '@shoppingtripstatus_pending'
			WHERE SHP.user_guid = @user_guid
			GROUP BY SHP.user_guid
		)SHP
		ON SHP.user_guid = USR.user_guid
		LEFT JOIN 
		(
			SELECT
				SHP.user_guid, SUM(cashback_amt) as approved_cashback_amt
			FROM dbo.tblshoppingtrip SHP (NOLOCK) 
				INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
					ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
					AND LKP.lkuplist_code = '@shoppingtripstatus_approved'
			WHERE SHP.user_guid = @user_guid
			GROUP BY SHP.user_guid
		)APR
		ON APR.user_guid = USR.user_guid
	WHERE USR.user_guid = @user_guid

SET NOCOUNT OFF

END
GO

/*
	EXEC dbo.sp_get_user_cashback_amt 'B1C39037-0DC3-4B34-8F9B-A6946C227217'
	EXEC dbo.sp_get_user_cashback_amt '02A16ACC-2379-4820-8A01-5E62066914B7'
*/
CREATE PROC dbo.sp_get_user_cashback_amt
(
	@user_guid VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	SELECT
		 DISTINCT
		 USR.user_guid
		,USR.user_email_id
		,ISNULL(USR.lifetime_cash_back_amt,0) AS lifetime_cash_back_amt
		,ISNULL(USR.available_withdrawl_cash_amt,0) AS available_withdrawl_cash_amt
		,ISNULL(SHP.pending_cashback_amt,0) as pending_cashback_amt
		,CASE WHEN ISNULL(phone_number,'') = '' THEN 'NO' ELSE 'YES' END as mobile_number_available
		,CASE WHEN ISNULL(approved_cashback_amt,0) = 0 THEN 'NO' ELSE 'YES' END as first_purchase_completed
	FROM dbo.tbluser USR (NOLOCK)
		LEFT JOIN 
		(
			SELECT
				SHP.user_guid, SUM(cashback_amt) as pending_cashback_amt
			FROM dbo.tblshoppingtrip SHP (NOLOCK) 
				INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
					ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
					AND LKP.lkuplist_code = '@shoppingtripstatus_pending'
			WHERE SHP.user_guid = @user_guid
			GROUP BY SHP.user_guid
		)SHP
		ON SHP.user_guid = USR.user_guid
		LEFT JOIN 
		(
			SELECT
				SHP.user_guid, SUM(cashback_amt) as approved_cashback_amt
			FROM dbo.tblshoppingtrip SHP (NOLOCK) 
				INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
					ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
					AND LKP.lkuplist_code = '@shoppingtripstatus_approved'
			WHERE SHP.user_guid = @user_guid
			GROUP BY SHP.user_guid
		)APR
		ON APR.user_guid = USR.user_guid
	WHERE USR.user_guid = @user_guid

SET NOCOUNT OFF

END
GO

/*
	EXEC dbo.sp_get_user_myearnings'E5CE75F4-1449-4960-A6E8-89509C839189'
	SELECT * FROM dbo.tbluser WHERE user_email_id LIKE '%sakthi%'
*/
ALTER PROC dbo.sp_get_user_myearnings
(
	@user_guid VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used to display the Pending & Approved shopping trips, Welcome Bonus in User > My Account > My Earnings */

	/* shopping trips */
	;WITH data_set AS
	(
		SELECT
			 USR.user_email_id
			,STO.store_name as store_name
			--,STO.image_url
			--,STO.logo_small_name as image_name
			,'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/other/' as image_url
			,'myearnings_inr.png' as image_name
			,ISNULL(SHP.cashback_amt,0.00) as cashback_amt
			,ISNULL(LKP.lkuplist_name , 'Pending') as [status]
			,'Purchased On' as display_txt1
			,dbo.udf_get_displayformat_date(SHP.createddatetime) as display_value1
			,CASE 
				WHEN ISNULL(LKP.lkuplist_name , 'Pending') = 'Approved'
				THEN 'Earned On'
				ELSE 'Expected By'
			 END as display_txt2
			,CASE 
				WHEN ISNULL(LKP.lkuplist_name , 'Pending') = 'Approved'
				THEN dbo.udf_get_displayformat_date(ISNULL(SHP.updateddatetime,DATEADD(DD,2,SHP.createddatetime)))
				ELSE dbo.udf_get_displayformat_date(DATEADD(DD,5,GETDATE())) 
			END as display_value2
			,CASE 
				WHEN ISNULL(LKP.lkuplist_name , 'Pending') = 'Approved'
				THEN ISNULL(CONVERT(DATE,SHP.updateddatetime),DATEADD(DD,2,SHP.createddatetime))
				ELSE CONVERT(DATE,DATEADD(DD,5,GETDATE()))
			END as data_dt
		FROM dbo.tblshoppingtrip SHP (NOLOCK)
			INNER JOIN dbo.tbluser USR (NOLOCK)
				ON USR.user_guid = SHP.user_guid
				AND USR.activeflag = 1
			INNER JOIN dbo.tblusertransaction TXN (NOLOCK)
				ON TXN.user_guid = USR.user_guid
			INNER JOIN dbo.tblstore STO (NOLOCK)
				ON STO.store_mdid = SHP.store_mdid
			INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
				ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
				AND LKP.lkuplist_code IN ('@shoppingtripstatus_pending','@shoppingtripstatus_approved')
		WHERE USR.user_guid = @user_guid
	
		UNION ALL

		/* welcome bonus */
		SELECT
			 USR.user_email_id
			,BON.bonusrewards_name as store_name
			,'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/other/' as image_url
			--,'CazhOn.png' as image_name
			,'myearnings_welcome.png' as image_name
			,USR.welcomebonus_amt as cashback_amt
			,'Approved' as status
			,NULL as display_txt1
			,NULL as display_value1
			,'Earned On' as display_txt2
			,dbo.udf_get_displayformat_date(USR.createddatetime) as display_value2
			,CONVERT(DATE,USR.createddatetime) as data_dt
		FROM dbo.tbluser USR (NOLOCK) 
			INNER JOIN dbo.tblusertransaction TXN (NOLOCK)
				ON TXN.user_guid = USR.user_guid
			INNER JOIN dbo.tblbonusrewards BON (NOLOCK)
				ON BON.bonusrewards_guid = USR.welcomebonus_guid
		WHERE USR.user_guid = @user_guid
		
		UNION ALL

		/* refer-a-friend bonus */
		SELECT
			 USR.user_email_id
			,'Referral Bonus' as store_name
			,'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/other/' as image_url
			--,'ReferralBonus.png' as image_name
			,'myearnings_referral.png' as image_name
			,REF.referral_amt as cashback_amt
			,CASE WHEN REF.is_purchase_completed = 1 THEN 'Approved' ELSE 'Pending' END as status
			,NULL as display_txt1
			,NULL as display_value1
			,CASE WHEN REF.is_purchase_completed = 1 THEN 'Earned On' ELSE 'Expected By' END as display_txt2
			,CASE 
				WHEN REF.is_purchase_completed = 1 
				THEN dbo.udf_get_displayformat_date(REF.updateddatetime) 
				ELSE dbo.udf_get_displayformat_date(DATEADD(DD,5,GETDATE()))
			 END as display_value2
			 ,CASE 
				WHEN REF.is_purchase_completed = 1 
				THEN CONVERT(DATE,REF.updateddatetime)
				ELSE CONVERT(DATE,DATEADD(DD,5,GETDATE()))
			 END as data_dt
		FROM dbo.tbluser USR (NOLOCK)
			INNER JOIN dbo.tblusertransaction TXN (NOLOCK)
				ON TXN.user_guid = USR.user_guid
			INNER JOIN dbo.tbluserreferral REF (NOLOCK)
				ON REF.referred_by_user_guid = USR.user_guid
				AND REF.active_flag = 1
		WHERE USR.user_guid = @user_guid

		UNION ALL

		/* Adhoc Cashback, Giveaway, Giftcard */

		SELECT
			 USR.user_email_id
			,CONCAT(RWD.bonusrewards_name, CASE WHEN ISNULL(TXN.coupon_code,'') = '' THEN '' ELSE ' - ' + TXN.coupon_code END)  as store_name
			,'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/other/' as image_url
			,'myearnings_welcome.png' as image_name
			,TXN.transaction_amt as cashback_amt
			,'Approved' as status
			,NULL as display_txt1
			,NULL as display_value1
			,'Earned On' as display_txt2
			,dbo.udf_get_displayformat_date(TXN.createddatetime)  as display_value2
			,TXN.createddatetime as data_dt
		FROM dbo.tblusertransaction TXN (NOLOCK)
			INNER JOIN dbo.tbllkuplist TYP (NOLOCK)
				ON TYP.lkuplist_mdid = TXN.transactiontype_lkupmdid
				AND TYP.lkuplist_code = '@transactiontype_bonusrewards'
			INNER JOIN dbo.tblbonusrewards RWD (NOLOCK)
				ON RWD.bonusrewards_guid = TXN.transaction_reference_id
			INNER JOIN dbo.tbllkuplist BON (NOLOCK)
				ON BON.lkuplist_mdid = RWD.rewardtype_lkupmdid
				AND BON.lkuplist_code IN ('@rewardtypes_giftcardcashback','@rewardtypes_cashback','@rewardtypes_giveaway')
			INNER JOIN dbo.tbluser USR (NOLOCK)
				ON USR.user_guid = TXN.user_guid
		WHERE TXN.user_guid = @user_guid
	)
	SELECT
		 TOP 30
		 user_email_id
		,store_name
		,image_url
		,image_name
		,cashback_amt
		,status
		,display_txt1
		,display_value1
		,display_txt2
		,display_value2
	FROM
	(
		SELECT
			ROW_NUMBER() OVER (ORDER BY data_dt DESC) as row_num
			,* 
		FROM data_set
	)A
	ORDER BY row_num

SET NOCOUNT OFF

END
GO

/*
	DECLARE @status INT
	EXEC dbo.sp_save_notification_list
	     @notification_type_mdid = 'c7fa3bfb-bb35-4dbb-abf1-056fbd12b1f4'
		,@notification_title = 'Vikram Movie Giveaway'
		,@notification_description = 'Congrats! You won a giveway. Please contact our Team at contact@cazhon.com'
		,@open_new_tab = 1
		,@redirect_url = 'https://twitter.com/CazhOn/status/1516401209107570690'
		,@image_url = 'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/other/'
		,@image_name = 'myearnings_inr.png'
		,@start_date = '2022-05-17'
		,@end_date = '2022-12-31'
		,@notification_publish_type_mdid = '545598da-9f42-4cec-9cae-3401021ab027e'
		,@status = @status OUTPUT
*/
ALTER PROC dbo.sp_save_notification_list
(
	 @notification_type_mdid VARCHAR(100)
	,@notification_title VARCHAR(200)
	,@notification_description VARCHAR(MAX)
	,@open_new_tab BIT
	,@redirect_url VARCHAR(MAX)
	,@image_url VARCHAR(MAX)
	,@image_name VARCHAR(255)
	,@start_date DATE
	,@end_date DATE
	,@notification_publish_type_mdid VARCHAR(100)
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used to save notification list details in dbo.tblnotificationlist */

	SELECT @status = 1 --success

	BEGIN TRY

		IF @start_date > @end_date
		BEGIN
			RAISERROR('Start Date must be lesser than End Date',16,1)
			RETURN
		END

		IF EXISTS (SELECT 1 FROM dbo.tblnotificationlist LIS (NOLOCK) INNER JOIN dbo.tbllkuplist LKP (NOLOCK) 
						ON LKP.lkuplist_mdid = LIS.notification_type_mdid AND LKP.lkuplist_code LIKE '@notificationtype%'
					WHERE LIS.notification_type_mdid = @notification_type_mdid AND LIS.notification_title = @notification_title 
					AND LIS.active_flag = 1 AND (@start_date BETWEEN LIS.start_date AND LIS.end_date OR @end_date BETWEEN LIS.start_date AND LIS.end_date))
		BEGIN
			RAISERROR('Notification is already available for the same combination',16,1)
			RETURN
		END
		
		IF NOT EXISTS(SELECT 1 FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code = '@notificationpublishtype_allusers' AND lkuplist_mdid = @notification_publish_type_mdid)
		BEGIN
			RAISERROR('Notification Publish Type must be "All Users"',16,1)
			RETURN
		END

		/* update all past records to inactive */
		UPDATE NT SET
			 NT.active_flag = 0
			,NT.updated_by = 'AUTO'
			,NT.updateddatetime = GETDATE()
			,NT.updateddatetimeutc = GETUTCDATE()
		FROM dbo.tblnotificationlist NT
		WHERE NT.end_date < CONVERT(DATE,GETDATE())
		AND NT.active_flag = 1

		/*save the details in the dbo.tblnotificationlist based on inputfrom Back Office UI */
			
		INSERT INTO dbo.tblnotificationlist
		(
			 notification_list_mdid
			,notification_type_mdid
			,notification_title
			,notification_description
			,open_new_tab
			,redirect_url
			,image_url
			,image_name
			,start_date
			,end_date
			,notification_publish_type_mdid
			,active_flag
			,created_by
			,createddatetime
			,createddatetimeutc
		)
		SELECT 
			 NEWID()
			,@notification_type_mdid
			,@notification_title
			,@notification_description
			,@open_new_tab
			,@redirect_url
			,@image_url
			,@image_name
			,@start_date
			,@end_date
			,@notification_publish_type_mdid
			,1 AS active_flag
			,'ADMIN' AS created_by
			,GETDATE() AS createddatetime
			,GETUTCDATE() AS createddatetimeutc

		PRINT 'No: of records inserted into dbo.tblnotificationtype : ' + CONVERT(VARCHAR,@@ROWCOUNT)

		IF @@ERROR = 0
			SELECT @status = 1 --success
		ELSE
			SELECT @status = 0 --failure
	
	END TRY
	BEGIN CATCH

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure
	
	END CATCH

SET NOCOUNT OFF

END
GO

/*
	DECLARE @recharge_id BIGINT, @status INT
	EXEC dbo.sp_save_recharge_transaction
		 @reference_no = 'REF #'
	    ,@user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'
		,@recharge_amt ='100'
	    ,@recharge_mobileno ='9789246038'
		,@ext_opr_id = 'OPR # 1'
	    ,@ext_status_message ='Initiated'
		,@ext_operator = 'AR'
		,@cazhon_balance_amt = 1000
		,@recharge_id = @recharge_id OUTPUT
		,@status = @status OUTPUT
		,@debug = 1

	SELECT @recharge_id '@recharge_id', @status '@status'
*/
ALTER PROC dbo.sp_save_recharge_transaction
(
	 @reference_no VARCHAR(60)
	,@user_guid VARCHAR(100)
	,@recharge_amt DECIMAL(18,2)
	,@recharge_mobileNo VARCHAR(15)
	,@ext_opr_id VARCHAR(60)
	,@ext_status_message VARCHAR(60)
	,@ext_operator VARCHAR(60)
	,@cazhon_balance_amt DECIMAL(18,2) = NULL
	,@recharge_id BIGINT OUTPUT
	,@status INT OUTPUT
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON
	
	/* this proc helps to save the recharge transction before the recharge api call */

	SELECT @status = 1 -- success

	BEGIN TRY

		DECLARE 
			@avail_withdrawal_amount DECIMAL(18,2),		@balance_withdrawal_amount DECIMAL(18,2),	@user_available INT = 0,
			@rechargetxnstatus_lkupmdid VARCHAR(100),	@row_count INT,								@error_cnt INT,					@rec_id INT,
			@ext_operator_guid VARCHAR(100)

		/* get the current available balance from tbluser and calculate balance */
		SELECT 
			@user_available =  1, @avail_withdrawal_amount = available_withdrawl_cash_amt
		FROM dbo.tbluser (NOLOCK)
		WHERE user_guid = @user_guid 
		AND activeflag = 1

		/* check the user is valid */
		IF @user_available = 0
		BEGIN
			RAISERROR('Please register in Cazhon and proceed with the recharge',16,1)
			SELECT @status = 0 -- failure
			RETURN
		END

		/* calculate balance amt from available - recharge amt */
		SELECT @balance_withdrawal_amount = ISNULL(@avail_withdrawal_amount,0) - ISNULL(@recharge_amt,0)

		IF @debug = 1
		BEGIN
			SELECT @user_guid '@user_guid', @user_available '@user_available', @avail_withdrawal_amount '@avail_withdrawal_amount'
				, @recharge_amt '@recharge_amt', @balance_withdrawal_amount '@balance_withdrawal_amount'
		END

		/* recharge amt must be greater than Rs. 0 */
		IF @recharge_amt < 10
		BEGIN
			RAISERROR('Recharge amount must be greater than or equal Rs.10',16,1)
			SELECT @status = 0 -- failure
			RETURN
		END

		
		/* if the requested amount + balance amt is not eqal to available then throw error
		  "available withdrawal balance" must be greater than "balance withdrawal amount" */ 
		IF EXISTS (SELECT 1 FROM dbo.tbluser (NOLOCK) WHERE user_guid = @user_guid AND ISNULL(available_withdrawl_cash_amt,0) <= @balance_withdrawal_amount)
			OR ((@avail_withdrawal_amount <> (@recharge_amt + @balance_withdrawal_amount)) OR (@avail_withdrawal_amount < 0) 
			OR (@avail_withdrawal_amount < @recharge_amt))
		BEGIN
			RAISERROR('Invalid balance to do the recharge',16,1)
			SELECT @status = 0 -- failure
			RETURN
		END

		/* get recharge status "processing" status lkupid */
		SELECT @rechargetxnstatus_lkupmdid = lkuplist_mdid FROM dbo.tbllkuplist LKP (NOLOCK) WHERE LKP.lkuplist_code = '@rechargetxnstatus_inprocess'

		/* get the operator_guid based on code from tbloperator */
		SELECT @ext_operator_guid = operator_guid FROM dbo.tbloperator (NOLOCK) WHERE operator_value = @ext_operator

		IF ISNULL(@ext_operator_guid,'') = ''
		BEGIN
			RAISERROR('Invalid Operator(%s). Please choose the right one',16,1,@ext_operator)
			SELECT @status = 0 -- failure
			RETURN
		END

		BEGIN TRAN 

			/* initiate the txn in recharge txn table*/
			INSERT INTO dbo.tblrechargetransaction
			(
				 user_guid
				,reference_no
				,recharge_amt
				,recharge_mobileno
				,ext_operator_guid
				,ext_opr_id
				,ext_api_call_status_message
				,ext_transaction_desc_lkupmdid
				,avail_withdrawal_amount
				,request_withdrawal_amount
				,balance_withdrawal_amount
				,cazhon_balance_amt
				,createddatetime
				,createddatetimeutc	
			)
			SELECT
				 @user_guid
				,@reference_no
				,@recharge_amt
				,@recharge_mobileNo
				,@ext_operator_guid
				,@ext_opr_id
				,@ext_status_message
				,@rechargetxnstatus_lkupmdid
				,@avail_withdrawal_amount
				,@recharge_amt
				,@balance_withdrawal_amount
				,@cazhon_balance_amt
				,GETDATE() AS createddatetime
				,GETUTCDATE() AS createddatetimeutc

			SELECT @row_count = @@ROWCOUNT, @error_cnt = @@ERROR, @recharge_id = SCOPE_IDENTITY()

			PRINT 'No: of records inserted into dbo.tblrechargetransaction : ' + CONVERT(VARCHAR,@row_count)

			--debit the balance from available balance
			UPDATE USR SET
				USR.available_withdrawl_cash_amt = USR.available_withdrawl_cash_amt - ISNULL(@recharge_amt,0)
			FROM dbo.tbluser USR
			WHERE USR.user_guid = @user_guid

			IF @error_cnt =  0 
				SELECT @status= 1
			ELSE 
				SELECT @status = 0 -- failure

		COMMIT TRAN
	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		
		SELECT @status = 0--failure

		RAISERROR('%s',16,1,@error_msg)
		RETURN

	END CATCH

SET NOCOUNT OFF

END
GO

--EXEC dbo.sp_save_user_email_notification_cashback_offer_activated_job '20220616',1
ALTER PROC dbo.sp_save_user_email_notification_cashback_offer_activated_job
(
	 @date DATE = NULL
	,@status INT OUTPUT
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	BEGIN TRY

		SELECT @status = 1--success

		--Event log
		DECLARE @job_event_dtl_id BIGINT, @event_dt DATE = GETDATE()
		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_save_user_email_notification_cashback_offer_activated_job', @event_dt = @event_dt, @refresh_status = 'In-Progress' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

		--drop temp table
		DROP TABLE IF EXISTS #tmp_daily_shopping_stats, #tmp_daily_shopping_stats_email

		--create temp table
		CREATE TABLE #tmp_daily_shopping_stats 
		(
			 s_no				INT,		shopping_date	DATE,			user_guid				VARCHAR(100),		user_email_id		VARCHAR(100)
			,shoppingtrip_id	BIGINT,		store_name		VARCHAR(500),	shoppingtrip_status		VARCHAR(30),		cashback_amt		DECIMAL(18,2)
			,store_max_reward	VARCHAR(60)
		)

		--consolidates the sp call output
		INSERT INTO #tmp_daily_shopping_stats (s_no, shopping_date, user_guid, user_email_id, shoppingtrip_id, store_name, shoppingtrip_status, cashback_amt, store_max_reward)
		EXEC dbo.sp_get_daily_shoppingtrip_stats @date

		PRINT 'No: of records extracted from dbo.sp_get_daily_shoppingtrip_stats : ' + CONVERT(VARCHAR,@@ROWCOUNT)

		IF @debug = 1
		BEGIN
			SELECT '#tmp_daily_shopping_stats' '#tmp_daily_shopping_stats',* FROM #tmp_daily_shopping_stats
		END

		--extract only which are need to be inserted in email notification table
		SELECT
			 ROW_NUMBER() OVER (ORDER BY TMP.s_no) as r_no
			,TMP.*
		INTO #tmp_daily_shopping_stats_email
		FROM #tmp_daily_shopping_stats TMP 
			LEFT JOIN dbo.tbluseremailnotification EML (NOLOCK)
				ON EML.email_date = TMP.shopping_date
				AND EML.user_guid = TMP.user_guid
				AND EML.reference_type = 'Cashback Offer Activated'
				AND EML.reference_id = TMP.shoppingtrip_id
		WHERE EML.emailnotification_id IS NULL

		PRINT 'No: of records eligible for dbo.tbluseremailnotification insertion : ' + CONVERT(VARCHAR,@@ROWCOUNT)
	
		IF @debug = 1
		BEGIN
			SELECT '#tmp_daily_shopping_stats_email' '#tmp_daily_shopping_stats_email', * FROM #tmp_daily_shopping_stats_email
		END

		DECLARE @run INT = 1, @user_guid VARCHAR(100), @shoppingtrip_id BIGINT, @ex_status INT

		--loop thru
		WHILE @run <= (SELECT COUNT(1) FROM #tmp_daily_shopping_stats_email)
		BEGIN
			SELECT @user_guid = user_guid, @shoppingtrip_id = shoppingtrip_id FROM #tmp_daily_shopping_stats_email WHERE r_no = @run

			/* user email notification */
			EXEC dbo.sp_save_user_email_notification
				 @user_guid = @user_guid
				,@reference_type = 'Cashback Offer Activated'
				,@reference_id = @shoppingtrip_id
				,@email_template_nm = 'cashback_offer_activated'
				,@status = @ex_status OUTPUT
		
			SELECT @run = @run + 1
		END

		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_save_user_email_notification_cashback_offer_activated_job', @event_dt = @event_dt, @refresh_status = 'Completed' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END TRY
	BEGIN CATCH
		
		DECLARE @error_ln INT, @error_msg VARCHAR(500)
			
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_save_user_email_notification_cashback_offer_activated_job', @event_dt = @event_dt, @refresh_status = 'Error' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END CATCH

SET NOCOUNT OFF

END
GO

/*
DECLARE @status BIT
EXEC dbo.sp_save_user_profile
	 @user_email_id = 'sruthespk@gmail.com'
	,@user_first_name = 'Sruthe'
	,@user_last_name = 'S'
	,@phone_number = NULL
	,@user_pwd = '$2a$10$7yXo/ZKHE1r3pzQPcXJyFu7vNXr1xYMPQy34deo382VKBpegBdsv6'
	,@userlogintype_name = 'cazhon-dev'
	,@pic_name = NULL
	,@address_1 = NULL
	,@address_2 = NULL
	,@address_3 = NULL
	,@city_name = NULL
	,@state_code = NULL
	,@state_name = NULL
	,@country_name = NULL
	,@zip_code = NULL
	,@ref_by_referral_code = '31606ZL7'
	,@status = @status OUTPUT
*/
ALTER PROC dbo.sp_save_user_profile
(
	 @user_email_id			VARCHAR(100)
	,@user_first_name		VARCHAR(100)
	,@user_last_name		VARCHAR(100)
	,@phone_number			VARCHAR(15)
	,@user_pwd				VARCHAR(200)
	,@userlogintype_name	VARCHAR(50)
	,@pic_name				VARCHAR(15)
	,@address_1				VARCHAR(50)
	,@address_2				VARCHAR(250)
	,@address_3				VARCHAR(250)
	,@city_name				VARCHAR(100)
	,@state_code			VARCHAR(100)
	,@state_name			VARCHAR(100)
	,@country_name			VARCHAR(100)
	,@zip_code				VARCHAR(10)
	,@ref_by_referral_code	VARCHAR(10) = ''	
	,@status				BIT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is being called from "Join now" button in Registration page */

	BEGIN TRY

		DECLARE
			 @user_guid				VARCHAR(100) = NEWID()
			,@createddatetime		DATETIME = GETDATE()
			,@createddatetimeutc	DATETIME = GETUTCDATE()
			,@welcomebonus_guid		VARCHAR(100)
			,@welcomebonus_amt		DECIMAL(18,2)
			,@redeemtype_code		VARCHAR(100)
			
		/* check if the emailid is already exists */
		IF EXISTS(SELECT 1 FROM dbo.tbluser (NOLOCK) WHERE user_email_id = @user_email_id)
		BEGIN
			RAISERROR('Email(%s) already exists',16,1,@user_email_id)
			RETURN
		END

		/* get the active welcome bonus details from dbo.tblwelcomebonus */
		SELECT
			 TOP 1
			 @welcomebonus_guid = BRW.bonusrewards_guid
			,@welcomebonus_amt = ISNULL(BRW.bonus_amt,0)
			,@redeemtype_code = ISNULL(RWD.lkuplist_code,'')
		FROM dbo.tblbonusrewards BRW (NOLOCK)
			INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
				ON LKP.lkuplist_mdid = BRW.rewardtype_lkupmdid
				AND LKP.lkuplist_code = '@rewardtypes_welcomebonus'
			INNER JOIN dbo.tbllkuplist RWD (NOLOCK)
				ON RWD.lkuplist_mdid = BRW.redeemtype_lkupmdid
		WHERE (CONVERT(DATE,@createddatetime) BETWEEN BRW.start_date AND BRW.end_date)
		AND BRW.active_flag = 1
		
		/* save the details in dbo.tbluser based on the inputs from UI */
		INSERT INTO dbo.tbluser
		(
			 user_guid
			,user_mdid
			,user_email_id
			,user_first_name
			,user_last_name
			,phone_number
			,email_verified
			,phone_verified
			,user_pwd
			,userlogintype_name
			,last_login_datetime
			,pic_name
			,activeflag
			,accountactiveflag
			,createddatetime
			,createddatetimeutc
			,lifetime_cash_back_amt
			,available_withdrawl_cash_amt
			,welcomebonus_guid
			,welcomebonus_amt
		) 
		SELECT
			 @user_guid
			,dbo.udf_get_mdid(@user_guid)
			,@user_email_id
			,@user_first_name
			,@user_last_name
			,@phone_number
			,NULL AS email_verified
			,NULL AS phone_verified
			,@user_pwd
			,@userlogintype_name
			,NULL AS last_login_datetime
			,@pic_name
			,1 AS activeflag
			,1 AS accountactiveflag
			,@createddatetime AS createddatetime
			,@createddatetimeutc AS createddatetimeutc
			,ISNULL(@welcomebonus_amt,0) as lifetime_cash_back_amt
			,CASE WHEN @redeemtype_code = '@redeemtype_instant' THEN ISNULL(@welcomebonus_amt,0) ELSE 0 END as available_withdrawl_cash_amt
			,@welcomebonus_guid
			,@welcomebonus_amt

		PRINT 'No: of records inserted into dbo.tbluser : ' + CONVERT(VARCHAR,@@ROWCOUNT)

		/* call common proc to generate user referral_code */
		DECLARE @user_referral_code VARCHAR(8)
		EXEC dbo.sp_get_referral_code @user_guid = @user_guid, @referral_code = @user_referral_code OUTPUT

		/* if this current user is joined using other's referral_code */
		IF ISNULL(@ref_by_referral_code,'') <> ''
		BEGIN
			DECLARE @referred_by_user_guid VARCHAR(100)
			
			SELECT @referred_by_user_guid = user_guid FROM dbo.tbluser (NOLOCK) WHERE referral_code = @ref_by_referral_code

			IF ISNULL(@referred_by_user_guid,'') <> ''
			BEGIN
				INSERT INTO dbo.tbluserreferral
				( referral_guid, user_guid, referred_by_user_guid, referral_amt, is_purchase_completed, active_flag, createddatetime, createddatetimeutc)
				SELECT NEWID(), @user_guid, @referred_by_user_guid, 0, 0, 1, @createddatetime, @createddatetimeutc

				PRINT 'No: of records inserted into dbo.tbluserreferral : ' + CONVERT(VARCHAR,@@ROWCOUNT)
			END
		END

		/* save the address details in tbluseraddress table in case user wants to update their info in later stage */
		INSERT INTO dbo.tbluseraddress
		(
			 address_1
			,address_2
			,address_3
			,city_name
			,state_code
			,state_name
			,country_name
			,zip_code
			,activeflag
			,address_type_lkupid
			,createddatetime
			,createddatetimeutc
			,user_guid
		)
		SELECT
			 @address_1
			,@address_2
			,@address_3
			,@city_name
			,@state_code
			,@state_name
			,@country_name
			,@zip_code
			,1 AS activeflag
			,NULL AS address_type_lkupid
			,@createddatetime AS createddatetime
			,@createddatetimeutc AS createddatetimeutc
			,@user_guid

		PRINT 'No: of records inserted into dbo.tbluseraddress : ' + CONVERT(VARCHAR,@@ROWCOUNT)

		/* call proc sp_save_user_transaction to save the user txns */
		DECLARE @txn_status INT
		EXEC dbo.sp_save_user_transaction
			 @user_guid = @user_guid
			,@transaction_date = @createddatetime
			,@transaction_type = 'Bonus Rewards'
			,@transaction_reference_id = @welcomebonus_guid
			,@transaction_amt = @welcomebonus_amt
			,@comment_desc = 'Welcome Bonus'
			,@created_by = 'AUTO'
			,@logged_by_process_nm = 'sp_save_user_profile'
			,@status = @txn_status OUTPUT

		/* call proc sp_save_user_email_notification to send notification for each separate user  */
		DECLARE @en_status INT
		EXEC dbo.sp_save_user_email_notification @user_guid, 'Welcome Bonus', '', 'welcome_bonus', @en_status OUTPUT

		IF @@ERROR =  0 
			SET @status = 1--success
		ELSE 
			SET @status = 0--failure

	END TRY
	BEGIN CATCH
	
		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		
		SELECT @status = 0--failure
		
		RAISERROR('%s',16,1,@error_msg)
		RETURN
	
	END CATCH

SET NOCOUNT OFF

END
GO

/*
	DECLARE @status INT
	EXEC dbo.sp_update_couponfeed_job
		 @days = 1
		,@status = @status OUTPUT
		,@debug = 1
*/
ALTER PROC dbo.sp_update_couponfeed_job
(
	 @days INT = 1
	,@status INT OUTPUT
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is scheduled to run every day 
		- consolidates the data from tblcouponfeed api call table and updates "dbo.tblstoreoffer" table based on the valid coupon availability 
		- and moves the missing store to "dbo.tblcouponfeedmissingstore" based on the match from "dbo.tblvendorstoremapping" table */

	BEGIN TRY

		SELECT @status = 1--success

		--Event log
		DECLARE @job_event_dtl_id BIGINT, @event_dt DATE = GETDATE()
		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_couponfeed_job', @event_dt = @event_dt, @refresh_status = 'In-Progress' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

		BEGIN TRAN

			/* step 1 - copy the data from the actual tblcouponfeed api table to a staging table for last N no of days 
				to perform updates/inserts in tblstoreoffer based on coupon_label, offer, coupon_code combination exists or not */

			--trucnate & load on every run
			TRUNCATE TABLE dbo.tbl_stg_couponfeed

			INSERT INTO dbo.tbl_stg_couponfeed
			(
				 coupon_id
				,coupon_url
				,coupon_label
				,offer
				,coupon_code
				,steps
				,coupon_desc
				,expire_date
				,external_storelogo_id
				,external_category
				,couponlogo_id
				,store_name
				,vendor
				,createdby
				,createddatetime
				,createddatetimeutc
				,is_updated
			)
			SELECT
				 CF.coupon_id
				,CF.coupon_url
				,CF.coupon_label
				,CF.offer
				,CF.coupon_code
				,CF.steps
				,CF.coupon_desc
				,CF.expire_date
				,CF.external_storelogo_id
				,CF.external_category
				,CF.couponlogo_id
				,CF.store_name
				,CF.vendor
				,CF.createdby
				,GETDATE() AS createddatetime
				,GETUTCDATE() AS createddatetimeutc
				,0 as is_updated
			FROM dbo.tblcouponfeed CF (NOLOCK)
				INNER JOIN 
				(
					--pick the most recent record if the combination exists
					SELECT
						 coupon_id, coupon_label, offer, coupon_code, expire_date
						,ROW_NUMBER() OVER (PARTITION BY coupon_label, offer, coupon_code ORDER BY createddatetime DESC, expire_date DESC) as r_no
					FROM dbo.tblcouponfeed cpn (NOLOCK)
					WHERE CONVERT(DATE,cpn.createddatetime) >= CONVERT(DATE,DATEADD(DAY,(-1 * @days),GETDATE()))
					AND CONVERT(DATE,cpn.createddatetime) <= CONVERT(DATE,GETDATE()) 
				)TMP
					ON TMP.coupon_id = CF.coupon_id
			WHERE TMP.r_no = 1

			PRINT 'No: of records inserted into staging table dbo.tbl_stg_couponfeed : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			IF @debug = 1
			BEGIN
				SELECT 'tbl_stg_couponfeed' 'tbl_stg_couponfeed', * FROM dbo.tbl_stg_couponfeed
			END

			/* step 2 - insert the missing store info into dbo.tblcouponfeedmissingstore table if the api store name 
				is not present in dbo.tblvendorstoremapping mapping table */

			INSERT INTO dbo.tblcouponfeedmissingstore
			(
				 coupon_id
				,coupon_url
				,coupon_label
				,offer
				,coupon_code
				,steps
				,coupon_desc
				,expire_date
				,external_storelogo_id
				,external_category
				,couponlogo_id
				,store_name
				,vendor
				,createdby
				,createddatetime
				,createddatetimeutc
				,is_updated
			)
			SELECT 
				 STG.coupon_id
				,STG.coupon_url
				,STG.coupon_label
				,STG.offer
				,STG.coupon_code
				,STG.steps
				,STG.coupon_desc
				,STG.expire_date
				,STG.external_storelogo_id
				,STG.external_category
				,STG.couponlogo_id
				,STG.store_name
				,STG.vendor
				,STG.createdby
				,GETDATE() AS createddatetime
				,GETUTCDATE() AS createddatetimeutc
				,0 as is_updated
			FROM dbo.tbl_stg_couponfeed STG (NOLOCK)
				LEFT JOIN dbo.tblstoremeta MAP (NOLOCK)
					ON MAP.vendor_store_name = STG.store_name
					AND MAP.vendor_name = STG.vendor
				LEFT JOIN dbo.tblcouponfeedmissingstore MIS (NOLOCK)
					ON MIS.coupon_id = STG.coupon_id
			WHERE STG.is_updated = 0
			AND MAP.store_meta_id IS NULL
			AND MIS.coupon_id IS NULL

			PRINT 'No: of records inserted into missing stores table dbo.tblcouponfeedmissingstore : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			IF @debug = 1
			BEGIN
				SELECT 'tblcouponfeedmissingstore' 'tblcouponfeedmissingstore', * FROM dbo.tblcouponfeedmissingstore
			END

			/* step 3 - update the expiry date (offer end date) of existing offer coupon code combination  */
			UPDATE OFR SET
				 OFR.offer_end_date = STG.expire_date
				,OFR.updateddatetime = GETDATE()
				,OFR.updateddatetimeutc = GETUTCDATE()
			FROM dbo.tblstoreoffer OFR
				INNER JOIN dbo.tblstoremeta MAP (NOLOCK)
					ON MAP.store_mdid = OFR.store_mdid
				INNER JOIN dbo.tbl_stg_couponfeed STG (NOLOCK)
					ON STG.store_name = ISNULL(MAP.vendor_store_name,MAP.store_name)
					AND STG.vendor = MAP.vendor_name
					AND STG.coupon_label = OFR.coupon_label
					AND STG.offer = OFR.offer_title
					AND STG.coupon_code = OFR.offer_coupon_code
					AND STG.is_updated = 0
			WHERE OFR.active_flag = 1
			AND OFR.offer_end_date <> STG.expire_date

			PRINT 'No: of existing offers updated with new expiry date in table dbo.tblstoreoffer : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			/* step 4 - Insert set values to offer table along with its vendor name */

			DECLARE
				 @commissioncalctype_Cash VARCHAR(100)	,@commissioncalctype_Percent VARCHAR(100)	,@commissioncalctype_rewards VARCHAR(100)
				,@cazhoncomms_2 VARCHAR(100)			,@cazhoncomms_4 VARCHAR(100)				,@commissiontype_CPS_Cost_Per_Sale VARCHAR(100)

			SELECT @commissiontype_CPS_Cost_Per_Sale		= lkuplist_mdid FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code = '@commissiontype_CPS_Cost Per Sale'

			/* commission calc type */
			SELECT @commissioncalctype_Cash		= lkuplist_mdid FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code = '@commissioncalctype_Cash'
			SELECT @commissioncalctype_Percent	= lkuplist_mdid FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code = '@commissioncalctype_Percent'
			SELECT @commissioncalctype_rewards	= lkuplist_mdid FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code = '@commissioncalctype_rewards'

			/* cazhon comm */

			SELECT @cazhoncomms_2 = lkuplist_mdid FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code = '@cazhoncomms_2'
			SELECT @cazhoncomms_4 = lkuplist_mdid FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code = '@cazhoncomms_4'

			INSERT INTO dbo.tblstoreoffer
			(
				 storeoffer_guid
				,store_mdid
				,offer_title
				,offer_start_date
				,offer_end_date
				,offer_added_date
				,offer_coupon_code
				,affiliate_url
				,vendor_name_lkupid
				,active_flag
				,createddatetime
				,createddatetimeutc
				,comm_payout
				,comm_calc_type_lkupmdid
				,comm_type_lkupmdid
				,offer_cazhon_commission
				,offer_user_cashback
				,image_url
				--,banner_1
				--,banner_2
				--,banner_3
				,coupon_label			
			)
			SELECT
				 NEWID() as storeoffer_guid
				,MAP.store_mdid
				,STG.offer as offer_title
				,CONVERT(DATE,GETDATE()) AS offer_start_date
				,STG.expire_date as offer_end_date
				,CONVERT(DATE,GETDATE()) AS offer_added_date
				,STG.coupon_code as offer_coupon_code
				,STG.coupon_url as affiliate_url
				,MAP.vendor_name_guid as vendor_name_lkupid
				,1 as active_flag
				,GETDATE() AS createddatetime
				,GETUTCDATE() AS createddatetimeutc
				,CONVERT(DECIMAL(18,2),ROUND(COM.max_comm_payout + ((COM.max_comm_payout * 2) / 100),1)) as comm_payout
				,CASE 
					WHEN COM.comm_calc_type = 'Percent'	THEN @commissioncalctype_Percent 
					WHEN COm.comm_calc_type = 'Cash'	THEN @commissioncalctype_Cash 
					ELSE NULL 
				END as comm_calc_type_lkupmdid
				,@commissiontype_CPS_Cost_Per_Sale as comm_type_lkupmdid
				,@cazhoncomms_2 as offer_cazhon_commission
				,COM.max_comm_payout as offer_user_cashback
				,'https://d2so8w89vve7sn.cloudfront.net/app/assets/images/offer/' as image_url
				--,banner_1
				--,banner_2
				--,banner_3
				,STG.coupon_label
			FROM dbo.tbl_stg_couponfeed STG (NOLOCK)
				INNER JOIN dbo.tblstoremeta MAP (NOLOCK)
					ON MAP.vendor_store_name = STG.store_name
					AND MAP.vendor_name = STG.vendor
				INNER JOIN dbo.vw_storecampaignmaxpayout COM (NOLOCK)
					ON COM.store_mdid = MAP.store_mdid
				LEFT JOIN dbo.tblstoreoffer OFR (NOLOCK)
					ON OFR.store_mdid = MAP.store_mdid
					AND OFR.vendor_name_lkupid = MAP.vendor_name_guid
					AND OFR.coupon_label = STG.coupon_label
					AND OFR.offer_title = STG.offer
					AND OFR.offer_coupon_code = STG.coupon_code				
			WHERE STG.is_updated = 0
			AND OFR.storeoffer_guid IS NULL
					
			PRINT 'No: of new offers inserted into table dbo.tblstoreoffer : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			/* step 5 - update the is_updated flag to 1 for all the offers already get updated */
			
			UPDATE STG SET
				STG.is_updated = 1
			FROM dbo.tbl_stg_couponfeed STG
			WHERE STG.is_updated = 0

			PRINT 'No: of records updated with is_updated = 1 in staging table : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			SELECT @status = 1--success
			
		COMMIT TRAN

		--Event Log
		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_couponfeed_job', @event_dt = @event_dt, @refresh_status = 'Completed' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END TRY
	BEGIN CATCH
		
		IF @@TRANCOUNT > 0
			ROLLBACK	

		DECLARE @error_ln INT, @error_msg VARCHAR(500)
			
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

		--Event Log
		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_couponfeed_job', @event_dt = @event_dt, @refresh_status = 'Error' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END CATCH

SET NOCOUNT OFF

END
GO

/*
	DECLARE @status INT 
	EXEC sp_update_globalpostback_from_apidata_job @status OUTPUT,1
*/
ALTER PROC dbo.sp_update_globalpostback_from_apidata_job
(
	  @status INT OUTPUT
	 ,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	BEGIN TRY

		SELECT @status = 1--success

		/* this proc is scheduled to run every day 
		- this proc pulls out the data from globalpostback api call table "dbo.tbl_raw_globalpostback" for missing txns and push into "dbo.tblglobalpostback" */

		--Event log
		DECLARE @job_event_dtl_id BIGINT, @event_dt DATE = GETDATE()
		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_globalpostback_from_apidata_job', @event_dt = @event_dt, @refresh_status = 'In-Progress' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

		INSERT INTO dbo.tblglobalpostback 
		(
			 transactionid, advertisername, transactiondate, transactiontime, saleamount, commission, ipaddress, status, subid, source, vendor, createddate, updateddate
			,external_id, external_clickid, external_updatedate, external_referralurl
		)
		SELECT
			 DISTINCT
			 RWA.transactionid
			,RWA.advertisername
			,RWA.transactiondate
			,RWA.transactiontime
			,RWA.saleamount
			,RWA.commission
			,RWA.ipaddress
			,RWA.status
			,RWA.subid
			,RWA.source
			,RWA.vendor
			,RWA.createddatetime
			,RWA.updateddatetime
			,RWA.external_id
			,RWA.external_clickid
			,RWA.external_updatedate
			,RWA.external_referralurl
		FROM dbo.tbl_raw_globalpostback RWA (NOLOCK)
			LEFT JOIN dbo.tblglobalpostback GPB (NOLOCK)
				ON GPB.subid = RWA.subid
				AND GPB.status = RWA.status
				AND GPB.saleamount = RWA.saleamount
				AND GPB.commission = GPB.commission
				AND GPB.transactiondate = GPB.transactiondate
		WHERE RWA.subid IS NOT NULL 
		AND RWA.advertisername NOT IN ('Swiggy')
		AND GPB.globalpostbackid IS NULL

		PRINT 'No: of records inserted into dbo.tblglobalpostback from dbo.tbl_raw_globalpostback : ' + CONVERT(VARCHAR,@@ROWCOUNT)

		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_globalpostback_from_apidata_job', @event_dt = @event_dt, @refresh_status = 'Completed' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END TRY
	BEGIN CATCH
		
		IF @@TRANCOUNT > 0
			ROLLBACK	

		DECLARE @error_ln INT, @error_msg VARCHAR(500)
			
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_globalpostback_from_apidata_job', @event_dt = @event_dt, @refresh_status = 'Error' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END CATCH

SET NOCOUNT OFF

END
GO

/*
	DECLARE @status INT
	EXEC dbo.sp_update_pending_shoppingtrip_job
		 @days = 6
		,@status = @status OUTPUT
*/
ALTER PROC dbo.sp_update_pending_shoppingtrip_job 
(
	 @days INT = 6
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/*	this proc is scheduled to run every day - 
		updates the shoppingtrip_status as "NO CASH BACK" for the shoppingtrips which status was not updated in last 5 days either by GLOBALPOSTBACK call OR BACK OFFICE Admin */

	BEGIN TRY

		SELECT @status = 1--success

		--Event log
		DECLARE @job_event_dtl_id BIGINT, @event_dt DATE = GETDATE()
		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_pending_shoppingtrip_job', @event_dt = @event_dt, @refresh_status = 'In-Progress' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

		BEGIN TRAN

			DECLARE
				@nocashback_lkupmdid VARCHAR(100), @cur_date DATETIME = GETDATE(), @cur_date_utc DATETIME = GETUTCDATE()

			/* no cash back lkupmdid */
			SELECT
				@nocashback_lkupmdid = LKP.lkuplist_mdid FROM dbo.tbllkuplist LKP (NOLOCK) WHERE LKP.lkuplist_code = '@shoppingtripstatus_nocashback'

			/* update the tblshoppingtrip status as "NO CASH BACK" */
			DROP TABLE IF EXISTS #t_shptrp_status

			/* capture the shoppingtrip_id in temp table */
			SELECT
				 ROW_NUMBER() OVER (ORDER BY SHP.shoppingtrip_id) as r_no
				,SHP.shoppingtrip_id
			INTO #t_shptrp_status 
			FROM dbo.tblshoppingtrip SHP (NOLOCK)
			WHERE ISNULL(status_updated_by,'') <> 'ADMIN' --ignore it has been updated by BACKOFFICE "ADMIN"
			--AND DATEDIFF(DD,createddatetime,@cur_date) + 1 >= @days
			AND DATEDIFF(HH,createddatetime,@cur_date) >= 48 --as per Mani request
			AND shoppingtripstatus_lkupmdid IN
			(
				SELECT LKP.lkuplist_mdid FROM dbo.tbllkuplist LKP (NOLOCK) 
				WHERE LKP.lkuplist_code = '@shoppingtripstatus_offeractivated'--Clarification - only offer activated or pending also??
			)

			/* step 1 - insert latest record of tblshoppingtrip to tblshoppingtriphistory */
			INSERT INTO dbo.tblshoppingtriphistory
			(
				 shoppingtrip_id
				,user_guid
				,shoppingtripstatus_lkupmdid
				,cashback_amt
				,status_comments
				,sub_id
				,globalpostbackstatus_lkupmdid
				,transactiondate
				,transactiontime
				,createddatetime
				,createddatetimeutc
				,status_updated_by
				,is_cashback_updated
			)
			SELECT
				 SHP.shoppingtrip_id
				,SHP.user_guid
				,SHP.shoppingtripstatus_lkupmdid
				,SHP.cashback_amt
				,NULL AS status_comments
				,SHP.sub_id
				,globalpostbackstatus_lkupmdid
				,SHP.transactiondate
				,SHP.transactiontime
				,@cur_date AS createddatetime
				,@cur_date_utc AS createddatetimeutc
				,status_updated_by
				,SHP.is_cashback_updated
			FROM dbo.tblshoppingtrip SHP (NOLOCK)
			WHERE shoppingtrip_id IN (SELECT shoppingtrip_id FROM #t_shptrp_status)

			PRINT 'No: of records inserted into dbo.tblshoppingtriphistory : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			/* step 2 - update the tblshoppingtrip status base on the temp table */
			UPDATE SHP SET  
				 SHP.cashback_amt = 0
				,SHP.shoppingtripstatus_lkupmdid = @nocashback_lkupmdid
				,SHP.is_cashback_updated = 0--0  is the appropriate for the "NO CASH BACK" txn
				,SHP.status_updated_by = 'AUTO'
				,SHP.updateddatetime = @cur_date
				,SHP.updateddatetimeutc = @cur_date_utc
				,SHP.timestamp_cnt = SHP.timestamp_cnt + 1
			FROM dbo.tblshoppingtrip SHP (NOLOCK)
			WHERE shoppingtrip_id IN (SELECT shoppingtrip_id FROM #t_shptrp_status)

			PRINT 'No: of records updated with cashbackk amt & shoppingtrip status in dbo.tblshoppingtrip : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			SELECT @status = 1--success

		COMMIT TRAN

		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_pending_shoppingtrip_job', @event_dt = @event_dt, @refresh_status = 'Completed' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END TRY
	BEGIN CATCH
		
		IF @@TRANCOUNT > 0
			ROLLBACK	

		DECLARE @error_ln INT, @error_msg VARCHAR(500)
			
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_pending_shoppingtrip_job', @event_dt = @event_dt, @refresh_status = 'Error' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END CATCH

SET NOCOUNT OFF

END
GO

/*
	DECLARE @status INT 
	EXEC dbo.sp_update_recharge_transaction 1,'SUCCESS', 'TRAN #','TRAN DESC',1, @status OUTPUT
	SELECT @status
*/
ALTER PROC dbo.sp_update_recharge_transaction
(
	 @recharge_id BIGINT
	,@ext_status_message VARCHAR(60)
	,@ext_transaction_id VARCHAR(60)
	,@ext_transaction_desc VARCHAR(MAX)
	,@debug INT = 0
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	BEGIN TRY

		SELECT @status = 1 -- success

		BEGIN TRAN

			DECLARE 
				 @user_guid VARCHAR(100), @recharge_amt DECIMAL(18,2), @rechargetxnstatus VARCHAR(100), @rechargetxnstatus_systemfailed VARCHAR(100)

			/* get the recharge details from rechargetxn and tbluser */
			SELECT 
				 @user_guid = user_guid
				,@recharge_amt = recharge_amt
			FROM dbo.tblrechargetransaction (NOLOCK) 
			WHERE recharge_id = @recharge_id

			/* recharge txn status */
			SELECT @rechargetxnstatus = lkuplist_mdid FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code LIKE '@rechargetxnstatus%' AND lkuplist_name =  @ext_transaction_desc
			SELECT @rechargetxnstatus_systemfailed = lkuplist_mdid FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code = '@rechargetxnstatus_systemfailed'

			IF @debug = 1
			BEGIN
				SELECT @recharge_id '@recharge_id', @user_guid '@user_guid', @recharge_amt '@recharge_amt', @ext_status_message '@ext_status_message'
					,@rechargetxnstatus '@rechargetxnstatus', @rechargetxnstatus_systemfailed '@rechargetxnstatus_systemfailed'
			END

			/* update the available withdrawal amt in dbo.tbluser */
			IF ISNULL(@ext_status_message,'') = 'Success' AND ISNULL(@ext_transaction_desc,'') <> 'Success'--api call is success and txn is not success
			BEGIN
				UPDATE USR SET
					USR.available_withdrawl_cash_amt = USR.available_withdrawl_cash_amt + ISNULL(@recharge_amt,0)
				FROM dbo.tbluser USR
				WHERE USR.user_guid = @user_guid

				PRINT 'No: of records updated in dbo.tbluser with available_withdrawl_cash_amt : ' + CONVERT(VARCHAR,@@ROWCOUNT)
			END

			/* Transaction Status > 0 = Pending/Request Accepted, 1 = Success, 2 = Operator Failed, 3 = System Failed, 4 = On Hold, 5 = Refunded, 6 = In Process */
			
			/* update recharge txn */
			UPDATE REC SET
				 REC.ext_api_call_status_message = @ext_status_message--api call status
				,REC.ext_transaction_id = @ext_transaction_id
				,REC.ext_transaction_desc_lkupmdid = ISNULL(@rechargetxnstatus, @rechargetxnstatus_systemfailed) --recharge status
				,REC.updateddatetime = GETDATE()
				,REC.updateddatetimeutc = GETUTCDATE()
				,REC.timestamp_cnt = REC.timestamp_cnt + 1
			FROM dbo.tblrechargetransaction REC
			WHERE REC.recharge_id = @recharge_id

			PRINT 'No: of records updated in dbo.tblrechargetransaction with status & balance : ' + CONVERT(VARCHAR,@@ROWCOUNT)

		COMMIT TRAN
	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

	END CATCH

SET NOCOUNT OFF

END
GO

/*
	DECLARE @status INT
	EXEC dbo.sp_update_shoppingtrip_status_job
		 @days = 1
		,@status = @status OUTPUT
		,@debug = 1
*/
ALTER PROC dbo.sp_update_shoppingtrip_status_job
(
	 @days INT = 1
	,@status INT OUTPUT
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is scheduled to run every day 
		- Consolidates the data from globalpostback api call and updates the dbo.tblshoppingtrip table status and maintains history */

	BEGIN TRY

		SELECT @status = 1--success

		--Event log
		DECLARE @job_event_dtl_id BIGINT, @event_dt DATE = GETDATE()
		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_shoppingtrip_status_job', @event_dt = @event_dt, @refresh_status = 'In-Progress' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

		BEGIN TRAN

			/* truncate the staging table */
			TRUNCATE TABLE dbo.tbl_stg_globalpostback

			/* step 1 - copy the data from the actual tblglobalpostback table to a staging table for last (n) days to perform updates in the shoppingtrip table */
			INSERT INTO dbo.tbl_stg_globalpostback 
			(
				 stg_subid_rowno
				,globalpostbackid
				,transactionid
				,advertisername
				,transactiondate
				,transactiontime
				,saleamount
				,commission
				,ipaddress
				,status
				,subid
				,source
				,vendor
				,createddatetime
				,updateddatetime
				,cashback_status_id
				,jobrundatetime
			)
			SELECT
				 DENSE_RANK() OVER (ORDER BY subid) as stg_subid_rowno
				,globalpostbackid
				,transactionid
				,advertisername
				,transactiondate
				,transactiontime
				,saleamount
				,commission
				,ipaddress
				,status
				,subid
				,source
				,vendor
				,createddate
				,updateddate
				,CBS.cashback_status_id
				,GETDATE()
			FROM dbo.tblglobalpostback GPB (NOLOCK) 
				INNER JOIN dbo.tblcashbackstatus CBS (NOLOCK) 
					ON CBS.vendorname = GPB.vendor
				INNER JOIN dbo.tbllkuplist LKP (NOLOCK) 
					ON LKP.lkuplist_name = GPB.status
					AND LKP.lkuplist_mdid = CBS.globalpostbackstatus_lkupmdid
			WHERE CONVERT(DATE,GPB.createddate) >= CONVERT(DATE,DATEADD(DAY,(-1 * @days),GETDATE()))
			AND CONVERT(DATE,GPB.createddate) <= CONVERT(DATE,GETDATE())

			IF @debug = 1
			BEGIN
				SELECT 'tbl_stg_globalpostback' 'tbl_stg_globalpostback', * FROM tbl_stg_globalpostback
				SELECT COUNT(DISTINCT stg_subid_rowno) as dist_stg_subid_rowno FROM dbo.tbl_stg_globalpostback (NOLOCK)
			END

			DECLARE 
				 @run INT = 1, @globalpostbackid BIGINT, @rec_count INT = 0
				,@cashback_amt DECIMAL(18,2), @subid VARCHAR(50), @cashback_status_id INT, @transactiondate VARCHAR(50), @transactiontime VARCHAR(50)
				,@shoppingtripstatus_pending_lkupmdid VARCHAR(100)

			/* get shoppingtrip stauts - pending lkupmdid */
			SELECT @shoppingtripstatus_pending_lkupmdid = lkuplist_mdid FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code = '@shoppingtripstatus_pending'

			/* create temp table to hold shoppingtripid list for user cashback update */
			DROP TABLE IF EXISTS #t_upt_shptrp_status
			CREATE TABLE #t_upt_shptrp_status (r_no INT, shoppingtrip_id BIGINT)

			/* loop through each subid from staging table */
			WHILE @run <= (SELECT COUNT(DISTINCT stg_subid_rowno) FROM dbo.tbl_stg_globalpostback (NOLOCK))
			BEGIN
				--get the subid n commission based on subid_rowno
				SELECT 
					 @subid = MAX(subid),  @cashback_amt = SUM(CONVERT(DECIMAL(18,2),commission)), @cashback_status_id = MAX(cashback_status_id)
					,@transactiondate = MAX(transactiondate), @transactiontime = MAX(transactiontime)
				FROM dbo.tbl_stg_globalpostback (NOLOCK) 
				WHERE stg_subid_rowno = @run

				/* Check if cashback status and commission amount combination already available in shoppingtrip table */
				IF EXISTS (SELECT 1 FROM dbo.tblshoppingtrip STH (NOLOCK)
								INNER JOIN dbo.tblcashbackstatus CBS (NOLOCK)
									ON CBS.cashback_status_id = @cashback_status_id
									AND CBS.globalpostbackstatus_lkupmdid = STH.globalpostbackstatus_lkupmdid
									AND CBS.shoppingtripstatus_lkupmdid = STH.shoppingtripstatus_lkupmdid
							WHERE STH.sub_id = @subid
							AND STH.cashback_amt = @cashback_amt)
				BEGIN
					SELECT @subid = @subid
				END
				ELSE
				BEGIN

					/* step 2 - insert tblshoppingtrip into tblshoppingtriphistory before updates the cashback status & amt */
					INSERT INTO dbo.tblshoppingtriphistory
					(
						 shoppingtrip_id
						,user_guid
						,shoppingtripstatus_lkupmdid
						,cashback_amt
						,status_comments
						,sub_id
						,globalpostbackstatus_lkupmdid
						,transactiondate
						,transactiontime
						,createddatetime
						,createddatetimeutc
						,status_updated_by
						,is_cashback_updated
					)
					SELECT
						 SHP.shoppingtrip_id
						,SHP.user_guid
						,CASE WHEN SHP.cashback_amt <= 50 THEN SHP.shoppingtripstatus_lkupmdid ELSE @shoppingtripstatus_pending_lkupmdid END
						,SHP.cashback_amt
						,NULL AS status_comments
						,SHP.sub_id
						,SHP.globalpostbackstatus_lkupmdid
						,SHP.transactiondate
						,SHP.transactiontime
						,GETDATE() AS createddatetime
						,GETUTCDATE() AS createddatetimeutc
						,SHP.status_updated_by
						,SHP.is_cashback_updated
					FROM dbo.tblshoppingtrip SHP
						INNER JOIN dbo.tblcashbackstatus CBS (NOLOCK)
							ON cashback_status_id = @cashback_status_id
					WHERE SHP.sub_id = @subid
					AND ISNULL(SHP.status_updated_by,'') <> 'ADMIN' --ignore the record which was updated by ADMIN from Backoffice
					AND SHP.shoppingtripstatus_lkupmdid <> CASE WHEN ISNULL(@cashback_amt,0) <= 50 THEN CBS.shoppingtripstatus_lkupmdid ELSE @shoppingtripstatus_pending_lkupmdid END

					/* step 3 - update tblshoppingtrip with cashback status and amount if hasnt been updated by "ADMIN" then */
					UPDATE SHP SET  
						 --SHP.shoppingtripstatus_lkupmdid = CBS.shoppingtripstatus_lkupmdid-- as per mani & shanawa
						 SHP.shoppingtripstatus_lkupmdid = CASE WHEN ISNULL(@cashback_amt,0) <= 50 THEN CBS.shoppingtripstatus_lkupmdid ELSE @shoppingtripstatus_pending_lkupmdid END
						,SHP.globalpostbackstatus_lkupmdid = CBS.globalpostbackstatus_lkupmdid
						,SHP.cashback_amt = ISNULL(@cashback_amt,0)
						,SHP.transactiondate = @transactiondate
						,SHP.transactiontime = @transactiontime
						,SHP.status_updated_by = 'AUTO'
						,SHP.updateddatetime = GETDATE()
						,SHP.updateddatetimeutc = GETUTCDATE()
						,SHP.timestamp_cnt = SHP.timestamp_cnt + 1
					FROM dbo.tblshoppingtrip SHP
						INNER JOIN dbo.tblcashbackstatus CBS (NOLOCK)
							ON cashback_status_id = @cashback_status_id
					WHERE SHP.sub_id = @subid
					AND ISNULL(SHP.status_updated_by,'') <> 'ADMIN' --ignore the record which was updated by ADMIN from Backoffice
					AND SHP.shoppingtripstatus_lkupmdid <> CASE WHEN ISNULL(@cashback_amt,0) <= 50 THEN CBS.shoppingtripstatus_lkupmdid ELSE @shoppingtripstatus_pending_lkupmdid END

					IF @@ROWCOUNT > 0 --check if there has been any update in prior step
					BEGIN
						IF ISNULL(@cashback_amt,0) <= 50
						BEGIN
							--consolidates the shoppingtrip_id for user cashback calculation & email notification
							INSERT INTO #t_upt_shptrp_status (r_no, shoppingtrip_id)
							SELECT 
								 (@rec_count + 1) as r_no ,SHP.shoppingtrip_id 
							FROM dbo.tblshoppingtrip SHP (NOLOCK)
							WHERE sub_id = @subid

							SELECT @rec_count =  @rec_count + 1
						END
					END
				END
			
				SELECT @run = @run + 1
			END

			PRINT 'No: of shoppingtrip updated with globalpostback status in dbo.tblshoppingtrip & dbo.tblshoppingtriphistory : ' + CONVERT(VARCHAR,@rec_count)

			--step 4 - global proc to calculate user cashback shopping trip amount
			DECLARE @shoppingtrip_id_list typ_shoppingtrip_id_list
			INSERT INTO @shoppingtrip_id_list (shoppingtrip_id) SELECT shoppingtrip_id FROM #t_upt_shptrp_status

			IF @debug = 1
			BEGIN
				SELECT '@shoppingtrip_id_list' '@shoppingtrip_id_list', * FROM @shoppingtrip_id_list
			END

			EXEC dbo.sp_update_user_cashback_shoppingtrip_amt @shoppingtrip_id = @shoppingtrip_id_list

			/* step 5 - save the details for email notification */
			DECLARE @run_l INT = 1, @user_guid VARCHAR(100), @shoppingtrip_id VARCHAR(100), @ex_status INT, @cur_dt DATE = GETDATE(), @txn_status INT

			WHILE @run_l <= (SELECT COUNT(1) FROM #t_upt_shptrp_status)--loop through all the shoppingtrip
			BEGIN
				SELECT @shoppingtrip_id = shoppingtrip_id FROM #t_upt_shptrp_status WHERE r_no = @run_l

				/* get the user_guid and shopping trip status */
				SELECT 
					 @user_guid = SHP.user_guid 
					,@cashback_amt = ISNULL(SHP.cashback_amt,0)
				FROM dbo.tblshoppingtrip SHP (NOLOCK) 
					INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
						ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
				WHERE SHP.shoppingtrip_id = @shoppingtrip_id

				/* user txns */
				EXEC dbo.sp_save_user_transaction
					 @user_guid = @user_guid
					,@transaction_date = @cur_dt
					,@transaction_type = 'Shopping Trip'
					,@transaction_reference_id = @shoppingtrip_id
					,@transaction_amt = @cashback_amt
					,@comment_desc = 'Shopping Trip'
					,@created_by = 'AUTO'
					,@logged_by_process_nm = 'sp_update_shoppingtrip_status_job'
					,@status = @txn_status OUTPUT

				/* user email notification */
				EXEC dbo.sp_save_user_email_notification
					 @user_guid = @user_guid
					,@reference_type = 'Shopping Trip'
					,@reference_id = @shoppingtrip_id
					,@email_template_nm = 'shopping_trip'
					,@status = @ex_status OUTPUT

				SELECT @run_l = @run_l + 1
			END

			SELECT @status = 1--success

		COMMIT TRAN

		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_shoppingtrip_status_job', @event_dt = @event_dt, @refresh_status = 'Completed' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END TRY
	BEGIN CATCH
		
		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(500)
			
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		
		SELECT @status = 0--failure

		RAISERROR('%s',16,1,@error_msg)

		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_shoppingtrip_status_job', @event_dt = @event_dt, @refresh_status = 'Error' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

		RETURN

	END CATCH

SET NOCOUNT OFF

END
GO


/*
	DECLARE @STATUS INT
	EXEC dbo.sp_update_user_referral_amount_job @status = @status OUTPUT, @debug = 1
*/
ALTER PROC dbo.sp_update_user_referral_amount_job
(
	  @status INT OUTPUT
	 ,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is scheduled to run every day to calcuate the referral bonus for the users based on the shoppingtrip approved transactions */
	
	BEGIN TRY

		SELECT @status = 1--success

		--Event log
		DECLARE @job_event_dtl_id BIGINT, @event_dt DATE = GETDATE()
		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_user_referral_amount_job', @event_dt = @event_dt, @refresh_status = 'In-Progress' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

		DECLARE
			@bonusrewards_guid VARCHAR(100), @referral_bonus DECIMAL(18,2), @redeemtype_lkupmdid VARCHAR(100), @row_count INT, @redeemtype_code VARCHAR(150)

		/*  store the active referral amount in variable  */

		SELECT
			 TOP 1
			 @bonusrewards_guid	 = BON.bonusrewards_guid
			,@referral_bonus = ISNULL(BON.bonus_amt,0)
			,@redeemtype_lkupmdid = ISNULL(BON.redeemtype_lkupmdid,'')
			,@redeemtype_code = ISNULL(RDM.lkuplist_code,'')
		FROM dbo.tblbonusrewards BON (NOLOCK)
			INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
				ON LKP.lkuplist_mdid = BON.rewardtype_lkupmdid
				AND LKP.lkuplist_code = '@rewardtypes_referafriend'
			INNER JOIN dbo.tbllkuplist RDM (NOLOCK)
				ON RDM.lkuplist_mdid = BON.redeemtype_lkupmdid
		WHERE CONVERT(DATE,GETDATE()) BETWEEN BON.start_date and BON.end_date
		AND BON.active_flag = 1

		IF @debug = 1
		BEGIN
			SELECT 
				 @bonusrewards_guid '@bonusrewards_guid', @referral_bonus '@referral_bonus'
				,@redeemtype_lkupmdid '@redeemtype_lkupmdid', @redeemtype_code '@redeemtype_code'
		END

		/* get the list of new users id from tbluserreferral who have completed their first purchase -->based on approved status in tblshoppingtrip */

		DROP TABLE IF EXISTS #t_referral_user

		SELECT
			 DISTINCT
			 ROW_NUMBER() OVER (ORDER BY REF.referral_guid) as r_no
			,REF.referral_guid
			,REF.user_guid
			,REF.referred_by_user_guid
			,@bonusrewards_guid AS bonusrewards_guid
			,@referral_bonus AS referral_bonus
		INTO #t_referral_user
		FROM dbo.tbluserreferral REF (NOLOCK)
			--INNER JOIN dbo.tblshoppingtrip SHP (NOLOCK)
			--	ON SHP.user_guid = REF.user_guid
			--INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
			--	ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
			--	AND LKP.lkuplist_code = '@shoppingtripstatus_approved'
			OUTER APPLY
			(
				SELECT CASE WHEN MAX(SHP.shoppingtrip_id) IS NULL THEN 'NO' ELSE 'YES' END as is_purchase_made 
				FROM dbo.tblshoppingtrip SHP (NOLOCK) INNER JOIN dbo.tbllkuplist LKP (NOLOCK) 
					ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid AND LKP.lkuplist_code = '@shoppingtripstatus_approved' 
				WHERE SHP.user_guid = REF.user_guid
			)SHP
		WHERE REF.is_purchase_completed = 0
		AND REF.active_flag = 1
		AND SHP.is_purchase_made = 'YES'
	
		SELECT @row_count = @@ROWCOUNT
			
		PRINT 'No: of users who have completed their first purchase successfully : ' + CAST(@row_count AS VARCHAR(10))

		IF @debug = 1
		BEGIN
			SELECT '#t_referral_user' '#t_referral_user', * FROM #t_referral_user
		END

		IF @row_count > 0
		BEGIN
			
			BEGIN TRAN
				
				/* update the purchase completed status and referral amount of the user available in #t_referral_user temp table */
				UPDATE REF SET
					 REF.bonusrewards_guid = TMP.bonusrewards_guid
					,REF.referral_amt = TMP.referral_bonus
					,REF.is_purchase_completed = 1
					,REF.updateddatetime = GETDATE()
					,REF.updateddatetimeutc = GETUTCDATE()
				FROM dbo.tbluserreferral REF
					INNER JOIN #t_referral_user TMP
						ON TMP.referral_guid = REF.referral_guid

				PRINT 'No: of records with is_purchase_completed = 1 in dbo.tbluserreferral : ' + CAST(@@ROWCOUNT AS VARCHAR(10))

				/* update the lifetime cashback , referral amount and withdrawal (if isredeem is in status 1) of tbluser table */

				UPDATE USR SET
					 USR.lifetime_cash_back_amt = ISNULL(USR.lifetime_cash_back_amt,0) + TMP.referral_bonus
					,USR.available_withdrawl_cash_amt = CASE
															WHEN @redeemtype_code = '@redeemtype_instant' 
															THEN ISNULL(USR.available_withdrawl_cash_amt,0) + TMP.referral_bonus
															ELSE ISNULL(USR.available_withdrawl_cash_amt,0)
														END
					,USR.referral_amt = ISNULL(USR.referral_amt,0) + TMP.referral_bonus
				FROM dbo.tbluser USR
					INNER JOIN 
					(
						SELECT 
							referred_by_user_guid, SUM(referral_bonus) as referral_bonus
						FROM #t_referral_user TMP 
						GROUP BY referred_by_user_guid
					) TMP
						ON TMP.referred_by_user_guid = USR.user_guid

				PRINT 'No: of records updated with lifetime & available cashback in dbo.tbluser  : ' + CAST(@@ROWCOUNT AS VARCHAR(10))

				DECLARE 
					 @run INT = 1, @referral_guid VARCHAR(100), @user_guid VARCHAR(100), @cur_dt DATE = GETDATE(), @ref_bonus DECIMAL(18,2), @txn_status INT

				WHILE @run <= (SELECT COUNT(1) FROM #t_referral_user)
				BEGIN

					SELECT @referral_guid = referral_guid, @user_guid = referred_by_user_guid, @ref_bonus = referral_bonus FROM #t_referral_user WHERE r_no = @run	
					
					/* save user txns in dbo.tblusertransaction */					
					EXEC dbo.sp_save_user_transaction
						 @user_guid = @user_guid
						,@transaction_date = @cur_dt
						,@transaction_type = 'Bonus Rewards'
						,@transaction_reference_id = @referral_guid
						,@transaction_amt = @ref_bonus
						,@comment_desc = 'Referral Bonus'
						,@created_by = 'ADMIN'
						,@logged_by_process_nm = 'sp_update_user_referral_amount_job'
						,@status = @txn_status OUTPUT

					SELECT @run = @run + 1
				END

				SELECT @status = 1--success

			COMMIT TRAN
		END

		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_user_referral_amount_job', @event_dt = @event_dt, @refresh_status = 'Completed' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_user_referral_amount_job', @event_dt = @event_dt, @refresh_status = 'Error' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT


	END CATCH

SET NOCOUNT ON

END
GO

CREATE TABLE [dbo].[tbljobprocesshdr] (
    [process_id]             INT            IDENTITY (1, 1) NOT NULL,
    [process_name]           VARCHAR (120)  NOT NULL,
    [run_frequency_lkupmdid] VARCHAR (100)  NOT NULL,
    [refresh_status]         VARCHAR (100)  NULL,
    [last_refresh_dts]       DATETIME       NULL,
    [comments]               VARCHAR (2000) NULL,
    [active_flag]            BIT            NOT NULL,
    [createddatetime]        DATETIME       NULL,
    [createddatetimeutc]     DATETIME       NULL,
    [updateddatetime]        DATETIME       NULL,
    [updateddatetimeutc]     DATETIME       NULL,
    CONSTRAINT [PK_tbljobprocesshdr] PRIMARY KEY CLUSTERED ([process_id] ASC),
    CONSTRAINT [FK_tbljobprocesshdr_run_frequency_lkupmdid] FOREIGN KEY ([run_frequency_lkupmdid]) REFERENCES [dbo].[tbllkuplist] ([lkuplist_mdid])
);
GO

CREATE UNIQUE NONCLUSTERED INDEX [IDX_tbljobprocesshdr_1]
    ON [dbo].[tbljobprocesshdr]([process_name] ASC, [run_frequency_lkupmdid] ASC, [active_flag] ASC);
GO

CREATE TABLE [dbo].[tbljobprocessdtl] (
    [job_process_id]     INT            IDENTITY (1, 1) NOT NULL,
    [process_id]         INT            NOT NULL,
    [job_type]           VARCHAR (30)   NULL,
    [job_nm]             VARCHAR (1000) NOT NULL,
    [job_exec_seq]       INT            NOT NULL,
    [active_flag]        BIT            NOT NULL,
    [createddatetime]    DATETIME       NULL,
    [createddatetimeutc] DATETIME       NULL,
    [updateddatetime]    DATETIME       NULL,
    [updateddatetimeutc] DATETIME       NULL,
    CONSTRAINT [PK_tbljobprocessdtl] PRIMARY KEY CLUSTERED ([job_process_id] ASC),
    CONSTRAINT [FK_tbljobprocessdtl_process_id] FOREIGN KEY ([process_id]) REFERENCES [dbo].[tbljobprocesshdr] ([process_id])
);
GO


CREATE TABLE [dbo].[tbljobeventdtl] (
    [job_event_dtl_id]   BIGINT        IDENTITY (1, 1) NOT NULL,
    [job_process_id]     INT           NOT NULL,
    [event_dt]           DATE          NULL,
    [start_dts]          DATETIME      NULL,
    [end_dts]            DATETIME      NULL,
    [duration_min]       INT           NULL,
    [refresh_status]     VARCHAR (100) NULL,
    [createddatetime]    DATETIME      NULL,
    [createddatetimeutc] DATETIME      NULL,
    [updateddatetime]    DATETIME      NULL,
    [updateddatetimeutc] DATETIME      NULL,
    CONSTRAINT [PK_tbljobeventdtl] PRIMARY KEY CLUSTERED ([job_event_dtl_id] ASC),
    CONSTRAINT [FK_tbljobeventdtl_job_process_id] FOREIGN KEY ([job_process_id]) REFERENCES [dbo].[tbljobprocessdtl] ([job_process_id])
);
GO

CREATE VIEW dbo.vw_tbljobprocesshdr
AS
(
	SELECT
		 PRO.process_id
		,PRO.process_name
		,PRO.run_frequency_lkupmdid
		,LKP1.lkuplist_name as run_frequency
		,PRO.refresh_status
		,PRO.last_refresh_dts
		,PRO.comments
		,PRO.active_flag
		,PRO.createddatetime
		,PRO.createddatetimeutc
		,PRO.updateddatetime
		,PRO.updateddatetimeutc
	FROM dbo.tbljobprocesshdr PRO (NOLOCK)
		INNER JOIN dbo.tbllkuplist LKP1 (NOLOCK)
			ON LKP1.lkuplist_mdid = PRO.run_frequency_lkupmdid
)
GO

CREATE VIEW dbo.vw_jobprocesssummary
AS
(
	SELECT
		 HDR.process_id
		,HDR.process_name
		,HDR.run_frequency
		,HDR.refresh_status
		,HDR.last_refresh_dts
		,CONVERT(VARCHAR(60),HDR.last_refresh_dts,109) as last_refresh_dts_display_txt
		,HDR.comments
		,DTL.job_process_id
		,DTL.job_type
		,DTL.job_nm
	FROM dbo.vw_tbljobprocesshdr HDR (NOLOCK)
		INNER JOIN dbo.tbljobprocessdtl DTL (NOLOCK)
			ON DTL.process_id = HDR.process_id
			AND DTL.active_flag = 1
	WHERE HDR.active_flag = 1
)
GO

CREATE VIEW dbo.vw_tblrechargetransaction
AS
(
	SELECT
		 RCH.recharge_id
		,RCH.user_guid
		,USR.user_email_id
		,RCH.reference_no
		,RCH.recharge_amt
		,RCH.recharge_mobileno
		,RCH.ext_operator_guid
		,OPR.operator_displayname
		,RCH.ext_opr_id
		,RCH.ext_api_call_status_message
		,RCH.ext_transaction_id
		,RCH.ext_transaction_desc_lkupmdid
		,STS.lkuplist_name as ext_transaction_desc
		,RCH.avail_withdrawal_amount
		,RCH.request_withdrawal_amount
		,RCH.balance_withdrawal_amount
		,RCH.cazhon_balance_amt
		,OPR.image_url
		,OPR.image_name
		,RCH.createddatetime
		,RCH.createddatetimeutc
		,RCH.updateddatetime
		,RCH.updateddatetimeutc
		,RCH.timestamp_cnt
	FROM dbo.tblrechargetransaction RCH (NOLOCK)
		INNER JOIN dbo.tbluser USR (NOLOCK)
			ON USR.user_guid = RCH.user_guid
		INNER JOIN dbo.tbloperator OPR (NOLOCK)
			ON OPR.operator_guid = RCH.ext_operator_guid
		INNER JOIN dbo.tbllkuplist STS (NOLOCK)
			ON STS.lkuplist_mdid = RCH.ext_transaction_desc_lkupmdid
)
GO

CREATE PROC dbo.sp_get_dashboard_automation_service_details
AS
BEGIN

SET NOCOUNT ON

	/* this proc get us the list of automation services has been scheduled and runnign */

	SELECT
		 process_id
		,process_name
		,run_frequency
		,refresh_status
		,last_refresh_dts
		,last_refresh_dts_display_txt
		,comments
		,job_process_id
		,job_type
		,job_nm
	FROM dbo.vw_jobprocesssummary

SET NOCOUNT OFF

END
GO

CREATE PROC dbo.sp_get_dashboard_chart_cazhon_business
(
	 @start_dt DATE = NULL
	,@end_dt DATE = NULL
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is called from Backfoffice Dashboard - Chart Section */

	--display last 7 days records if the call is from Dashboard otherwise as per start_dt and end_dt
	SELECT 
		 @start_dt =  CASE WHEN ISNULL(@start_dt,'') = '' THEN DATEADD(DD,-6,GETDATE()) ELSE @start_dt END
		,@end_dt =  CASE WHEN ISNULL(@end_dt,'') = '' THEN GETDATE() ELSE @end_dt END

	--drop temp table
	DROP TABLE IF EXISTS #t_tmp_dash_chart_cazhon_business, #t_tmp_dash_chart_cazhon_business_gpb

	CREATE TABLE #t_tmp_dash_chart_cazhon_business 
	(data_date DATE, total_sales_amt DECIMAL(28,2), total_cashback_amt DECIMAL(28,2), total_cazhon_commission_amt DECIMAL(28,2), total_user_earning_amt DECIMAL(28,2))

	DECLARE @run INT = 0, @run_dt DATE

	WHILE @run <= DATEDIFF(DD,@start_dt,@end_dt)
	BEGIN
		INSERT INTO #t_tmp_dash_chart_cazhon_business (data_date, total_sales_amt, total_cashback_amt, total_cazhon_commission_amt, total_user_earning_amt)
		SELECT DATEADD(DD,@run,@start_dt), 0, 0, 0, 0

		SELECT @run = @run + 1
	END

	--consolidate data from globalpostback
	SELECT
		 createddate_dt as data_date
		,subid
		,globalpostbackstatus
		,shoppingtripstatus
		,SUM(saleamount) as total_sales_amt
		,SUM(commission) as total_cashback_amt
		,CONVERT(DECIMAL(28,2),0) as total_user_earning_amt
	INTO #t_tmp_dash_chart_cazhon_business_gpb
	FROM dbo.vw_get_valid_globalpostback
	WHERE createddate_dt BETWEEN @start_dt AND @end_dt
	AND shoppingtripstatus IN ('Approved')
	GROUP BY createddate_dt, subid, globalpostbackstatus, shoppingtripstatus


	--get user earning amount from tblshoppingtrip based sub_id from gpb
	UPDATE GPB SET
		GPB.total_user_earning_amt = SHP.cashback_amt
	FROM #t_tmp_dash_chart_cazhon_business_gpb GPB
		INNER JOIN dbo.tblshoppingtrip SHP (NOLOCK)
			ON SHP.sub_id = GPB.subid

	IF @debug = 1
	BEGIN
		SELECT '#t_tmp_dash_chart_cazhon_business_gpb' '#t_tmp_dash_chart_cazhon_business_gpb',* FROM #t_tmp_dash_chart_cazhon_business_gpb
	END

	--update the data in final temp table
	UPDATE TMP SET
		 TMP.total_sales_amt = AMT.total_sales_amt
		,TMP.total_cashback_amt = AMT.total_cashback_amt
		,TMP.total_cazhon_commission_amt = AMT.total_cazhon_commission_amt
		,TMP.total_user_earning_amt = AMT.total_user_earning_amt
	FROM #t_tmp_dash_chart_cazhon_business TMP
		INNER JOIN
		(
			SELECT
				 data_date
				,SUM(total_sales_amt) as total_sales_amt
				,SUM(total_cashback_amt) as total_cashback_amt
				,ISNULL(SUM(total_cashback_amt),0) - ISNULL(SUM(total_user_earning_amt),0) as total_cazhon_commission_amt
				,SUM(total_user_earning_amt) as total_user_earning_amt
			FROM dbo.#t_tmp_dash_chart_cazhon_business_gpb
			GROUP BY data_date
		)AMT
		ON AMT.data_date = TMP.data_date

	--final result set
	SELECT 
		 data_date
		,total_sales_amt
		,total_cashback_amt
		,total_cazhon_commission_amt
		,total_user_earning_amt
	FROM #t_tmp_dash_chart_cazhon_business
	
SET NOCOUNT OFF

END
GO

CREATE PROC dbo.sp_get_dashboard_chart_newuser_txn
(
	 @start_dt DATE = NULL
	,@end_dt DATE = NULL
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is called from Backfoffice Dashboard - Chart Section */

	--display last 7 days records if the call is from Dashboard otherwise as per start_dt and end_dt
	SELECT 
		 @start_dt =  CASE WHEN ISNULL(@start_dt,'') = '' THEN DATEADD(DD,-6,GETDATE()) ELSE @start_dt END
		,@end_dt =  CASE WHEN ISNULL(@end_dt,'') = '' THEN GETDATE() ELSE @end_dt END

	--drop temp table
	DROP TABLE IF EXISTS #t_tmp_dash_chart_newuser_txn

	CREATE TABLE #t_tmp_dash_chart_newuser_txn (data_date DATE, new_users_cnt INT, user_total_txn INT, user_approved_txn INT)

	DECLARE @run INT = 0, @run_dt DATE

	WHILE @run <= DATEDIFF(DD,@start_dt,@end_dt)
	BEGIN
		INSERT INTO #t_tmp_dash_chart_newuser_txn (data_date)
		SELECT DATEADD(DD,@run,@start_dt)

		SELECT @run = @run + 1
	END

	--total user registered for the data_date
	UPDATE TMP SET
		TMP.new_users_cnt = ISNULL(USR.new_users_cnt,0)
	FROM #t_tmp_dash_chart_newuser_txn TMP
		LEFT JOIN
		(
			SELECT
				CONVERT(DATE,USR.createddatetime) as data_date, COUNT(1) as new_users_cnt
			FROM dbo.tbluser USR (NOLOCK)
			WHERE CONVERT(DATE,USR.createddatetime) BETWEEN @start_dt AND @end_dt
			GROUP BY CONVERT(DATE,USR.createddatetime)
		)USR
		ON USR.data_date = TMP.data_date

	--total shopping trip for the data_date
	UPDATE TMP SET
		TMP.user_total_txn = ISNULL(SHP.user_total_txn,0)
	FROM #t_tmp_dash_chart_newuser_txn TMP
		LEFT JOIN
		(
			SELECT
				CONVERT(DATE,SHP.createddatetime) as data_date, COUNT(1) as user_total_txn
			FROM dbo.tblshoppingtrip SHP (NOLOCK)
			WHERE CONVERT(DATE,SHP.createddatetime) BETWEEN @start_dt AND @end_dt
			GROUP BY CONVERT(DATE,SHP.createddatetime)
		)SHP
		ON SHP.data_date = TMP.data_date
		
	--total approved shopping trip for the data_date
	UPDATE TMP SET
		TMP.user_approved_txn = ISNULL(SHP.user_approved_txn,0)
	FROM #t_tmp_dash_chart_newuser_txn TMP
		LEFT JOIN
		(
			SELECT
				CONVERT(DATE,SHP.createddatetime) as data_date, COUNT(1) as user_approved_txn
			FROM dbo.tblshoppingtrip SHP (NOLOCK)
				INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
					ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
					AND LKP.lkuplist_code = '@shoppingtripstatus_approved'
			WHERE CONVERT(DATE,SHP.createddatetime) BETWEEN @start_dt AND @end_dt
			GROUP BY CONVERT(DATE,SHP.createddatetime)
		)SHP
		ON SHP.data_date = TMP.data_date
		
	--final result set
	SELECT 
		 data_date
		,new_users_cnt
		,user_total_txn
		,user_approved_txn
	FROM #t_tmp_dash_chart_newuser_txn

SET NOCOUNT OFF

END
GO

/*
	EXEC dbo.sp_get_dashboard_chart_topstores_txn '2020-01-01','2022-10-13',0
*/
CREATE PROC dbo.sp_get_dashboard_chart_topstores_txn
(
	 @start_dt DATE = NULL
	,@end_dt DATE = NULL
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is called from Backfoffice Dashboard - Chart Section */

	--drop temp table
	DROP TABLE IF EXISTS #t_tmp_dash_chart_topstores_txn_shp, #t_tmp_dash_chart_topstores_txn_gpb

	--display last 7 days records if the call is from Dashboard otherwise as per start_dt and end_dt
	SELECT 
		 @start_dt = CASE WHEN ISNULL(@start_dt,'') = '' THEN DATEADD(DD,-6,GETDATE()) ELSE @start_dt END
		,@end_dt = CASE WHEN ISNULL(@end_dt,'') = '' THEN GETDATE() ELSE @end_dt END

	--data consolidation from shoppingtrip
	SELECT
		 STO.store_mdid
		,STO.store_mdname
		,STO.store_name
		,COUNT(1) as total_clicks
		,SUM(CASE WHEN LKP.lkuplist_name = 'Approved' THEN 1 ELSE 0 END) as total_approved_txn
		,SUM(CASE WHEN LKP.lkuplist_name = 'Approved' THEN SHP.cashback_amt ELSE 0 END) as total_user_earning_amt
	INTO #t_tmp_dash_chart_topstores_txn_shp
	FROM dbo.tblshoppingtrip SHP (NOLOCK)
		INNER JOIN dbo.tblstore STO (NOLOCK)
			ON STO.store_mdid = SHP.store_mdid
		INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
			ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
	WHERE CONVERT(DATE,SHP.createddatetime) BETWEEN @start_dt AND @end_dt
	GROUP BY STO.store_mdid, STO.store_mdname, STO.store_name

	--data consolidation from globalpostback
	SELECT
		 GPB.store_mdid
		,GPB.store_mdname
		,GPB.store_name
		,SUM(GPB.saleamount) as total_sales_amt
		,SUM(GPB.commission) as total_cashback_amt
	INTO #t_tmp_dash_chart_topstores_txn_gpb
	FROM dbo.vw_get_valid_globalpostback GPB
	WHERE GPB.shoppingtripstatus IN ('Approved')
	GROUP BY GPB.store_mdid, GPB.store_mdname, GPB.store_name

	--debug stmnt
	IF @debug = 1
	BEGIN
		SELECT '#t_tmp_dash_chart_topstores_txn_shp' '#t_tmp_dash_chart_topstores_txn_shp',* FROM #t_tmp_dash_chart_topstores_txn_shp
		SELECT '#t_tmp_dash_chart_topstores_txn_gpb' '#t_tmp_dash_chart_topstores_txn_gpb',* FROM #t_tmp_dash_chart_topstores_txn_gpb
	END

	--final resultset
	SELECT
		 TOP 5
		 SHP.store_mdid, SHP.store_mdname, SHP.store_name, SHP.total_clicks, SHP.total_approved_txn
		,ISNULL(total_sales_amt,0) as total_sales_amt
		,ISNULL(GPB.total_cashback_amt,0) as total_cashback_amt
		,(ISNULL(GPB.total_cashback_amt,0) - SHP.total_user_earning_amt) as total_cazhon_commission_amt
		,SHP.total_user_earning_amt
	FROM #t_tmp_dash_chart_topstores_txn_shp SHP
		LEFT JOIN #t_tmp_dash_chart_topstores_txn_gpb GPB
			ON GPB.store_mdid = SHP.store_mdid
	ORDER BY SHP.total_user_earning_amt DESC

SET NOCOUNT OFF

END
GO

/*
	EXEC dbo.sp_get_dashboard_chart_userclicks
	EXEC dbo.sp_get_dashboard_chart_userclicks '20220201','20220228',0
*/
CREATE PROC dbo.sp_get_dashboard_chart_userclicks
(
	 @start_dt DATE = NULL
	,@end_dt DATE = NULL
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is called from Backfoffice Dashboard - Chart Section */

	--display last 7 days records if the call is from Dashboard otherwise as per start_dt and end_dt
	SELECT 
		 @start_dt =  CASE WHEN ISNULL(@start_dt,'') = '' THEN DATEADD(DD,-6,GETDATE()) ELSE @start_dt END
		,@end_dt =  CASE WHEN ISNULL(@end_dt,'') = '' THEN GETDATE() ELSE @end_dt END

	--drop temp table
	DROP TABLE IF EXISTS #t_tmp_dash_chart_userclicks, #t_tmp_dash_chart_userclicks_txn

	CREATE TABLE #t_tmp_dash_chart_userclicks (data_date DATE, total_clicks INT, total_cazhon_txn INT, total_user_txn INT, total_cazhon_approved_txn INT, total_user_approved_txn INT)

	DECLARE @run INT = 0, @run_dt DATE

	WHILE @run <= DATEDIFF(DD,@start_dt,@end_dt)
	BEGIN
		INSERT INTO #t_tmp_dash_chart_userclicks (data_date)
		SELECT DATEADD(DD,@run,@start_dt)

		SELECT @run = @run + 1
	END

	--consolidate shopping trip data
	SELECT
		 CONVERT(DATE,SHP.createddatetime) as data_date
		,CASE WHEN USR.user_email_id = 'dummy@cazhon.com' THEN 'CAZHON' ELSE 'USER' END as user_type
		,LKP.lkuplist_name as shoppingtrip_status
		,COUNT(SHP.shoppingtrip_id) as total_clicks
	INTO #t_tmp_dash_chart_userclicks_txn
	FROM dbo.tblshoppingtrip SHP (NOLOCK)
		INNER JOIN dbo.tbluser USR (NOLOCK)
			ON USR.user_guid = SHP.user_guid
		INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
			ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
	WHERE CONVERT(DATE,SHP.createddatetime) BETWEEN @start_dt AND @end_dt
	GROUP BY CONVERT(DATE,SHP.createddatetime), CASE WHEN USR.user_email_id = 'dummy@cazhon.com' THEN 'CAZHON' ELSE 'USER' END, LKP.lkuplist_name

	IF @debug = 1
	BEGIN
		SELECT @start_dt '@start_dt', @end_dt '@end_dt'
		SELECT '#t_tmp_dash_chart_userclicks_txn' '#t_tmp_dash_chart_userclicks_txn',* FROM #t_tmp_dash_chart_userclicks_txn
	END

	--total shopping trip clicks
	UPDATE TMP SET
		TMP.total_clicks = ISNULL(SHP.total_clicks,0)
	FROM #t_tmp_dash_chart_userclicks TMP
		LEFT JOIN (SELECT data_date, SUM(total_clicks) as total_clicks FROM #t_tmp_dash_chart_userclicks_txn GROUP BY data_date) SHP
			ON SHP.data_date = TMP.data_date

	--total shopping trip clicks for "dummy@cazhon.com"
	UPDATE TMP SET
		TMP.total_cazhon_txn = ISNULL(SHP.total_cazhon_txn,0)
	FROM #t_tmp_dash_chart_userclicks TMP
		LEFT JOIN (SELECT data_date, SUM(total_clicks) as total_cazhon_txn FROM #t_tmp_dash_chart_userclicks_txn  WHERE user_type = 'CAZHON' GROUP BY data_date) SHP
			ON SHP.data_date = TMP.data_date

	--total shopping trip clicks for cazhon users
	UPDATE TMP SET
		TMP.total_user_txn = ISNULL(SHP.total_user_txn,0)
	FROM #t_tmp_dash_chart_userclicks TMP
		LEFT JOIN (SELECT data_date, SUM(total_clicks) as total_user_txn FROM #t_tmp_dash_chart_userclicks_txn  WHERE user_type = 'USER' GROUP BY data_date) SHP
			ON SHP.data_date = TMP.data_date

	--total shopping trip clicks for "dummy@cazhon.com" approved txns
	UPDATE TMP SET
		TMP.total_cazhon_approved_txn = ISNULL(SHP.total_cazhon_approved_txn,0)
	FROM #t_tmp_dash_chart_userclicks TMP
		LEFT JOIN (SELECT data_date, SUM(total_clicks) as total_cazhon_approved_txn FROM #t_tmp_dash_chart_userclicks_txn  
						WHERE user_type = 'CAZHON' and shoppingtrip_status = 'Approved' GROUP BY data_date) SHP
			ON SHP.data_date = TMP.data_date

	--total shopping trip clicks for cazhon approved txns
	UPDATE TMP SET
		TMP.total_user_approved_txn = ISNULL(SHP.total_user_approved_txn,0)
	FROM #t_tmp_dash_chart_userclicks TMP
		LEFT JOIN (SELECT data_date, SUM(total_clicks) as total_user_approved_txn FROM #t_tmp_dash_chart_userclicks_txn  
						WHERE user_type = 'USER' and shoppingtrip_status = 'Approved' GROUP BY data_date) SHP
			ON SHP.data_date = TMP.data_date

	--final result set
	SELECT 
		 data_date
		,total_clicks
		,total_cazhon_txn
		,total_user_txn
		,total_cazhon_approved_txn
		,total_user_approved_txn
	FROM #t_tmp_dash_chart_userclicks

SET NOCOUNT OFF

END
GO

CREATE PROC dbo.sp_get_dashboard_missingcashbackrequest
AS
BEGIN

SET NOCOUNT ON

	/* this proc gets us the list of missing cashback requests for past 10 days */

	SELECT
		 CONVERT(VARCHAR(10),MIS.createddatetime,103) as request_submitted_date
		,LKP.lkuplist_name as missingcashback_status
		,MIS.missingcashback_guid
		,MIS.user_guid
		,USR.user_email_id
		,USR.phone_number
		,MIS.shoppingtrip_id
		,STO.store_name
		,MIS.billing_amt
		,MIS.cashback_amt
		,MIS.user_cmt
		,MIS.approved_amt
		,MIS.admin_cmt
		 
	FROM dbo.tblmissingcashback MIS (NOLOCK)
		INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
			ON LKP.lkuplist_mdid = MIS.missingcashbackstatus_lkupmdid
		INNER JOIN dbo.tbluser USR (NOLOCK)
			ON USR.user_guid = MIS.user_guid
		INNER JOIN dbo.tblshoppingtrip SHP (NOLOCK)
			ON SHP.shoppingtrip_id = MIS.shoppingtrip_id
		INNER JOIN dbo.tblstore STO (NOLOCK)
			ON STO.store_mdid = SHP.store_mdid
	WHERE DATEDIFF(DD,MIS.createddatetime, GETDATE()) BETWEEN 1 AND 100
	ORDER BY MIS.createddatetime DESC

SET NOCOUNT OFF

END
GO

CREATE PROC dbo.sp_get_dashboard_thirdparty_apibalancestatus
AS
BEGIN

SET NOCOUNT ON

	/* this proc gets us the list of 3rd party api services and their credit checking urls */

	SELECT
		 'http://fastsms.fitnesshunt.in/api/v1/balance?api-key=hZPw5spkDz4XMpkUtnhtkTBaVRE3DF2OMYU7ewbg' as sms_credits_url
		,'' as mobile_recharge_credits_url

SET NOCOUNT OFF

END
GO

/*
	EXEC dbo.sp_get_dashboard_topusers @no_of_user = 5
*/
CREATE PROC dbo.sp_get_dashboard_topusers
(
	@no_of_user INT = 5
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc display top 'n' users based on the total earning/cashback received - by default, this display TOP 5 USES */

	SELECT
		 user_guid
		,user_email_id
		,lifetime_cashback_amt
		,available_withdrawal_cash_amt
		,welcomebonus_amt
		,referral_amt
		,sales_amt
		,shoppingtrip_earning_amt
		,cash_withdrawn_approved_amt
		,cash_withdrawn_processing_amt
	FROM
	(
		SELECT
			 ROW_NUMBER() OVER (ORDER BY TXN.shoppingtrip_earning_amt DESC) as user_earning_order
			,TXN.user_guid
			,TXN.user_email_id
			,TXN.lifetime_cashback_amt
			,TXN.available_withdrawal_cash_amt
			,TXN.welcomebonus_amt
			,TXN.referral_amt
			,TXN.sales_amt
			,TXN.shoppingtrip_earning_amt
			,TXN.cash_withdrawn_approved_amt
			,TXN.cash_withdrawn_processing_amt 
		FROM dbo.vw_user_transaction_summary TXN
	)TMP
	WHERE TMP.user_earning_order <= @no_of_user

SET NOCOUNT OFF

END
GO

--sp_get_dashboard_totalbusiness '2022-01-01','2022-10-01'

CREATE PROC dbo.sp_get_dashboard_totalbusiness
(
	 @start_dt DATE = NULL
	,@end_dt DATE = NULL
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is called from Backfoffice Dashboard - Chart Section */

	--display last 7 days records if the call is from Dashboard otherwise as per start_dt and end_dt
	SELECT 
		 @start_dt =  CASE WHEN ISNULL(@start_dt,'') = '' THEN DATEADD(DD,-6,GETDATE()) ELSE @start_dt END
		,@end_dt =  CASE WHEN ISNULL(@end_dt,'') = '' THEN GETDATE() ELSE @end_dt END

	--drop temp table
	DROP TABLE IF EXISTS #t_tmp_dash_chart_totalbusiness_global_txn, #t_tmp_dash_chart_totalbusiness_missing_txn,#t_tmp_dash_chart_totalbusiness_txn

	CREATE TABLE #t_tmp_dash_chart_totalbusiness(data_date DATE, total_sales INT, cazhon_commission INT, user_commission INT)

	DECLARE @run INT = 0, @run_dt DATE

	WHILE @run <= DATEDIFF(DD,@start_dt,@end_dt)
	BEGIN
		INSERT INTO #t_tmp_dash_chart_totalbusiness (data_date)
		SELECT DATEADD(DD,@run,@start_dt)

		SELECT @run = @run + 1
	END

	-- consolidating global post back data
	SELECT
		 CONVERT(DATE,SHP.createddatetime) as data_date
		,SUM(CAST(TSG.saleamount AS INT)) as globalsales
		,SUM(CAST(TSG.commission AS INT)) as globalcommission
		,TSG.subid
	INTO #t_tmp_dash_chart_totalbusiness_global_txn
	FROM dbo.tblshoppingtrip SHP (NOLOCK)
		INNER JOIN dbo.tblglobalpostback TSG (NOLOCK)
			ON SHP.sub_id = TSG.subid
	WHERE CONVERT(DATE,SHP.createddatetime) BETWEEN @start_dt AND @end_dt
	GROUP BY CONVERT(DATE,SHP.createddatetime),TSG.subid

		-- consolidate shopping trip data
	SELECT
		 CONVERT(DATE,TMC.createddatetime) as data_date
		,SUM(CAST(TMC.billing_amt AS INT)) as missingsales
		,SUM(CAST(TMC.approved_amt AS INT)) as missingcommission
	INTO #t_tmp_dash_chart_totalbusiness_missing_txn
	FROM dbo.tblmissingcashback TMC (NOLOCK)
		INNER JOIN dbo.tbllkuplist TLK (NOLOCK)
			ON TLK.lkuplist_mdid = TMC.missingcashbackstatus_lkupmdid
	WHERE CONVERT(DATE,TMC.createddatetime) BETWEEN @start_dt AND @end_dt
	GROUP BY CONVERT(DATE,TMC.createddatetime)

	IF @debug = 1
	BEGIN
		SELECT @start_dt '@start_dt', @end_dt '@end_dt'
		SELECT '##t_tmp_dash_chart_totalbusiness' '##t_tmp_dash_chart_totalbusiness',* FROM #t_tmp_dash_chart_totalbusiness
	END


	--total sales for the data_date
	UPDATE TMP SET
		TMP.total_sales = ISNULL(TSG.globalsales,0) + ISNULL(TMC.missingsales,0)
	FROM #t_tmp_dash_chart_totalbusiness TMP
	LEFT JOIN (SELECT data_date, SUM(globalsales) as globalsales FROM #t_tmp_dash_chart_totalbusiness_global_txn GROUP BY data_date) TSG
		ON TSG.data_date = TMP.data_date
	LEFT JOIN (SELECT data_date, SUM(missingsales) as missingsales FROM #t_tmp_dash_chart_totalbusiness_missing_txn GROUP BY data_date) TMC
		ON TMC.data_date = TMP.data_date

	--cazhon commission for the data_date
	UPDATE TMP SET
		TMP.cazhon_commission = ISNULL(TSG.globalcommission,0) + ISNULL(TMC.missingcommission,0)
	FROM #t_tmp_dash_chart_totalbusiness TMP
	LEFT JOIN (SELECT data_date, SUM(globalcommission) as globalcommission FROM #t_tmp_dash_chart_totalbusiness_global_txn GROUP BY data_date) TSG
		ON TSG.data_date = TMP.data_date
	LEFT JOIN (SELECT data_date, SUM(missingcommission) as missingcommission FROM #t_tmp_dash_chart_totalbusiness_missing_txn GROUP BY data_date) TMC
		ON TMC.data_date = TMP.data_date


	--users commission for the data_date
	UPDATE TMP SET
		TMP.user_commission = (ISNULL(TSG.globalcommission,0) + ISNULL(TMC.missingcommission,0))
	FROM #t_tmp_dash_chart_totalbusiness TMP
	LEFT JOIN (SELECT data_date, SUM(globalcommission) as globalcommission FROM #t_tmp_dash_chart_totalbusiness_global_txn GROUP BY data_date) TSG
		ON TSG.data_date = TMP.data_date
	LEFT JOIN (SELECT data_date, SUM(missingcommission) as missingcommission FROM #t_tmp_dash_chart_totalbusiness_missing_txn GROUP BY data_date) TMC
		ON TMC.data_date = TMP.data_date

	--final result set
	SELECT 
		 data_date
		,total_sales
		,cazhon_commission
		,user_commission
	FROM #t_tmp_dash_chart_totalbusiness TMP

SET NOCOUNT OFF

END
GO

CREATE PROC dbo.sp_get_dashboard_totaluserpayments
AS
BEGIN

SET NOCOUNT ON

	/* this proc gets us the list of payment status with amount */

	SELECT
		 LKP.lkuplist_name
		,SUM(PAY.request_withdrawal_amount) as payment_amount
		,COUNT(1) as no_of_payment_requests
		,COUNT(DISTINCT user_guid) as no_of_unique_users
	FROM dbo.tbluserpayment PAY (NOLOCK)
		INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
			ON LKP.lkuplist_mdid = PAY.payment_status_lkupid
	WHERE PAY.activeflag = 1
	GROUP BY LKP.lkuplist_name

SET NOCOUNT OFF

END
GO

/*
	SELECT * FROM dbo.tbluser WHERE user_email_id LIKE '%cz.pradeepp@gmail.com%'
	EXEC dbo.sp_get_recharge_transaction 'F60242A9-C1F6-4A20-B097-7B70BF592633'
*/
CREATE PROCEDURE dbo.sp_get_recharge_transaction
(
	@user_guid VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used to display all the recharge transactions for a USER_GUID in User > Accounts > Recharge History */
	
	SELECT
		 TRC.recharge_id
		,TRC.user_guid
		,TRC.user_email_id
		,TRC.reference_no
		,TRC.recharge_amt
		,TRC.recharge_mobileno
		,TRC.ext_operator_guid
		,TRC.operator_displayname as operator_name
		,TRC.ext_opr_id
		,TRC.ext_api_call_status_message
		,TRC.ext_transaction_id
		,TRC.ext_transaction_desc_lkupmdid
		,TRC.ext_transaction_desc
		,TRC.avail_withdrawal_amount
		,TRC.request_withdrawal_amount
		,TRC.balance_withdrawal_amount
		,TRC.image_url
		,TRC.image_name
		,'Recharged On' as display_txt
		,dbo.udf_get_displayformat_date(TRC.createddatetime) as display_value
	FROM dbo.vw_tblrechargetransaction TRC (NOLOCK)
	WHERE TRC.user_guid	= @user_guid
	ORDER BY TRC.recharge_id DESC

SET NOCOUNT OFF
	 
END
GO

--select  * from tbllkupgrroupcode b where lkupgroupcode_code like '@sectionstoreorderby%'
--select  * from tbllkuplist b where lkuplist_code like '@sectionstoreorderby%' order by createddatetime 
--EXEC dbo.sp_get_sectionstorelist_orderby @lkuplist_mdid = 'a8be4529-5d94-4316-a23e-7c484f6bae2f'
CREATE PROC dbo.sp_get_sectionstorelist_orderby
(
	@lkuplist_mdid VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used at Back Office to order the stores within each section/segment */

	DECLARE
		@sectionstore VARCHAR(100)

	--get section name from lkuplist table
	SELECT
		@sectionstore = lkuplist_name FROM dbo.tbllkuplist (NOLOCK)	WHERE lkuplist_mdid = @lkuplist_mdid

	--temp table to hold final result
	DROP TABLE IF EXISTS #t_tmp_sectionstorelist_orderby, #t_tmp_topcashbackdeals, #t_tmp_storemeta

	CREATE TABLE #t_tmp_sectionstorelist_orderby  (section_name VARCHAR(100), store_mdid VARCHAR(100), store_mdname VARCHAR(500), store_name VARCHAR(100), order_by INT)

	CREATE TABLE #t_tmp_proc_call
	(
		 store_mdid VARCHAR(100),			storecampaign_guid VARCHAR(100),			store_name VARCHAR(500),			store_mdname VARCHAR(500),		storeoffer_guid VARCHAR(100), 
		 dealtype_guid VARCHAR(100),		dealtype VARCHAR(30),						offer_title VARCHAR(1000),			offer_end_date VARCHAR(10),		offer_coupon_code VARCHAR(50), 
		 image_url VARCHAR(1000),			image_name VARCHAR(200),					store_type VARCHAR(100),			cash_back_desc VARCHAR(100),	total_coupons VARCHAR(100), 
		 total_offers VARCHAR(100),			banner_small_name VARCHAR(50),				color_code VARCHAR(30),				design_type VARCHAR(30),		segment_type VARCHAR(30),
		 category_type VARCHAR(30),			category_desc VARCHAR(1000),				order_by INT
	)

	--get store meta
	SELECT 
		DISTINCT 
		store_mdid, store_mdname, store_name, topcashbackdeals_orderby, todayspopulardeals_orderby, foodcategory_orderby, dailydeals_orderby,
		travelcategory_orderby, dealsoftheweek_orderby, topstoresearch_orderby
	INTO #t_tmp_storemeta
	FROM dbo.tblstoremeta (NOLOCK)

	--call respective stored proc and get the details
	IF @sectionstore = 'Top Cash Back Deals'
	BEGIN

		INSERT INTO #t_tmp_proc_call 
		(store_mdid, storecampaign_guid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_coupons, total_offers)
		EXEC dbo.sp_get_topcashbackdeals

		--update order by 
		UPDATE TMP SET
			TMP.order_by = STO.topcashbackdeals_orderby
		FROM #t_tmp_proc_call TMP
			INNER JOIN #t_tmp_storemeta STO
				ON STO.store_mdid = TMP.store_mdid

	END
	ELSE IF @sectionstore = 'Todays Popular Deals'
	BEGIN
		INSERT INTO #t_tmp_proc_call
		(
			 store_mdid, storecampaign_guid, store_name, store_mdname, storeoffer_guid, dealtype_guid, dealtype, offer_title, cash_back_desc
			,offer_end_date, offer_coupon_code, image_url, image_name, banner_small_name
		)
		EXEC dbo.sp_get_todayspopulardeals

		--update order by 
		UPDATE TMP SET
			TMP.order_by = STO.todayspopulardeals_orderby
		FROM #t_tmp_proc_call TMP
			INNER JOIN #t_tmp_storemeta STO
				ON STO.store_mdid = TMP.store_mdid
	END
	ELSE IF @sectionstore IN ( 'Food Category', 'Daily Deals', 'Travel Category', 'Deals of the week')
	BEGIN
		INSERT INTO #t_tmp_proc_call
		(
			design_type, segment_type, category_type, category_desc, store_mdid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_offers, color_code
		)
		EXEC dbo.sp_get_storebysegmenttype

		DELETE FROM #t_tmp_proc_call WHERE category_type <> @sectionstore

		--update order by 
		UPDATE TMP SET
			TMP.order_by = CASE 
								WHEN @sectionstore =  'Food Category'		THEN STO.foodcategory_orderby
								WHEN @sectionstore =  'Daily Deals'			THEN STO.dailydeals_orderby
								WHEN @sectionstore =  'Travel Category'		THEN STO.travelcategory_orderby
								WHEN @sectionstore =  'Deals of the week'	THEN STO.dealsoftheweek_orderby
								ELSE TMP.order_by
							END
		FROM #t_tmp_proc_call TMP
			INNER JOIN #t_tmp_storemeta STO
				ON STO.store_mdid = TMP.store_mdid

	END
	ELSE IF @sectionstore = 'Top Store Search'
	BEGIN
		INSERT INTO #t_tmp_proc_call 
		(store_mdid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_offers, color_code)
		EXEC dbo.sp_get_search_topstores

		--update order by 
		UPDATE TMP SET
			TMP.order_by = STO.topstoresearch_orderby
		FROM #t_tmp_proc_call TMP
			INNER JOIN #t_tmp_storemeta STO
				ON STO.store_mdid = TMP.store_mdid

	END

	--assign the data to final table
	INSERT INTO #t_tmp_sectionstorelist_orderby (section_name, store_mdid, store_mdname, store_name, order_by)
	SELECT @sectionstore as section_name, store_mdid, store_mdname, store_name, order_by FROM #t_tmp_proc_call

	SELECT 
		 section_name
		,store_mdid
		,store_mdname
		,store_name
		,order_by
	FROM #t_tmp_sectionstorelist_orderby
	ORDER BY order_by, store_mdname

SET NOCOUNT OFF

END
GO

CREATE PROC dbo.sp_refresh_storemeta
AS
BEGIN

SET NOCOUNT ON

	/* this proc would be called when there is a new store insertion */

	DROP TABLE IF EXISTS #t_tmp_vendor_list

	--cross join vendor vs store
	SELECT
		 LKP.lkuplist_mdid as vendor_name_guid
		,LKP.lkuplist_name as vendor_name
		,STO.store_mdid
		,STO.store_mdname
		,STO.store_name
	INTO #t_tmp_vendor_list 
	FROM dbo.tbllkuplist LKP (NOLOCK)
		CROSS APPLY (SELECT store_mdid, store_mdname, store_name FROM dbo.tblstore (NOLOCK) WHERE active_flag = 1) STO
	WHERE LKP.lkuplist_code LIKE '@vendorname%' 
	AND LKP.active_flag = 1

	--insert dbo.tblstoremeta
	INSERT INTO dbo.tblstoremeta (store_mdid, store_mdname, store_name, vendor_name, vendor_name_guid, active_flag, createddatetime, createddatetimeutc)
	SELECT
		VEN.store_mdid, VEN.store_mdname, VEN.store_name, VEN.vendor_name, VEN.vendor_name_guid, 1, GETDATE(), GETUTCDATE()
	FROM #t_tmp_vendor_list VEN
		LEFT JOIN dbo.tblstoremeta MET (NOLOCK)
			ON MET.store_mdid = VEN.store_mdid
			AND MET.vendor_name_guid = VEN.vendor_name_guid
	WHERE MET.store_meta_id IS NULL
	ORDER BY VEN.store_mdname, VEN.vendor_name

	PRINT 'No: of records inserted into dbo.tblstoremeta : ' + CONVERT(VARCHAR,@@ROWCOUNT)

	--update vendor_store_name from dbo.tblcouponfeed (vendor data feed)
	UPDATE MET SET MET.vendor_store_name = VEN.vendor
	FROM dbo.tblstoremeta MET
		INNER JOIN ( SELECT DISTINCT store_name, vendor from tblcouponfeed (NOLOCK) ) VEN
			ON VEN.store_name = MET.store_name
			AND VEN.vendor = MET.vendor_name
	WHERE MET.vendor_store_name IS NULL

	PRINT 'No: of records updated with vendor_store_name in dbo.tblstoremeta : ' + CONVERT(VARCHAR,@@ROWCOUNT)

SET NOCOUNT OFF

END
GO

/*
	DECLARE @job_event_dtl_id BIGINT
	EXEC dbo.sp_save_job_event
		 @job_nm = 'dbo.sp_update_couponfeed_job'
		,@event_dt = '2022-07-22'
		,@refresh_status = 'Completed'
		,@job_event_dtl_id = @job_event_dtl_id OUTPUT
		,@debug = 1
	SELECT @job_event_dtl_id ' @job_event_dtl_id'
*/
CREATE PROC dbo.sp_save_job_event
(
	 @job_nm VARCHAR(1000)
	,@event_dt DATE
	,@refresh_status VARCHAR(100)
	,@job_event_dtl_id BIGINT OUTPUT
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	BEGIN TRY

		DECLARE 
			@process_id INT, @job_process_id BIGINT, @current_dts DATETIME = GETDATE()

		--get process_id, job_process_id from job process detail
		SELECT @process_id = process_id, @job_process_id = job_process_id FROM dbo.tbljobprocessdtl (NOLOCK) WHERE job_nm = @job_nm and active_flag = 1

		IF @refresh_status = 'In-Progress'
		BEGIN
			DECLARE 
				@job_event_dtl_id_tbl TABLE (job_event_dtl_id BIGINT)

			--capture the inprogress status in dbo.tbljobeventdtl
			INSERT INTO dbo.tbljobeventdtl
			(
				 job_process_id
				,event_dt
				,start_dts
				,refresh_status
				,createddatetime
				,createddatetimeutc
			)
			OUTPUT INSERTED.job_event_dtl_id INTO @job_event_dtl_id_tbl
			SELECT
				 @job_process_id
				,@event_dt
				,@current_dts
				,@refresh_status
				,GETDATE()
				,GETUTCDATE()

			PRINT 'No: of records inserted into dbo.tbljobeventdtl : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			SELECT @job_event_dtl_id = job_event_dtl_id FROM @job_event_dtl_id_tbl
		END
		ELSE
		BEGIN
			--capture the status in dbo.tbljobeventdtl
			UPDATE DTL SET
				 DTL.end_dts = @current_dts
				,DTL.duration_min = DATEDIFF(MM,DTL.start_dts,@current_dts)
				,DTL.refresh_status = @refresh_status
				,DTL.updateddatetime = GETDATE()
				,DTL.updateddatetimeutc = GETUTCDATE()
			FROM dbo.tbljobeventdtl DTL
			WHERE DTL.job_event_dtl_id IN (SELECT MAX(job_event_dtl_id) FROM dbo.tbljobeventdtl (NOLOCK) WHERE job_process_id = @job_process_id)
			AND DTL.end_dts IS NULL

			PRINT 'No: of records updated in dbo.tbljobeventdtl : ' + CONVERT(VARCHAR,@@ROWCOUNT)
		END

		--update the refresh status in job process hdr table
		--update the final refresh status to the header once all the jobs have been completed

		DECLARE
			@max_job_process_id INT, @no_of_jobs INT, @no_of_completed_jobs INT, @refresh_status_final VARCHAR(100)

		SELECT @max_job_process_id = MAX(job_process_id), @no_of_jobs = COUNT(1) FROM dbo.tbljobprocessdtl (NOLOCK) WHERE process_id = @process_id and active_flag = 1

		SELECT @no_of_completed_jobs = COUNT(1)
		FROM
		(
			SELECT
				EVN.refresh_status, RANK() OVER (PARTITION BY PRO.job_process_id ORDER BY EVN.start_dts DESC) as most_recent_run_of_jobs
			FROM dbo.tbljobprocessdtl PRO (NOLOCK)
				INNER JOIN dbo.tbljobeventdtl EVN (NOLOCK)
					ON EVN.job_process_id = PRO.job_process_id
			WHERE PRO.process_id = @process_id
		)STS
		WHERE STS.most_recent_run_of_jobs = 1 AND STS.refresh_status = 'Completed'
	
		--derive the final status cd
		SELECT
			@refresh_status_final = CASE	
										WHEN @job_process_id = @max_job_process_id AND @no_of_jobs = @no_of_completed_jobs
										THEN 'Completed'
										WHEN @refresh_status IN ('In-Progress','Error')
										THEN @refresh_status
										ELSE NULL
									END
	
		IF @debug = 1
		BEGIN
			SELECT 
				@no_of_completed_jobs '@no_of_completed_jobs', @refresh_status_final '@refresh_status_final', @refresh_status '@refresh_status', 
				@job_process_id '@job_process_id', @max_job_process_id '@max_job_process_id'
		END

		--update the final status in job process hdr table 
		UPDATE HDR SET
			 HDR.refresh_status = ISNULL(@refresh_status_final, HDR.refresh_status)
			,HDR.last_refresh_dts = CASE 
										WHEN ISNULL(@refresh_status_final,'') IN ('In-Progress','Error','')
										THEN HDR.last_refresh_dts
										ELSE @current_dts
									END
		FROM dbo.tbljobprocesshdr HDR
		WHERE HDR.process_id = @process_id

		PRINT 'No: of records updated in dbo.tbljobprocesshdr : ' + CONVERT(VARCHAR,@@ROWCOUNT)
	
	END TRY
	BEGIN CATCH
		
		DECLARE @error_ln INT, @error_msg VARCHAR(500)
			
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()
		RAISERROR('%s',16,1,@error_msg)

		--SELECT @status = 0--failure

	END CATCH

SET NOCOUNT OFF

END
GO

CREATE PROC dbo.sp_save_trackingtemp
AS
BEGIN

SET NOCOUNT ON

INSERT INTO dbo.tbltrackingtemp
(
 [Current Date]
,[user_with_shopping_trip_click]
,[user_with_shopping_complete]
,[user_one_shopping_complete]
,[user_two_shopping_complete]
,[user_three_shopping_complete]
,[user_four_shopping_complete]
,[user_five_shopping_complete]
,[user_five+_shopping_complete]
)
SELECT	CAST(GETDATE() AS DATE) As 'Current Date',
		COUNT(1) As 'user_with_shopping_trip_click',
		SUM(CASE WHEN shopping_complete > 0 THEN 1 ELSE 0 END) As 'user_with_shopping_complete',
		SUM(CASE WHEN shopping_complete =1  THEN 1 ELSE 0 END) As 'user_one_shopping_complete',
		SUM(CASE WHEN shopping_complete =2  THEN 1 ELSE 0 END) As 'user_two_shopping_complete',
		SUM(CASE WHEN shopping_complete =3  THEN 1 ELSE 0 END) As 'user_three_shopping_complete',
		SUM(CASE WHEN shopping_complete =4  THEN 1 ELSE 0 END) As 'user_four_shopping_complete',
		SUM(CASE WHEN shopping_complete =5  THEN 1 ELSE 0 END) As 'user_five_shopping_complete',
		SUM(CASE WHEN shopping_complete >5  THEN 1 ELSE 0 END) As 'user_five+_shopping_complete
'
FROM 
(

		select	USR.user_email_id	,
				USR.phone_number ,
				COUNT(DISTINCT ShoppingDate) 'visit_on_diff_dates',
				USR.joined_date,
				MIN(ShoppingDate) 'first_visit_date',
				MAX(ShoppingDate) 'last_visit_date',
				COUNT(1)	total_click						, 

				SUM(shopping_complete) shopping_complete	,
				SUM(cashback_amt) as 'total_cashback',
				SUM(DISTINCT lifetime_cash_back_amt) as lifetime_cash_back_amt,
				SUM(DISTINCT available_withdrawl_cash_amt) as available_withdrawl_cash_amt,
				CONVERT(numeric(18,2),(CONVERT(numeric(18,2),SUM(shopping_complete)) / CONVERT(numeric(18,2),COUNT(1))) *100) 'shopping_complete_percentage'  
		from	 (
					SELECT			DISTINCT 
									CONVERT(DATE,USR.joined_date,101) joined_date,
									CONVERT(DATE,USR.createddatetime,101) ShoppingDate,
									USR.user_email_id	,
									USR.phone_number	,
									USR.store_mdname	,
									CASE WHEN cashback_amt > 0 THEN 1 ELSE 0 END as shopping_complete,
									lifetime_cash_back_amt,
									available_withdrawl_cash_amt,
									cashback_amt
					FROM			[dbo].[vw_merge_user_shoppintrip] 	USR
					where			USR.user_email_id not in ('dummy@cazhon.com','gmkprabhu1983@gmail.com','gunasekaranmkp@gmail.com',			
																'jananisai0417@gmail.com',
																'yoghapriya2212@gmail.com',
																'wr2shanu@gmail.com',
																'prasavenki@gmail.com',
																'rose.abbualu@gmail.com',
																'cz.praveenkumar@gmail.com',
																'cz.jagan@gmail.com',
																'cz.thenmozhi@gmail.com',
																'cz.vimalkumar@gmail.com',
																'cz.santhoshm@gmail.com',
																'cz.divyabharathi@gmail.com',
																'cz.nanthini@gmail.com',
																'cz.anjalicz@gmail.com',
																'divyaslm1125@gmail.com',
																'gunasekaranmkp@gmail.com',
																'mgunasekaran@wayfair.com',
																'developer@cazhon.com','m.elango81@gmail.com', 
																'bala16@gmail.com',
																'bala11@gmail.com',
																'bala12@gmail.com',
																'bala21@gmail.com',
																'bala22@gmail.com',
																'bala14@gmail.com',
																'bala@gmail.com',
																'crazy@yahoo.com','cz.aramya@gmail.com','cz.sakthig@gmail.com','cz.harim@gmail.com'
																		)
				) USR
		--LEFT JOIN dbo.tbluserpayment PYT
		--ON PYT.user_guid = PYT.user_guid
		--WHERE ShoppingDate >= '2022-09-07'
		Group by joined_date,user_email_id,USR.phone_number
		--HAVING COUNT(DISTINCT ShoppingDate) > 1 --and SUM(cashback_amt) >0
		--order by last_visit_date desc
		--order by shopping_complete desc
) A

SET NOCOUNT OFF

END
GO

/*
	DECLARE @status INT
	EXEC dbo.sp_update_notification_list
		 @notification_list_mdid  = '5A5B66A9-9731-4DE0-B271-5F745A2560FB'
		,@notification_type_mdid = 'd45d1051-96e4-4f8f-b757-bce472118a22'
		,@notification_title = 'Notify 2 - SPK'
		,@notification_description = 'dfhdsdfjsdj - SPK'
		,@open_new_tab = 1
		,@redirect_url = 'www.google.com/'
		,@image_url = 'https://s3.ap-south-1.amazonaws.com/www.dev.cazhon.com/assets/images/notification/'
		,@image_name = 'cazhon_alert.jpg'
		,@start_date = '2022-09-01'
		,@end_date = '2022-09-10'
		,@notification_publish_type_mdid = '545598da-9f42-4cec-9cae-3401021ab027'
		,@status = @status OUTPUT
*/
CREATE PROC dbo.sp_update_notification_list
(
	 @notification_list_mdid VARCHAR(100)
	,@notification_type_mdid VARCHAR(100)
	,@notification_title VARCHAR(200)
	,@notification_description VARCHAR(MAX)
	,@open_new_tab BIT
	,@redirect_url VARCHAR(MAX)
	,@image_url VARCHAR(MAX)
	,@image_name VARCHAR(255)
	,@start_date DATE
	,@end_date DATE
	,@notification_publish_type_mdid VARCHAR(100)
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used to update notification list details in dbo.tblnotificationlist */

	SELECT @status = 1 --success

	BEGIN TRY

		IF @start_date > @end_date
		BEGIN
			RAISERROR('Start Date must be lesser than End Date',16,1)
			RETURN
		END

		IF EXISTS (SELECT 1 FROM dbo.tblnotificationlist LIS (NOLOCK) INNER JOIN dbo.tbllkuplist LKP (NOLOCK) 
						ON LKP.lkuplist_mdid = LIS.notification_type_mdid AND LKP.lkuplist_code LIKE '@notificationtype%'
					WHERE LIS.notification_type_mdid = @notification_type_mdid AND LIS.notification_title = @notification_title 
					AND LIS.active_flag = 1 AND (@start_date BETWEEN LIS.start_date AND LIS.end_date OR @end_date BETWEEN LIS.start_date AND LIS.end_date)
					AND LIS.notification_list_mdid <> @notification_list_mdid)
		BEGIN
			RAISERROR('Notification is already available for the same combination',16,1)
			RETURN
		END	

		IF NOT EXISTS(SELECT 1 FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code = '@notificationpublishtype_allusers' AND lkuplist_mdid = @notification_publish_type_mdid)
		BEGIN
			RAISERROR('Notification Publish Type must be "All Users"',16,1)
			RETURN
		END

		/* update the details in the dbo.tblnotificationlist based on input from Back Office UI */

		UPDATE NOI SET
			 NOI.notification_type_mdid = @notification_type_mdid
			,NOI.notification_title = @notification_title
			,NOI.notification_description = @notification_description
			,NOI.open_new_tab = @open_new_tab
			,NOI.redirect_url = @redirect_url
			,NOI.image_url = @image_url
			,NOI.image_name = @image_name
			,NOI.start_date = @start_date
			,NOI.end_date = @end_date
			,NOI.notification_publish_type_mdid = @notification_publish_type_mdid
			,NOI.updated_by = 'ADMIN'
			,NOI.updateddatetime = GETDATE()
			,NOI.updateddatetimeutc = GETUTCDATE()
		FROM dbo.tblnotificationlist NOI
		WHERE NOI.notification_list_mdid = @notification_list_mdid
		AND NOI.active_flag = 1

		PRINT 'No: of records updated in dbo.tblnotificationtype : ' + CONVERT(VARCHAR,@@ROWCOUNT)

		IF @@ERROR = 0
			SELECT @status = 1 --success
		ELSE
			SELECT @status = 0 --failure
	
	END TRY
	BEGIN CATCH

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure
	
	END CATCH

SET NOCOUNT OFF

END
GO


/*
	DECLARE @recharge_transaction_status dbo.typ_recharge_transaction_status, @status INT 

	INSERT INTO @recharge_transaction_status (recharge_id, ext_transaction_id, ext_transaction_desc, ext_status_message)
	--SELECT 1,24092239,'TX-SUCCESS','SUCCESS' UNION ALL 
	SELECT 1,24092239,'REFUNDED','SUCCESS'

	EXEC dbo.sp_update_recharge_transaction_status 
		 @recharge_transaction_status = @recharge_transaction_status
		,@status = @status OUTPUT
*/
CREATE PROC dbo.sp_update_recharge_transaction_status
(
	 @recharge_transaction_status typ_recharge_transaction_status READONLY
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc updates the ext_transaction_id, ext_transaction_desc, ext_status_message in recharge transactions in BULK MODE thru API service */

	BEGIN TRY

		DECLARE 
			 @rechargetxnstatus_systemfailed VARCHAR(100)

		/* recharge status */
		SELECT @rechargetxnstatus_systemfailed = lkuplist_mdid FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code LIKE '@rechargetxnstatus_systemfailed'

		BEGIN TRAN

			/* update the balance in tbluser */
			UPDATE USR SET
				USR.available_withdrawl_cash_amt = CASE 
														WHEN RTS.ext_status_message = 'Success' AND RTS.ext_transaction_desc = 'Success'
														THEN USR.available_withdrawl_cash_amt - REC.recharge_amt 
														ELSE USR.available_withdrawl_cash_amt + REC.recharge_amt 
													END
			FROM dbo.tbluser USR 
				INNER JOIN dbo.vw_tblrechargetransaction REC (NOLOCK)
					ON REC.user_guid = USR.user_guid
				INNER JOIN @recharge_transaction_status RTS
					ON RTS.recharge_id = REC.recharge_id
			WHERE ISNULL(REC.ext_transaction_desc,'') <> ISNULL(RTS.ext_transaction_desc,'')

			PRINT 'No: of records updated in dbo.tbluser with available_withdrawl_cash_amt : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			/* update the details in recharge transaction table */
			UPDATE REC SET
				 REC.ext_api_call_status_message = RTS.ext_status_message
				,REC.ext_transaction_id = RTS.ext_transaction_id
				,REC.ext_transaction_desc_lkupmdid = ISNULL(LKP.lkuplist_mdid, @rechargetxnstatus_systemfailed)
				,REC.updateddatetime = GETDATE()
				,REC.updateddatetimeutc = GETUTCDATE()
				,REC.timestamp_cnt = REC.timestamp_cnt + 1
			FROM dbo.tblrechargetransaction REC
				INNER JOIN @recharge_transaction_status RTS
					ON RTS.recharge_id = REC.recharge_id
				LEFT JOIN dbo.tbllkuplist LKP (NOLOCK) 
					ON LKP.lkuplist_name = RTS.ext_transaction_desc
					AND LKP.lkuplist_code LIKE '@rechargetxnstatus%'
			WHERE ISNULL(REC.ext_transaction_desc_lkupmdid,'') <> ISNULL(LKP.lkuplist_mdid, @rechargetxnstatus_systemfailed)

			PRINT 'No: of records updated in dbo.tblrechargetransaction with status & balance : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			SELECT @status = 1--success

		COMMIT TRAN

	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

	END CATCH

SET NOCOUNT OFF

END
GO

/*
	DECLARE @store_list typ_sectionstore_orderby_list, @status INT
	INSERT INTO @store_list (store_mdid, order_by)
	SELECT '0x8AE279C0CF469EA2294751131577F5CD',1 UNION ALL
	SELECT '0xDE5B499FB4CA0AD1656BD410F189818C',2 UNION ALL
	SELECT '350b20d1b047efbdbd03d2f4318e0a95',3

	EXEC dbo.sp_update_sectionstorelist_orderby	
		 @lkuplist_mdid = 'be07ec50-9dc1-4ce3-9183-8d60e4c606b4'
		,@store_list = @store_list 
		,@status = @status OUTPUT
	SELECT @status '@status'
*/

CREATE PROC dbo.sp_update_sectionstorelist_orderby
(
	 @lkuplist_mdid VARCHAR(100)
	,@store_list typ_sectionstore_orderby_list READONLY
	,@status INT OUTPUT
)
AS
BEGIN 

SET NOCOUNT ON
	
	BEGIN TRY

		SELECT @status = 1--success

		DECLARE
			@sectionstore VARCHAR(100)

		--get section name from lkuplist table
		SELECT
			@sectionstore = lkuplist_name FROM dbo.tbllkuplist (NOLOCK)	WHERE lkuplist_mdid = @lkuplist_mdid

		IF @sectionstore = 'Top Cash Back Deals'
		BEGIN
			--reset all order by
			UPDATE STO SET STO.topcashbackdeals_orderby = NULL FROM dbo.tblstoremeta STO WHERE STO.topcashbackdeals_orderby IS NOT NULL

			PRINT 'No: of records updated with order_by = NULL in topcashbackdeals_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			--update order by based on input from BO
			UPDATE STO SET
				 STO.topcashbackdeals_orderby = TMP.order_by
				,STO.updateddatetime = GETDATE()
				,STO.updateddatetimeutc = GETUTCDATE()
			FROM dbo.tblstoremeta STO
				INNER JOIN @store_list TMP
					ON TMP.store_mdid = STO.store_mdid

			PRINT 'No: of records updated with order_by in topcashbackdeals_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)

		END
		ELSE IF @sectionstore = 'Todays Popular Deals'
		BEGIN
			--reset all order by
			UPDATE STO SET STO.todayspopulardeals_orderby = NULL FROM dbo.tblstoremeta STO WHERE STO.todayspopulardeals_orderby IS NOT NULL

			PRINT 'No: of records updated with order_by = NULL in todayspopulardeals_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			--update order by based on input from BO
			UPDATE STO SET
				 STO.todayspopulardeals_orderby = TMP.order_by
				,STO.updateddatetime = GETDATE()
				,STO.updateddatetimeutc = GETUTCDATE()
			FROM dbo.tblstoremeta STO
				INNER JOIN @store_list TMP
					ON TMP.store_mdid = STO.store_mdid

			PRINT 'No: of records updated with order_by in todayspopulardeals_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)
		END
		ELSE IF @sectionstore = 'Food Category'
		BEGIN
			--reset all order by
			UPDATE STO SET STO.foodcategory_orderby = NULL FROM dbo.tblstoremeta STO WHERE STO.foodcategory_orderby IS NOT NULL

			PRINT 'No: of records updated with order_by = NULL in foodcategory_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			--update order by based on input from BO
			UPDATE STO SET
				 STO.foodcategory_orderby = TMP.order_by
				,STO.updateddatetime = GETDATE()
				,STO.updateddatetimeutc = GETUTCDATE()
			FROM dbo.tblstoremeta STO
				INNER JOIN @store_list TMP
					ON TMP.store_mdid = STO.store_mdid

			PRINT 'No: of records updated with order_by in foodcategory_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)
		END
		ELSE IF @sectionstore = 'Daily Deals'
		BEGIN
			--reset all order by
			UPDATE STO SET STO.dailydeals_orderby = NULL FROM dbo.tblstoremeta STO WHERE STO.dailydeals_orderby IS NOT NULL

			PRINT 'No: of records updated with order_by = NULL in dailydeals_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			--update order by based on input from BO
			UPDATE STO SET
				 STO.dailydeals_orderby = TMP.order_by
				,STO.updateddatetime = GETDATE()
				,STO.updateddatetimeutc = GETUTCDATE()
			FROM dbo.tblstoremeta STO
				INNER JOIN @store_list TMP
					ON TMP.store_mdid = STO.store_mdid

			PRINT 'No: of records updated with order_by in dailydeals_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)
		END
		ELSE IF @sectionstore = 'Travel Category'
		BEGIN
			--reset all order by
			UPDATE STO SET STO.travelcategory_orderby = NULL FROM dbo.tblstoremeta STO WHERE STO.travelcategory_orderby IS NOT NULL

			PRINT 'No: of records updated with order_by = NULL in travelcategory_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			--update order by based on input from BO
			UPDATE STO SET
				 STO.travelcategory_orderby = TMP.order_by
				,STO.updateddatetime = GETDATE()
				,STO.updateddatetimeutc = GETUTCDATE()
			FROM dbo.tblstoremeta STO
				INNER JOIN @store_list TMP
					ON TMP.store_mdid = STO.store_mdid

			PRINT 'No: of records updated with order_by in travelcategory_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)
		END
		ELSE IF @sectionstore = 'Deals of the week'
		BEGIN
			--reset all order by
			UPDATE STO SET STO.dealsoftheweek_orderby = NULL FROM dbo.tblstoremeta STO WHERE STO.dealsoftheweek_orderby IS NOT NULL

			PRINT 'No: of records updated with order_by = NULL in dealsoftheweek_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			--update order by based on input from BO
			UPDATE STO SET
				 STO.dealsoftheweek_orderby = TMP.order_by
				,STO.updateddatetime = GETDATE()
				,STO.updateddatetimeutc = GETUTCDATE()
			FROM dbo.tblstoremeta STO
				INNER JOIN @store_list TMP
					ON TMP.store_mdid = STO.store_mdid

			PRINT 'No: of records updated with order_by in dealsoftheweek_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)
		END
		ELSE IF @sectionstore = 'Top Store Search'
		BEGIN
			--reset all order by
			UPDATE STO SET STO.topstoresearch_orderby = NULL FROM dbo.tblstoremeta STO WHERE STO.topstoresearch_orderby IS NOT NULL

			PRINT 'No: of records updated with order_by = NULL in topstoresearch_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			--update order by based on input from BO
			UPDATE STO SET
				 STO.topstoresearch_orderby = TMP.order_by
				,STO.updateddatetime = GETDATE()
				,STO.updateddatetimeutc = GETUTCDATE()
			FROM dbo.tblstoremeta STO
				INNER JOIN @store_list TMP
					ON TMP.store_mdid = STO.store_mdid

			PRINT 'No: of records updated with order_by in topstoresearch_orderby : ' + CONVERT(VARCHAR,@@ROWCOUNT)
		END

	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

	END CATCH

SET NOCOUNT OFF

END
GO