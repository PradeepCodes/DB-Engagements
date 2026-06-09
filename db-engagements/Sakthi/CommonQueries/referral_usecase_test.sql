USE cazhondev
GO

SELECT 
	lifetime_cash_back_amt, available_withdrawl_cash_amt, referral_code, referral_amt
	, * --update u set referral_amt = 270
FROM dbo.tbluser u
WHERE user_email_id = 'sakthiprkU@gmail.com'

SELECT referred_by_user_email_id, is_purchase_completed, SUM(referral_amt) total_referral_amt, COUNT(1) as no_of_referral
FROM vw_tbluserreferral 
WHERE referred_by_user_email_id = 'sakthiprkU@gmail.com' GROUP BY referred_by_user_email_id, is_purchase_completed

SELECT * FROM vw_tbluserreferral WHERE referred_by_user_email_id = 'sakthiprkU@gmail.com'  
and user_email_id LIKE 'sruthespk@gmail.com%'
and user_email_id = 'sruthespk@gmail.com'
ORDER By createddatetime DESC

SELECT 
	lifetime_cash_back_amt, available_withdrawl_cash_amt, welcomebonus_guid, welcomebonus_amt
	,* --update u set u.user_email_id = concaT(user_email_id,LEFT(user_guid,8)), activeflag = 1
FROM dbo.tbluser u
WHERE 1=1
and user_email_id LIKE 'sruthespk@gmail.com%'
and user_email_id = 'sruthespk@gmail.com'
ORDER By createddatetime DESC

SELECT * FROM vw_tblshoppingtrip 
WHERE 1=1
and user_email_id LIKE 'sruthespk@gmail.com%' 
and user_email_id = 'sruthespk@gmail.com' 
ORDER BY createddatetime DESC

select * from vw_tblrechargetransaction where user_email_id  = 'sruthespk@gmail.com' order by createddatetime desc


declare @user_guid varchar(100)
select @user_guid = user_guid from tbluser where user_email_id = 'sruthespk@gmail.com'
exec sp_get_user_myearnings @user_Guid


/*
	--USE THE BELOW TO TEST THE SAME USER AGAIN & AGAIN

	update r set bonusrewards_guid = NULL, referral_amt = 0, is_purchase_completed = 0  FROM dbo.vw_tbluserreferral  r
	WHERE referred_by_user_email_id = 'sakthiprkU@gmail.com'  and user_email_id LIKE 'sruthespk@gmail.com%'  and user_email_id = 'sruthespk@gmail.com' 
	
	update u set u.welcomebonus_guid = NULL, welcomebonus_amt = 0
	FROM dbo.tbluser u WHERE 1=1 and user_email_id LIKE 'sruthespk@gmail.com%' and user_email_id = 'sruthespk@gmail.com'

	update s  set cashback_amt = 10,shoppingtripstatus_lkupmdid = '397ab385-6ad4-4ac8-933d-509cc6cd9d9a' from vw_tblshoppingtrip s 
	WHERE 1=1 and user_email_id LIKE 'sruthespk@gmail.com%'  and user_email_id = 'sruthespk@gmail.com' 

	select * from tbllkuplist where lkuplist_code like '%shoppingtripstatus%'

	update r set recharge_amt = 209 from vw_tblrechargetransaction r where user_email_id  = 'sruthespk@gmail.com'

*/
-----------------------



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

--approve shopping trip
/*
	DECLARE @shopping_cashback_list typ_shopping_cashback_list, @status INT

	INSERT INTO @shopping_cashback_list (shoppingtrip_id, shoppingtripstatus_lkupmdid, cashback_amt)
	SELECT 50500,'397ab385-6ad4-4ac8-933d-509cc6cd9d9a',10
	
	--select * from tbllkuplist WHERE lkuplist_code like '%shoppingtripstatus%'
	--cf1520c2-b6e2-44be-aab7-6fe902d26991 / 01559fc6-3e10-4e40-95fe-d1e3d0e33e9c / 397ab385-6ad4-4ac8-933d-509cc6cd9d9a / 47374798-fe9f-42fe-9510-ca659813cb50

	EXEC dbo.sp_update_shopping_cashback
		 @shopping_cashback_list = @shopping_cashback_list
		,@status = @status OUTPUT
*/

--select * from tblrechargeplandetail where recharge_amount = 209 and activeflag = 1 order by 1 desc

/*
	DECLARE @recharge_id BIGINT, @status INT
	EXEC dbo.sp_save_recharge_transaction_v1	
		 @reference_no = 'REF #'
		,@user_guid = 'A007EF01-821D-485A-B313-899585FB682A'
		,@recharge_amt ='209'
		,@recharge_mobileno ='9789246038'
		,@ext_opr_id = 'OPR # 1'
		,@ext_status_message ='Initiated'
		,@ext_operator = 'AR'
		,@cazhon_balance_amt = 10
		,@rechargeplandetail_id = 74421
		,@upi_id = 'UPI ID'
		,@external_amt= 199
		,@recharge_id = @recharge_id OUTPUT
		,@status = @status OUTPUT
		,@debug = 1

	SELECT @recharge_id '@recharge_id', @status '@status'

*/

/*
	DECLARE @status INT 
	EXEC dbo.sp_update_recharge_transaction @recharge_id = 40210, @ext_status_message = 'SUCCESS', @ext_transaction_id = 'TRAN #', @ext_transaction_desc = 'SUCCESS', @status = @status OUTPUT, @debug = 1
	SELECT @status
*/
--run below stored procedure to apply referral bonus & welcome bonus for referral & referred user

/*
	DECLARE @STATUS INT
	EXEC dbo.sp_update_user_referral_amount_job @status = @status OUTPUT, @debug = 1
*/
-----------------------

SELECT
DISTINCT
ROW_NUMBER() OVER (ORDER BY REF.referral_guid) as r_no
,REF.referral_guid
,REF.user_guid
,REF.referred_by_user_guid
--	,@bonusrewards_guid AS bonusrewards_guid
--	,@referral_bonus AS referral_bonus
--	,@ref_wb_bonusrewards_guid AS ref_wb_bonusrewards_guid
--	,@ref_wb_referral_bonus AS ref_wb_referral_bonus
--INTO #t_referral_user
,SHP.has_successful_shoppingtrip, REC.has_successful_mobile_recharge
FROM dbo.tbluserreferral REF (NOLOCK)
	OUTER APPLY
	(
		SELECT 
			CASE WHEN MAX(SHP.shoppingtrip_id) IS NULL THEN 'NO' ELSE 'YES' END as has_successful_shoppingtrip 
		FROM dbo.vw_tblshoppingtrip SHP (NOLOCK)
		WHERE SHP.shoppingtripstatus_code = '@shoppingtripstatus_approved' 
		AND SHP.user_guid = REF.user_guid
	)SHP
	OUTER APPLY
	(
		SELECT 
			CASE WHEN MAX(REC.recharge_id) IS NULL THEN 'NO' ELSE 'YES' END as has_successful_mobile_recharge 
		FROM dbo.vw_tblrechargetransaction REC (NOLOCK)
		WHERE REC.ext_api_call_status_message = 'Success' AND REC.ext_transaction_desc = 'Success'
		AND REC.recharge_amt >= 200 --get user who has done success recharge >= 200
		AND REC.user_guid = REF.user_guid
	)REC
WHERE REF.is_purchase_completed = 0
AND REF.active_flag = 1
AND ( SHP.has_successful_shoppingtrip = 'YES' OR REC.has_successful_mobile_recharge = 'YES' )