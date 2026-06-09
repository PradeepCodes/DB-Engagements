--select * from tbllkuplist where lkuplist_code LIKE '%@transactiontype%'

--select * from tbllkuplist where lkuplist_code LIKE '%@redeemtype%'

--select * from tbllkuplist where lkuplist_code LIKE '%@rewardtypes_C%'

--select * from vw_tblbonusrewards where active_flag = 1 --and bonusrewards_desc = 'Welcome Bonus' 
--and rewardtype_lkupmdid IN (select lkuplist_mdid from tbllkuplist where lkuplist_code LIKE '%@rewardtypes_C%')
--order by rewardtype


select * from tblbonusrewards where active_flag = 1 --and bonusrewards_desc = 'Welcome Bonus' 
and rewardtype_lkupmdid IN (select lkuplist_mdid from tbllkuplist where lkuplist_code LIKE '%@rewardtypes_C%')

select * FROM vw_tblusertransaction WHERE user_email_id = 'sakthiprku@gmail.com'   order by transaction_id desc

/*
select transactiontype_lkupmdid, transactiontype, comment_desc, logged_by_process_nm, count(1) as cnt from vw_tblusertransaction 
group  by transactiontype_lkupmdid, transactiontype, comment_desc, logged_by_process_nm order by 1,2
*/

RETURN
select top  10 * FROM vw_tblusertransaction


--ADD VALIDATION FOR CAZHON50 FOR 2ND TIME

--select distinct coupon_code from vw_tblusertransaction



--dbo.sp_save_user_transaction

--dbo.sp_save_user_bonusrewards
--dbo.sp_save_user_profile
--dbo.sp_update_missing_cashback
--dbo.sp_update_recharge_transaction_cashback_job
--dbo.sp_update_shopping_cashback
--dbo.sp_update_shoppingtrip_status_job
--dbo.sp_update_user_referral_amount_job

--****** CUOPON CODE IN TBLUSER TXN ****