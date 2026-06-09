USE cazhon
GO

SELECT * FROM vw_tblbonusrewards WHERE bonusrewards_name LIKE '%refer%' ORDER BY rewardtype_code, end_date
--SELECT * FROM vw_tblbonusrewards WHERE bonusrewards_name LIKE '%Welcome%' ORDER BY end_date , rewardtype_code
--SELECT * FROM vw_tblbonusrewards WHERE bonusrewards_name LIKE 'Welcome Bonus' ORDER BY end_date , rewardtype_code

--Add new Referral Bonus
/*
	--deactive existing one
	UPDATE BON SET BON.end_date = '20240104', updated_by = 'SPK', updateddatetime = GETDATE(), updateddatetimeutc = GETUTCDATE()
	FROM tblbonusrewards BON
	WHERE BON.bonusrewards_guid = '1A09C742-18BA-4842-A70F-C7A70E4ABFC9'
	AND active_flag = 1

	DECLARE @status INT
	EXEC dbo.sp_save_bonus_rewards
 		 @rewardtype_lkupmdid = '9953a412-dd47-4c8b-a128-8473b2295987'
		,@bonusrewards_name = 'Referral Bonus'
		,@bonusrewards_desc= 'Referral Bonus'
		,@bonus_amt = 20
		,@start_date = '2024-01-05'
		,@end_date = '9999-12-31'
		,@redeemtype_lkupmdid = 'a392cb2b-6c79-47fe-ae01-934fc51b7dfc'
		,@status = @status OUTPUT
	GO

	
*/

--Add new Referral Welcome Bonus
/*
	--deactive existing one
	UPDATE BON SET BON.end_date = '20240104', updated_by = 'SPK', updateddatetime = GETDATE(), updateddatetimeutc = GETUTCDATE()
	FROM tblbonusrewards BON
	WHERE BON.bonusrewards_guid = '83EBC8F0-9F7F-42B2-842B-98F86550A57D'
	AND active_flag = 1
	GO

	DECLARE @status INT
	EXEC dbo.sp_save_bonus_rewards
 		 @rewardtype_lkupmdid = 'd317899a-d41a-45bc-8be1-fc8d7cdf028b'
		,@bonusrewards_name = 'Referral Welcome Bonus'
		,@bonusrewards_desc= 'Referral Welcome Bonus'
		,@bonus_amt = 5
		,@start_date = '2024-01-05'
		,@end_date = '9999-12-31'
		,@redeemtype_lkupmdid = 'a392cb2b-6c79-47fe-ae01-934fc51b7dfc'
		,@status = @status OUTPUT
	GO

	
*/





select
	welcomebonus_guid,
	* 
from tbluser 
where createddatetime >= '20240104'
and welcomebonus_guid is not null
order by createddatetime desc

SELECT * From vw_tbluserreferral where createddatetime >= '20240104' 
--and referral_completed = 'YES' 
order by createddatetime desc--431

--SELECT referred_by_user_phone_number, COUNT(1)  From vw_tbluserreferral where createddatetime >= '20240101' group by referred_by_user_phone_number order by 2 desc


--select * from tbljobeventdtl where job_procesS_id in (select job_process_id from tbljobprocessdtl where job_nm = 'dbo.sp_update_user_referral_amount_job') order by 1  desc