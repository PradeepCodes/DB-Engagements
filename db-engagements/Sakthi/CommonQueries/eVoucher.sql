/*
	DECLARE @status INT
	EXEC dbo.sp_save_bonus_rewards
 		 @rewardtype_lkupmdid = 'ebe01838-506d-487a-a9ee-0f46c5d5db55'
		,@bonusrewards_name = 'CazhOn eVoucher'
		,@bonusrewards_desc= 'CazhOn eVoucher Rs.10000/-'
		,@bonus_amt = 10000
		,@start_date = '2025-12-05'
		,@end_date = '9999-12-31'
		,@redeemtype_lkupmdid = 'a392cb2b-6c79-47fe-ae01-934fc51b7dfc'
		,@status = @status OUTPUT
*/

--step 1 -- create coupon code reward type for specific amt - this can be done from Back Office > Admin > Bonus & Rewards if the specific amount doesnt exists
SELECT 
	* --update b set b.end_Date = '9999-12-31'--update b set b.bonusrewards_desc = 'CazhOn eVoucher Rs.50000/-', bonus_amt = 155 --update b set bonusrewards_name = 'CazhOn eVoucher'
FROM vw_tblbonusrewards b
WHERE active_flag = 1 
and rewardtype_code = '@rewardtypes_couponcode'
--and bonusrewards_guid = '3D12BCCE-08C7-4542-A772-41F684AB59AB'
order by bonus_amt desc

--step 2  --generate coupon code - need BO screen
--EXEC dbo.sp_generate_coupon_code 200,''


/*
	--0050 - 24869FAC-BE61-4F17-AEF8-318EFADA50DF
	--0100 - 7F8E5EAB-0861-4BF0-91D1-7E32AE81AA8B
	--0200 - 40F1FFD4-BC25-43DC-B6E4-6C13DE2FD116
	--0300 - 1E765749-1AE9-491F-8372-77C67475DECC
	--0500 - 43986E86-FEB6-4B73-A00C-E967D75D0427
	--1000 - FB84EF62-ADBF-448D-B856-10F27B3CDC21
	--2000 - 6E9DE8F0-D2A7-48B9-B3E9-261CCE05A07E
	--5000 - 02227838-D342-4B0A-8933-B1385AE46E9A
	--10000 - 31830733-074B-458F-A76E-7EF5EBDCBFBA
*/

--step 3 : map bonus reward to specific coupon  code  - need BO screen
select 
	* --update c set bonusrewards_Guid = 'FB84EF62-ADBF-448D-B856-10F27B3CDC21'--update c set is_Generic_code = 1--update c set end_date = GETDATE(),updateddatetime = getdate(), updateddatetimeutc = getutcdate()
	--update c set end_Date = '2024-12-31'
	--update c set c.is_coupon_issued = 1--, c.updateddatetime = GETDATE(), c.updateddatetimeutc = GETUTCDATE(), c.end_date = GETDATE()
from vw_tblcouponcode  c
where 1=1
--and end_date >= GETDATE()
--and bonusrewards_guid is null
and bonus_amt  = 1000
--and cast(createddatetime as date) = casT(getdate() as date)
--and end_date <= GETDATE()	
--and start_date <= '2024-08-26'
--where coupon_id = 23
--where coupon_id <> 2
--and is_generic_code = 0 
--and coupon_code IN ( '30449BC9' )
and is_coupon_issued = 0
ORDER BY createddatetime DESC

/*
	--step 4 : apply to specific user  
	DECLARE @status bit
	EXEC sp_apply_user_coupon_code 'C6A7AF25-347F-4A59-A383-3E7A976E2676','5BA30598',@status output
	select @status

*/


/*
	SELECT * FROm vw_tblusertransaction 
	WHERE 1=1
	AND coupon_code = '662EE8C6'
	AND transaction_amt = 50000
*/

select * from vw_tblcouponcode where coupon_code IN

(
	'662EE8C6','662EE8C6'
)

select * from vw_tblusertransaction where coupon_code IN

(
	'662EE8C6','662EE8C6'
)


SELECT * FROM dbo.vw_tbllkuplist WHERE lkuplist_mdid = '43986E86-FEB6-4B73-A00C-E967D75D0427'
GO

SELECT * FROM dbo.vw_tblbonusrewards WHERE rewardtype_code = '@rewardtypes_couponcode' ORDER BY BONUS_Amt
GO

SELECT * FROM dbo.vw_tblcouponcode WHERE bonusrewards_guid = '24869FAC-BE61-4F17-AEF8-318EFADA50DF'
GO