
DROP TABLE IF EXISTS dbo.tbloperatortype
GO

CREATE TABLE dbo.tbloperatortype
(
	 operatortype_guid VARCHAR(100)
	,operatortype VARCHAR(100)
	,comments VARCHAR(MAX)
	,activeflag	bit
	,createddatetime	datetime
	,createddatetimeutc	datetime
	,updateddatetime	datetime
	,updateddatetimeutc	datetime
)
GO

SELECT * FROM dbo.tbloperatortype
Go

DROP TABLE IF EXISTS dbo.tbloperatormargin
GO

CREATE TABLE dbo.tbloperatormargin
(
	 operatormargin_guid VARCHAR(100)
	,operator_guid VARCHAR(100) NOT NULL
	,operatortype_guid VARCHAR(100) NOT NULL
	,value_from DECIMAL(28,2)
	,value_to DECIMAL(28,2)
	,margin_value DECIMAL(28,2)
	,margin_commission_lkupmdid VARCHAR(100) NOT NULL
	,comments VARCHAR(MAX)
	,activeflag	bit
	,createddatetime	datetime
	,createddatetimeutc	datetime
	,updateddatetime	datetime
	,updateddatetimeutc	datetime
)
GO


SELECT * FROM dbo.tbloperatormargin
Go


ALTER VIEW dbo.vw_store_cashback_percentage_deals
AS    
(    
	SELECT
		CASE    
			WHEN cashback_amt BETWEEN 0 AND 10	THEN	'upto_10_per'
			WHEN cashback_amt BETWEEN 11 AND 20 THEN	'upto_20_per'
			WHEN cashback_amt BETWEEN 21 AND 30 THEN	'upto_30_per'
			WHEN cashback_amt BETWEEN 31 AND 40 THEN	'upto_40_per'
			WHEN cashback_amt BETWEEN 41 AND 50 THEN	'upto_50_per'
			ELSE										'above_50_per'
		END AS cashback_deals_code
		,CASE    
			WHEN cashback_amt BETWEEN 0 AND 10	THEN	'Upto 10%'
			WHEN cashback_amt BETWEEN 11 AND 20 THEN	'Upto 20%'
			WHEN cashback_amt BETWEEN 21 AND 30 THEN	'Upto 30%'
			WHEN cashback_amt BETWEEN 31 AND 40 THEN	'Upto 40%'
			WHEN cashback_amt BETWEEN 41 AND 50 THEN	'Upto 50%'
			ELSE										'Above 50%'
		END AS cashback_deals
		,CASE    
			WHEN cashback_amt BETWEEN 0 AND 10	THEN	1
			WHEN cashback_amt BETWEEN 11 AND 20 THEN	2
			WHEN cashback_amt BETWEEN 21 AND 30 THEN	3
			WHEN cashback_amt BETWEEN 31 AND 40 THEN	4
			WHEN cashback_amt BETWEEN 41 AND 50 THEN	5
			ELSE										5
		END AS cashback_deals_order
		,*
	FROM
	(
		SELECT
			CONVERT(INT,REPLACE(replace(store_max_cash_back_desc,'%',''),' Cash Back','')) as cashback_amt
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
		FROM dbo.vw_store_category_offer_info
		WHERE store_max_cash_back_desc like '%[%]%'
		AND store_store_type_unique_row = 1
		AND is_top_store_cashback = 1
		AND active_flag = 1
		AND store_mdname NOT IN ('flipkart','amazonindia')
	)A
)
GO

ALTER VIEW dbo.vw_storecampaignmaxpayout
AS
(
	SELECT 
		 CASE 
			WHEN MAX(CAP.campaign_user_cashback) = -1
			THEN MAX(CAP.comm_payout)
			ELSE MAX(CAP.campaign_user_cashback)
		 END AS max_comm_payout
		,CAP.store_mdid as store_mdid
		,MIN(COM.comm_calc_type) as comm_calc_type
	FROM dbo.tblstorecampaign CAP (NOLOCK)
		INNER JOIN dbo.vw_lkupcommcalctype COM (NOLOCK)
			ON CAP.comm_calc_type_lkupmdid = COM.comm_calc_type_mdid
			AND CAP.active_flag = 1
	GROUP BY CAP.store_mdid
)
GO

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
	FROM dbo.tbloperatormargin MAR (NOLOCK)
		INNER JOIN dbo.tbloperator OPR (NOLOCK)
			ON OPR.operator_guid = MAR.operator_guid
		INNER JOIN dbo.tbloperatortype TYP (NOLOCK)
			ON TYP.operatortype_guid = MAR.operatortype_guid
		INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
			ON LKP.lkuplist_mdid = MAR.margin_commission_lkupmdid
)
GO

ALTER VIEW dbo.vw_tbluser_tblusertransaction_summary_discrepancies
AS
(
	SELECT
		 USR.user_guid
		,USR.user_email_id
		
		,USR.lifetime_cash_back_amt
		,TXN.lifetime_cashback_amt as txn_lifetime_cash_back_amt

		,USR.available_withdrawl_cash_amt
		,TXN.available_withdrawal_cash_amt as txn_available_withdrawl_cash_amt

		,USR.welcomebonus_amt
		,TXN.welcomebonus_amt as txn_welcomebonus_amt

		,ISNULL(USR.referral_amt,0) as referral_amt
		,TXN.referral_amt as txn_referral_amt
		
		,TXN.shoppingtrip_earning_amt as txn_shoppingtrip_amt
		,TXN.cash_withdrawn_approved_amt as txn_cash_withdrawn_approved_amt
		,TXN.cash_withdrawn_processing_amt as txn_cash_withdrawn_processing_amt
	FROM dbo.tbluser USR (NOLOCK)
		INNER JOIN dbo.vw_user_transaction_summary TXN
			ON TXN.user_guid = USR.user_guid 
	WHERE (USR.lifetime_cash_back_amt <> TXN.lifetime_cashback_amt
	OR USR.available_withdrawl_cash_amt <> TXN.available_withdrawal_cash_amt
	OR USR.welcomebonus_amt <> TXN.welcomebonus_amt
	OR USR.referral_amt <> TXN.referral_amt)
	AND USR.user_email_id NOT IN ('wr2shanu@gmail.com','dummy@cazhon.com','gmkprabhu1983@gmail.com')

)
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
		,TXN.mobile_rechare_amt
	FROM
	(
		SELECT
			user_guid, user_email_id
			,ISNULL([Welcome Bonus],0) + ISNULL([Refer-a-friend],0) + ISNULL([Shopping Trip],0) 
				+ ISNULL([Giveaway],0) + ISNULL([Gift Card Cashback],0) + ISNULL([Cashback],0) as lifetime_cashback_amt
			,(ISNULL([Welcome Bonus],0) + ISNULL([Refer-a-friend],0) + ISNULL([Shopping Trip],0) + ISNULL([Giveaway],0)) 
				- (ISNULL([Cash Withdraw Approved],0) + ISNULL([Cash Withdraw Processing],0) + ISNULL([Mobile Recharged Amt],0)) as available_withdrawal_cash_amt
			,ISNULL([Welcome Bonus],0) as welcomebonus_amt
			,ISNULL([Refer-a-friend],0) as referral_amt
			,ISNULL([Shopping Trip],0) as shoppingtrip_earning_amt
			,ISNULL([Cash Withdraw Approved],0) as cash_withdrawn_approved_amt
			,ISNULL([Cash Withdraw Processing],0) as cash_withdrawn_processing_amt
			,ISNULL([Mobile Recharged Amt],0) as mobile_rechare_amt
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
		OUTER APPLY 
		(
			SELECT 
				SUM(recharge_amt) as [Mobile Recharged Amt] 
			FROM dbo.vw_tblrechargetransaction REC (NOLOCK) 
			WHERE REC.user_guid = A.user_guid
			AND REC.ext_api_call_status_message = 'Success'
			AND REC.ext_transaction_desc = 'Success'
		)REC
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
	DECLARE @row_count inT
	EXEC dbo.sp_get_brandsdetails 'All','',1,10,'', @row_count OUTPUT
	SELECT @row_count '@row_count'
*/
ALTER PROCEDURE dbo.sp_get_brandsdetails
(
	 @section		VARCHAR(10) = 'Popular'
	,@filter		VARCHAR(200) = NULL
	,@limit_from	INT = NULL
	,@limit_to		INT = NULL
	,@cashback_deals_code VARCHAR(200) = NULL
	,@row_count		INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	IF ISNULL(@cashback_deals_code,'') = ''--assign all values if nothing has been passed in param
	BEGIN
		SELECT @cashback_deals_code = 'rs_50_cashback_deals,rs_100_cashback_deals,rs_150_cashback_deals,rs_200_cashback_deals,rs_250_cashback_deals,rs_300_cashback_deals,rs_300_plus_cashback_deals,'
		SELECT @cashback_deals_code += 'upto_10_per,upto_20_per,upto_30_per,upto_40_per,upto_50_per,above_50_per'
	END

	--temp table
	DROP TABLE IF exists tempdb..#tmp_store

	CREATE TABLE #tmp_store 
	(
		r_no INT, store_mdid VARCHAR(100), storecampaign_guid VARCHAR(100), store_name VARCHAR(500), store_mdname VARCHAR(500), image_url VARCHAR(1000), 
		image_name VARCHAR(100), store_type VARCHAR(100), cash_back_desc VARCHAR(1000), total_coupons VARCHAR(30), total_offers VARCHAR(30)
	)
	
	IF @section = 'Popular'
	BEGIN
		INSERT INTO #tmp_store (r_no, store_mdid, storecampaign_guid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_coupons, total_offers)
		SELECT  TOP 14
				ROW_NUMBER() OVER (ORDER BY STO.store_mdid) AS r_no			,
				STO.store_mdid					AS 	store_mdid				,
				STO.store_mdid					AS 	storecampaign_guid		,
				STO.store_name					AS	store_name				,
				STO.store_mdname				AS	store_mdname			,
				STO.image_url					AS	image_url				,
				STO.logo_small_name			AS	image_name				,
				STO.storetype					AS	store_type				,
				CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
				CASE WHEN STO.store_total_active_offer_with_coupon IS NULL THEN CONCAT('', STO.store_max_cash_back_desc) ELSE CONCAT(STO.store_total_active_offer_with_coupon, ' Coupons') END AS total_coupons	,
				CONCAT(STO.store_total_active_offer + STO.store_total_active_campaign, ' Deals')	AS total_offers
		FROM	dbo.vw_store_category_offer_info STO
--		OUTER APPLY dbo.udf_get_store_coupons_offers (STO.store_mdid) OFR
		WHERE	STO.store_unique_row		= 1
		AND		STO.campaign_active_flag	= 1
		ORDER BY is_top_brand ASC

		SELECT @row_count = @@ROWCOUNT
	END
	 
	IF @section = 'All'
	BEGIN

		IF ISNULL(@filter,'') = ''
		BEGIN 
			INSERT INTO #tmp_store (r_no, store_mdid, storecampaign_guid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_coupons, total_offers)
			SELECT	ROW_NUMBER() OVER (ORDER BY STO.store_mdid) AS r_no			,
					STO.store_mdid					AS 	store_mdid				,
					STO.store_mdid					AS 	storecampaign_guid		,
					STO.store_name					AS	store_name				,
					STO.store_mdname				AS	store_mdname			,
					STO.image_url					AS	image_url				,
					STO.logo_small_name			AS	image_name				,
					STO.storetype					AS  store_type				,
					CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
					CASE WHEN STO.store_total_active_offer_with_coupon IS NULL THEN CONCAT('',  STO.store_max_cash_back_desc) ELSE CONCAT(STO.store_total_active_offer_with_coupon, ' Coupons') END AS total_coupons	,
					CONCAT(STO.store_total_active_offer + STO.store_total_active_campaign, ' Deals')	AS total_offers
			FROM	dbo.vw_store_category_offer_info STO
--			OUTER APPLY dbo.udf_get_store_coupons_offers (STO.store_mdid) OFR
			WHERE	STO.store_unique_row		= 1
--			AND		STO.is_top_brand			= 1
			AND		STO.campaign_active_flag	= 1
			ORDER BY is_top_brand ASC

			SELECT @row_count = @@ROWCOUNT
		END
		ELSE
		BEGIN
			INSERT INTO #tmp_store (r_no, store_mdid, storecampaign_guid, store_name, store_mdname, image_url, image_name, store_type, cash_back_desc, total_coupons, total_offers)
			SELECT	ROW_NUMBER() OVER (ORDER BY STO.store_mdid) AS r_no			,
					STO.store_mdid					AS 	store_mdid				,
					STO.store_mdid					AS 	storecampaign_guid		,
					STO.store_name					AS	store_name				,
					STO.store_mdname				AS	store_mdname			,
					STO.image_url					AS	image_url				,
					STO.logo_small_name			AS	image_name				,
					STO.storetype					AS  store_type				,
					CASE WHEN STO.store_max_cash_back_desc IS NULL THEN 'No Cash Back'	ELSE STO.store_max_cash_back_desc END AS  cash_back_desc,
					CASE WHEN STO.store_total_active_offer_with_coupon IS NULL THEN CONCAT('',  STO.store_max_cash_back_desc) ELSE CONCAT(STO.store_total_active_offer_with_coupon, ' Coupons') END AS total_coupons	,
					CONCAT(STO.store_total_active_offer + STO.store_total_active_campaign, ' Deals')	AS total_offers
			FROM	dbo.vw_store_category_offer_info STO
--			OUTER APPLY dbo.udf_get_store_coupons_offers (STO.store_mdid) OFR
			WHERE	STO.store_store_type_unique_row		= 1
--			AND		STO.is_top_brand					= 1
			AND		STO.campaign_active_flag			= 1
			AND     storetype IN (SELECT TRIM([Data]) FROM [dbo].[Split] (@filter,','))
			ORDER BY is_top_brand ASC

			SELECT @row_count = @@ROWCOUNT
		END
	END

	--final output
	SELECT
		*
	FROM
	(
		SELECT
			 r_no
			,store_mdid
			,storecampaign_guid
			,store_name
			,store_mdname
			,image_url
			,image_name
			,store_type
			,cash_back_desc
			,total_coupons
			,total_Offers
			,CASE
				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE 'Rs.%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'Rs. ',''),' Cash Back','')) <= 50				THEN	'rs_50_cashback_deals'
				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE 'Rs.%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'Rs. ',''),' Cash Back','')) BETWEEN 51 AND 100	THEN	'rs_100_cashback_deals'
				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE 'Rs.%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'Rs. ',''),' Cash Back','')) BETWEEN 101 AND 150	THEN	'rs_150_cashback_deals'
				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE 'Rs.%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'Rs. ',''),' Cash Back','')) BETWEEN 151 AND 200	THEN	'rs_200_cashback_deals'
				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE 'Rs.%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'Rs. ',''),' Cash Back','')) BETWEEN 201 AND 250	THEN	'rs_250_cashback_deals'
				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE 'Rs.%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'Rs. ',''),' Cash Back','')) BETWEEN 251 AND 300	THEN	'rs_300_cashback_deals'
				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE 'Rs.%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'Rs. ',''),' Cash Back','')) >= 301				THEN	'rs_300_plus_cashback_deals'

				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE '%[%]%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'%',''),' Cash Back','')) BETWEEN 0 AND 10		THEN	'upto_10_per'
				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE '%[%]%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'%',''),' Cash Back','')) BETWEEN 11 AND 20		THEN	'upto_20_per'
				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE '%[%]%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'%',''),' Cash Back','')) BETWEEN 21 AND 30		THEN	'upto_30_per'
				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE '%[%]%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'%',''),' Cash Back','')) BETWEEN 31 AND 40		THEN	'upto_40_per'
				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE '%[%]%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'%',''),' Cash Back','')) BETWEEN 41 AND 50		THEN	'upto_50_per'
				WHEN store_mdname NOT IN ('flipkart','amazonindia') AND cash_back_desc LIKE '%[%]%' AND CONVERT(INT,REPLACE(replace(cash_back_desc,'%',''),' Cash Back','')) >= 51					THEN	'above_50_per'
			
				ELSE cash_back_desc

			 END AS cashback_deals_code
		FROM #tmp_store A
		WHERE A.r_no BETWEEN ISNULL(@limit_from,1) AND ISNULL(@limit_to,100000)
	)A
	WHERE cashback_deals_code IN ( SELECT TRIM(Data) FROM dbo.Split (@cashback_deals_code,',') ) 

SET NOCOUNT OFF

END
GO

/*
	EXEC dbo.sp_get_daily_report
	EXEC dbo.sp_get_daily_report '20220531'
*/
ALTER PROC dbo.sp_get_daily_report
(
	@dt DATE = NULL
)
AS
BEGIN

SET NOCOUNT ON

	IF ISNULL(@dt,'') = ''
		SELECT @dt = DATEADD(DD,-1,GETDATE())

	DROP TABLE IF EXISTS #t_daily_report

	CREATE TABLE #t_daily_report (category VARCHAR(60), cnts INT)

	INSERT INTO #t_daily_report (category, cnts)
	SELECT 'New User Registered', 0 UNION ALL
	SELECT 'No: of Shopping Trip (User)', 0 UNION ALL
	SELECT 'No: of Shopping Trip (Unique User)', 0 UNION ALL
	SELECT 'No: of Shopping Trip (Guest)', 0 UNION ALL
	SELECT 'Transaction Approved', 0 UNION ALL
	SELECT 'Missing Claim Submitted', 0 UNION ALL
	SELECT 'Missing Claim Approved', 0 UNION ALL
	SELECT 'Payment Request Submitted', 0 UNION ALL
	SELECT 'Payment Request Approved', 0 UNION ALL
	SELECT 'New Subscribers', 0 UNION ALL
	SELECT 'Other Request from Contact Us page', 0 UNION ALL
	SELECT 'Mobile Recharge', 0 

	UPDATE r SET cnts = (SELECT COUNT(1) FROM dbo.tbluser WHERE CONVERT(DATE,createddatetime) = @dt)
	FROM #t_daily_report r
	WHERE category = 'New User Registered'

	UPDATE r SET cnts = (SELECT COUNT(1) FROM dbo.tblshoppingtrip WHERE CONVERT(DATE,createddatetime) = @dt AND user_guid <> '70116175063175420675570004411117')
	FROM #t_daily_report r
	WHERE category = 'No: of Shopping Trip (User)'

	UPDATE r SET cnts = (SELECT COUNT(DISTINCT user_guid) FROM dbo.tblshoppingtrip WHERE CONVERT(DATE,createddatetime) = @dt AND user_guid <> '70116175063175420675570004411117')
	FROM #t_daily_report r
	WHERE category = 'No: of Shopping Trip (Unique User)'

	UPDATE r SET cnts = (SELECT COUNT(1) FROM dbo.tblshoppingtrip WHERE CONVERT(DATE,createddatetime) = @dt AND user_guid = '70116175063175420675570004411117')
	FROM #t_daily_report r
	WHERE category = 'No: of Shopping Trip (Guest)'

	UPDATE r SET cnts = (SELECT COUNT(1) FROM dbo.tblshoppingtrip s INNER JOIN dbo.tbllkuplist l on l.lkuplist_mdid = s.shoppingtripstatus_lkupmdid 
								AND l.lkuplist_name = 'Approved'
								WHERE CONVERT(DATE,s.updateddatetime) = @dt)
	FROM #t_daily_report r
	WHERE category = 'Transaction Approved'

	UPDATE r SET cnts = (SELECT COUNT(1) FROM dbo.tblmissingcashback WHERE CONVERT(DATE,createddatetime) = @dt)
	FROM #t_daily_report r
	WHERE category = 'Missing Claim Submitted'

	UPDATE r SET cnts = (SELECT COUNT(1) FROM dbo.tblmissingcashback m inner join dbo.tbllkuplist l on l.lkuplist_mdid = m.missingcashbackstatus_lkupmdid
							AND l.lkuplist_name = 'Approved' WHERE CONVERT(DATE,m.updateddatetime) = @dt)
	FROM #t_daily_report r
	WHERE category = 'Missing Claim Approved'

	UPDATE r SET cnts = (SELECT COUNT(1) FROM dbo.tbluserpayment WHERE CONVERT(DATE,createddatetime) = @dt)
	FROM #t_daily_report r
	WHERE category = 'Payment Request Submitted'

	UPDATE r SET cnts = (SELECT COUNT(1) FROM dbo.tbluserpayment p inner join dbo.tbllkuplist l on l.lkuplist_mdid = p.payment_status_lkupid
							AND l.lkuplist_name = 'Approved' WHERE CONVERT(DATE,p.updateddatetime) = @dt)
	FROM #t_daily_report r
	WHERE category = 'Payment Request Approved'

	UPDATE r SET cnts = (SELECT COUNT(1) FROM dbo.tblsubscription WHERE CONVERT(DATE,createddatetime) = @dt)
	FROM #t_daily_report r
	WHERE category = 'New Subscribers'

	UPDATE r SET cnts = (SELECT COUNT(1) FROM dbo.tblcontactus WHERE CONVERT(DATE,createddatetime) = @dt)
	FROM #t_daily_report r
	WHERE category = 'Other Request from Contact Us page'

	UPDATE r SET cnts = (SELECT COUNT(1) FROM dbo.tblrechargetransaction WHERE CONVERT(DATE,createddatetime) = @dt)
	FROM #t_daily_report r
	WHERE category = 'Mobile Recharge'

	SELECT 
		* 
	FROM #t_daily_report

SET NOCOUNT OFF

END
GO

--EXEC dbo.sp_get_daily_shoppingtrip_stats '20220607'
ALTER PROC dbo.sp_get_daily_shoppingtrip_stats
(
	  @date DATE = NULL
	 ,@user_email_id VARCHAR(100) = NULL
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc gets the list of user who has tried to purchase today */

	SELECT @date = CASE WHEN ISNULL(@date,'') = '' THEN GETDATE() ELSE @date END
	SELECT @user_email_id = CASE WHEN ISNULL(@user_email_id,'') = '' THEN NULL ELSE @user_email_id END

	SELECT
		 ROW_NUMBER() OVER (ORDER BY shopping_date) as s_no
		,shopping_date, user_guid, user_email_id, shoppingtrip_id, store_name, shoppingtrip_status, cashback_amt, store_max_reward
	FROM
	(
		SELECT
			 ROW_NUMBER() OVER (PARTITION BY USR.user_guid, STO.store_name ORDER BY SHP.shoppingtrip_id DESC) as r_no
			,CONVERT(DATE,SHP.createddatetime) as shopping_date
			,USR.user_guid
			,USR.user_email_id
			,SHP.shoppingtrip_id
			,STO.store_name
			,SLKP.lkuplist_name as shoppingtrip_status
			,SHP.cashback_amt
			,SUM(cashback_amt) OVER (PARTITION BY USR.user_guid, STO.store_name ) as cashback_amt_total
			,CASE
				WHEN PAY.comm_calc_type = 'Percent' AND STO.store_mdname IN ('amazonindia','flipkart') THEN CONCAT('Get Upto',' ',FLOOR(PAY.max_comm_payout),'% Rewards')
				WHEN PAY.comm_calc_type = 'Percent' THEN CONCAT('Get Upto',' ',FLOOR(PAY.max_comm_payout),'% Cash Back')
				WHEN PAY.comm_calc_type = 'Cash' AND STO.store_mdname IN ('amazonindia','flipkart') THEN CONCAT('Get Upto','' ,N' ₹',' ',FLOOR(PAY.max_comm_payout),' ', 'Rewards')
				WHEN PAY.comm_calc_type = 'Cash' THEN CONCAT('Get Upto','' ,N' ₹',' ',FLOOR(PAY.max_comm_payout),' ', 'Cash Back')
			END AS store_max_reward

		FROM dbo.tblshoppingtrip SHP (NOLOCK)
			INNER JOIN dbo.tbllkuplist SLKP (NOLOCK)
				ON SLKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
				AND SLKP.lkuplist_name IN ('Offer Activated','No Cash Back')
			INNER JOIN dbo.tblstore STO (NOLOCK)
				ON STO.store_mdid = SHP.store_mdid
			INNER JOIN dbo.tbluser USR (NOLOCK)
				ON USR.user_guid = SHP.user_guid
				AND USR.user_email_id <> 'dummy@cazhon.com'
			LEFT JOIN dbo.vw_storecampaignmaxpayout PAY (NOLOCK)
				ON PAY.store_mdid = SHP.store_mdid
		WHERE CONVERT(DATE,SHP.createddatetime) = @date
		AND USR.user_email_id = ISNULL(@user_email_id,USR.user_email_id)
	)A
	WHERE 1 = 1
	AND A.r_no = 1
	AND a.cashback_amt_total = 0
	ORDER BY A.user_guid, A.store_name

SET NOCOUNT OFF

END
GO

ALTER PROC dbo.sp_get_mobile_recharge_operatormargin
AS
BEGIN

SET NOCOUNT ON

	SELECT
		 operatormargin_guid
		,operator_guid
		,operator_displayname
		,operator_value
		,operatortype_guid
		,operatortype
		,margin_commission_lkupmdid
		,value_from
		,value_to
		,margin_value
		,margin_commission
		,comments
		,activeflag
		,createddatetime
		,createddatetimeutc
		,updateddatetime
		,updateddatetimeutc 
	FROM dbo.vw_tbloperatormargin

SET NOCOUNT OFF

END
GO

ALTER PROCEDURE dbo.sp_get_storecampaignterms
(
	@store_mdname			varchar(100)
)
AS
BEGIN

SET NOCOUNT ON

	SELECT 		
		DISTINCT
		 STO.store_mdid	as store_mdid
		,STO.store_mdid	as storecampaign_guid
		,STO.store_mdname as store_mdname
		,CASE	
			WHEN @store_mdname in ( 'dominos', 'pizzahut', 'swiggy', 'ajio', 'myntra') 
			THEN 
				'* Cashback is applicable for every successful purchase made on CazhOn </br></br>
				* Switching for other cashback sites can interrupt the cashback process </br></br>
				* Earned cashback will be credited to your account within 48 hrs </br></br>
				* No cashback for cancelled or return orders</br></br>
				* Cashback is not applicable on shopping through mobile app'
			WHEN @store_mdname = 'amazonindia' 
			THEN 
				'* Cashback is applicable for every successful purchase made on CazhOn </br></br>
				* Switching for other cashback sites can interrupt the cashback process </br></br>
				* Earned cashback will be credited to your account within 48 hrs </br></br>
				* No cashback for cancelled or return orders</br></br>
				* No cashback for Amazon Prime Users'
			ELSE
				'* Cashback is applicable for every successful purchase made on CazhOn </br></br>
				* Switching for other cashback sites can interrupt the cashback process </br></br>
				* Earned cashback will be credited to your account within 48 hrs </br></br>
				* No cashback for cancelled or return orders' 
		END as campaign_terms

	FROM dbo.tblstore STO (NOLOCK)
		INNER JOIN dbo.tblstorecampaign	CAP (NOLOCK)
			ON STO.store_mdid = CAP.store_mdid
			AND STO.active_flag	= 1
	WHERE STO.store_mdname = @store_mdname

SET NOCOUNT OFF

END
GO

/*
	EXEC dbo.sp_get_user_myearnings '02A16ACC-2379-4820-8A01-5E62066914B7'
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

	;WITH data_set AS
	(
		/* shopping trips */
		SELECT
			 USR.user_email_id
			,STO.store_name as store_name
			,'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/other/' as image_url
			,'myearnings_inr.png' as image_name
			,ISNULL(SHP.cashback_amt, 0.00) as cashback_amt
			,ISNULL(LKP.lkuplist_name, 'Pending') as [status]
			,CASE 
				WHEN ISNULL(LKP.lkuplist_name , 'Pending') = 'Approved'
				THEN ISNULL(CONVERT(DATE,SHP.updateddatetime),DATEADD(DD,2,SHP.createddatetime))
				ELSE CONVERT(DATE,DATEADD(DD,5,GETDATE()))
			END as data_dt

			,'Purchased On : ' as display_text1
			,dbo.udf_get_displayformat_date(SHP.createddatetime) as display_value1
			,CASE
				WHEN ISNULL(LKP.lkuplist_name, 'Pending') IN ( 'Approved' )
				THEN 'Earned On : '
				WHEN ISNULL(LKP.lkuplist_name, 'Pending') IN ( 'No Cash Back' )
				THEN 'Cancelled On : '
				ELSE 'Expected By : '
			 END as display_text2
			,CASE 
				WHEN ISNULL(LKP.lkuplist_name , 'Pending') IN  ( 'Approved', 'No Cash Back' )
				THEN dbo.udf_get_displayformat_date(ISNULL(SHP.updateddatetime, DATEADD(DD,2,SHP.createddatetime)))
				ELSE dbo.udf_get_displayformat_date(DATEADD(DD,5,GETDATE())) 
			END as display_value2
			,'' as display_text3
			,'' as display_value3
			,'' as display_text4
			,'' as display_value4
		FROM dbo.tblshoppingtrip SHP (NOLOCK)
			INNER JOIN dbo.tbluser USR (NOLOCK)
				ON USR.user_guid = SHP.user_guid
				AND USR.activeflag = 1
			INNER JOIN dbo.tblstore STO (NOLOCK)
				ON STO.store_mdid = SHP.store_mdid
			INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
				ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
				AND LKP.lkuplist_code IN ('@shoppingtripstatus_pending', '@shoppingtripstatus_approved')
		WHERE USR.user_guid = @user_guid
	
		UNION ALL

		/* welcome bonus */
		SELECT
			 USR.user_email_id
			,BON.bonusrewards_name as store_name
			,'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/other/' as image_url
			,'myearnings_welcome.png' as image_name
			,USR.welcomebonus_amt as cashback_amt
			,'Approved' as status
			,CONVERT(DATE,USR.createddatetime) as data_dt

			,'Joined On : ' as display_text1
			,dbo.udf_get_displayformat_date(USR.createddatetime) as display_value1
			,'Earned On : ' as display_text2
			,dbo.udf_get_displayformat_date(USR.createddatetime) as display_value2
			,'' as display_text3
			,'' as display_value3
			,'' as display_text4
			,'' as display_value4
		FROM dbo.tbluser USR (NOLOCK) 
			INNER JOIN dbo.tblbonusrewards BON (NOLOCK)
				ON BON.bonusrewards_guid = USR.welcomebonus_guid
		WHERE USR.user_guid = @user_guid
		
		UNION ALL

		/* refer-a-friend bonus */
		SELECT
			 USR.user_email_id
			,'Referral Bonus' as store_name
			,'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/other/' as image_url
			,'myearnings_referral.png' as image_name
			,CASE WHEN ISNULL(REF.referral_amt,0) = 0 THEN BON.bonus_amt ELSE REF.referral_amt END as cashback_amt
			,CASE WHEN REF.is_purchase_completed = 1 THEN 'Approved' ELSE 'Pending' END as status
			,CASE 
				WHEN REF.is_purchase_completed = 1 
				THEN CONVERT(DATE,REF.updateddatetime)
				ELSE CONVERT(DATE,DATEADD(DD,5,GETDATE()))
			END as data_dt
			
			,'Joined On : ' as display_text1
			,dbo.udf_get_displayformat_date(REF.createddatetime) as display_value1
			,'Earned On : ' as display_text2
			,CASE 
				WHEN REF.is_purchase_completed = 1 
				THEN dbo.udf_get_displayformat_date(REF.updateddatetime) 
				ELSE '-N/A-'
			END as display_value2
			,'User : ' as display_text3
			,SUBSTRING(REF.user_email_id,1,25) as display_value3
			,'' as display_text4
			,'' as display_value4
		FROM dbo.tbluser USR (NOLOCK)
			INNER JOIN dbo.vw_tbluserreferral REF (NOLOCK)
				ON REF.referred_by_user_guid = USR.user_guid
				AND REF.active_flag = 1
			LEFT JOIN dbo.vw_tblbonusrewards BON (NOLOCK)
				ON BON.rewardtype = 'Refer-a-friend'
				AND CONVERT(DATE,REF.createddatetime) BETWEEN BON.start_date AND BON.end_date
				AND REF.active_flag = 1
		WHERE USR.user_guid = @user_guid

		UNION ALL

		/* Adhoc Cashback, Giveaway, Giftcard */
		SELECT
			 USR.user_email_id
			,RWD.bonusrewards_name as store_name
			,'https://s3.ap-south-1.amazonaws.com/www.cazhon.com/assets/images/other/' as image_url
			,'myearnings_welcome.png' as image_name
			,TXN.transaction_amt as cashback_amt
			,'Approved' as status
			,TXN.createddatetime as data_dt
			
			,'Earned On : '  as display_text1
			,dbo.udf_get_displayformat_date(TXN.createddatetime) as display_value1
			,CASE
				WHEN BON.lkuplist_code IN ( '@rewardtypes_giveaway', '@rewardtypes_cashback' )
				THEN ''
				WHEN BON.lkuplist_code IN ( '@rewardtypes_giftcardcashback')
				THEN 'Expiry By : '
			 END as display_text2
			,CASE
				WHEN BON.lkuplist_code IN ( '@rewardtypes_giveaway', '@rewardtypes_cashback' )
				THEN ''
				WHEN BON.lkuplist_code IN ( '@rewardtypes_giftcardcashback')
				THEN dbo.udf_get_displayformat_date(DATEADD(DD,30,TXN.createddatetime))
			 END as display_text2

			 ,CASE
				WHEN BON.lkuplist_code IN ( '@rewardtypes_giveaway', '@rewardtypes_cashback' )
				THEN ''
				WHEN BON.lkuplist_code IN ( '@rewardtypes_giftcardcashback')
				THEN 'Coupon : '
			 END as display_text3
			,CASE
				WHEN BON.lkuplist_code IN ( '@rewardtypes_giveaway', '@rewardtypes_cashback' )
				THEN ''
				WHEN BON.lkuplist_code IN ( '@rewardtypes_giftcardcashback')
				THEN ISNULL(TXN.coupon_code,'-')
			 END as display_text3
			,'' as display_text4
			,'' as display_value4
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

		UNION ALL

		/* Mobile Recharge - Cashback Amt */
		SELECT
			 USR.user_email_id
			,REC.recharge_mobileno as store_name
			,REC.image_url as image_url
			,REC.image_name
			,TXN.transaction_amt as cashback_amt
			,'Approved' as status
			,TXN.createddatetime as data_dt
			
			,'Recharged On : '  as display_text1
			,dbo.udf_get_displayformat_date(REC.createddatetime) as display_value1
			,'Earned On : '  as display_text2
			,dbo.udf_get_displayformat_date(TXN.createddatetime) as display_value2
			,'' as display_text3
			,'' as display_value3
			,'' as display_text4
			,'' as display_value4
		FROM dbo.tblusertransaction TXN (NOLOCK)
			INNER JOIN dbo.tbllkuplist TYP (NOLOCK)
				ON TYP.lkuplist_mdid = TXN.transactiontype_lkupmdid
				AND TYP.lkuplist_code = '@transactiontype_mobilerecharge'
				AND TXN.comment_desc = 'Mobile Recharge'
			INNER JOIN dbo.vw_tblrechargetransaction REC
				ON REC.recharge_id = TXN.transaction_reference_id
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
		,display_text1 
		,display_value1 
		,display_text2 
		,display_value2
		,display_text3 
		,display_value3
		,display_text4
		,display_value4
	FROM
	(
		SELECT
			ROW_NUMBER() OVER (ORDER BY data_dt DESC) as row_num
			,* 
		FROM data_set
	)A
	--WHERE image_name NOT IN ('myearnings_inr.png','myearnings_welcome.png')
	ORDER BY row_num

SET NOCOUNT OFF

END
GO

ALTER PROC [dbo].[sp_save_cashbackstatus]
(
	 @globalpostbackstatus	VARCHAR(100)
	,@shoppingtripstatus	VARCHAR(100)
	,@vendorname			VARCHAR(100)
)
AS
BEGIN

SET NOCOUNT ON

	DECLARE
		 @globalpostbackstatus_lkupmdid VARCHAR(100)
		,@shoppingtripstatus_lkupmdid	VARCHAR(100)
	
	--get global postback status lookup mdid
	SELECT 
		@globalpostbackstatus_lkupmdid =  ll.lkuplist_mdid
	FROM dbo.tbllkuplist ll (NOLOCK)
		INNER JOIN dbo.tbllkupgroupcode lg (NOLOCK)
			ON lg.lkupgroupcode_mdid = ll.lkupgroupcode_mdid
			AND lg.lkupgroupcode_code = '@globalpostbackstatus'
	WHERE ll.lkuplist_name = @globalpostbackstatus

	--get shopping trip status lookup mdid
	SELECT 
		@shoppingtripstatus_lkupmdid =  ll.lkuplist_mdid
	FROM dbo.tbllkuplist ll (NOLOCK)
		INNER JOIN dbo.tbllkupgroupcode lg (NOLOCK)
			ON lg.lkupgroupcode_mdid = ll.lkupgroupcode_mdid
			AND lg.lkupgroupcode_code = '@shoppingtripstatus'
	WHERE ll.lkuplist_name = @shoppingtripstatus

	IF EXISTS (SELECT 1 FROM dbo.tblcashbackstatus (NOLOCK) 
		WHERE globalpostbackstatus_lkupmdid = @globalpostbackstatus_lkupmdid AND shoppingtripstatus_lkupmdid = @shoppingtripstatus_lkupmdid 
		AND vendorname = @vendorname)
	BEGIN
		RAISERROR('Global Postback Status & Shopping Trip Status combination already exists for the Vendor(%s)',16,1,@vendorname)
		RETURN
	END
	ELSE
	BEGIN
		INSERT INTO dbo.tblcashbackstatus (globalpostbackstatus_lkupmdid, shoppingtripstatus_lkupmdid, active_flag, createddatetime, vendorname, start_date, end_date)
		SELECT @globalpostbackstatus_lkupmdid, @shoppingtripstatus_lkupmdid, 1, GETDATE(), @vendorname, '2021-01-01','9999-12-31'
	END

SET NOCOUNT OFF

END
GO

/*
	DECLARE @status INT
	EXEC dbo.sp_save_user_email_notification
		 @user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'
		,@reference_type = 'Welcome Bonus'
		,@reference_id = ''
		,@email_template_nm = 'welcome_bonus'
		,@status = @status OUTPUT
		,@debug = 1
*/
ALTER PROCEDURE dbo.sp_save_user_email_notification
(
    @user_guid VARCHAR(100)
   ,@reference_type VARCHAR(100) -- this could be SHOPPING TRIP/WELCOME BONUS
   ,@reference_id VARCHAR(100) -- this id should be relavent to reference_type
   ,@email_template_nm VARCHAR(120)
   ,@status INT OUTPUT
   ,@debug INT = 0
)
AS 
BEGIN

SET NOCOUNT ON

	/*this proc is called to save the details which are requried for email notification  */

	BEGIN TRY

		SELECT @status = 1 --success
			
		DECLARE
			 @user_email_id VARCHAR(100), @user_nm VARCHAR(200), @welcome_bonus_amt DECIMAL(18,2), @email_template_guid VARCHAR(100), @email_body NVARCHAR(MAX)

		/* get the user details from tbluser based on user_guid */
		SELECT 
			 @user_email_id = user_email_id
			,@user_nm = CASE WHEN ISNULL(user_first_name,'') = '' THEN user_email_id ELSE CONCAT(user_first_name,' ', user_last_name) END
			,@welcome_bonus_amt = ISNULL(welcomebonus_amt,0)
		FROM dbo.tbluser (NOLOCK)
		WHERE user_guid = @user_guid

		/* this is dummy user created for capturing "Continue & Lose Rewards" while shopping */
		IF ISNULL(@user_email_id,'dummy@cazhon.com') = 'dummy@cazhon.com'
		BEGIN
			RETURN
		END

		/* get email template information */
		SELECT
			 @email_template_guid = email_template_guid
			,@email_body = email_template_body
		FROM dbo.tbl_email_template (NOLOCK)
		WHERE email_template_nm = @email_template_nm

		/* dont perform any of the below if the email_body is NULL/BLANK */
		IF ISNULL(@email_body,'') = ''
		BEGIN
			PRINT 'EMAIL TEMPLATE NOT AVAILABLE'
			RETURN
		END

		/* get template dynamic variables */ -- TEMPORARILY COMMENTED - CHANGE AS DYNAMIC USING LOOP RATHER THAN HARDCODING LIKE BELOW
		--SELECT
		--	ROW_NUMBER() OVER (ORDER BY email_template_variable_guid) AS row_num
		--	,variable_nm
		--FROM dbo.tbl_email_template_variable (NOLOCK) 
		--WHERE email_template_guid = @email_template_guid

		/* get the user_nm replaced */
		SELECT @email_body = REPLACE(@email_body,'@@USER_NM',@user_nm)

		--if the details are pushed from shopping trip proc
		IF @reference_type IN ( 'Shopping Trip', 'Cashback Offer Activated' )
		BEGIN
			DECLARE	
				  @store_nm VARCHAR(100), @shoppingtrip_amt VARCHAR(60), @shoppingtrip_status VARCHAR(100), @shoppingtrip_dt VARCHAR(15), @store_mdid VARCHAR(100)
				 ,@shoppingtrip_amt_dec DECIMAL(18,2), @store_image_url VARCHAR(2000)

			--get cashback amt from shoppingtip
			SELECT 
				 @shoppingtrip_amt = ISNULL(SHP.cashback_amt,0)
				,@shoppingtrip_amt_dec = ISNULL(SHP.cashback_amt,0)
				,@shoppingtrip_dt =  dbo.udf_get_displayformat_date(SHP.createddatetime)
				,@shoppingtrip_status = LKP.lkuplist_name
				,@store_nm = STO.store_name
				,@store_mdid = STO.store_mdid
				,@store_image_url = CONCAT(STO.image_url,COALESCE(STO.logo_small_name,STO.logo_medium_name,STO.logo_large_name))
			FROM dbo.tblshoppingtrip SHP (NOLOCK)
				INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
					ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid
				INNER JOIN dbo.tblstore STO (NOLOCK)
					ON STO.store_mdid = SHP.store_mdid
			WHERE SHP.shoppingtrip_id = @reference_id

			IF @reference_type = 'Cashback Offer Activated'
			BEGIN
				SELECT @shoppingtrip_amt =  CASE
												WHEN PAY.comm_calc_type = 'Percent' AND STO.store_mdname IN ('amazonindia','flipkart') 
												THEN CONCAT('Get Upto',' ',FLOOR(PAY.max_comm_payout),'% Rewards')
												WHEN PAY.comm_calc_type = 'Percent' 
												THEN CONCAT('Get Upto',' ',FLOOR(PAY.max_comm_payout),'% Cash Back')
												WHEN PAY.comm_calc_type = 'Cash' AND STO.store_mdname IN ('amazonindia','flipkart') 
												THEN CONCAT('Get Upto','' ,N' ₹',' ',FLOOR(PAY.max_comm_payout),' ', 'Rewards')
												WHEN PAY.comm_calc_type = 'Cash' 
												THEN CONCAT('Get Upto','' ,N' ₹',' ',FLOOR(PAY.max_comm_payout),' ', 'Cash Back')
											END
						,@shoppingtrip_amt_dec =  
											CASE
												WHEN PAY.comm_calc_type = 'Percent' AND STO.store_mdname IN ('amazonindia','flipkart') 
												THEN FLOOR(PAY.max_comm_payout)
												WHEN PAY.comm_calc_type = 'Percent' 
												THEN FLOOR(PAY.max_comm_payout)
												WHEN PAY.comm_calc_type = 'Cash' AND STO.store_mdname IN ('amazonindia','flipkart') 
												THEN FLOOR(PAY.max_comm_payout)
												WHEN PAY.comm_calc_type = 'Cash' 
												THEN FLOOR(PAY.max_comm_payout)
											END
				FROM dbo.vw_storecampaignmaxpayout PAY(NOLOCK)
					INNER JOIN dbo.tblstore STO (NOLOCK)
						ON STO.store_mdid = PAY.store_mdid
				WHERE PAY.store_mdid = @store_mdid

				SELECT @shoppingtrip_amt = ISNULL(@shoppingtrip_amt,0), @shoppingtrip_amt_dec = ISNULL(@shoppingtrip_amt_dec,0)
			END

			SELECT @email_body 
				= REPLACE(REPLACE(REPLACE(REPLACE(@email_body,'@@CASHBACK_AMT',@shoppingtrip_amt),'@@STORE_NM',@store_nm),'@@SHOPPING_DT',@shoppingtrip_dt),'@@STORE_IMG',@store_image_url)
		END

		/* for welcome bonus */
		IF @reference_type = 'Welcome Bonus'
		BEGIN
			SELECT @email_body = REPLACE(@email_body,'@@WELCOME_BONUS_AMT',@welcome_bonus_amt)
		END

		/* reset the welcomebonus_amt if the call is from shoppingtrip related pages */
		IF @reference_type IN ( 'Shopping Trip', 'Cashback Offer Activated' )
		BEGIN
			SELECT @welcome_bonus_amt = 0
		END

		IF @debug = 1
		BEGIN
			SELECT 
				 @user_email_id '@user_email_id', @user_nm '@user_nm', @welcome_bonus_amt '@welcome_bonus_amt'
				,@shoppingtrip_amt '@shoppingtrip_amt', @shoppingtrip_amt_dec '@shoppingtrip_amt_dec', @email_body '@email_body'
		END

		IF ISNULL(@shoppingtrip_amt_dec,0) > 0 OR ISNULL(@welcome_bonus_amt,0) > 0
		BEGIN
			/* save the details in dbo.tbluseremailnotification based on input from Batch Processing/UI */
			INSERT INTO dbo.tbluseremailnotification
			(
				 email_date
				,user_guid
				,user_email_id
				,reference_type
				,reference_id
				,email_template_guid
				,email_body
				,is_email_sent
				,created_by
				,createddatetime
				,createddatetimeutc
			)
			SELECT 
				 GETDATE() AS email_date
				,@user_guid
				,@user_email_id
				,@reference_type
				,@reference_id
				,@email_template_guid
				,@email_body
				,0 AS is_email_sent
				,'AUTO' AS created_by
				,GETDATE() AS createddatetime
				,GETUTCDATE() AS createddatetimeutc
			
			PRINT 'No: of records inserted into dbo.tbluseremailnotification : ' + CONVERT(VARCHAR,@@ROWCOUNT)
		END
			
		IF @@ERROR = 0
			SELECT @status = 1 --success
		ELSE
			SELECT @status = 0 --failure
	END TRY
	BEGIN CATCH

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
	EXEC dbo.sp_save_user_email_notification_cashback_offer_activated_job @date = NULL, @status = @status OUTPUT,@debug = 1
*/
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
			,store_max_reward	NVARCHAR(60)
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
	DECLARE @status INT
	EXEC dbo.sp_save_user_notification
		 @notification_list_code = '@notificationtype_welcomebonus'
		,@user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'
		,@status = @status OUTPUT
*/
ALTER PROC dbo.sp_save_user_notification
(
	 @notification_list_code VARCHAR(100)
	,@user_guid VARCHAR(100)
	,@notification_reference_id VARCHAR(100) = NULL
	,@debug INT = 0
	,@status INT OUTPUT
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used to save user notification details in dbo.tblusernotification based on teh called from sp_save_user_transaction & from BO UI */

	SELECT @status = 1 --success
	
	BEGIN TRY

		DECLARE 
			@notification_list_mdid VARCHAR(100), @notification_title VARCHAR(200), @notification_message VARCHAR(MAX)

		/* get the notification details */
		SELECT 
			 @notification_list_mdid = NOI.notification_list_mdid
			,@notification_title = NOI.notification_title
			,@notification_message = NOI.notification_description
		FROM dbo.tblnotificationlist NOI (NOLOCK) 
			INNER JOIN tbllkuplist LKP (NOLOCK) 
				ON LKP.lkuplist_mdid = NOI.notification_type_mdid
				AND LKP.lkuplist_code = @notification_list_code
				AND CONVERT(DATE,GETDATE()) BETWEEN NOI.start_date AND NOI.end_date
				AND NOI.active_flag = 1

		IF @debug = 1
		BEGIN
			SELECT @notification_list_code '@notification_list_code',  @notification_list_mdid '@notification_list_mdid'
				, @notification_title '@notification_title', @notification_message '@notification_message'
		END

		BEGIN TRAN

			/*save the details in the tblusernotification based on inputfrom Back Office UI */
			INSERT INTO dbo.tblusernotification
			(
				 notification_date
				,notification_reference_id
				,notification_list_mdid
				,user_guid
				,notification_title
				,notification_message
				,is_read
				,created_by
				,createddatetime
				,createddatetimeutc
			)
			SELECT 
				 CONVERT(DATE,GETDATE()) as notification_date
				,@notification_reference_id
				,@notification_list_mdid
				,@user_guid
				,@notification_title
				,@notification_message
				,0 as is_Read
				,'ADMIN' AS created_by
				,GETDATE() AS createddatetime
				,GETUTCDATE() AS createddatetimeutc

				PRINT 'No: of records inserted into dbo.tblusernotification : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			IF @@ERROR = 0
				SELECT @status = 1 --success
			ELSE
				SELECT @status = 0 --failure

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

/*
	DECLARE @status INT
	EXEC dbo.sp_save_user_transaction
		 @user_guid = '02A16ACC-2379-4820-8A01-5E62066914B7'
		,@transaction_date = '20220319'
		,@transaction_type = 'Shopping Trip'
		,@transaction_reference_id = '123456789'
		,@transaction_amt = 200
		,@comment_desc = 'Shopping Trip'
		,@created_by = 'ADMIN'
		,@status = @status OUTPUT
*/
ALTER PROC dbo.sp_save_user_transaction
(
	 @user_guid VARCHAR(100)
	,@transaction_date DATE
	,@transaction_type VARCHAR(30)
	,@transaction_reference_id VARCHAR(100)
	,@transaction_amt DECIMAL(18,2)
	,@comment_desc VARCHAR(MAX)
	,@created_by VARCHAR(100)
	,@coupon_code VARCHAR(60) = NULL
	,@logged_by_process_nm VARCHAR(120) = NULL
	,@status INT OUTPUT 
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is used to save every single txns of the users and this is called from 
	other txns procs i.e. user profile save, referral bonus, gpb automate, shopping trip approval etc. */

	SELECT @status = 1 -- success

    BEGIN TRY

		DECLARE 
			@transactiontype_lkupmdid VARCHAR(100), @row_cnt INT, @error_cnt INT

		/* get txn type lkupmdid based on name */
		SELECT 
			@transactiontype_lkupmdid = LKP.lkuplist_mdid
		FROM dbo.tbllkupgroupcode GRP (NOLOCK)
			INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
				ON LKP.lkupgroupcode_mdid = GRP.lkupgroupcode_mdid
				AND LKP.lkuplist_name = @transaction_type
		WHERE GRP.lkupgroupcode_code = '@transactiontype'

		IF ISNULL(@transactiontype_lkupmdid,'') = '' /* Check if the txn type is available in lkuplist table */
		BEGIN
			RAISERROR('Invalid Transaction Type',16,1)
			RETURN
		END

		BEGIN TRAN

			/* save the user txns in dbo.tblusertransaction */
			INSERT INTO dbo.tblusertransaction
			(
				 user_guid
				,transaction_date
				,transactiontype_lkupmdid
				,transaction_reference_id
				,transaction_amt
				,comment_desc
				,created_by
				,createddatetime
				,createddatetimeutc
				,coupon_code
				,logged_by_process_nm
			)
			SELECT
				 @user_guid
				,@transaction_date
				,@transactiontype_lkupmdid
				,@transaction_reference_id
				,@transaction_amt
				,@comment_desc
				,@created_by
				,GETDATE() AS createddatetime
				,GETUTCDATE() AS createddatetimeutc
				,@coupon_code
				,@logged_by_process_nm

			SELECT @row_cnt = @@ROWCOUNT, @error_cnt = @@ERROR

			PRINT 'No: of records inserted into dbo.tblusertransaction : ' + CONVERT(VARCHAR,@row_cnt)
			
			/*************************** LOG THE DATA IN USER PUSH/POPUP NOTIFICATION TABLE **********************************/
			
			DECLARE @notification_list_code VARCHAR(200), @notif_status INT, @notif_send INT = 0

			--welcome bonus
			IF @transaction_type = 'Bonus Rewards' AND @comment_desc = 'Welcome Bonus' AND @logged_by_process_nm = 'sp_save_user_profile'  
			BEGIN
				SELECT @notification_list_code = '@notificationtype_welcomebonus', @notif_send = 1
			END

			--referralbonus
			IF @transaction_type = 'Bonus Rewards' AND @comment_desc = 'Referral Bonus' AND @logged_by_process_nm = 'sp_update_user_referral_amount_job'  
			BEGIN
				SELECT @notification_list_code = '@notificationtype_referafriend', @notif_send = 1
			END

			--shopping trip - job, BO shopping cashback update, BO missing cashback update
			IF @transaction_type = 'Shopping Trip' AND @comment_desc = 'Shopping Trip' 
				AND @logged_by_process_nm IN ( 'sp_update_shoppingtrip_status_job', 'sp_update_shopping_cashback', 'sp_update_missing_cashback')
			BEGIN
				SELECT @notification_list_code = '@notificationtype_cashback', @notif_send = 1
			END

			--referralbonus
			IF @transaction_type = 'Bonus Rewards' AND @logged_by_process_nm = 'sp_save_user_bonusrewards'  
			BEGIN
				SELECT @notification_list_code = '@notificationtype_giveaway', @notif_send = 1
			END

			IF @notif_send = 1 AND ISNULL(@transaction_amt,0) > 0
			BEGIN
				EXEC dbo.sp_save_user_notification
					 @notification_list_code = @notification_list_code
					,@user_guid = @user_guid
					,@notification_reference_id = @transaction_reference_id
					,@status = @notif_status OUTPUT
			END

			/*************************** LOG THE DATA IN USER PUSH/POPUP NOTIFICATION TABLE **********************************/

			IF @error_cnt = 0 
				SELECT @status = 1 -- success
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
	,@status INT OUTPUT
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is instantly called after the api call response from mobile recharge vendor to update user_guid recharge status  */

	BEGIN TRY

		SELECT @status = 1 -- success

		DECLARE 
			@user_guid VARCHAR(100), @recharge_amt DECIMAL(18,2), @rechargetxnstatus VARCHAR(100), @rechargetxnstatus_failed VARCHAR(100)

		/* get the recharge details from rechargetxn and tbluser */
		SELECT 
			 @user_guid = user_guid
			,@recharge_amt = recharge_amt
		FROM dbo.tblrechargetransaction (NOLOCK) 
		WHERE recharge_id = @recharge_id

		/* recharge txn status */
		SELECT @rechargetxnstatus_failed = lkuplist_mdid FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code = '@rechargetxnstatus_failed'
		SELECT @rechargetxnstatus = lkuplist_mdid FROM dbo.tbllkuplist (NOLOCK) WHERE lkuplist_code LIKE '@rechargetxnstatus%' AND lkuplist_name =  @ext_transaction_desc

		IF @debug = 1
		BEGIN
			SELECT 
				 @recharge_id '@recharge_id', @user_guid '@user_guid', @recharge_amt '@recharge_amt', @ext_status_message '@ext_status_message'
				,@rechargetxnstatus '@rechargetxnstatus', @rechargetxnstatus_failed '@rechargetxnstatus_failed'
		END

		BEGIN TRAN

			/* update the available withdrawal amt in dbo.tbluser */
			UPDATE USR SET
				USR.available_withdrawl_cash_amt = CASE 
														WHEN ISNULL(@ext_status_message,'') <> 'Success' AND ISNULL(@ext_transaction_desc,'') = 'Failed'
														THEN USR.available_withdrawl_cash_amt + ISNULL(@recharge_amt,0) --refund the amount since non "PENDING" txn are never touched for BULK updates
														
														ELSE USR.available_withdrawl_cash_amt
													END
			FROM dbo.tbluser USR 
			WHERE USR.user_guid = @user_guid

			PRINT 'No: of records updated in dbo.tbluser with available_withdrawl_cash_amt : ' + CONVERT(VARCHAR,@@ROWCOUNT)

			/* Transaction Status > 0 = Pending/Request Accepted, 1 = Success, 2 = Operator Failed, 3 = System Failed, 4 = On Hold, 5 = Refunded, 6 = In Process */
			
			/* update recharge txn */
			UPDATE REC SET
				 REC.ext_api_call_status_message = @ext_status_message--api call status
				,REC.ext_transaction_id = @ext_transaction_id
				,REC.ext_transaction_desc_lkupmdid = ISNULL(@rechargetxnstatus, @rechargetxnstatus_failed) --recharge status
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

CREATE VIEW dbo.vw_tbljobeventdtl
AS
(
	SELECT
		 HDR.process_id
		,HDR.process_name
		,HDR.run_frequency
		,HDR.refresh_status
		,HDR.last_refresh_dts
		,DTL.job_process_id
		,DTL.job_nm
		,EVN.job_event_dtl_id
		,EVN.event_dt
		,EVN.start_dts
		,EVN.end_dts
		,EVN.duration_min
		,EVN.refresh_status as event_refresh_status
	FROM dbo.vw_tbljobprocesshdr HDR (NOLOCK)
		INNER JOIN dbo.tbljobprocessdtl DTL (NOLOCK)
			ON DTL.process_id = HDR.process_id
		LEFT JOIN dbo.tbljobeventdtl EVN (NOLOCK)
			ON EVN.job_process_id = DTL.job_process_id	
)
GO

CREATE VIEW dbo.vw_tblshoppingtrip_tblusertransaction_summary_discrepancies
AS
(
	SELECT
		SHP.user_guid, SHP.cashback_amt, TXN.transaction_amt
	FROM
	(
		SELECT 
			SHP.user_guid, SUM(SHP.cashback_amt) as cashback_amt
		FROM dbo.tblshoppingtrip SHP (NOLOCK)
			INNER JOIN dbo.tbllkuplist LKP (NOLOCK)
				ON LKP.lkuplist_mdid = SHP.shoppingtripstatus_lkupmdid			
		WHERE LKP.lkuplist_name = 'Approved'
		GROUP BY SHP.user_guid
	)SHP
	LEFT JOIN
	(
		SELECT 
			TXN.user_guid, SUM(TXN.transaction_amt) AS transaction_amt 
		FROM dbo.vw_tblusertransaction TXN 
		WHERE TXN.transactiontype = 'Shopping Trip' 
		GROUP BY TXN.user_guid
	)TXN
	ON TXN.user_guid = SHP.user_guid
	WHERE ISNULL(SHP.cashback_amt,0) <> ISNULL(TXN.transaction_amt,0)
	AND SHP.user_guid <> '70116175063175420675570004411117'
)
GO

CREATE VIEW dbo.vw_tbluserreferral
AS
(
	SELECT
		 REF.referral_guid
		,REF.user_guid
		,USR.user_email_id
		,REF.referred_by_user_guid
		,RUSR.user_email_id as referred_by_user_email_id
		,REF.bonusrewards_guid
		,REF.referral_amt
		,REF.is_purchase_completed
		,REF.active_flag
		,REF.createddatetime
		,REF.createddatetimeutc
		,REF.updateddatetime
		,REF.updateddatetimeutc
	FROM dbo.tbluserreferral REF (NOLOCK)
		INNER JOIN dbo.tbluser USR (NOLOCK)
			ON USR.user_guid = REF.user_guid
		INNER JOIN dbo.tbluser RUSR (NOLOCK)
			ON RUSR.user_guid = REF.referred_by_user_guid
)
GO

/*
	DECLARE @status INT
	EXEC dbo.sp_update_recharge_transaction_cashback_job @days = 30, @status = @status OUTPUT, @debug = 1
	SELECT @status
*/
CREATE PROC dbo.sp_update_recharge_transaction_cashback_job
(
	 @days INT = 1
	,@status INT OUTPUT
	,@debug INT = 0
)
AS
BEGIN

SET NOCOUNT ON

	/* this proc is scheduled to run every day to calcuate the cashback amount for mobile recharge done  */
	
	BEGIN TRY

		SELECT @status = 1--success

		--Event log
		DECLARE @job_event_dtl_id BIGINT, @event_dt DATE = GETDATE()
		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_recharge_transaction_cashback_job', @event_dt = @event_dt, @refresh_status = 'In-Progress' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

		/* drop temp table */
		DROP TABLE IF EXISTS #t_tmp_mobilerecharge_cashback

		/* consolidate valid data from mobile recharge for processing */
		SELECT
			 CONVERT(INT, NULL) as r_no
			,REC.recharge_id
			,REC.user_guid
			,REC.user_email_id
			,REC.ext_operator_guid as operator_guid
			,REC.operator_displayname
			,REC.recharge_amt
			,MAR.margin_commission
			,MAR.margin_value
			,CONVERT(DECIMAL(28,2),ROUND(CASE 
				WHEN MAR.margin_commission = 'Percent'	THEN REC.recharge_amt * (MAR.margin_value / 100)
				WHEN MAR.margin_commission = 'Cash'		THEN MAR.margin_value
			END,1)) as cashback_amt
		INTO #t_tmp_mobilerecharge_cashback
		FROM dbo.vw_tblrechargetransaction REC
			INNER JOIN dbo.vw_tbloperatormargin MAR
				ON MAR.operator_guid = REC.ext_operator_guid
				AND MAR.operatortype = 'Prepaid'
				AND MAR.activeflag = 1
				AND REC.recharge_amt BETWEEN MAR.value_from AND MAR.value_to
		WHERE CONVERT(DATE,REC.createddatetime) >= CONVERT(DATE,DATEADD(DAY,(-1 * @days),GETDATE()))
		AND CONVERT(DATE,REC.createddatetime) <= CONVERT(DATE,GETDATE())
		AND ext_api_call_status_message = 'Success' AND ext_transaction_desc = 'Success'

		IF @debug = 1
		BEGIN
			SELECT '#t_tmp_mobilerecharge_cashback_before_delete' '#t_tmp_mobilerecharge_cashback', * FROM #t_tmp_mobilerecharge_cashback
		END

		/* identify already cashback rewarded txns and delete from temp table */
		DELETE FROM #t_tmp_mobilerecharge_cashback WHERE recharge_id IN (SELECT transaction_reference_id FROM dbo.vw_tblusertransaction WHERE comment_desc = 'Mobile Recharge')

		/* generate new r_no */
		UPDATE REC SET
			REC.r_no = TMP.r_no
		FROM #t_tmp_mobilerecharge_cashback REC
			INNER JOIN ( SELECT ROW_NUMBER() OVER (ORDER BY recharge_id) as r_no, recharge_id FROM #t_tmp_mobilerecharge_cashback ) TMP
				ON TMP.recharge_id = REC.recharge_id

		IF @debug = 1
		BEGIN
			SELECT '#t_tmp_mobilerecharge_cashback_after_delete' '#t_tmp_mobilerecharge_cashback', * FROM #t_tmp_mobilerecharge_cashback
		END

		BEGIN TRAN

			/* update the lifetime cashback , available withdrawal amt in tbluser table */
			UPDATE USR SET
				 USR.lifetime_cash_back_amt = ISNULL(USR.lifetime_cash_back_amt,0) + TMP.cashback_amt
				,USR.available_withdrawl_cash_amt = ISNULL(USR.available_withdrawl_cash_amt,0) + TMP.cashback_amt
			FROM dbo.tbluser USR
				INNER JOIN ( SELECT user_guid, SUM(cashback_amt) as cashback_amt FROM #t_tmp_mobilerecharge_cashback TMP GROUP BY user_guid ) TMP
					ON TMP.user_guid = USR.user_guid

			PRINT 'No: of records updated with lifetime & available cashback in dbo.tbluser  : ' + CAST(@@ROWCOUNT AS VARCHAR(10))

			/* loop through all the eligible mobile recharge txn */
			DECLARE @run INT = 1, @user_guid VARCHAR(100), @recharge_id BIGINT, @cashback_amt DECIMAL(28,2), @cur_dt DATE = GETDATE(), @txn_status INT, @noti_status INT
		
			WHILE @run <= (SELECT COUNT(1) FROM #t_tmp_mobilerecharge_cashback)
			BEGIN
				SELECT @recharge_id = recharge_id, @user_guid = user_guid, @cashback_amt = cashback_amt FROM #t_tmp_mobilerecharge_cashback WHERE r_no = @run

				/* user txns */
				EXEC dbo.sp_save_user_transaction
					 @user_guid = @user_guid
					,@transaction_date = @cur_dt
					,@transaction_type = 'Mobile Recharge'
					,@transaction_reference_id = @recharge_id
					,@transaction_amt = @cashback_amt
					,@comment_desc = 'Mobile Recharge'
					,@created_by = 'AUTO'
					,@logged_by_process_nm = 'sp_update_recharge_transaction_cashback_job'
					,@status = @txn_status OUTPUT

				/* user email notification */
				EXEC dbo.sp_save_user_email_notification
					 @user_guid = @user_guid
					,@reference_type = 'Mobile Recharge'
					,@reference_id = @recharge_id
					,@email_template_nm = 'mobile_recharge'
					,@status = @noti_status OUTPUT

				SELECT @run = @run + 1
			END

			SELECT @status = 1--success

		COMMIT TRAN

		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_recharge_transaction_cashback_job', @event_dt = @event_dt, @refresh_status = 'Completed' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK

		DECLARE @error_ln INT, @error_msg VARCHAR(MAX)  
		SELECT @error_ln = ERROR_LINE(), @error_msg = ERROR_MESSAGE()  
		RAISERROR('%s',16,1,@error_msg)

		SELECT @status = 0--failure

		EXEC dbo.sp_save_job_event @job_nm = 'dbo.sp_update_recharge_transaction_cashback_job', @event_dt = @event_dt, @refresh_status = 'Error' ,@job_event_dtl_id = @job_event_dtl_id OUTPUT

	END CATCH

SET NOCOUNT ON

END
GO

CREATE TYPE [dbo].[typ_amazontracking_usermapping] AS TABLE (
    [amazon_usermapping_id] INT           NULL,
    [user_guid]             VARCHAR (100) NULL,
    [amazon_tracking_id]    INT           NULL,
    [comments_desc]         VARCHAR (MAX) NULL);
GO